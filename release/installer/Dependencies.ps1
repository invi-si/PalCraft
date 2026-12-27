# SPDX-License-Identifier: GPL-3.0-or-later
# Only official non-development archives. Never install both loader layouts.
function Get-PalCraftPlan([string]$Game) {
  $d=Get-DependencyInfo $Game
  $win=Join-Path $Game 'Pal\Binaries\Win64'
  $native=Join-Path $Game 'Mods\NativeMods\UE4SS'
  $nested=Join-Path $win 'ue4ss'
  $proxy=Test-Path -LiteralPath (Join-Path $win 'dwmapi.dll') -PathType Leaf
  $dirs=@($native,$nested,$win | Where-Object { Test-Path -LiteralPath (Join-Path $_ 'UE4SS.dll') -PathType Leaf })
  $d | Add-Member NoteProperty Downloads @()
  $d | Add-Member NoteProperty Conflict $false
  $d | Add-Member NoteProperty SourceGame $Game
  $block=$dirs.Count -gt 1 -or ($proxy -and ($dirs -contains $native))
  if (!$dirs.Count) {
    $block=$block -or $proxy -or (Test-Path -LiteralPath $native) -or (Test-Path -LiteralPath $nested) -or
      (Test-Path -LiteralPath (Join-Path $win 'Mods\PalSchema')) -or (Test-Path -LiteralPath (Join-Path $win 'version.dll'))
    $d.ModsPrefix='Pal/Binaries/Win64/ue4ss/Mods'
    $d.ModsDir=Join-Path $nested 'Mods'
    $d.Ue4ssDir=$nested
    $d.Ue4ssOk=$true
    $d.Ue4ssVersion='4.0.0'
    $d.Downloads+=@{Name='UE4SS 4.0.0'; Path='RE-UE4SS/releases/download/palworld-4.0.0/UE4SS-Palworld.zip'; Hash='442b24c696413a4309c8ab3320f3e4b783144ab326e241e021c790b94d4ce53d'; Prefix='Pal/Binaries/Win64'}
  } elseif (!$block) {
    if ($dirs[0] -ne $native -and !$proxy) { $block=$true }
    $dll=Join-Path $dirs[0] 'UE4SS.dll'
    switch (Get-Sha256 $dll) {
      '3843D81A8280096B0DE3C750EEBF15507E374C250DC551CBF07E7BE7ACC1E2BA' { $d.Ue4ssVersion='4.0.0' }
      '21B691A69A20C0801F465369D4FCBCA7D7444764022FAC2A7E8EDC7709EF92B8' { $d.Ue4ssVersion='2281fa31' }
    }
    if ($d.Ue4ssDir -ne $dirs[0]) { $block=$true }
  }
  $modern=$d.Ue4ssVersion -eq '4.0.0'
  if ($d.PalSchemaOk) {
    if (!$d.PalSchemaVersion -or ($d.Ue4ssVersion -eq '2281fa31' -and $d.PalSchemaVersion -ge [version]'0.6.72')) { $block=$true }
  } elseif (!$block) {
    if ($modern) { $v='0.6.73'; $hash='782b3ffd36c5d5140c1d91460a988df1eec0f2a1984a1a5d6f91279cca7fca24' }
    elseif ($d.Ue4ssVersion -eq '2281fa31') { $v='0.6.71'; $hash='15fd72cccf2f56f6d5737355d0ea0a911838a0e5bf4108470477266b85418195' }
    else { $block=$true }
    if (!$block) {
      $d.Downloads+=@{Name="PalSchema $v";Path="PalSchema/releases/download/$v/PalSchema_$v.zip";Hash=$hash;Prefix=$d.ModsPrefix}
      $d.PalSchemaOk=$true
      $d.PalSchemaVersion=[version]$v
    }
  }
  $d.Conflict=$block
  if ($block) { $d.Downloads=@() }
  return $d
}

function Install-PalCraftDependencies($Game,$Dep) {
  if (!$Dep.PSObject.Properties['Downloads']) { return }
  $fresh=Get-PalCraftPlan $Dep.SourceGame
  if ($fresh.Conflict -or $fresh.ModsPrefix -ne $Dep.ModsPrefix -or
      (@($fresh.Downloads | ForEach-Object {$_.Hash}) -join ',') -ne (@($Dep.Downloads | ForEach-Object {$_.Hash}) -join ',') -or
      @((Get-DependencyProblems $fresh) | Where-Object Level -eq 'error').Count) { throw (T 'deps_conflict') }
  if (!$fresh.Downloads.Count) { Write-Log 'UE4SS and PalSchema already installed; skipping downloads.'; return }
  if ($script:Dry) { Write-Log (T 'deps_auto' @($fresh.Downloads.Name -join ', ')); return }
  if (Get-Process -Name Palworld,Palworld-Win64-Shipping -ErrorAction SilentlyContinue) { throw (T 'deps_running') }
  Add-Type -AssemblyName System.IO.Compression
  $client=New-Object Net.WebClient
  $archives=@()
  $files=@{}
  $tls=[Net.ServicePointManager]::SecurityProtocol
  try {
    [Net.ServicePointManager]::SecurityProtocol=$tls -bor [Net.SecurityProtocolType]::Tls12
    foreach ($pkg in $fresh.Downloads) {
      Write-Log "Downloading $($pkg.Name) from GitHub"
      $data=$client.DownloadData("https://github.com/Okaetsu/"+$pkg.Path)
      $sha=[Security.Cryptography.SHA256]::Create()
      try { $hash=[BitConverter]::ToString($sha.ComputeHash($data)).Replace('-','') } finally { $sha.Dispose() }
      if ($hash -ne $pkg.Hash) { throw "SHA256 mismatch: $($pkg.Name)" }
      $zip=[IO.Compression.ZipArchive]::new([IO.MemoryStream]::new($data,$false),[IO.Compression.ZipArchiveMode]::Read)
      $archives+=$zip
      foreach ($entry in $zip.Entries) {
        if (!$entry.Name) { continue }
        $rel=$pkg.Prefix+'/'+$entry.FullName
        $path=Resolve-UnderRoot $Game $rel
        $walk=$Game
        foreach ($part in $rel.Split('/')) {
          $walk=Join-Path $walk $part
          if ((Test-Path -LiteralPath $walk) -and ((Get-Item -LiteralPath $walk -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw "Unexpected link: $walk" }
        }
        if (Test-Path -LiteralPath $path) { throw "Refusing overwrite: $path" }
        $files.Add($path,$entry)
      }
    }
    # Activate the proxy last. Roll back only files just created by this run.
    $created=New-Object Collections.ArrayList
    try {
      foreach ($path in ($files.Keys | Sort-Object { [int]($_ -like '*\dwmapi.dll') })) {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
        $out=[IO.File]::Open($path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        [void]$created.Add($path)
        try { $src=$files[$path].Open(); try { $src.CopyTo($out) } finally { $src.Dispose() } } finally { $out.Dispose() }
      }
    } catch {
      $created.Reverse()
      foreach ($path in $created) { Write-Log "Rollback new dependency file: $path"; [IO.File]::Delete($path) }
      throw
    }
    $Dep | Add-Member NoteProperty AddedFiles $files
  } finally {
    foreach ($zip in $archives) { $zip.Dispose() }
    $client.Dispose()
    [Net.ServicePointManager]::SecurityProtocol=$tls
  }
}
