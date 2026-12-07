# Restore missing files in an existing SrankFlag 1.2.14.6 installation.
# Close FF14 and XIVLauncherCN completely before running.
[CmdletBinding()]
param([string]$ZipPath = '', [string]$LauncherData = (Join-Path $env:APPDATA 'XIVLauncherCN'))
$ErrorActionPreference = 'Stop'
$version = '1.2.14.6'
$expected = '092bc92161c36d2abccce77fd16a6702d4fd16073c92d946c81670d3b6d66112'
$uri = 'https://github.com/2077-SA/FF14-Srank-Dalamud-Releases/releases/download/v1.2.14.6/SrankFlag.zip'
if (Get-Process -Name 'ffxiv_dx11','ffxiv','XIVLauncher','XIVLauncherCN' -ErrorAction SilentlyContinue) {
    throw 'Close FF14 and XIVLauncher completely, then run again.'
}
$target = Join-Path $LauncherData "installedPlugins\SrankFlag\$version"
$localManifest = Join-Path $target 'SrankFlag.json'
if (!(Test-Path -LiteralPath $localManifest -PathType Leaf)) {
    throw 'Existing installation manifest not found. Reinstall via the Dalamud plugin installer first; this tool does not create installation records.'
}
$local = Get-Content -LiteralPath $localManifest -Raw | ConvertFrom-Json
if ($local.InternalName -cne 'SrankFlag' -or $local.AssemblyVersion -ne $version) { throw 'Unexpected local plugin identity or version.' }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('SrankFlag-repair-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    if (!$ZipPath) {
        $ZipPath = Join-Path $tmp 'SrankFlag.zip'
        Invoke-WebRequest -Uri $uri -OutFile $ZipPath -UseBasicParsing
    }
    if ((Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $expected) {
        throw 'ZIP SHA256 mismatch; no installation files were changed.'
    }
    $stage = Join-Path $tmp 'stage'
    Expand-Archive -LiteralPath $ZipPath -DestinationPath $stage
    $manifest = Get-Content -LiteralPath (Join-Path $stage 'SrankFlag.json') -Raw | ConvertFrom-Json
    if ($manifest.InternalName -cne 'SrankFlag' -or $manifest.AssemblyVersion -ne $version -or $manifest.DalamudApiLevel -ne 15) { throw 'Unexpected package manifest.' }
    $required = @('SrankFlag.dll','SrankFlag.deps.json','KamiToolKit.dll','FFXIVClientStructs.Expansion.dll','icon.png','srank_data.json','KamiToolKit.LICENSE','THIRD-PARTY-NOTICES.md')
    foreach ($name in $required) {
        $f = Get-Item -LiteralPath (Join-Path $stage $name)
        if ($f.PSIsContainer -or $f.Length -le 0) { throw "Missing or empty package entry: $name" }
    }
    $maps = @(Get-ChildItem -LiteralPath (Join-Path $stage 'maps') -Filter '*.jpg' -File)
    if ($maps.Count -ne 94) { throw 'Expected exactly 94 map images.' }
    $restored = 0
    # Restore missing resources/dependencies first, main DLL last. Do not overwrite user files.
    foreach ($name in ($required | Where-Object { $_ -ne 'SrankFlag.dll' })) {
        $dst = Join-Path $target $name
        if (!(Test-Path -LiteralPath $dst)) { Copy-Item -LiteralPath (Join-Path $stage $name) -Destination $dst; $restored++ }
    }
    $mapTarget = Join-Path $target 'maps'
    if (!(Test-Path -LiteralPath $mapTarget)) { New-Item -ItemType Directory -Path $mapTarget | Out-Null }
    foreach ($map in $maps) {
        $dst = Join-Path $mapTarget $map.Name
        if (!(Test-Path -LiteralPath $dst)) { Copy-Item -LiteralPath $map.FullName -Destination $dst; $restored++ }
    }
    $dll = Join-Path $target 'SrankFlag.dll'
    if (!(Test-Path -LiteralPath $dll)) { Copy-Item -LiteralPath (Join-Path $stage 'SrankFlag.dll') -Destination $dll; $restored++ }
    foreach ($name in @('SrankFlag.dll','SrankFlag.deps.json','KamiToolKit.dll','FFXIVClientStructs.Expansion.dll')) {
        $actual = (Get-FileHash -LiteralPath (Join-Path $target $name) -Algorithm SHA256).Hash
        $wanted = (Get-FileHash -LiteralPath (Join-Path $stage $name) -Algorithm SHA256).Hash
        if ($actual -ne $wanted) { throw "Existing file differs from the release: $name. Reinstall via Dalamud; existing files were not overwritten." }
    }
    Write-Host "Restored $restored missing files. Main DLL and dependencies match release. Existing settings and manifest were preserved."
    Write-Host 'Restart the game and enable SrankFlag. If the DLL disappears again, inspect Windows Security protection history; do not disable security protection.'
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
