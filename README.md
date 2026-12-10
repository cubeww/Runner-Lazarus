# YoYo70 (GameMaker 8.1 Native Win32 Runner — `gm81-win32` branch)

A Free Pascal / Lazarus **GameMaker 8.1** Windows game runner ported from the restored **YoYo70** runtime codebase and aligned 1:1 with the original Windows GameMaker 8.1 runner (`gm81.exe`) across both runtime semantics and native Win32/DirectX 8 platform subsystems.

## Overview

On the `gm81-win32` branch, all SDL 1.2, OpenGL, SDL_mixer, and macOS platform code has been replaced with native Windows implementations matching `gm81.exe`:

- **Direct3D 8 Rendering & DirectDraw 7 VSync**: Full COM-based `IDirect3D8` / `IDirect3DDevice8` pipeline (`Direct3D8.pas`, `Graphics_Direct3D.pas`, `Graphics_Texture.pas`, `Graphics_Surface.pas`, `Graphics_Draw.pas`, `Graphics_3D.pas`, `Graphics_3D_Model.pas`) with dynamic `d3d8.dll` and embedded `D3DX8` DLL loading (plus built-in D3DX8 math/texture fallbacks), DirectDraw 7 `WaitForVerticalBlank` synchronization (`DirectDraw.pas`, `Graphics_Sync.pas`), and `dwmapi.dll` `DwmEnableMMCSS` integration.
- **DirectMusic 8 + DirectSound 8 + MCI Audio**: Native COM `IDirectMusicPerformance8` / `IDirectMusicLoader8` / `IDirectSound8` audio engine (`DirectSound.pas`, `Sound_DirectSound.pas`, `Sound_Class.pas`, `Sound_Main.pas`) supporting uncompressed WAV/MIDI/segment playback, 3D positional audio (`IDirectSound3DBuffer8` / `IDirectSound3DListener8`), DirectSound FX (`chorus`, `echo`, `flanger`, `gargle`, `reverb`), and WinMM `mciSendStringW` playback for MP3/multimedia tracks.
- **DirectPlay 3A/4 Multiplayer**: Native COM `IDirectPlay3A` and `IDirectPlayLobby2A` networking (`DirectPlay.pas`, `Support_MPlay.pas`) with TCP/IP, IPX, Modem, and Serial compound-address builders, authentic binary wire framing, and WinSock IP discovery.
- **Win32 Window, Display, Fonts, Input & Timing**:
  - `ChangeDisplaySettings` / `EnumDisplaySettings` mode switching (`Graphics_Display.pas`) and native LCL/Win32 `TRunnerForm` window management (`Graphics_Window.pas`, `Run_Main.pas`) with `WM_SYSCOMMAND` screensaver/monitor-power blocking.
  - Win32 GDI `CreateFontW` / `GetTextMetricsW` / `GetGlyphOutlineW` glyph rasterization into D3D8 textures (`Font_Class.pas`).
  - Win32 keyboard/mouse events (`IO_Main.pas`), `GetKeyState` / `GetAsyncKeyState` / `keybd_event` (`Function_Interaction.pas`), and WinMM `joyGetPosEx` / `joyGetDevCapsW` joystick support (`Run_Handle.pas`, `Function_Interaction.pas`).
  - High-resolution `QueryPerformanceCounter` / `QueryPerformanceFrequency` timing (`Support_Various.pas`), process/thread priority control (`Function_Misc.pas`), and native LCL/Win32 dialogs, RichEdit help viewer, high-score table, and MCI/image/text/web splash screens (`Support_Message.pas`, `Help_Main.pas`, `Run_Score.pas`, `Support_Menu.pas`).
- **GM 8.1 Binary Formats & 100% GML API Parity**: Full GM 8.1 WAD decryption (`0xF7140067` / `_MJD<seed>#RWK`), resource loaders (`800`/`810`/`811`), VM semantics, and exact parity across all **1,281** GML functions, **166** built-in variables, and **331** built-in constants.

## Project Structure

