# Windows foundation

This directory contains the first platform-independent foundation for a Windows Hi Skydive app.

## Scope

- Matches the same greeting variants as the macOS `WakeCore`.
- Separates activation behind `ISkydiveActivator`.
- Supports a disabled, process, or HTTP(S) URI activation target.
- Leaves WinUI 3, Windows speech recognition, microphone capture, startup and desktop automation to a Windows build.

## Status

This foundation can be compiled and tested on Linux. A real Windows voice handoff cannot be completed until a Windows Skydive or ChatGPT target is identified and its UI automation contract is available.

## License

The Windows foundation uses the same [MIT License](../LICENSE) as Hi Skydive.
