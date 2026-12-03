# Design: grading what an agent said would happen

This page is the short version of why tetlock exists, how it works, and what a run shows. Every output below comes from a command on this page, run from a clone after `cargo build`.

## The problem

When an agent with tool access is about to do something irreversible, most tools show the command and ask whether it may run. A command is a poor thing to approve. Its effects depend on state the operator cannot see at a glance, and a yes says nothing about what either side expected.

There is also no feedback. After the command runs, nobody records whether it did what the agent thought it would, so an agent that is often wrong about consequences looks the same as one that is usually right.

## Why it matters now

Agents now run migrations, rotate keys, delete files, and deploy services with little more than an approval prompt in the way. The more of that work they take on, the more it matters whether their stated expectations hold up, and that can only be known if the expectations are written down before the action and checked after it.

## The mechanism

tetlock replaces the approval of a command with the approval of a sentence.

1. Before the action, the agent confesses one plain sentence saying what it believes will happen, with an action name, a due date, and a reference to the approval. tetlock refuses a sentence that is not one line ending in a single period.
2. After the action, a grader records what actually happened and grades the confession `held`, `broke`, or `unverifiable`.
3. Views read the record and show the result. The ledger lists every confession with its state. The wall shows the confessions that broke in a given week next to what happened. The tally counts confessions by state, grade, and action.

Everything lives in one append-only JSON Lines file. Each confession and each outcome is a claim in the [onrecord](https://github.com/david-engelmann/onrecord) format, with an id derived from its content and its position in the record. Nothing is edited or deleted. A wrong grade is corrected by appending a new outcome that supersedes the old one, and the views read only the live outcome. The views are computed from the record on every run, so there is no second store to fall out of step. [README.md](./README.md) in this folder has the details of each rule.

tetlock does not run, block, or wrap the action, and it does not decide whether a sentence is true. The grade is whatever the grader supplies.

## What a run shows

### A confession, a grade, and the wall

The README's 30-second run confesses before a key rotation, grades the sentence `broke` the next day, and prints the wall for that week. Its full commands and output are in [the README](../README.md#30-second-run).

### The same commands give the same record

Claim ids come from content and position, so a run is reproducible byte for byte. Both example scripts compare equal to the output committed next to them.

```sh
TETLOCK=target/debug/tetlock sh examples/deploy-week.sh | diff - examples/deploy-week.out && echo identical
TETLOCK=target/debug/tetlock sh examples/correct-a-grade.sh | diff - examples/correct-a-grade.out && echo identical
```

```text
identical
identical
```

### A correction appends, it does not edit

[examples/correct-a-grade.sh](../examples/correct-a-grade.sh) grades a migration `held`, finds out it was wrong, and corrects it. A second grade without `--supersedes` exits 1 and names the outcome a correction must supersede. The correction then appends a fourth line to the record, and the ledger shows the corrected grade.

```text
$ tetlock grade record.jsonl --confession claim-594d8a652130c1ab --grade broke --happened "A trigger dropped soft-deleted rows during the copy." --at 2026-05-12T08:00:00Z --asserter operator
error, confession claim-594d8a652130c1ab is already graded; a correction must supersede outcome claim-b3f0388fbfce7860
[exit 1]
```

The full output is in [examples/correct-a-grade.out](../examples/correct-a-grade.out). The same run shows a second confession that was never graded turning `overdue` once its due date has passed.

### Counting over a record

```sh
cargo run --quiet -- tally --now 2026-01-09T00:00:00Z tests/fixtures/record_synthetic.jsonl
```

The tally over the sample record in the test fixtures counts two confessions, one graded `broke` and one awaiting its outcome. The full document is in [the README](../README.md#30-second-run).

## Limits

- A grade is only as good as the grader. tetlock records it and does not check it.
- The sentence rule is mechanical. It catches a missing period or two sentences in one, not a vague prediction.
- tetlock does not classify what kind of wrong a broken confession was.

## Where to go next

- [README.md](./README.md) in this folder for the record format, the states, the views, and the exit codes.
- [examples/README.md](../examples/README.md) for both example scripts and what each step shows.
