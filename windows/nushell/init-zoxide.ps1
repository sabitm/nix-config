# WinGet can add this link before the current switch process sees the updated PATH.
$zoxide = Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\zoxide.exe'
if (-not (Test-Path -LiteralPath $zoxide -PathType Leaf)) {
    $zoxide = Get-Command zoxide.exe -CommandType Application -ErrorAction SilentlyContinue |
        Select-Object -First 1 -ExpandProperty Source
}
if (-not $zoxide) {
    throw 'zoxide.exe was not found. Check the WinGet installation.'
}

$lines = @(& $zoxide init nushell)
if ($LASTEXITCODE -ne 0 -or $lines.Count -eq 0) {
    throw 'zoxide init nushell did not generate a configuration.'
}
$text = ($lines -join [Environment]::NewLine) + [Environment]::NewLine
$autoload = Join-Path $env:APPDATA 'nushell\autoload'
$target = Join-Path $autoload 'zoxide.nu'
if (-not (Test-Path -LiteralPath $target -PathType Leaf) -or [IO.File]::ReadAllText($target) -cne $text) {
    [IO.Directory]::CreateDirectory($autoload) | Out-Null
    [IO.File]::WriteAllText($target, $text, [Text.UTF8Encoding]::new($false))
}
