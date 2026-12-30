$ErrorActionPreference = 'Stop'

$name = 'OpenSSH.Server~~~~0.0.1.0'
$capability = Get-WindowsCapability -Online -Name $name
if (-not $capability) { throw "Windows does not report the $name capability." }
if ($capability.State -eq 'Installed') { return }
if ($capability.State -in @('InstallPending', 'UninstallPending')) {
    throw 'Restart Windows and apply the profile again. OpenSSH Server has a pending change.'
}

$version = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$useCab = $version.InstallationType -eq 'Client' -and
    $version.CurrentBuildNumber -in @('26100', '26200') -and
    [Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq 'X64'

if ($useCab) {
    # The byte range is valid only for this Microsoft Windows 11 24H2/25H2 x64 FoD ISO.
    $iso = 'https://software-static.download.prss.microsoft.com/dbazure/888969d5-f34g-4e03-ac9d-1f9786c66749/26100.1.240331-1435.ge_release_amd64fre_CLIENT_LOF_PACKAGES_OEM.iso'
    $expectedHash = 'FC40C1573A6DACD58C57E2D85FB6FE9B75A7883B054CC541AA9929453CF7C5CC'
    $source = Join-Path ([IO.Path]::GetTempPath()) "openssh-fod-$([guid]::NewGuid())"
    New-Item -ItemType Directory -Path $source | Out-Null
    try {
        $cab = Join-Path $source 'OpenSSH-Server-Package~31bf3856ad364e35~amd64~~.cab'
        $curl = Join-Path $env:WINDIR 'System32\curl.exe'
        $curlArgs = @(
            '--disable', '--fail', '--silent', '--show-error',
            '--connect-timeout', '15', '--max-time', '120',
            '--range', '5576660992-5578990579', '--max-filesize', '2329588',
            '--output', $cab, $iso
        )
        Write-Host 'Downloading the OpenSSH Server CAB from Microsoft.'
        & $curl @curlArgs
        if ($LASTEXITCODE -ne 0) { throw "OpenSSH Server CAB download failed (curl exit code $LASTEXITCODE)." }
        if ((Get-FileHash -LiteralPath $cab -Algorithm SHA256).Hash -ne $expectedHash) {
            throw 'OpenSSH Server CAB checksum mismatch. The capability was not installed.'
        }
        Write-Host 'Installing OpenSSH Server from the CAB.'
        $install = Add-WindowsCapability -Online -Name $name -Source $source -LimitAccess
    } finally {
        Remove-Item -LiteralPath $source -Recurse -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host 'Installing OpenSSH Server from the configured Windows capability source.'
    $install = Add-WindowsCapability -Online -Name $name
}

if ($install.RestartNeeded) {
    throw 'Restart Windows and apply the profile again to finish installing OpenSSH Server.'
}
if ((Get-WindowsCapability -Online -Name $name).State -ne 'Installed') {
    throw 'Windows did not report OpenSSH Server as installed after the capability install.'
}
