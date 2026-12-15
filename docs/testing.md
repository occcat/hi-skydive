# Test plan

[Development](development.md) · [Setup](setup.md)

Start with the lowest applicable tier. Budget for a cold SDK build separately from steady-state test time. Keep tasks requiring a live desktop out of unattended test runs.

| Tier | Run when | Cost and prerequisites | How to verify |
| --- | --- | --- | --- |
| 1 · Matching | Every code change | Seconds on a warm build. No microphone, speech model or Skydive session. | Run `swift test`. Check both accepted greetings and unrelated speech. |
| 2 · Build | App, script, icon or configuration changes | A cold Swift build may take tens of seconds or longer. Local CPU and disk only. | Run `swift build -c release`, `./build` and the checks below. |
| 3 · Synthetic speech | Recognition, buffering, matching or timing changes | Roughly a minute. Requires Samantha and a local en_US dictation model. | Run `./test`. Two positive and five negative cases must return the expected status codes. |
| 4 · Live desktop | Before a user-facing release or after a handoff change | Several minutes with a person present. Requires a microphone, Accessibility and a working Skydive account. A real session may use network services. | Follow the manual checks below on an authorized Mac. |

## Build and packaging

```sh
for f in run build test Scripts/*.zsh; do zsh -n "$f" || exit 1; done
plutil -lint Config/*.plist Config/*.entitlements
swift build -c release
./build
```

For an installation check, use a clean checkout with no existing app, private signing settings or login job. Run `./build --local`, then `./Scripts/verify.zsh --app-only`. Inspect the output of `plutil -p "$(./Scripts/launch-agent.zsh)"`. Check the executable path, including spaces, and the single `--login` argument. Generating this file does not load it.

## Live desktop

1. Check the app's menu for authorization and verify that the Dock displays one icon. Pause the app before testing the CLI. The terminal has its own permissions.
2. Run `./run --dry-run`. Say **Hi Skype**, then **Hi Skydive**. Only the second phrase should end the test. The helper should release its microphone.
3. With no active session, run `./run --wake`. Wait for **Talk or type**. Only end the session you opened for the test.
4. Run `./run --once` and repeat the real greeting. Check that the helper releases its microphone before Skydive listens. Verify that an existing or muted session is left alone.
5. Resume the menu app. Check pause, resume, exit and relaunch. If login startup was explicitly enabled, run `./Scripts/verify.zsh`. A loaded job and a genuine new login are separate checks.

Record the macOS version, Swift version, model availability and observed outcomes in the pull request. Do not attach microphone audio, transcripts or unredacted configuration.
