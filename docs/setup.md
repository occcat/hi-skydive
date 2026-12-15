# Setup and troubleshooting

[Quick start](../README.md#quick-start) · [Development](development.md) · [Testing](testing.md)

## Choose a build

| Command | Result |
| --- | --- |
| `./build --local` | Creates an ad hoc signed `Hi Skydive.app` in the repository root. Refuses to overwrite an existing app. |
| `./build` | Stages a separate test app inside `.build` and prints its path. Leaves the installed copy untouched. |
| `./build --sign` | Signs a release with a Developer ID Application identity in your Keychain. Verifies the certificate team, identifier and signature, then moves the old app to a backup under `.build`. |

For a local update, quit Hi Skydive, move the existing app to a safe location, and run `./build --local` again. A rebuild may require fresh permissions. Keep the app at the same path if you have configured login startup.

### Developer ID signing

This section is optional. Copy `.env.example` to `.env` if you do not already have one. Use `chmod 600 .env`. Each line is a literal `KEY=value` pair. Omit quotes, even for names with spaces. Exported environment variables take precedence over nonempty file values.

- `BUNDLE_ID` defaults to `io.github.occcat.hi-skydive`. Keep it stable across your builds.
- `SIGN_IDENTITY` is the name or SHA-1 fingerprint of a Developer ID Application certificate available to `codesign`.
- `TEAM_ID` is the ten-character team identifier used to check the signed result.

Use `security find-identity -v -p codesigning` locally to identify your certificate. Do not put private keys, passwords or GitHub tokens in the file. The signing command uses Keychain, enables Hardened Runtime and requests a secure timestamp. It does not submit the app for notarization.

```sh
./build --sign
./Scripts/verify.zsh --app-only
```

## First launch from source

The first manual launch opens **使用引导…**. The guide highlights the next missing permission, starting with Microphone and then Accessibility. Open **权限设置** in the menu bar to revisit either setting. If the US English model is missing, the guide links to Keyboard settings. All grants require your input.

Choose **试试口令** for an optional 12-second local practice session. It shares the listener lock, leaves active Skydive sessions alone and stops at recognition. Closing the window ends practice and restores the previous listening or paused state. **稍后设置** lets you leave before granting access. The helper waits until all required permissions are available.

LaunchAgent startup with `--login` keeps the window hidden. Use **使用引导…** or ⌘, while Hi Skydive is active to reopen it.

## Optional login startup

The build leaves login startup off. You can add the app through **System Settings → General → Login Items & Extensions**. If you prefer a LaunchAgent, use the procedure below and avoid enabling both methods.

Quit the manually opened helper. From the repository root, generate and inspect the job. Its paths depend on your home folder and checkout location.

```sh
job="$(./Scripts/launch-agent.zsh)"
plutil -p "$job"
```

For a first installation, run the following commands in the same shell. They refuse to replace an existing job. The helper runs in the logged-in user's graphical session. It waits for Skydive and the necessary permissions.

```sh
label="$(plutil -extract Label raw -o - "$job")"
target="$HOME/Library/LaunchAgents/$label.plist"
mkdir -p "$HOME/Library/LaunchAgents"
if [ ! -e "$target" ]; then
  install -m 644 "$job" "$target" &&
  launchctl bootstrap "gui/$(id -u)" "$target" &&
  ./Scripts/verify.zsh
fi
```

To stop and remove the job you installed, run the following from the same checkout before moving the app. These commands only act on the matching generated job.

```sh
job="$(./Scripts/launch-agent.zsh)"
label="$(plutil -extract Label raw -o - "$job")"
target="$HOME/Library/LaunchAgents/$label.plist"
cmp "$job" "$target" &&
  launchctl bootout "gui/$(id -u)/$label" &&
  rm "$target"
```

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| The menu shows a crossed-out microphone | Open it to see the current state. **恢复监听** resumes a paused listener. A muted Skydive voice session keeps the helper waiting. |
| The terminal works but the app waits | The terminal and app have separate grants. Choose **权限设置 → 麦克风…** for Microphone and **权限设置 → 辅助功能…** for Accessibility. Check **Privacy & Security** in System Settings. |
| The English model is missing | Check `./run --check`. The listener needs the US English dictation model installed on this Mac. It will not fetch a model or fall back to remote recognition. |
| Only a text field opens | Use **Speak to Skydive** manually. Check the Skydive version, English control labels and connection. Control+Space can also be assigned to input switching. |
| The audio device changed | Resume or reopen the helper. Test the microphone independently with `./run --dry-run`. |
| The login job fails | Run `./Scripts/verify.zsh` and inspect `~/Library/Logs/HiSkydive.log` and `HiSkydive.error.log` locally. Regenerate the job after moving the checkout. |

The helper uses [Apple's on-device transcription](https://developer.apple.com/videos/play/wwdc2025/277/). Skydive controls the subsequent interaction. See [OpenAI's guide to Skydive](https://help.openai.com/en/articles/20001745-using-skydive-on-your-mac) for its availability and permissions.
