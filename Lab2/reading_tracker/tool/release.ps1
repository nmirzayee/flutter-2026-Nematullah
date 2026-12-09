# Builds a signed, obfuscated release APK, archives the symbols and proves
# the signature (R39-R44). Usage, from the project folder:
#   powershell -ExecutionPolicy Bypass -File tool\release.ps1 -Version 1.0.0 -Build 1
#   powershell -ExecutionPolicy Bypass -File tool\release.ps1 -Version 1.0.1 -Build 2
# Add -Publish to create the GitHub Release with the gh CLI
# (https://cli.github.com, after `gh auth login`).

param(
    [string]$Version = "1.0.1",
    [int]$Build = 2,
    [switch]$Publish
)

Set-Location (Join-Path $PSScriptRoot "..")

function Stop-If-Failed($what) {
    if ($LASTEXITCODE -ne 0) {
        Write-Host "$what failed." -ForegroundColor Red
        exit 1
    }
}

if (-not (Test-Path android/key.properties)) {
    Write-Host "android/key.properties is missing - the APK would be signed with the debug key." -ForegroundColor Red
    exit 1
}

flutter pub get
Stop-If-Failed "flutter pub get"

flutter build apk --release --split-per-abi --obfuscate `
    "--split-debug-info=symbols/$Version" `
    "--build-name=$Version" "--build-number=$Build" `
    --dart-define-from-file=env/prod.json
Stop-If-Failed "flutter build apk"

$apk = "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk"
New-Item -ItemType Directory -Force releases | Out-Null
$named = "releases/reading_tracker-$Version-arm64-v8a.apk"
Copy-Item $apk $named -Force
Compress-Archive -Force -Path "symbols/$Version/*" -DestinationPath "releases/symbols-$Version.zip"

# keytool ships with Java / Android Studio; look in the usual places.
$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool) {
    $candidates = @(
        "$env:JAVA_HOME\bin\keytool.exe",
        "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe",
        "$env:ProgramFiles\Android\Android Studio\jre\bin\keytool.exe"
    )
    $keytool = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if ($keytool) {
    & $keytool -printcert -jarfile $apk | Out-File -Encoding utf8 docs/keystore_printcert.txt
    Write-Host "Signature written to docs/keystore_printcert.txt"
} else {
    Write-Host "keytool not found - install Android Studio or set JAVA_HOME, then run again." -ForegroundColor Yellow
}

Write-Host "`nAPK:     $named" -ForegroundColor Green
Write-Host "Symbols: releases/symbols-$Version.zip" -ForegroundColor Green

if ($Publish) {
    git tag "v$Version"
    git push origin "v$Version"
    gh release create "v$Version" $named "releases/symbols-$Version.zip" `
        --title "Reading Tracker $Version" --notes-file CHANGELOG.md
    Stop-If-Failed "gh release create"
}
