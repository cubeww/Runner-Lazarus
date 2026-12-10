# YoYo70 (GameMaker 8.1 Runner — `gm81` branch)

A Free Pascal / Lazarus **GameMaker 8.1** game runner ported from the restored **YoYo70** runtime codebase and aligned 1:1 with the GameMaker 8.1 Windows runner (`gm81.exe`) binary formats, runtime semantics, and GML APIs.

## Overview

On the `gm81` branch, **YoYo70** implements the full **GameMaker 8.1** runtime architecture:

- **GM 8.1 EXE & Stream Decryption**: Detects the GM 8.1 obfuscated payload marker (`0xF7140067`) and decrypts the `_MJD<seed>#RWK` CRC32/XOR wrapper (`DecryptWad`), followed by version `810`/`800` header parsing, `ReadStreamE` inner-stream decryption, and per-resource zlib-compressed (`ReadStreamC`) chunks.
- **GM 8.1 Binary Resource Loaders**: Upgraded `Options` (800), `Trigger` (800), `Constant` (800), `Sound` (800), `Sprite` (800/810 + `TMask` collision masks & `.gmspr`), `Background` (710/800 + `.gmbkg`), `Path` (530/800), `Script` (800, UTF-8), `Font` (800, charset & anti-aliasing), `TimeLine` (800), `Object` (430/800, 12 event types including `ev_trigger`), `Room` (541/810/811, `clearviewbackground`, instance & tile scale/blend/alpha/angle), `DataFile` (800), `Help` (800), and `Extension` (700) loaders.
- **Runtime & VM Semantics**: `argument_count` and optional `Option_ArgumentErrors` validation, `timeline_running` / `timeline_loop` with forward & reverse timeline playback, custom trigger execution (`ev_trigger = 11`), same-object collision deduplication, mask-based collision detection, `Option_CreateBeforeCreationCode`, deferred `display_reset` anti-aliasing reset, PNG/BMP screenshot & image saving, UTF-8 string handling, and 32,000-vertex 2D/3D primitives.
- **100% GM 8.1 GML API Parity**: All **1,281** GML functions (matching exact argument counts and Pro flags, including `mplay_*`, `YoYo_*`, `sprite_collision_mask`, `sprite_add_sprite`, `background_add_background`, `draw_self`, `draw_sprite_pos`, `d3d_set_zwriteenable`, `d3d_light_define_ambient`, `irandom`/`clamp`/`lerp`/`dot_product*`, `file_*eoln`/`disk_*`, `timeline_clear`, `action_timeline_*`, `action_splash_*`, etc.), **166** built-in variables (`gamemaker_version = 810`, `argument_count`, `debug_mode`, `os_*`, `browser_*`, `display_aa`, `async_load`, `timeline_running`, `timeline_loop`), and **331** built-in constants (`ev_trigger`, `os_*`, `device_*`, `browser_*`, `*_CHARSET`, `vk_enter = 13`, etc.).

## Project Structure

```text
YoYo70/
├── src/                    # Free Pascal / Lazarus source tree (103 Pascal sources + LFM forms)
│   ├── YoYo70.lpi          # Lazarus project configuration (Release & Debug build modes)
│   ├── YoYo70.lpr          # Program entry point, GM 8.1 EXE/data loader, and unit initialization order
│   ├── YoYo70.res          # Windows application resources
│   ├── Code_*.pas / .lfm   # GML lexer, 4-phase compiler, bytecode VM, constants, and error dialog
│   ├── Variable_*.pas      # Instance, global, local, and built-in GML variable dispatch
│   ├── Debug_*.pas / .lfm  # Runtime debugger form and info dialog
│   ├── Graphics_*.pas      # SDL/OpenGL backend, 32-bit bitmaps, TMask, textures, surfaces, drawing, text, transitions, and 3D
│   ├── Trigger_*.pas       # GM 8.1 custom trigger resources and runtime condition evaluation
│   ├── Sprite_*, Background_*, Sound_*, Font_*, Path_*, Script_*, Timeline_*, Object_*, Room_*, DataNew_*, Extension_*
│   │                       # Resource containers, GM 8.1 stream loaders, and entity runtime
│   ├── Instance_Class.pas  # Instance physics, paths, timelines, animations, and mask collisions
│   ├── Event_*, Action_*   # Event dispatch (0..11) and drag-and-drop action compilation/execution
│   ├── Run_*.pas           # Main game loop, trigger/input/collision/timeline handlers, commands, and high scores
│   ├── Motion_*.pas        # Motion-planning grids and potential-field pathfinding
│   ├── Particle_*.pas      # Particle systems, emitters, modifiers, and built-in effects
│   ├── Function_*.pas      # All 13 built-in GML function libraries (3D, Action, DS, File, Game,
│   │                       #   Graphics, Interaction, Math, Misc, MPlay, Particles, Resource, Sound)
│   └── Support_*, SDLAudioMixer.pas, SDLInput.pas, GIFReader.pas, GLGrab.pas, ZLibEx.pas
│                           # Platform helpers, GM 8.1 stream/WAD decryption, multiplayer, audio/input wrappers
└── build/                  # Generated build artifacts (git-ignored)
    ├── bin/                # Compiled YoYo70 executable and runtime SDL DLLs
    └── lib/                # Intermediate FPC units (.ppu / .o / .or)
```

