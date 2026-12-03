# Runs the tests of RingJava: .\run.ps1 [-Ring path\to\ring.exe] [-JavaHome C:\PL\Java\jdk-25]
# Every test file prints "N passed, M failed"; the script prints a summary and "N failed" at the end.
param(
	[string]$Ring = "ring",
	[string]$JavaHome = $env:JAVA_HOME
)
if ($JavaHome) { $env:JAVA_HOME = $JavaHome }
Set-Location $PSScriptRoot
$failed = 0
$passed = 0
foreach ($file in Get-ChildItem -Filter "t*.ring" | Where-Object { $_.Name -match "^t\d" } | Sort-Object Name) {
	$out = & $Ring $file.Name 2>&1 | Out-String
	$line = ($out -split "`n" | Where-Object { $_ -match "^\d+ passed, \d+ failed" } | Select-Object -Last 1)
	if ($line -match "^(\d+) passed, (\d+) failed") {
		$passed += [int]$Matches[1]; $failed += [int]$Matches[2]
		$mark = if ([int]$Matches[2] -eq 0) { "ok  " } else { "FAIL" }
		Write-Host ("{0} {1,-28} {2}" -f $mark, $file.Name, $line.Trim())
		if ([int]$Matches[2] -gt 0) { $out -split "`n" | Where-Object { $_ -match "FAIL" } | ForEach-Object { Write-Host "       $_" } }
	} else {
		$failed++
		Write-Host ("FAIL {0,-28} did not finish" -f $file.Name)
		$out -split "`n" | Select-Object -First 8 | ForEach-Object { Write-Host "       $_" }
	}
}
Write-Host ""
Write-Host "$passed checks passed, $failed failed"
exit $failed
