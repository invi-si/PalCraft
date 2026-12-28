# Third-party components and format references

The install-time texture/font pak patcher is PalCraft GPL-3.0-or-later source.
It uses the Windows .NET Framework (`System.Drawing`, compression, JSON and
cryptography). The native icon reader uses an x64 build of [ooz by Powzix](https://github.com/powzix/ooz/tree/05038060aa68f9187ae9923b2388ca8db40e58d1), GPL-3.0-or-later. Its modified source and build instructions are in [release/asset-runtime/ooz-source](release/asset-runtime/ooz-source). See LICENSE for the GPL text. No proprietary Oodle library is included. Only matching, hash-checked data blocks are decoded.

The deterministic pak layout was checked against
[repak's public format implementation](https://github.com/trumank/repak), licensed
MIT or Apache-2.0. No repak source or executable is incorporated.

The TrueType serializer implements the public sfnt/simple-glyph format. Its output
is checked against the earlier authored FontTools build. FontTools is an optional
maintainer verification dependency under MIT; it is not an installer dependency
or bundled binary. [FontTools license](https://github.com/fonttools/fonttools/blob/main/LICENSE).

Unreal Engine and the modding kit are separately installed build/verification
tools under their own licenses. Proprietary Oodle texture compression is replaced
with BGRA8 for small textures and the included authored deterministic BC3 encoder for seven large atlas instances in v1.0.1. NVIDIA Texture Tools was evaluated
locally and is not included in this release.

UE4SS and PalSchema remain separately installed runtime dependencies. Minecraft
jar/asset-index inputs, generated font/pixel caches, and patched paks are private
outputs belonging to the user's installation and are excluded from distribution.

The v1.0.1 BC3 implementation (`DeterministicBc.cs`) is authored GPL-3.0-or-later C# source using independent blocks and bounded .NET workers. No external texture encoder or native codec is distributed.
