# PalCraft · v1.2.0-beta.2

An unofficial Minecraft crossover for Windows single-player Palworld. Trade with villagers, build with blocks, import a skin and visit the plains, desert, jungle and mushroom islands. Back up saves and start with a separate world.

[Download the public beta](https://github.com/invi-si/PalCraft/releases/tag/v1.2.0-beta.2) · [Report a bug](https://github.com/invi-si/PalCraft/issues/new?template=bug.yml) · [Korean](README.md)

1. Launch your licensed vanilla Minecraft Java 1.21.11 once. Installer r3 downloads only missing prerequisites from the official GitHub releases and checks SHA-256. A clean install uses UE4SS 4.0.0 and PalSchema 0.6.73. Compatible installations are preserved. Never combine Workshop and manual loaders. Uninstalling PalCraft leaves shared dependencies intact.
2. Close Palworld. Extract the entire [Installer-and-Overlay-r3 ZIP](https://github.com/invi-si/PalCraft/releases/download/v1.2.0-beta.2/PalCraft-v1.2.0-beta.2-Installer-and-Overlay-r3.zip) to a short path. Run Install-PalCraft.bat, choose English or 한국어 and select the game directory, .minecraft directory and Everything.
3. For manual installation, skip the installer and run Make-Overlay.bat. Remove previous versions before merging the generated ZIP contents into the folder containing Palworld.exe. Enable PalCraft in mods.txt if managed manually. Keep generated assets private.
4. Run Uninstall-PalCraft.bat to remove recorded mod files. Confirm the directory and type YES. Keep a pre-install save backup.

World-specific boss stalls, first-use menu delays and missing native bindings may occur. The public beta is not fully regression-tested. [Release details](RELEASE_NOTES.md).

Forks and pull requests are welcome. The optional [stdio MCP server](tools/mcp/server.py) runs with Python 3.10+ and no third-party packages. It supports read-only source search, module discovery, installation receipts, code integrity checks and log counters. [Configuration](docs/MCP.ko.md) · [Development notes](docs/MODDING.ko.md) · [Contributing](CONTRIBUTING.md) · [GPL](LICENSE) · [Art license](LICENSE-ART.md).