```text
YoYo70/
├── src/                    # Free Pascal / Lazarus source tree (105 Pascal sources + LFM forms)
│   ├── YoYo70.lpi          # Lazarus project configuration (Release & Debug build modes)
│   ├── YoYo70.lpr          # Win32 entry point, splash loader, D3DX8 extraction, GM 8.1 WAD loader
│   ├── YoYo70.res          # Windows application resources
│   ├── Direct3D8.pas, DirectDraw.pas, DirectSound.pas, DirectPlay.pas
│   │                       # Native COM interface headers and dynamic loaders for DirectX 8 / DirectPlay
│   ├── Graphics_*.pas      # Direct3D 8 device, DirectDraw 7 VSync, Win32 display/window, textures,
│   │                       #   surfaces, 2D/3D drawing, models, text, transitions, and 32-bit bitmaps
│   ├── Sound_*.pas         # DirectMusic 8 / DirectSound 8 / MCI audio backend and sound resources
│   ├── Code_*.pas / .lfm   # GML lexer, 4-phase compiler, bytecode VM, constants, and error dialog
│   ├── Variable_*.pas      # Instance, global, local, and built-in GML variable dispatch
│   ├── Debug_*.pas / .lfm  # Runtime debugger form and info dialog
│   ├── Trigger_*.pas       # GM 8.1 custom trigger resources and runtime condition evaluation
│   ├── Sprite_*, Background_*, Font_*, Path_*, Script_*, Timeline_*, Object_*, Room_*, DataNew_*, Extension_*
│   │                       # Resource containers, GM 8.1 stream loaders, GDI font rasterizer, and runtime
│   ├── Instance_Class.pas  # Instance physics, paths, timelines, animations, and mask collisions
│   ├── Event_*, Action_*   # Event dispatch (0..11) and drag-and-drop action compilation/execution
│   ├── IO_Main.pas, Help_Main.pas, Run_*.pas
│   │                       # Win32 input, RichEdit help viewer, main loop, joystick/event handlers, high scores
│   ├── Motion_*.pas        # Motion-planning grids and potential-field pathfinding
│   ├── Particle_*.pas      # Particle systems, emitters, modifiers, and built-in effects
│   ├── Function_*.pas      # All 13 built-in GML function libraries (3D, Action, DS, File, Game,
│   │                       #   Graphics, Interaction, Math, Misc, MPlay, Particles, Resource, Sound)
│   └── Support_*.pas, GIFReader.pas, ZLibEx.pas
│                           # Win32 timing, GM 8.1 decryption, DirectPlay, menus, message/splash dialogs
└── build/                  # Generated build artifacts (git-ignored)
    ├── bin/                # Compiled YoYo70.exe (no third-party runtime DLLs required)
    └── lib/                # Intermediate FPC units (.ppu / .o / .or)
```

## Prerequisites

- **Windows** (32-bit x86 / WoW64 on 64-bit Windows) with standard DirectX 8 / Win32 system libraries (`d3d8.dll`, `ddraw.dll`, `winmm.dll`, `wsock32.dll`; DirectMusic/DirectSound and DirectPlay COM components when audio/multiplayer features are used)
- **Lazarus** with **Free Pascal 3.2.2** (`i386-win32` target, Delphi syntax mode `-Mdelphi`)
- Standard Lazarus packages: `LCL`, `Printer4Lazarus` (bundled with Lazarus)
- **Zero third-party DLL dependencies**: `YoYo70.exe` links exclusively against standard Windows system DLLs (no `SDL.dll`, `SDL_mixer.dll`, or `opengl32.dll`).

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

Or launch `build\bin\YoYo70.exe` without arguments to pick a game file via the file dialog (or run directly if a GM 8.1 game payload is appended to the executable itself).

### Supported Command-Line Options

| Option | Description |
| --- | --- |
| `<file>` | Path to a standalone GameMaker 8.0/8.1 `.exe` or game data archive |
| `-YYDir <dir>` | Override the working directory used by the running game |
| `-YYDebug` | Force-enable the runtime debugger window (`DebugForm`) |
| `--YYTrace` | Append diagnostic trace output to `Trace.log` alongside the executable (also enabled via `YYLOG_TRACE=1`) |

## Fidelity Notes

- Unit structure, initialization order, binary stream layouts, error strings, Direct3D 8 render states, DirectSound/DirectMusic/MCI audio routing, DirectPlay wire protocol, and Win32 input/window/dialog behaviors are aligned 1:1 with `gm81.exe`.
- For standalone Windows GM 8.1 executables, the loader scans for the `0xF7140067` marker, runs `DecryptWad` (`_MJD<seed>#RWK`), extracts and loads any embedded `D3DX8` DLL payload, and decrypts the inner `810`/`800` game stream.
