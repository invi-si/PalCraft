# SPDX-License-Identifier: GPL-3.0-or-later
param([Parameter(Mandatory=$true)][string]$GameRoot,
      [Parameter(Mandatory=$true)][string]$PaksRoot,
      [Parameter(Mandatory=$true)][string]$AssetsRoot)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing,System.Web.Extensions
if (-not ('PalCraftAtlas339' -as [type])) {
 Add-Type -Path (Join-Path $PSScriptRoot 'Atlas.cs') -ReferencedAssemblies System.Drawing,System.Web.Extensions,System.Core
}
# Assets always come from the current user's own installation.
$pak=Join-Path $GameRoot 'Pal\Content\Paks\Pal-Windows.pak'
$n=[PalCraftAtlas339]::Catalog($PSScriptRoot,$PaksRoot,$AssetsRoot)
$pal=[PalCraftAtlas339]::Native($PSScriptRoot,$PaksRoot,$pak)
[pscustomobject]@{catalog=$n;native=$pal}
