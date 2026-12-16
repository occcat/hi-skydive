# Working on Hi Skydive

Hi Skydive supports macOS only. The delivery workflow is for repository collaborators. External pull requests are closed.

## Delivery

- Follow the [delivery workflow](docs/workflow.md) in each affected repository. Keep the primary checkout on the latest `main`. Check local and remote names before creating a unique English `$USER/<feature-slug>` branch from `origin/main` in an ignored `.worktree/` checkout.
- Commit each small milestone separately on that branch. Use English [Conventional Commits](https://www.conventionalcommits.org/) with a subject, blank line and detailed body covering only what changed and why.
- After testing, push the branch and open a PR or MR against `main` in English. Include the implementation, test plan, procedure, results, conclusions and remaining gaps.
- Merge directly once required checks pass. Verify that the branch tip is an ancestor of remote `main`, sync local `main` and remove only the merged branches and worktrees for this task.

## Development

- Read the [project guide](docs/development.md) before changing the app, packaging or login behavior. Run commands from the checkout root. Use `ego-browser` for browser control.
- Keep macOS integration in `HiSkydive` and `WakeCore` independent of AppKit, Speech and microphone permissions. Preserve local recognition, microphone handoff and active voice sessions. Never log speech or commit private configuration.
- Plan [tiered tests](docs/testing.md) around execution time, resource costs and risk. Start with the cheapest tier that exercises the change.

## Maintaining these instructions

Keep this file concise and clearly sectioned. Use progressive disclosure. Link to Markdown files in [docs](docs/) for procedures, examples and checklists.
