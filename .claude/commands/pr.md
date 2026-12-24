# /pr

Commit the current changes, push them, and open a pull request. Running this command is the explicit instruction to commit and push.

## Rules

- Commit format: `type: description` — no scope, no parentheses. Types: `feat` `fix` `docs` `ci` `chore` `refactor` `test` `build`
- Commit messages are English and imperative. Do not add `Co-Authored-By` or any other attribution line to a commit or a pull request.
- Make a single commit per repository. Keep every body line of a multi-line message within 100 characters by passing one `-m` per line. Do not write the message with a heredoc.
- The pull request title is a plain English imperative sentence with no `feat:` or `fix:` prefix, for example "Show only the platform of a session in the Android app".
- Never chain pull requests: always branch from the default branch of the repository and open the pull request against it.
- A change that spans several submodules gets one branch and one pull request per submodule, each against that submodule's own base branch. Submodule pointer changes in the root repository are not part of it.
- Read the base branch from the repository (`gh repo view --json defaultBranchRef`) instead of assuming `main`. Follow the repository's own instructions when they name another base branch, for example `apps/android-native` branches from `preview` and opens against `preview`.
- Before pushing, run `git fetch origin` and check `gh pr list --head <branch> --state all --json number,state`. If the branch has a merged pull request, do not push to it: branch from the latest `origin/<base>` and cherry-pick the commits that are not in the base yet. Never recreate a merged branch.
- Stage files by name. Never use `git add -A` or `git add .`.
- Do not force-push. If the remote branch needs its history rewritten, stop and tell the user.
- Do not use `echo` as a separator or label between commands.
- Do not write code comments into the changes.
- Never start a dev or prod server, and never open a browser.
- Do not build unless the repository's instructions or the user ask for it. A type check of the changed files is enough for a small change.

## Steps

1. Read `git status`, `git diff` and `git log --oneline -10` of each repository that has changes.
2. Create a branch named `type/short-description` from the latest `origin/<base>`.
3. Stage the changed files by name and commit them.
4. Push with `git push -u origin <branch>`.
5. Read the repository's pull request template (`.github/PULL_REQUEST_TEMPLATE/ai.md`, or `.github/pull_request_template.md` in a submodule) and write the body to a file in the scratchpad directory.
6. Open the pull request:

   ```
   gh pr create --title "<title>" --body-file <scratchpad-file> --base <base>
   ```

7. Confirm the body with `gh pr view <number> --json body -q .body`.

## Pull request body

- English only, in full sentences. No Japanese text in the title or the body.
- `## Summary` opens with the previous behavior or problem, then what the pull request does about it.
- After the opening paragraph, list the changes as one flat bullet list. Do not split the list under bold headings per area or file group. Name files, classes and functions in backticks.
- Put what was intentionally left unchanged in the same bullet list.
- Keep `## Check List` and every item in it. Check only what was actually run, and leave anything not run unchecked. Do not add items about real devices, browsers or operation checks.
- No `## Test plan` section and no attribution footer.

## Updating a body

`gh pr edit` fails on this repository. Update a title or body with the REST API instead:

```
gh api repos/<owner>/<repo>/pulls/<number> -X PATCH -F body=@<scratchpad-file>
```

## Report

- Give each pull request URL on its own line.
- Report only what was changed. Do not report commits, pushes, checks, or what was left undone, and do not end with a question.
