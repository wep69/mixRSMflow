# Run from an extracted source snapshot, not from an installed package.
[CmdletBinding()]
param(
  [string]$PackagePath = $PSScriptRoot,
  [string]$OutputRoot = (Join-Path $env:LOCALAPPDATA 'mixRSMflow-validation'),
  [ValidateSet('core','full')][string]$Profile = 'full',
  [switch]$InstallDependencies,
  [string]$RscriptPath,
  [switch]$AcceptModifiedSource
)
$ErrorActionPreference = 'Stop'
$src = (Resolve-Path -LiteralPath $PackagePath).Path
if (-not (Test-Path (Join-Path $src 'DESCRIPTION'))) { throw 'Invalid source directory.' }
$out = [IO.Path]::GetFullPath($OutputRoot)
if ($out.TrimEnd('\') -eq $src.TrimEnd('\') -or $out.StartsWith($src.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'OutputRoot must be outside PackagePath.' }
if (-not $RscriptPath) {
  $cmd = Get-Command Rscript.exe -ErrorAction SilentlyContinue
  if ($cmd) { $RscriptPath = $cmd.Source }
  else {
    $RscriptPath = Get-ChildItem 'C:\Program Files\R' -Directory -Filter 'R-*' -ErrorAction SilentlyContinue |
      Where-Object { Test-Path (Join-Path $_.FullName 'bin\Rscript.exe') } |
      Sort-Object @{Expression={try {[version]($_.Name -replace '^R-','')} catch {[version]'0.0'}}} -Descending |
      ForEach-Object { Join-Path $_.FullName 'bin\Rscript.exe' } | Select-Object -First 1
  }
}
if (-not $RscriptPath -or -not (Test-Path -LiteralPath $RscriptPath)) { throw 'Rscript.exe not found. Install R or supply -RscriptPath.' }
$run = Join-Path $out ((Get-Date -Format 'yyyyMMdd-HHmmss')+'-'+[guid]::NewGuid().ToString('N').Substring(0,8))
$work = Join-Path $run 'work\mixRSMflow'; $ev = Join-Path $run 'evidence'; $lib = Join-Path $run 'library'
New-Item -ItemType Directory -Force -Path $work,$ev,$lib | Out-Null
function Get-TreeHashes([string]$Root) {
  @(Get-ChildItem -LiteralPath $Root -Recurse -Force -File | Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' -and $_.Name -ne 'SOURCE_MANIFEST_SHA256.txt' } | ForEach-Object {
    [pscustomobject]@{path=$_.FullName.Substring($Root.TrimEnd('\').Length+1).Replace('\','/'); sha256=(Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()}
  } | Sort-Object path)
}
$actual = @(Get-TreeHashes $src); $actual | Export-Csv (Join-Path $ev 'input_source_sha256.csv') -NoTypeInformation -Encoding UTF8
$manifest = Join-Path $src 'SOURCE_MANIFEST_SHA256.txt'; $problems = @()
if (Test-Path -LiteralPath $manifest) {
  $expected = @{}
  foreach ($line in Get-Content -LiteralPath $manifest -Encoding UTF8) {
    if ($line -notmatch '^([a-fA-F0-9]{64})  (.+)$') { $problems += "Invalid manifest line: $line"; continue }
    $key=$Matches[2]; if ($expected.ContainsKey($key)) { $problems += "Duplicate: $key" }; $expected[$key]=$Matches[1].ToLowerInvariant()
  }
  foreach ($row in $actual) { if (-not $expected.ContainsKey($row.path) -or $expected[$row.path] -ne $row.sha256) { $problems += "Added or modified: $($row.path)" }; $expected.Remove($row.path) }
  foreach ($key in $expected.Keys) { $problems += "Missing: $key" }
} else { $problems += 'Original manifest missing.' }
$problems | Out-File (Join-Path $ev 'input_manifest_differences.txt') -Encoding utf8
if ($problems.Count -gt 0 -and -not $AcceptModifiedSource) { throw "Source differs from manifest. Review $ev; use -AcceptModifiedSource only for intentional local corrections." }
# Copy only hashed files, then verify copy; do not change original snapshot.
foreach ($row in $actual) {
  $dest = Join-Path $work $row.path
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
  Copy-Item -LiteralPath (Join-Path $src $row.path) -Destination $dest
  if ((Get-FileHash -LiteralPath $dest -Algorithm SHA256).Hash.ToLowerInvariant() -ne $row.sha256) { throw "Copy hash mismatch: $($row.path)" }
}
$inputState = if ($problems.Count) {'MODIFIED_ACCEPTED'} else {'MATCH'}
[pscustomobject]@{profile=$Profile; input_manifest=$inputState; source=$src; Rscript=$RscriptPath; start=(Get-Date).ToString('o'); install_dependencies=[bool]$InstallDependencies; machine_os=[Environment]::OSVersion.VersionString} | ConvertTo-Json | Set-Content (Join-Path $ev 'run_context.json') -Encoding UTF8
$install = if ($InstallDependencies) {'yes'} else {'no'}
Write-Host "Evidence: $ev"
# Redirect native process streams separately (PowerShell 5.1 compatible).
$oldPref=$ErrorActionPreference; $ErrorActionPreference='Continue'
try {
  & $RscriptPath --vanilla (Join-Path $work 'inst\scripts\validate_local.R') $work $ev $lib $Profile $install 1> (Join-Path $ev 'runner_stdout.log') 2> (Join-Path $ev 'runner_stderr.log')
  $code=$LASTEXITCODE
} finally { $ErrorActionPreference=$oldPref }
$finalHashes = @(Get-TreeHashes $work); $finalHashes | Export-Csv (Join-Path $ev 'validated_work_sha256.csv') -NoTypeInformation -Encoding UTF8
$gatesFile=Join-Path $ev 'stage_results.csv'; $gates=@()
if (Test-Path $gatesFile) { $gates=@(Import-Csv $gatesFile) }
# Strict, fail closed: no automatic release, even with all computational gates passed.
$ready = ($Profile -eq 'full' -and $code -eq 0 -and $gates.Count -gt 0 -and @($gates | Where-Object {$_.status -ne 'PASS'}).Count -eq 0)
$tar = @(Get-ChildItem -LiteralPath $ev -Filter 'mixRSMflow_*.tar.gz' -File)
$tarHash = if ($tar.Count -eq 1) {(Get-FileHash -LiteralPath $tar[0].FullName -Algorithm SHA256).Hash.ToLowerInvariant()} else {''}
[pscustomobject]@{profile=$Profile; input_manifest=$inputState; runner_exit=$code; computational_pass=$ready; release_authorized=$false; tar_sha256=$tarHash; stage_results=$gates; manual_review_required=$true} | ConvertTo-Json -Depth 6 | Set-Content (Join-Path $ev 'evidence_summary.json') -Encoding UTF8
$review = Join-Path $ev 'manual_review.csv'
Copy-Item (Join-Path $work 'validation\local\manual_review_template.csv') $review
# Index evidence outside the work and library; do not hash the index itself.
Get-TreeHashes $ev | Export-Csv (Join-Path $run 'evidence_index.csv') -NoTypeInformation -Encoding UTF8
$summary=@('# Local validation report', '', "Profile: $Profile", "R runner exit: $code", "Input: $inputState", "All computational gates PASS: $ready", 'Release authorized: NO. Review manual gates, source changes and exact candidate version.', '', "Tar SHA-256: $tarHash", '', 'See stage_results.csv, logs, evidence_summary.json and manual_review.csv in evidence/.')
$summary | Set-Content (Join-Path $run 'RELATORIO_FINAL_DESENVOLVEDOR.md') -Encoding UTF8
Write-Host "Completed local run: $run (runner exit $code). No publication performed."
if (-not $ready) { exit 2 }; exit 0
