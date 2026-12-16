<div align="center">

<img src="docs/assets/banner.svg" alt="Hi Skydive" width="100%">

**Say “Hi Skydive” to start a Skydive voice session on your Mac. No Siri required.**

<p>
  <a href="https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg"><img src="https://img.shields.io/badge/Download%20for%20macOS-v1.0.0%20DMG-1266BC?style=for-the-badge&amp;logo=apple&amp;logoColor=white&amp;labelColor=101722" alt="Download for macOS · v1.0.0 DMG"></a>
</p>

<p><b>English</b> · <a href="README.zh-CN.md">简体中文</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.pt.md">Português</a> · <a href="README.es.md">Español</a> · <a href="README.fr.md">Français</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a></p>

<p><a href="#install">Install</a> · <a href="#first-use">Quick start</a> · <a href="docs/setup.md">Troubleshooting</a> · <a href="docs/testing.md">Testing</a> · <a href="LICENSE">MIT License</a></p>

</div>

Hi Skydive is a small, independent menu bar app for [Skydive in ChatGPT for Mac](https://openai.com/index/meet-skydive/). It recognizes a greeting on your Mac, releases the microphone and asks Skydive to start voice input. You can keep your hands on the keyboard or step away from it.

> **Try it** · Say **“Hi Skydive”** on its own. Wait for **Talk or type** in Skydive, then say **“Summarize the page I’m reading.”** Anything spoken during the handoff stays out of the request.

## Features

| | What happens |
| --- | --- |
| **On-device wake phrase** | Apple's local US English dictation model listens for the greeting. Hi Skydive keeps no recordings or transcript history. |
| **Direct voice entry** | The helper uses **Session → Start Voice**. A normal launcher shortcut can reopen a text field depending on the last input mode. |
| **Session awareness** | It waits while Skydive is speaking, listening or muted, then resumes after the session ends. It never unmutes an existing session. |
| **Visible controls** | A microphone in the menu bar shows the listening state. Click it or the Dock icon to pause, resume or quit. |
| **Independent checks** | Test a voice sample, microphone recognition and Skydive activation separately from the terminal. Login startup is optional. |

<a id="install"></a>

## Installation

**Hi Skydive supports macOS only. Windows is unsupported.**

**[Download the DMG](https://github.com/occcat/hi-skydive/releases/download/v1.0.0/Hi-Skydive-1.0.0-universal.dmg)** · [v1.0.0](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0) · Apple Silicon + Intel

Open the disk image, drag **Hi Skydive** to **Applications**, then launch it from Applications. The Universal 2 installer is signed with Developer ID and notarized by Apple. No Xcode or developer account is required.

Requires macOS 26 or later, the installed **en_US** dictation model and [Skydive in ChatGPT for Mac](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac). Open Skydive once and keep it running in the background.

[Release notes and checksum](https://github.com/occcat/hi-skydive/releases/tag/v1.0.0)

<img src="docs/assets/installer.png" alt="Drag Hi Skydive to Applications in the disk image" width="540">

### Build from source

Source builds require Swift 6.2+ and the macOS 26 SDK or newer.

```sh
git clone https://github.com/occcat/hi-skydive.git
cd hi-skydive
./build --local
open "Hi Skydive.app"
```

This creates a locally signed app in your checkout. The build uses Swift Package Manager and Apple's command-line tools with no third-party packages. No developer account, API key or `.env` is required. Keep the app in place for the scripts below.

<a id="first-use"></a>

## Quick start

If you built from source, open **使用引导…** from the menu bar. Allow **麦克风** (Microphone) and **辅助功能** (Accessibility), then choose **试试口令** to practice locally or **开始使用** to finish. **权限设置** reopens each permission. For the v1.0.0 download, follow steps 1 and 2 below.

1. Click the microphone in the menu bar. The helper currently uses Simplified Chinese labels. Choose **允许辅助功能…** and enable **Hi Skydive** in **System Settings → Privacy & Security → Accessibility**.
2. Open the same menu, choose **允许麦克风…** and grant microphone access. These permissions are separate from Skydive's own permissions.
3. A filled microphone means the helper is listening. Say **Hi Skydive**, pause and wait for **Talk or type**. Now speak your request.
4. Use **暂停监听** to pause and **恢复监听** to resume. **退出 Hi Skydive** quits the helper. An active Skydive voice session continues until you end it in Skydive.

A crossed-out microphone means the listener is waiting or paused. Check the menu for the reason. The helper leaves a muted voice session alone. End the session to let wake-phrase detection resume.

## Test one step at a time

Run these commands from a source checkout. Pause the menu app before running a microphone test. Terminal may ask for its own permissions.

| Command | Effect |
| --- | --- |
| `./run --check` | Inspect the current host's permissions, model availability, Skydive status and shortcut. |
| `./run --dry-run` | Listen once and exit on a match without opening Skydive. |
| `./run --wake` | Start a **real voice session** immediately, skipping the greeting. |
| `./run --once` | Wait for a greeting, try one handoff and exit. |
| `./run` | Listen continuously in the foreground. Stop with Control+C. |
| `./run --file sample.aiff` | Check a local file without opening the microphone or Skydive. Exit codes are 0 for a match, 2 for a miss and 1 for an error. |
| `swift test` · `./test` | Run the matching tests and seven synthetic audio cases respectively. |

## How it works and where it can fail

[Apple's on-device transcription](https://developer.apple.com/videos/play/wwdc2025/277/) can hear **High** for **Hi**, or split **Skydive** into **Sky Dive**. The matcher accepts those variants. It waits for a stable result and looks for a separate greeting to reduce accidental activation. Noise, other speakers and audio playback can still trigger it. It does not verify who is speaking. Continuous listening consumes power.

The helper looks for Skydive's English Accessibility controls. It can expand voice input, use **Speak to Skydive** or open the composer. It only tries Control+Space as a fallback after checking the configured shortcut. macOS may also assign this combination to input switching. If voice has not started after about ten seconds, check the Skydive window and connection.

While listening, the helper processes microphone audio locally to find the greeting. Skydive handles the subsequent conversation under its own permissions and service terms. This project is independent of OpenAI.

## Guides

- [Local builds, optional Developer ID signing and login startup](docs/setup.md)
- [Packaging and notarizing a release](docs/releasing.md)
- [Source layout and microphone handoff](docs/development.md)
- [Test tiers and manual verification](docs/testing.md)
- [Maintainer instructions](AGENTS.md) · [Report an issue](https://github.com/occcat/hi-skydive/issues)

## Contributions

We don’t accept external pull requests. If you have an idea, feel free to [fork this repository](https://github.com/occcat/hi-skydive/fork) and develop it in your own version.
