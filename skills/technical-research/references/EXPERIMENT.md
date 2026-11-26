# Experiment protocol

Run an experiment only when a research question depends on how something behaves at runtime, and no source settles it. The experiment exists to make a decision, so its output is an observation, not code to keep.

## Before you run anything

1. **Name what it settles.** The `RQ-n` it answers, and the decision that answer feeds.
2. **Write the hypothesis.** What you expect to observe, in one sentence.
3. **Write the pass rule.** The exact observation that confirms the hypothesis, such as "the second call returns 409" or "p99 under 50 ms over 1,000 requests". Decide it now, so the result cannot be reinterpreted afterwards.

## Build and run

- Use the smallest script that can show the behavior: one file, in a scratch directory outside the target project's source.
- Pin the versions to match the project's lockfile or manifest.
- Run the exact command you will record. Do not tidy it afterwards.

## Safety

- No production endpoints. Use a local service, an emulator, a sandbox account, or a stub.
- No real credentials. Use test keys or none.
- No destructive commands, and nothing that changes shared state.
- Nothing committed to the target repository. Delete the scratch directory when you are done, or say where it is.

If the experiment cannot meet these rules, do not run it. Record the protocol below with "Not run, because {reason}", and say what uncertainty that leaves.

## Record

Copy this into the note's Experiment section:

```markdown
- **Settles:** {RQ-n}
- **Hypothesis:** {what you expect to observe}
- **Passes when:** {the observation decided before the run}
- **Setup:** {tool and library versions, scratch location, inputs}
- **Command:** `{exact command}`
- **Result:** {pass or fail}. Raw output excerpt:
  {a few lines of real output}
- **Limits:** {what this run does not show: load, platform, version range}
```

## Example

A synthetic record for "Does the queue client redeliver an unacknowledged message to the same consumer?":

```markdown
- **Settles:** RQ-2
- **Hypothesis:** an unacknowledged message is redelivered after the visibility timeout, possibly to another consumer.
- **Passes when:** with two consumers and a 2-second timeout, the message ID appears in both consumers' logs.
- **Setup:** queue-client 4.2.1 (from package-lock.json), local emulator 1.9.0 in Docker, scratch dir /tmp/rq2.
- **Command:** `node rq2.js --consumers 2 --visibility-timeout 2s --no-ack`
- **Result:** pass. Raw output excerpt:
  consumer-a received msg_7f3 attempt=1
  consumer-b received msg_7f3 attempt=2
- **Limits:** emulator only; one message; does not show ordering under load.
```
