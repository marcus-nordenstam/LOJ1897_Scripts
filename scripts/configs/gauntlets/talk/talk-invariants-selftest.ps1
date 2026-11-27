# The talk-invariants self-test: the trace script talk-invariants-selftest.txt implants each forbidden
# state into the real-clock gauntlet's run (talk-invariants-real.mc), and every audit it can implant for
# must count it, every law it implants for must see it. Exit 0 proven, 1 a guard that did not fire, 2 broken.
#   powershell -File talk-invariants-selftest.ps1 -Msim <msim.exe> [-Scripts <scripts root>]

param([Parameter(Mandatory = $true)][string]$Msim, [string]$Scripts = "")

$talk_dir = $PSScriptRoot
$configs_dir = (Resolve-Path (Join-Path $talk_dir "..\..")).Path
if ($Scripts -eq "") { $Scripts = (Resolve-Path (Join-Path $configs_dir "..")).Path }
$out = Join-Path $env:TEMP "talk-invariants-selftest.txt"
Push-Location $configs_dir
& $Msim --cfg gauntlets/talk/talk-invariants-real.mc --script-path $Scripts --timestamp-output --trace-script (Join-Path $talk_dir "talk-invariants-selftest.txt") *> $out
$code = $LASTEXITCODE
Pop-Location
if ($code -ne 0) {
    Write-Host "selftest BROKEN: msim exited $code (output $out)"
    exit 2
}
$text = Get-Content $out -Raw
$audits = @("audit-no-hail-within-talk", "audit-only-hail-then-take-up", "audit-one-talk-each",
            "audit-no-ping-pong", "audit-no-rehail-after-leave")
$worst = 0
foreach ($audit in $audits) {
    $count = ([regex]::Matches($text, "expectation failed in $audit")).Count
    if ($count -gt 0) { Write-Host "proven  $audit counted $count" }
    else { Write-Host "FAILED  $audit never counted its implanted state"; $worst = 1 }
}
$proven = ([regex]::Matches($text, "talk-invariants selftest PROVEN")).Count
foreach ($m in [regex]::Matches($text, "talk-invariants selftest FAILED: [^\r\n]*")) { Write-Host "FAILED  $($m.Value)"; $worst = 1 }
Write-Host "proven  $proven law and gate checks"
if ($proven -ne 5) { Write-Host "FAILED  expected 5 law and gate checks proven, got $proven"; $worst = 1 }
Write-Host "unproven by implant: audit-no-say-outside-talk (I2, counted at the line's onset), audit-one-verbal-act (I5) and audit-no-hail-into-crowd (I8, counted in the second a hail begins) - a running act cannot be implanted"
exit $worst
