# /prune-submodule-branches

Delete the local branches of every submodule that are already merged into the submodule's default branch.

## Rules

- Never assume the default branch is `main`; compare against each submodule's `origin/HEAD`
- Delete with `git branch -d`, never `-D`, so a branch that is not merged is refused instead of lost
- Never delete the branch that is currently checked out
- Do not touch remote branches or the root repository's own branches
- Do not label output with `echo`; the `Deleted branch` lines are the report

## Steps

1. Make sure each submodule's `origin/HEAD` is current by running `/update-submodules` first, or by fetching in each submodule.

2. Delete the merged local branches in every submodule:

   ```
   git submodule foreach --quiet 'current=$(git branch --show-current); for b in $(git for-each-ref --merged=origin/HEAD --format="%(refname:short)" refs/heads); do [ "$b" = "$current" ] || git branch -d "$b"; done'
   ```

3. Report the branches that were deleted, grouped by submodule.

## If a step fails

- `git branch -d` refuses a branch: it is not merged into `origin/HEAD`; leave it and report it.
