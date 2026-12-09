# Runs every check the lab asks for and saves the outputs in docs/checks/
# (R10, R35, R37). Usage, from the project folder:
#   powershell -ExecutionPolicy Bypass -File tool\check.ps1

Set-Location (Join-Path $PSScriptRoot "..")
$out = "docs/checks"
New-Item -ItemType Directory -Force $out | Out-Null
$failed = @()

function Run-Step($name, $file, [scriptblock]$command) {
    Write-Host "`n=== $name ===" -ForegroundColor Cyan
    $text = & $command 2>&1 | Out-String
    $code = $LASTEXITCODE
    $header = "`$ $name`r`n# $(Get-Date -Format 'yyyy-MM-dd HH:mm') - exit code $code`r`n"
    ($header + $text) | Out-File -Encoding utf8 (Join-Path $out $file)
    Write-Host $text
    if ($code -ne 0) { $script:failed += $name }
}

Run-Step "flutter pub get" "pub_get.txt" { flutter pub get }

# Formats first, then checks that nothing is left to change.
Write-Host "`n=== dart format . ===" -ForegroundColor Cyan
dart format . | Out-Null
Run-Step "dart format --output=none --set-exit-if-changed ." "dart_format.txt" {
    dart format --output=none --set-exit-if-changed .
}

Run-Step "flutter analyze" "flutter_analyze.txt" { flutter analyze }
Run-Step "flutter test" "flutter_test.txt" { flutter test --reporter expanded }

# R10: package:http only in core/api/* and *_repository.dart.
Write-Host "`n=== check layers ===" -ForegroundColor Cyan
$bad = Get-ChildItem lib -Recurse -Filter *.dart |
    Where-Object { Select-String -Path $_.FullName -Pattern "package:http" -Quiet } |
    Where-Object { $_.FullName -notmatch '[\\/]core[\\/]api[\\/]' -and $_.Name -notmatch '_repository\.dart$' } |
    ForEach-Object { $_.FullName }
$layers = if ($bad) { $bad -join "`r`n" } else { "(nothing printed - layers are clean)" }
"`$ tool/check_layers`r`n$layers" | Out-File -Encoding utf8 (Join-Path $out "check_layers.txt")
Write-Host $layers
if ($bad) { $failed += "check layers" }

# R3: who committed what (only inside a git repository).
if (Test-Path .git) {
    git shortlog -sn --all | Out-File -Encoding utf8 (Join-Path $out "git_shortlog.txt")
}

if ($failed.Count -eq 0) {
    Write-Host "`nAll checks passed. Outputs are in $out." -ForegroundColor Green
} else {
    Write-Host "`nFailed: $($failed -join ', '). See $out." -ForegroundColor Red
    exit 1
}