## Prerequisites

- **Lazarus** with **Free Pascal 3.2.2** (`i386-win32` target, Delphi syntax mode `-Mdelphi`)
- Standard Lazarus packages: `LCL`, `Printer4Lazarus` (bundled with Lazarus)
- Runtime libraries placed alongside the executable in `build/bin/`:
  - **Windows (32-bit x86)**: `SDL.dll` (SDL 1.2) and `SDL_mixer.dll` (SDL_mixer 1.2 + codec DLLs such as `libogg-0.dll`, `libvorbis-0.dll`, `libvorbisfile-3.dll`, `libmikmod-2.dll`, `libFLAC-8.dll`, `smpeg.dll`)
  - **macOS**: `SDL.framework` and `YoYoSound.framework`
- Optional built-in runner bitmap resources (particle sprites `0.bmp`–`14.bmp`, message-box chrome, and splash assets) placed in `Resources/` (or `build/bin/Resources/`).

## Building

### Command Line (`lazbuild`)

```powershell
# Release build (default: -O3, smart linking -CX -XX, stripped symbols -Xs)
C:\lazarus\lazbuild.exe -B src\YoYo70.lpi

# Debug build (-O0, DWARF3 debug info & line info -gw3 -gl)
C:\lazarus\lazbuild.exe -B --build-mode=Debug src\YoYo70.lpi
```

Intermediate units are placed in `build/lib/i386-win32/release/` or `build/lib/i386-win32/debug/`, and the linked executable is written to `build/bin/YoYo70.exe`.

### Lazarus IDE

Open `src\YoYo70.lpi` in Lazarus, choose the **Release** or **Debug** build mode, and press **Build** (`Ctrl+F9`).

## Running a Game

Pass a standalone GameMaker 8.0 / 8.1 Windows `.exe` or raw game data archive directly on the command line:

```powershell
build\bin\YoYo70.exe "path\to\game.exe"
```

Or launch `build\bin\YoYo70.exe` without arguments to pick a game file via the file dialog.

### Supported Command-Line Options

| Option | Description |
| --- | --- |
| `<file>` | Path to a standalone GameMaker 8.0/8.1 `.exe` or game data archive |
| `-YYDir <dir>` | Override the working directory used by the running game |
| `-YYDebug` | Force-enable the runtime debugger window (`DebugForm`) |

## Fidelity & Platform Notes

- Unit names, initialization order, binary stream layouts, error strings, and authentic GameMaker 8.1 runtime semantics are preserved.
- Rendering and audio use the portable SDL 1.2 + OpenGL + SDL_mixer backend while preserving GameMaker 8.1 API behavior on Windows (`i386-win32`) and macOS (`{$IFDEF DARWIN}`).
- For standalone Windows GM 8.1 executables, the loader automatically scans for the `0xF7140067` marker, runs `DecryptWad` (`_MJD<seed>#RWK`), skips any embedded `D3DX` DLL payload, and decrypts the inner `810`/`800` game stream.
