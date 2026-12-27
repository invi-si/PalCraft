# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright Invi
param([ValidateSet('Overlay','Remove')][string]$Mode='Overlay',
      [string]$Target,[string]$JavaRoot,[string]$OutputRoot,
      [switch]$LocalTest,[switch]$Preview,[switch]$ConfirmRemoval)
$ErrorActionPreference='Stop'
$kitRoot=$PSScriptRoot
. (Join-Path $kitRoot 'installer\PalCraft-Installer.ps1') -LibraryOnly -Silent -CandidateTest:$LocalTest -WhatIf:$Preview
$ErrorActionPreference='Stop'
function Pick-Root([string]$Title,[string]$Initial) {
  Add-Type -AssemblyName System.Windows.Forms
  $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
  $dialog.Description=$Title
  $dialog.ShowNewFolderButton=$false
  if ($Initial) { $dialog.SelectedPath=$Initial }
  try {
    if ($dialog.ShowDialog() -ne 'OK') { throw 'Cancelled.' }
    return $dialog.SelectedPath
  } finally { $dialog.Dispose() }
}
if (!$Target) {
  $games=@(Find-Palworld)
  $Target=Pick-Root 'Select the Palworld folder containing Palworld.exe.' $games[0]
}
if (!(Test-PalworldDir $Target) -or (Test-XboxPalworld $Target)) { throw 'Select a supported Palworld folder.' }
$Target=(Get-Item -LiteralPath $Target).FullName
if ($Mode -eq 'Remove') {
  if (!$Preview -and (Get-Process -Name Palworld,Palworld-Win64-Shipping -ErrorAction SilentlyContinue)) { throw 'Close Palworld first.' }
  $mp=Find-Manifest $Target
  if (!$mp) { throw 'No PalCraft install manifest found. Nothing changed.' }
  $m=Read-Manifest $mp
  if ($m.palcraft_dir -notin @('Mods/NativeMods/UE4SS/Mods/PalCraft','Pal/Binaries/Win64/ue4ss/Mods/PalCraft','Pal/Binaries/Win64/Mods/PalCraft') -or
      (Resolve-UnderRoot $Target ($m.palcraft_dir+'/install-manifest.json')) -ne [IO.Path]::GetFullPath($mp)) { throw 'Invalid PalCraft path.' }
  if (!$Preview -and !$ConfirmRemoval) {
    Write-Host "Uninstall PalCraft from $Target and keep saves and custom skins?"
    if ((Read-Host 'Type YES to confirm') -cne 'YES') { throw 'Cancelled.' }
  }
  $count=Invoke-Uninstall $Target $false
  Write-Host "PalCraft files selected: $count. Preview: $Preview"
  return
}
if ($Preview) { throw 'Preview is for removal only.' }
$dep=Get-PalCraftPlan $Target
foreach ($issue in @(Get-DependencyProblems $dep)) {
  if ($issue.Level -eq 'error') { throw (Format-DependencyProblem $issue) }
}
$mcInfo=Find-MinecraftInstall @($JavaRoot)
if (!$mcInfo -or (Test-McReady $mcInfo)) {
  $JavaRoot=Pick-Root 'Select .minecraft with Minecraft Java 1.21.11 installed.' $JavaRoot
  $mcInfo=Find-MinecraftInstall @($JavaRoot)
}
if (!$mcInfo -or (Test-McReady $mcInfo)) { throw 'Start Minecraft Java 1.21.11 once, then retry.' }
if (!$OutputRoot) { $OutputRoot=Split-Path -Parent $kitRoot }
$OutputRoot=(Get-Item -LiteralPath $OutputRoot).FullName
if (($OutputRoot+'\').StartsWith(($Target+'\'),[StringComparison]::OrdinalIgnoreCase)) { throw 'Choose output outside Palworld.' }
$leaf='PalCraft-Local-'+(Get-Date -Format 'yyyyMMdd-HHmmss')
$work=Join-Path $OutputRoot $leaf
$zipPath=$work+'.zip'
if ((Test-Path -LiteralPath $work) -or (Test-Path -LiteralPath $zipPath)) { throw 'Output exists.' }
[void](New-Item -ItemType Directory -Path $work)
$dep.ModsDir=Join-Path $work $dep.ModsPrefix
$dep.Ue4ssDir=Split-Path -Parent $dep.ModsDir
[void][IO.Directory]::CreateDirectory($dep.ModsDir)
$run=Invoke-Install $work 'all' $false $mcInfo $dep $PayloadDir $RequiredList
$manifestPath=Join-Path $dep.ModsDir 'PalCraft\install-manifest.json'
$receipt=Read-Manifest $manifestPath
if (!$receipt.complete -or @($receipt.missing_assets).Count) { throw 'Incomplete overlay. See the install log.' }
foreach ($part in 'cooked-patch','cooked-sound') {
  $rp=Join-Path $dep.ModsDir "PalCraft\assets\minecraft\_palcraft\$part-receipt.json"
  $result=[IO.File]::ReadAllText($rp) | ConvertFrom-Json
  if (!$result.complete) { throw "Incomplete $part. See $rp" }
}
$receipt.game_dir='.'
[IO.File]::WriteAllText($manifestPath,($receipt|ConvertTo-Json -Depth 8),$script:Utf8NoBom)
foreach ($item in Get-ChildItem -LiteralPath $work -Force -Recurse) {
  if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Unexpected link in output.' }
  if ($item.PSIsContainer) { continue }
  if ($dep.PSObject.Properties["AddedFiles"] -and $dep.AddedFiles.ContainsKey($item.FullName)) { continue }
  $rel=Get-RelPath $work $item.FullName
  if ($rel -notmatch ('^('+[regex]::Escape($dep.ModsPrefix)+'/(PalCraft/|PalSchema/mods/PalCraft_[^/]+/)|Pal/Content/Paks/~mods/PalCraft/[^/]+\.pak$)')) { throw "Unexpected output: $rel" }
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::CreateFromDirectory($work,$zipPath,[IO.Compression.CompressionLevel]::Fastest,$false)
Write-Host "Personal use only. Extract into your Palworld folder: $zipPath"
Write-Host "Unpacked copy: $work"
