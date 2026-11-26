# Answer format

The answer is a chat reply. Put the answer first, and keep each section short. Write "None" in a section that has nothing to say.

```markdown
**Answer.** {one to three sentences}

**Scope.** {repo} at {rev}; {paths, or base...head}; left out: {what you did not look at}

**How it works.** {or **Why it is this way.** Steps with `path:line`; an optional diagram with at most six participants}

**Evidence.** Code shows … · Tests cover … (run: yes or no) · Authors stated … (link) · Documented … · Inferred …

**Not established.** {gap}: settle with `{command}`, or ask {person or role}
```

When the question has both parts, write both sections, "How it works" first.

## Example

A synthetic answer to "Why does the webhook sender give up after five attempts?":

```markdown
**Answer.** The sender stops after five attempts because commit `3e9a7b1` replaced unbounded retries with a cap of five. The commit has no message body and no PR, so the reason below is inferred.

**Scope.** notify-service at `8c41d02`; `internal/webhook/send.go` and its tests; left out: the retry settings under `deploy/`.

**Why it is this way.**
1. `maxAttempts = 5` is defined at `internal/webhook/send.go:18`, and the loop at `internal/webhook/send.go:36-52` stops when it is reached.
2. `git log -L :Send:internal/webhook/send.go` shows the cap arrived in `3e9a7b1` ("tweak retries", 2025-03-04). Before that, the loop retried until the context was cancelled.
3. The same commit capped the backoff at 30 seconds (`internal/webhook/send.go:41`).

**Evidence.** Code shows the cap and the backoff: `internal/webhook/send.go:18`, `:41` · Tests cover giving up after five attempts: `internal/webhook/send_test.go:77` (run: yes, `go test ./internal/webhook -run TestSendGivesUp`, passed) · Authors stated: nothing found · Inferred: the cap bounds the load on receivers, because the commit removed unbounded retries in the same change.

**Not established.** Whether five was chosen to fit a receiver limit. `gh api repos/example/notify-service/commits/3e9a7b1/pulls` returned no PR, so ask the author of `3e9a7b1`.
```
