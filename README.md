# Runner-Lazarus

An open-source 1:1 Lazarus (Free Pascal / LCL) reconstruction of the classic **GameMaker 8.1** Windows runner, aiming to faithfully reproduce its original architecture, native Win32/DirectX 8 platform layer, binary resource formats, and GML runtime semantics.

## Project Structure

- `Runner.lpr` / `Runner.lpi` / `Runner.res` — Lazarus project entry point, build configuration (`Release` and `Debug` modes), and Windows application resources.
- `src/` — Pascal source units (`.pas`) and LCL form definitions (`.lfm`).
- `build/` — Generated build outputs (`build/bin/Runner.exe` and `build/lib/`).

## Building

### Requirements

- Windows (32-bit target: `i386-win32`)
- [Lazarus](https://www.lazarus-ide.org/) (tested with Lazarus 4.8 / FPC 3.2.2) with the standard `LCL` and `Printer4Lazarus` packages

### Build via CLI

```powershell
# Release build
lazbuild --bm=Release Runner.lpi

# Debug build
lazbuild --bm=Debug Runner.lpi
```

You can also open `Runner.lpi` directly in the Lazarus IDE and build the `Debug` or `Release` mode. The compiled executable will be placed in `build/bin/`.

## Usage

```powershell
build\bin\Runner.exe "path\to\game.exe"
```

Launching `Runner.exe` without arguments opens a file dialog (or runs an embedded GameMaker 8.0/8.1 game payload if appended to the executable). Supported flags: `-YYDir <dir>`, `-YYDebug`, and `--YYTrace`.
