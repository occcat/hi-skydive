# Working on Hi Skydive

- The default branch is `main`. Start from the latest `origin/main` and target pull requests at `main`.
- Run SwiftPM and shell commands from the repository root. Read [the project guide](docs/development.md) before changing the app, packaging or login behavior.
- Use `ego-browser` whenever browser control is required.

## Branches and commits

- Create a separate, short, hyphenated branch for every small milestone. Commit each milestone on its own branch.
- Write every commit message in English and follow [Conventional Commits](https://www.conventionalcommits.org/). A multiline message is mandatory. Use a `type(scope): summary` subject, a blank line and a detailed body.
- Describe only what changed and why. Include enough detail to explain the behavior and the reason for the change. Keep test output, task status and unrelated commentary out of the message.
- Keep pull requests focused. Include verification results and any untested behavior in the pull request.

## Implementation and testing

- Keep `WakeCore` independent of AppKit, Speech and microphone permissions. Put macOS integration in `HiSkydive`.
- Preserve local recognition, microphone handoff and existing voice sessions. Never log speech or bundle private configuration.
- When designing the test architecture, account for execution time, resource use and operational cost. Define a tiered test plan with clear triggers and use the cheapest tier that exercises the change. See [testing](docs/testing.md).

## Maintaining these instructions

Keep `AGENTS.md` concise and clearly sectioned. Consistently apply progressive disclosure. Maintain implementation details, examples and procedures in Markdown files under `./docs` and link to them here.
