# Installs the release APK on a phone connected by USB (USB debugging on).
# For R43 the APK must also be installed "from the file over mobile data":
# send releases\reading_tracker-<version>-arm64-v8a.apk to the phone
# (Telegram / Google Drive) and open it there.
param([string]$Version = "1.0.1")
Set-Location (Join-Path $PSScriptRoot "..")
adb install -r "releases/reading_tracker-$Version-arm64-v8a.apk"
