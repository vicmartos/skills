# Review output

The review is a chat reply. It never changes the document.

## Format

```markdown
**Verdict:** {Ready | Ready after fixes | Not ready} — {one line}

{Re-review only:}
**Earlier findings:** F-01 Resolved · F-02 Open: "{current passage}"

**F-01 [{Blocker | Major | Minor}] {title}** — {file} § {heading}
> {quote}

Consequence: {what goes wrong if the document is followed as written}
Fix: {a concrete rewrite, or the next step}
Settle by: {run: /interrogate or /pstack:interrogate | experiment: technical-research | not needed}

**Top fix:** {the single change with the highest impact}
**Not inspected:** {sources you could not read, or "None"}
{Left out: N more findings. Ask to see them.}
```

- **Verdict.** Not ready when any Blocker remains. Ready after fixes when a Major finding remains but no Blocker. Ready when only Minor findings, or none, remain.
- **IDs.** Number findings `F-01`, `F-02`, and so on, in ranked order. In a re-review, keep the earlier IDs and number new findings after the highest one.
- **Location.** `{file} § {heading}` names the nearest heading above the quoted passage.
- **Quote.** Copy the passage exactly. Shorten with "…" only in the middle.

## Example

A review of a plan in which one acceptance criterion has no slice:

```markdown
**Verdict:** Not ready — AC-03 has no slice, so concurrent duplicates would ship untested.

**F-01 [Blocker] AC-03 is not covered by any slice** — plan.md § Coverage matrix
> | [AC-03](./spec.md) | |

Consequence: nothing in the plan builds or checks the two-instance case, so S2 can be marked Done while concurrent deliveries still create two invoices.
Fix: add AC-03 to S2's Covers line, and add a check "Concurrent duplicates | integration | `make test-integration RUN=TestInvoiceRequested_ConcurrentDuplicate` | 1 invoice, 2 acknowledgements".
Settle by: not needed

**F-02 [Major] The migration check has no pass condition** — plan.md § S2
> | Migration | integration | `make test-migrations` | |

Consequence: the check cannot fail, so a migration that locks the table would pass.
Fix: "Passes when no insert waits longer than 1 second while the migration runs."
Settle by: not needed

**Top fix:** F-01.
**Not inspected:** None
```

After the author fixes the plan, a second run starts with:

```markdown
**Verdict:** Ready — every AC is covered and every check can fail.

**Earlier findings:** F-01 Resolved · F-02 Resolved
```
