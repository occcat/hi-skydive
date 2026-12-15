# Delivery workflow

[Project instructions](../AGENTS.md) · [Development](development.md) · [Test tiers](testing.md)

Apply the full workflow independently in each affected repository. Use English for branch names, commit messages, PR or MR titles and descriptions, and merge messages.

## 1. Start from current main

1. Inspect the primary checkout with `git status -sb` and `git worktree list`. Preserve unrelated changes and checkouts. Fetch `origin/main`, switch the primary checkout to `main` and fast-forward it with `git merge --ff-only origin/main`. Verify both tips match. Resolve any divergence without discarding local work.
2. Choose a short, lowercase English capability name such as `guided-onboarding`. Prefix it with `$USER/`. Check the full name against local branches, remote heads and existing worktrees. If a name or path is taken, choose a distinct one and check again. A failed remote lookup does not establish availability.
3. Confirm that `.gitignore` covers `/.worktree/` and check the intended path with `git check-ignore -v`. Keep the primary checkout clean and available for parallel work.

For example, run these checks from the primary checkout before creating the branch.

```sh
slug=guided-onboarding
branch="$USER/$slug"
checkout=".worktree/$slug"
git check-ref-format --branch "$branch"
git branch --list "$branch"
git ls-remote --heads origin "refs/heads/$branch"
git worktree list
git check-ignore -v "$checkout/"
```

When both name lookups succeed with no matches and the path is unused, run `git worktree add --no-track -b "$branch" "$checkout" origin/main`. If the host manages checkout locations, create the worktree at its required path, link it under `.worktree/` and use the registered path for removal.

## 2. Commit small milestones

Work from the feature checkout root. Review each staged diff and run `git diff --cached --check`. Commit each coherent milestone on the same working branch. Write a `type(scope): summary` subject, a blank line and a detailed English explanation of the change and its reason. Put test output and delivery status in the review.

```text
feat(onboarding): prioritize missing permissions

Show microphone access before Accessibility in the guide and menus.
Highlight the first missing grant so returning users can continue
without repeating steps they have already completed.
```

## 3. Test and open the review

Select the applicable [test tiers](testing.md) and run them before pushing. Fetch the base again and review every outgoing commit, including author metadata, with the [publishing checklist](development.md#before-publishing). Check the complete diff with `git diff --check origin/main...HEAD`. If the base changed, integrate the latest changes and repeat affected checks.

Push the work branch with `git push -u origin "$branch"`. Open a GitHub pull request or GitLab merge request targeting `main`. Use these sections in the review body.

| Section | Include |
| --- | --- |
| Implementation | The problem, changes, design decisions and relevant tradeoffs. |
| Test plan | Risks, selected tiers, expected behavior and prerequisites. |
| Test procedure | Reproducible steps, commands, environment and fixtures. |
| Results | Actual outcomes, counts, failures and skipped checks. |
| Conclusion | What the results establish, remaining uncertainty and any follow-up. |

## 4. Merge, verify and clean up

1. Check the review target, exact head SHA, mergeability and required checks. Merge directly when the repository requirements are satisfied. Use a merge commit or a fast-forward that preserves all milestone SHAs. Avoid squash and rebase merges because they replace the original commits.
2. Fetch `origin/main` again. Confirm the review is merged and run `git merge-base --is-ancestor "$tip" origin/main` for each task branch tip recorded before merging. If any check fails, keep the branch and worktree for investigation.
3. From the primary checkout, fast-forward `main` to `origin/main`. Check each task worktree for uncommitted or untracked work and inspect ignored files before removal. Remove clean task worktrees with `git worktree remove` and remove any corresponding local links.
4. Delete a remote task branch only if it still points to the verified tip. Skip it if the host already deleted it. Delete merged local branches with `git branch -d`. Leave other worktrees and branches intact.
5. Fetch again and confirm `git rev-parse main` equals `git rev-parse origin/main`. Check the primary status, worktree list, local branches and remote heads for leftovers from this task.
