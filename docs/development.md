# Development

[Overview](../README.md) · [Verification tiers](testing.md) · [Packaging and login](setup.md)

## Where to make a change

| Area | Source | Responsibility |
| --- | --- | --- |
| Matching | [WakeCore](../Sources/WakeCore/WakePhrase.swift) | Normalize words and match the entire greeting. |
| Audio | [AudioFeed](../Sources/HiSkydive/Audio/AudioFeed.swift) and [Recognition](../Sources/HiSkydive/Audio/Recognition.swift) | Convert microphone and file buffers for the installed English model. |
| State | [WakeController](../Sources/HiSkydive/App/WakeController.swift) | Pause, share the listener lock, release the microphone and wait before listening again. |
| Interaction | [Skydive](../Sources/HiSkydive/Skydive/Skydive.swift) and [Accessibility](../Sources/HiSkydive/Skydive/Accessibility.swift) | Read voice controls and open a new session only when appropriate. |
| Interface | [App](../Sources/HiSkydive/App) | Start the menu bar and Dock app, or handle command-line options. |
| First launch | [Onboarding](../Sources/HiSkydive/Onboarding) | Present the guide, share permission actions with the menu and isolate optional practice from wake actions. |
| Packaging | [Config](../Config) and [Scripts](../Scripts) | Supply the bundle manifest, entitlements, icon generation and login template. |

## From speech to a session

1. The listener requests local US English dictation and adds the greeting as contextual vocabulary. A tentative exact match must remain unchanged for 350 ms. A final result can also match the last utterance after a pause longer than 650 ms.
2. On a match, the audio engine stops and the input tap is removed. The controller checks the session again before taking action. No audio is forwarded to Skydive.
3. The controller prefers **Session → Start Voice**. An existing compact panel may be expanded to check the microphone status. Without the menu, the fallback uses **Speak to Skydive** in the composer. If the composer is closed, the helper tries **Show Composer** and finally a verified Control+Space shortcut.
4. **Mute microphone** indicates readiness. Continuous listening has a four-second cooldown and waits while Skydive has a voice session. A muted session stays muted.

The controls have English accessibility labels. Check them against the target version before changing the integration. Avoid coordinate-based clicks and blind shortcut retries.

## Running the current source

```sh
swift build -c release
swift test
swift run hi-skydive --check
```

The `./run` wrapper prefers the packaged app in the repository root. Use `swift run` when testing newer source or when evaluating a change before packaging. The app's menus and command-line diagnostics currently use Simplified Chinese. Keep command names and visible Skydive labels consistent across translated READMEs.

## Before publishing

Review the staged diff and every commit being pushed. Check author details, paths, configuration, images and generated artifacts. Keep signing identities, actual team IDs, local login jobs and `.env` outside Git. Use synthetic fixtures for shared tests. Never include recordings or screenshots with personal content.
