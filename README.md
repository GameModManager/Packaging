# Packaging

Distribution packaging for GameModManager across all supported platforms.

## Supported formats

| Platform | Formats |
|----------|---------|
| Windows  | NSIS installer, portable standalone |
| Linux    | Qt Installer Framework (offline + online), AppImage, Flatpak, portable standalone |
| macOS    | DMG |

## Build

```bash
cmake -S . -B build -G Ninja -DGMM_VERSION=x.y.z
ninja -C build
```
