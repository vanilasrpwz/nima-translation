# Builds dist/NimaTranslation-<ver>.zip: BepInEx + plugin + all languages, laid out like the game folder (unpack it there)
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build.ps1 [-Version 1.2.3] [-SkipBuild]
# Downloads BepInEx 5 (pinned by SHA256) into .cache/. Works the same locally and in GitHub Actions.
param([string]$Version, [switch]$SkipBuild)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = Split-Path $PSScriptRoot -Parent
$cache = Join-Path $root ".cache"
$dist = Join-Path $root "dist"
New-Item -ItemType Directory -Force $cache, $dist | Out-Null

$BepInExUrl = "https://github.com/BepInEx/BepInEx/releases/download/v5.4.23.6/BepInEx_win_x64_5.4.23.6.zip"
$BepInExSha = "6c57a714a892efb4e9e1fef63d608a3391f30ec984031c465404e4ee381a0755"

function Get-Pinned($url, $sha) {
    $f = Join-Path $cache ([IO.Path]::GetFileName($url))
    if (-not (Test-Path $f) -or (Get-FileHash $f -Algorithm SHA256).Hash -ne $sha) {
        Write-Host "Downloading $url"
        Invoke-WebRequest -Uri $url -OutFile $f -UseBasicParsing
        $h = (Get-FileHash $f -Algorithm SHA256).Hash
        if ($h -ne $sha) { Remove-Item $f -Force; throw "SHA256 mismatch for $url`n  expected $sha`n  got      $h" }
    }
    return $f
}

function Write-Text($from, $to) {
    # UTF-8 with BOM and CRLF, so Notepad shows it right
    $text = [IO.File]::ReadAllText($from, [Text.Encoding]::UTF8)
    $text = ($text -replace "`r`n", "`n") -replace "`n", "`r`n"
    [IO.File]::WriteAllText($to, $text, (New-Object Text.UTF8Encoding $true))
}

# ---- version: -Version > tag v1.2.3 (GitHub Actions) > VERSION file (+ "-ci.N" in Actions)
if (-not $Version) {
    if ($env:GITHUB_REF_TYPE -eq "tag" -and $env:GITHUB_REF_NAME -match '^v?(\d+\.\d+\.\d+.*)$') { $Version = $Matches[1] }
    else {
        $vf = Join-Path $root "VERSION"
        $Version = if (Test-Path $vf) { (Get-Content $vf -TotalCount 1).Trim() } else { "0.0.0" }
        if ($env:GITHUB_RUN_NUMBER) { $Version += "-ci.$($env:GITHUB_RUN_NUMBER)" }
    }
}
if ($Version -notmatch '^(\d+)\.(\d+)\.(\d+)') { throw "Bad version '$Version' (expected 1.2.3)" }
$numVersion = "$($Matches[1]).$($Matches[2]).$($Matches[3])"
Write-Host "Version $Version"

# ---- BepInEx 5
$bep = Join-Path $cache "bepinex"
if (-not (Test-Path (Join-Path $bep "BepInEx\core\BepInEx.dll"))) {
    $zip = Get-Pinned $BepInExUrl $BepInExSha
    if (Test-Path $bep) { Remove-Item $bep -Recurse -Force }
    New-Item -ItemType Directory -Force $bep | Out-Null
    Expand-Archive -LiteralPath $zip -DestinationPath $bep
}

# ---- plugin DLL
$out = Join-Path $cache "build"
if (-not $SkipBuild) {
    $proj = Join-Path $root "src\NimaTranslation\NimaTranslation.csproj"
    $buildArgs = @("build", $proj, "-c", "Release", "-o", $out, "/p:Version=$numVersion", "/p:InformationalVersion=$Version", "-nologo")
    & dotnet @buildArgs
    if ($LASTEXITCODE -ne 0) { throw "dotnet build failed ($LASTEXITCODE)" }
}
$dll = Join-Path $out "NimaTranslation.dll"
if (-not (Test-Path $dll)) { throw "Plugin DLL not found: $dll" }

# ---- stage = exact layout of the game folder
$stage = Join-Path $cache "stage"
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force $stage | Out-Null
Copy-Item (Join-Path $bep "*") $stage -Recurse -Force
$plug = Join-Path $stage "BepInEx\plugins\NimaTranslation"
New-Item -ItemType Directory -Force $plug | Out-Null
Copy-Item $dll $plug
Write-Text (Join-Path $root "docs\TECHNICAL.md") (Join-Path $plug "README.md")

# languages: language.json + strings.json (+ images) from languages/, fonts from the shared fonts/ (with their licences)
$fontFiles = @{}
Get-ChildItem (Join-Path $root "fonts") -Recurse -File | ForEach-Object { $fontFiles[$_.Name] = $_ }
$langs = @()
foreach ($l in Get-ChildItem (Join-Path $root "languages") -Directory) {
    foreach ($n in "language.json", "strings.json") {
        if (-not (Test-Path (Join-Path $l.FullName $n))) { throw "Language $($l.Name): $n missing" }
    }
    $meta = Get-Content (Join-Path $l.FullName "language.json") -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($meta.code -ne $l.Name) { throw "Language $($l.Name): code in language.json is '$($meta.code)'" }
    $dst = Join-Path $plug "languages\$($l.Name)"
    Copy-Item $l.FullName $dst -Recurse
    # diary.json is the source text for scripts/diary, the game does not need it
    Remove-Item (Join-Path $dst "images\diary.json") -ErrorAction SilentlyContinue
    if ($meta.fonts) {
        $fdst = Join-Path $dst "fonts"
        New-Item -ItemType Directory -Force $fdst | Out-Null
        foreach ($p in $meta.fonts.PSObject.Properties) {
            $name = [IO.Path]::GetFileName($p.Value)
            $src = $fontFiles[$name]
            if (-not $src) { throw "Language $($l.Name): font $name not found in fonts/" }
            Copy-Item $src.FullName $fdst -Force
            Get-ChildItem $src.DirectoryName -File | Where-Object { $_.Name -match '^(OFL|LICENSE)' } | Copy-Item -Destination $fdst -Force
        }
    }
    $mb = "{0:N2}" -f ((Get-ChildItem $dst -Recurse -File | Measure-Object Length -Sum).Sum / 1MB)
    Write-Host ("  {0,-6} {1,-20} {2} MB" -f $l.Name, $meta.name, $mb)
    $langs += $l.Name
}
if (-not $langs) { throw "No languages in languages/" }

# ---- zip
$zipOut = Join-Path $dist "NimaTranslation-$Version.zip"
if (Test-Path $zipOut) { Remove-Item $zipOut -Force }
Push-Location $stage
try { tar -a -cf $zipOut . } finally { Pop-Location }
if ($LASTEXITCODE -ne 0) { throw "tar failed" }
Write-Host "Created $zipOut ($("{0:N1}" -f ((Get-Item $zipOut).Length / 1MB)) MB)"
