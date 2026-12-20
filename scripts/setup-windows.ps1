#Requires -Version 5.1
[CmdletBinding()]
param(
    [switch] $Install,
    [switch] $Apply
)

$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) {
    throw 'Run this script on Windows.'
}
if ($Install -and $Apply) {
    throw 'Run -Install and -Apply separately.'
}

$revision = 'b080d3d0849a64b9c18aaf64ad0315cc598bcdc7'
$novaVersion = 'v0.14.0.0'
$programs = Join-Path $env:LOCALAPPDATA 'Programs'
$installDir = Join-Path $programs "nix-windows-$revision"
$cli = Join-Path $installDir 'bin\nix-windows.ps1'
$installer = Join-Path $installDir 'install.ps1'
$nova = Join-Path $programs 'nova-nix-windows-x64\bin\nova-nix.exe'

if ($Install) {
    if (-not (Test-Path -LiteralPath $cli -PathType Leaf)) {
        if (Test-Path -LiteralPath $installDir) {
            throw "The nix-windows checkout at '$installDir' is incomplete. Move it aside and run -Install again."
        }
        $temp = Join-Path ([IO.Path]::GetTempPath()) "nix-windows-$([guid]::NewGuid())"
        New-Item -ItemType Directory -Path $temp | Out-Null
        try {
            $archive = Join-Path $temp 'nix-windows.zip'
            Invoke-WebRequest -Uri "https://github.com/wosahq/nix-windows/archive/$revision.zip" -OutFile $archive -UseBasicParsing
            Expand-Archive -LiteralPath $archive -DestinationPath $temp
            $checkout = Join-Path $temp "nix-windows-$revision"
            if (-not (Test-Path -LiteralPath (Join-Path $checkout 'install.ps1') -PathType Leaf) -or
                -not (Test-Path -LiteralPath (Join-Path $checkout 'bin\nix-windows.ps1') -PathType Leaf)) {
                throw 'The nix-windows archive is incomplete.'
            }
            New-Item -ItemType Directory -Path $programs -Force | Out-Null
            Move-Item -LiteralPath $checkout -Destination $installDir
        } finally {
            Remove-Item -LiteralPath $temp -Recurse -Force
        }
    }

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $installer -Version $novaVersion
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $nova -PathType Leaf)) {
        throw "The nix-windows installer did not finish successfully (exit code $LASTEXITCODE)."
    }
    Write-Host 'Run this script without flags to preview the configuration.'
    return
}

if (-not (Test-Path -LiteralPath $cli -PathType Leaf) -or -not (Test-Path -LiteralPath $nova -PathType Leaf)) {
    throw 'The pinned nix-windows tools are not installed. Run this script with -Install first.'
}

$config = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\windows\configuration.nix')).ProviderPath
$switchArgs = @('switch', '-Config', $config)
if (-not $Apply) {
    $switchArgs += '-DryRun'
}

$previousNova = $env:NIXWIN_NOVA_NIX
try {
    $env:NIXWIN_NOVA_NIX = $nova
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $cli @switchArgs
    $status = $LASTEXITCODE
} finally {
    $env:NIXWIN_NOVA_NIX = $previousNova
}
exit $status
