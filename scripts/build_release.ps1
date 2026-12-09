$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$AppDir = Join-Path $Root "01_APLICATIVO_CLIENTE"
$OutDir = Join-Path $Root "APKS_COMPILADOS"

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

Push-Location $AppDir
try {
  Write-Host "1/3 - Running flutter analyze..."
  flutter analyze
  if ($LASTEXITCODE -ne 0) { throw "flutter analyze failed" }

  Write-Host "2/3 - Building Flutter Web (release)..."
  flutter build web --release
  if ($LASTEXITCODE -ne 0) { throw "flutter build web failed" }

  $WebDest = Join-Path $OutDir "web"
  if (Test-Path $WebDest) { Remove-Item -Recurse -Force $WebDest }
  Copy-Item -Recurse -Force (Join-Path $AppDir "build\web") $WebDest

  Write-Host "3/3 - Building Android Release APK..."
  flutter build apk --release --split-per-abi
  if ($LASTEXITCODE -ne 0) { throw "flutter build apk failed" }

  Copy-Item -Force (Join-Path $AppDir "build\app\outputs\flutter-apk\*.apk") $OutDir
  Write-Host "Build concluido com sucesso! Artefatos em: $OutDir"
}
finally {
  Pop-Location
}
