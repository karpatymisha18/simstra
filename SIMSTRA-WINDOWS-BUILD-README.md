# Simstra 838 — Windows build preparation

This source tree was prepared from the supplied `0838.zip` archive. It includes the Pascal/Lazarus source, forms, project resources, data files, and the sibling `Units` directory. Backup folders and stale compiler outputs (`.o`, `.ppu`, `.compiled`) were excluded.

## Windows build

The workflow `.github/workflows/build-simstra-windows.yml` installs Lazarus on a Windows GitHub Actions runner and attempts a native Win64 build using `lazbuild`. It verifies that the output is a PE executable and uploads it as `Simstra-Windows-x64`.

## Important status

This is a build-preparation package, not a verified successful build. The supplied project declares Lazarus packages `RS232PortPackage`, `lhelpcontrolpkg`, `TurboPowerIPro`, `LazControls`, and `LCL`. The archive contains the RS232 and BGRABitmap package sources, but does not contain a `TurboPowerIPro` `.lpk` package file. The first CI run will establish whether the installed Lazarus distribution provides the remaining packages and whether additional Windows-specific source changes are required.

The program entry point no longer forcibly defines `UNIX`; Unix thread support is now included only when the compiler itself defines `UNIX`.
