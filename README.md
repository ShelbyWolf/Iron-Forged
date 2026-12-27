# Shelby's Iron-Forged Bodies (Source)

Open-source Papyrus scripts (`SIFB_*.psc`) and serialized plugin data (`CK_Values/`) for **Shelby's Iron-Forged Bodies** (Skyrim Special Edition / Anniversary Edition).

> **⚠️ Development Branch / Backup Notice:**  
> The Papyrus scripts (`SIFB_*.psc`) and serialized plugin records (`CK_Values/`) in this repository reflect **active work-in-progress development snapshots** used for version control and backups. They may contain unfinished features, experimental changes, or breaking edits that do not match the current stable release.
> * **No Support / Use at Your Own Risk:** This source repository is provided **as-is** for modders and developers who know how to work with Papyrus, the Creation Kit, and Spriggit. I do not provide step-by-step setup support for compiling raw dev builds, and I am not responsible for broken saves, load-order issues, or game instability caused by using unfinished source files.

> **Looking to play the mod?** Download the packaged release (`.esp` and compiled `.pex` scripts) from the official **Nexus Mods** page.
https://www.nexusmods.com/skyrimspecialedition/mods/170614

## Requirements
To compile the Papyrus source scripts, you will need:
* **Skyrim Special Edition / Anniversary Edition** + **Creation Kit** (`PapyrusCompiler.exe` and `TESV_Papyrus_Flags.flg`)
* **SKSE64** script headers (`.psc`)
* **[Shelby's Papyrus Extended - (AE SE)](www.nexusmods.com/skyrimspecialedition/mods/180421)**
* **[Dynamic Books](https://www.nexusmods.com/skyrimspecialedition/mods/117290)**
* **[MCM HELPER SDK](https://www.nexusmods.com/skyrimspecialedition/mods/53000?tab=files)**
* **[Spriggit](https://github.com/Mutagen-Modding/Spriggit)** (`v0.41.0`) — only required if rebuilding `SIFB.esp` from `CK_Values/`

## Building & Rebuilding from Source
1. Copy `batch.config.example.json` and rename the copy to `batch.config.json`.
2. Open `batch.config.json` and update the paths (`SKYRIM_DIR`, `SPRIGGIT`. `SCRIPTS_DIR` keep it empty "" if the psc are in the root folder of the repo) to match your local setup (remember to use double backslashes `\\` in JSON).
4. **To compile all `.psc` scripts** (and export `SIFB.esp` changes to `CK_Values/`):
   * Double-click `compile_all.bat`.
5. **To rebuild `SIFB.esp` from `CK_Values/`:**
   * Double-click `rebuild_esp.bat` and choose `[T]` for a local test build or `[R]` to restore to your Skyrim `Data` folder.

## License
* The Papyrus source scripts (`SIFB_*.psc`), build scripts, and serialized plugin definitions in this repository are licensed under the **GPL-3.0** (see `LICENSE`).
* **Shelby's Papyrus Extended** is a separate dependency licensed under **GPL-3.0-or-later** and is not bundled in this repository.
