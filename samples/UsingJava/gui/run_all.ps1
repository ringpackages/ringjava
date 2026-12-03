# Runs every GUI sample for 2.5 seconds (the windows open and close by themselves): .\run_all.ps1 [-Ring ring]
param([string]$Ring = "ring", [int]$Millis = 2500)
Set-Location $PSScriptRoot
$env:RINGJAVA_AUTOCLOSE = "$Millis"
$bad = 0
foreach ($f in Get-ChildItem -Filter "*.ring" | Where-Object { $_.Name -match "^[0-9]" } | Sort-Object Name) {
	$out = & $Ring $f.Name 2>&1 | Out-String
	if ($out -match "Error|Exception") { $bad++; Write-Host "FAIL $($f.Name)"; Write-Host $out } else { Write-Host "ok   $($f.Name)" }
}
Write-Host "$bad failed"
