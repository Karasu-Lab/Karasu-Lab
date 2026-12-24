# /update-submodules

Check out the default branch of every submodule, pull the latest commit, and leave the root repository's submodule pointers at those commits.

## Rules

- Never assume the default branch is `main`; read it from each submodule's `origin/HEAD`
- Use `git pull --ff-only` so a submodule is never merged or rewritten
- Do not label output with `echo`; read the command output and `git submodule status` instead
- Do not commit, push, or open a pull request unless the user asks
- Do not stage `pnpm-lock.yaml` or other files that are not submodule pointers as part of this command

## Steps

1. Initialize every submodule that is not checked out yet:

   ```
   git submodule update --init
   ```

2. Fetch each submodule, refresh its `origin/HEAD`, check out its default branch, and fast-forward it:

   ```
   git submodule foreach --quiet 'git fetch -q origin && git remote set-head origin -a >/dev/null && git checkout -q "$(git symbolic-ref --short refs/remotes/origin/HEAD | cut -d/ -f2-)" && git pull -q --ff-only'
   ```

3. Check the result. Every submodule must be on a branch and must have no commits behind `origin/HEAD`:

   ```
   git submodule foreach --quiet 'git branch --show-current && git rev-list --count HEAD..origin/HEAD'
   ```

4. Review the changed pointers with `git status` and `git diff --submodule=short`.

## If a step fails

- A submodule with uncommitted changes that conflict with the checkout: report which submodule it is and leave it untouched.
- A `--ff-only` pull that cannot fast-forward: report the submodule and stop for it; do not reset or force.
