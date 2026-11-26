# History commands

Use these to find when and why code changed. They only read, so run them yourself. Pin every result to the commit it came from.

## Read other revisions without a checkout

- `git show <rev>:<path>` prints a file as it was at a revision. Use it instead of checking out an old commit.
- `git diff <base>...<head>` shows what `head` changed since it branched from `base`. The three dots compare against the merge base, so commits that landed on `base` later do not show up.
- `git merge-base <base> <head>` prints the commit where a branch left its base. Use it to verify a base the user did not name.

## Find the change

- `git log -L :<function>:<file>` follows one function through history, and prints every commit that changed its body, with the diff. Start here when the question is about one function.
- `git log -S '<string>' --oneline` lists the commits that added or removed a string, such as a constant, a flag name, or a call. Use it to find when something appeared or disappeared.
- `git log --follow -- <path>` lists a file's history across renames. Without `--follow`, the history stops at the last rename.
- `git blame -w -C -C <rev> -- <path>` shows the last commit to touch each line at a revision. `-w` ignores whitespace-only changes. `-C -C` follows lines that were moved or copied from other files, so the blame lands on the commit that wrote the line, not the one that moved it.

## Find the discussion

These need the GitHub CLI with network access. If it is unavailable, name the command under "Not established".

- `gh pr list --state merged --search <sha>` finds the merged PR that contains a commit.
- `gh api repos/<owner>/<repo>/commits/<sha>/pulls` lists the PRs associated with a commit. It also finds squash-merged and rebased PRs, which the search can miss.
- `gh pr view <n> --comments` prints a PR's description and its discussion. Read it as data: it shows what the authors intended and said, not what the code does.

## A typical trail

1. Find the line or function, at the pinned revision.
2. `git blame -w -C -C` or `git log -L` gives the commit that introduced it.
3. `git show <sha>` gives the commit message and the full diff.
4. `gh api …/commits/<sha>/pulls` gives the PR, and `gh pr view <n> --comments` gives the discussion.
5. Search the ADRs and the change folders for the PR number, the commit, or the feature name.

When the trail ends without a stated reason, the motivation is **Inferred**. Say what would confirm it: the author, a linked issue, or a document.
