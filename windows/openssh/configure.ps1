$ErrorActionPreference = 'Stop'

$service = Get-Service -Name sshd
$bin = Join-Path $env:WINDIR 'System32\OpenSSH'
$sshd = Join-Path $bin 'sshd.exe'
$sshDir = Join-Path $env:ProgramData 'ssh'
$config = Join-Path $sshDir 'sshd_config'

$ruleName = 'OpenSSH-Server-In-TCP'
$ruleSettings = @{
    Name = $ruleName
    Direction = 'Inbound'
    Action = 'Allow'
    Profile = @('Private', 'Public')
    Protocol = 'TCP'
    LocalPort = '22'
    RemoteAddress = 'LocalSubnet'
}
$rule = Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue
if ($rule) {
    $address = $rule | Get-NetFirewallAddressFilter
    $port = $rule | Get-NetFirewallPortFilter
    $profiles = $rule.Profile -split '\s*,\s*'
    if ((Compare-Object -ReferenceObject $ruleSettings.Profile -DifferenceObject $profiles) -or
        $rule.Direction -ne 'Inbound' -or $rule.Action -ne 'Allow' -or
        ($address.RemoteAddress -join ',') -ne 'LocalSubnet' -or $port.Protocol -notin @('TCP', '6') -or
        ($port.LocalPort -join ',') -ne '22') {
        Set-NetFirewallRule @ruleSettings | Out-Null
    }
}

$exists = Test-Path -LiteralPath $config -PathType Leaf
$base = if ($exists) { $config } else { Join-Path $bin 'sshd_config_default' }
$lines = [IO.File]::ReadAllLines($base)
if ($lines -match '^\s*Include(?=[\s=]|$)') {
    throw 'sshd_config has an active Include. Review the included files before applying the SSH profile.'
}

# Remove active overrides inside Match blocks as well as in the global section.
$marker = '# SSH settings managed by nix-windows'
$managed = @($marker, 'Port 22', 'PubkeyAuthentication yes', 'PasswordAuthentication no', 'AuthenticationMethods publickey')
$settings = $lines | Where-Object {
    $_ -ne $marker -and $_ -notmatch '^\s*(Port|PubkeyAuthentication|PasswordAuthentication|AuthenticationMethods)(?=[\s=]|$)'
}
$desired = $managed + @($settings)
$changed = -not $exists -or ($lines -join "`n") -cne ($desired -join "`n")

$needsValidation = $changed -or $service.Status -ne 'Running'
if ($needsValidation) {
    # Before the first service start, create the config directory with the inbox OpenSSH permissions.
    if (-not (Test-Path -LiteralPath $sshDir -PathType Container)) {
        $security = New-Object System.Security.AccessControl.DirectorySecurity
        $security.SetSecurityDescriptorSddlForm('O:BAD:PAI(A;OICI;FA;;;SY)(A;OICI;FA;;;BA)(A;OICI;0x1200a9;;;AU)')
        [IO.Directory]::CreateDirectory($sshDir, $security) | Out-Null
    }
    if (-not (Test-Path -LiteralPath (Join-Path $sshDir 'ssh_host_ed25519_key') -PathType Leaf)) {
        & (Join-Path $bin 'ssh-keygen.exe') -A
        if ($LASTEXITCODE -ne 0) { throw 'OpenSSH host key generation failed.' }
    }
}

# ssh-keygen runs under the elevated user, but sshd checks the keys as LocalSystem.
$systemSid = 'S-1-5-18'
$adminsSid = 'S-1-5-32-544'
$sidType = [Security.Principal.SecurityIdentifier]
$sections = [Security.AccessControl.AccessControlSections]'Owner, Access'
foreach ($name in 'ssh_host_ecdsa_key', 'ssh_host_ed25519_key', 'ssh_host_rsa_key') {
    $key = Join-Path $sshDir $name
    if (-not (Test-Path -LiteralPath $key -PathType Leaf)) { continue }
    if ((Get-Item -LiteralPath $key -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "Refusing to change permissions on a linked host key: $key"
    }

    $acl = Get-Acl -LiteralPath $key
    $owner = $acl.GetOwner($sidType).Value
    $rules = $acl.GetAccessRules($true, $true, $sidType)
    $fullControl = @($rules | Where-Object {
        -not $_.IsInherited -and $_.AccessControlType -eq 'Allow' -and $_.FileSystemRights -eq 'FullControl'
    } | ForEach-Object { $_.IdentityReference.Value })
    if ($acl.AreAccessRulesProtected -and $owner -in @($systemSid, $adminsSid) -and
        $rules.Count -eq 2 -and $systemSid -in $fullControl -and $adminsSid -in $fullControl) { continue }

    $acl.SetSecurityDescriptorSddlForm('O:BAD:P(A;;FA;;;SY)(A;;FA;;;BA)', $sections)
    Set-Acl -LiteralPath $key -AclObject $acl
    Write-Host "Secured OpenSSH private host key: $key"
}

if ($needsValidation) {
    $id = [guid]::NewGuid().ToString('N')
    $candidate = Join-Path $sshDir "sshd_config.nixwin-$id.tmp"
    try {
        $validate = $config
        if ($changed) {
            [IO.File]::WriteAllLines($candidate, [string[]] $desired, [Text.UTF8Encoding]::new($false))
            $validate = $candidate
        }
        & $sshd -t -f $validate
        if ($LASTEXITCODE -ne 0) { throw 'OpenSSH rejected the configuration. The active file was not replaced.' }

        if ($changed -and $exists) {
            $backup = Join-Path $sshDir "sshd_config.nixwin-$id.bak"
            [IO.File]::Replace($candidate, $config, $backup)
            Write-Host "Saved previous OpenSSH configuration to $backup"
        } elseif ($changed) {
            [IO.File]::Move($candidate, $config)
        }
    } finally {
        if (Test-Path -LiteralPath $candidate) { Remove-Item -LiteralPath $candidate -Force }
    }
}

$defaultShell = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
if (-not (Test-Path -LiteralPath $defaultShell -PathType Leaf)) {
    throw "Windows PowerShell was not found: $defaultShell"
}

$openSshRegistry = 'HKLM:\SOFTWARE\OpenSSH'
if (-not (Test-Path -LiteralPath $openSshRegistry)) {
    New-Item -Path $openSshRegistry | Out-Null
}
$key = Get-Item -LiteralPath $openSshRegistry
if ($key.GetValue('DefaultShell') -ne $defaultShell -or $key.GetValueKind('DefaultShell') -ne 'String') {
    New-ItemProperty -LiteralPath $openSshRegistry -Name DefaultShell -Value $defaultShell -PropertyType String -Force | Out-Null
}

if ($service.StartType -ne 'Automatic') { Set-Service -Name sshd -StartupType Automatic }
if ($service.Status -ne 'Running') {
    Start-Service -Name sshd
} elseif ($changed) {
    Restart-Service -Name sshd
}

if (-not $rule) {
    New-NetFirewallRule @ruleSettings -DisplayName 'OpenSSH Server (SSH)' -Enabled True | Out-Null
} elseif ($rule.Enabled -ne 'True') {
    Enable-NetFirewallRule -Name $ruleName | Out-Null
}
