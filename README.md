# YoYo70

A faithful 1:1 Free Pascal / Lazarus source-code restoration of the classic **GameMaker 7.0** game runner (**YoYo70**).

## Overview

**YoYo70** restores the complete GameMaker 7.0 runtime architecture — including the `.g70` / standalone `.exe` binary loader, stream decryption, GML compiler and virtual machine, OpenGL/SDL 2D & 3D rendering backend, SDL_mixer audio engine, collision & motion-planning systems, particle engine, debugger UI, and all built-in GML function libraries — while keeping original macOS (`{$IFDEF DARWIN}`) behavior intact and supporting native compilation and execution on Windows (`i386-win32`).

## Project Structure

```text
YoYo70/
├── src/                    # Restored Free Pascal / Lazarus source tree (99 Pascal sources + LFM forms)
│   ├── YoYo70.lpi          # Lazarus project configuration
│   ├── YoYo70.lpr          # Program entry point, loader, and unit initialization order
│   ├── YoYo70.res          # Windows application resources
│   ├── Code_*.pas / .lfm   # GML lexer, 4-phase compiler, bytecode VM, constants, and error dialog
│   ├── Variable_*.pas      # Instance, global, local, and built-in GML variable dispatch
│   ├── Debug_*.pas / .lfm  # Runtime debugger form and info dialog
│   ├── Graphics_*.pas      # SDL/OpenGL backend, textures, surfaces, drawing, text, transitions, and 3D
│   ├── Sprite_*, Background_*, Sound_*, Font_*, Path_*, Script_*, Timeline_*, Object_*, Room_*, DataNew_*, Extension_*
│   │                       # Resource containers, stream loaders, and entity runtime
│   ├── Instance_Class.pas  # Instance physics, paths, animations, and precise mask collisions
│   ├── Event_*, Action_*   # Event dispatch and drag-and-drop action compilation/execution
│   ├── Run_*.pas           # Main game loop, input/collision handlers, commands, and high-score table
│   ├── Motion_*.pas        # Motion-planning grids and potential-field pathfinding
│   ├── Particle_*.pas      # Particle systems, emitters, modifiers, and built-in effects
│   ├── Function_*.pas      # All 12 built-in GML function libraries (3D, Action, DS, File, Game,
│   │                       #   Graphics, Interaction, Math, Misc, Particles, Resource, Sound)
│   └── Support_*, SDLAudioMixer.pas, SDLInput.pas, GIFReader.pas, GLGrab.pas, ZLibEx.pas
│                           # Platform helpers, stream decryption, audio/input wrappers, and utilities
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

Pass a GameMaker 7.0 `.g70` archive or standalone Windows GM7 `.exe` directly on the command line:

```powershell
build\bin\YoYo70.exe "path\to\game.g70"
build\bin\YoYo70.exe "path\to\game.exe"
```

Or launch `build\bin\YoYo70.exe` without arguments to pick a `.g70` / `.exe` file via the file dialog.

### Supported Command-Line Options

| Option | Description |
| --- | --- |
| `<file>` | Path to a `.g70` game file, macOS `.app` bundle, or standalone Windows GM7 `.exe` |
| `-YYDir <dir>` | Override the working directory used by the running game |
| `-YYDebug` | Force-enable the runtime debugger window (`DebugForm`) |

## Fidelity & Platform Notes

- Unit names, class field layouts, initialization order (`INITFINAL`), error strings, and authentic GameMaker 7.0 runtime semantics are preserved 1:1.
- Original macOS Carbon/Cocoa/framework integrations are retained under `{$IFDEF DARWIN}`, with native Win32/SDL_mixer equivalents under `{$IFDEF WINDOWS}` / `{$ELSE}`.
- For standalone Windows GM7 executables, the loader automatically detects the `MZ` header and locates the embedded GM7 game stream (`1234321` / version `700`) before invoking the standard `.g70` loader.
