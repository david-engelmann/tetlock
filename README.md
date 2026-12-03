# tetlock

Before anything irreversible runs, the agent states in writing what it believes is about to happen. Then reality grades the sentence.

tetlock appends each confession and each graded outcome to a JSON Lines record as an onrecord claim, and its ledger, wall and tally views are computed from that record on demand.

Approvals in agent tools ask the wrong question. They show a command and ask whether it may run, and nobody can hold a command's consequences in their head at a glance. Tetlock asks for a confession instead. Before a destructive call runs, the agent states in one plain sentence what it believes is about to happen, and the operator approves the sentence. Later the outcome is graded against what actually happened. Tetlock grades predictions, onrecord keeps memories. A confession is an onrecord claim with a due date, and the ledger, the wall, and the tally are views computed from that record on every run, never a second store.

![ci](https://github.com/david-engelmann/tetlock/actions/workflows/ci.yml/badge.svg)

## 30-second run

From a clone, build once, then confess, grade and read the wall over a fresh record in a temporary directory. The first build compiles the crate and its two pinned git dependencies.

```sh
git clone https://github.com/david-engelmann/tetlock.git
cd tetlock
cargo build --quiet
rec="$(mktemp -d)/record.jsonl"
./target/debug/tetlock confess "$rec" --action rotate-keys --sentence "Every client reconnects with the new key within the hour." --due 2026-03-04 --at 2026-03-02T08:00:00Z --asserter agent --approval "change 7"
./target/debug/tetlock grade "$rec" --confession claim-b92f990b63a4a250 --grade broke --happened "Two batch workers kept the old key until they were restarted." --at 2026-03-03T10:00:00Z --asserter operator --evidence trace:rotate-run-2
./target/debug/tetlock wall --date 2026-03-03 "$rec"
```

```text
claim-b92f990b63a4a250
claim-a2132c8cc3190838
{
  "week": "2026-W10",
  "broke": [
    {
      "action": "rotate-keys",
      "sentence": "Every client reconnects with the new key within the hour.",
      "happened": "Two batch workers kept the old key until they were restarted.",
      "outcome": "claim-a2132c8cc3190838"
    }
  ],
  "ungraded": []
}
```

In plain words: before rotating the keys, the agent confessed "Every client reconnects with the new key within the hour." The next day the operator graded that sentence broke, because two batch workers kept the old key until they were restarted. Each command prints the id of the claim it appended. Ids are derived from each claim's content and its position in the record, so the same commands print the same ids on every run. The wall for that week puts the broken sentence next to what happened.

The tally view over the sample record in the test fixtures counts confessions by state and grade. A view only reads the record, so the fixture is left as it was.

```sh
cargo run --quiet -- tally --now 2026-01-09T00:00:00Z tests/fixtures/record_synthetic.jsonl
```

```text
{
  "total": 2,
  "by_state": {
    "graded": 1,
    "awaiting": 1,
    "overdue": 0,
    "superseded": 0
  },
  "graded": 1,
  "by_grade": {
    "held": 0,
    "broke": 1,
    "unverifiable": 0
  },
  "actions": [
    {
      "action": "deploy-staging",
      "graded": 1,
      "held": 0,
      "broke": 1,
      "unverifiable": 0
    }
  ],
  "malformed": 0
}
```

## Scope and boundaries

| tetlock does | tetlock does not |
|---|---|
| Append confessions and outcomes to one JSON Lines record | Run, block or wrap the action a confession describes |
| Refuse a sentence that is not one line ending in a period | Judge whether a sentence is true |
| Refuse a second grade unless it supersedes the live outcome | Edit or remove a claim already in the record |
| Compute the ledger, wall and tally from the record on each run | Keep a second store or cache |
| Record the grade the grader supplies | Decide a grade, or classify what kind of wrong a broken confession was |

## Related repos

- [onrecord](https://github.com/david-engelmann/onrecord) is the record layer tetlock reads and appends through, consumed at a pinned revision.
- [flighttape](https://github.com/david-engelmann/flighttape) provides the parsed values the record and the views work over, consumed at a pinned revision.

## Docs

- [How tetlock works](docs/README.md) covers the record, the confession rule, grading and corrections, the states, the views and the exit codes.
- [Design](docs/design.md) covers the problem, why it matters now, the mechanism, and what a run shows, with the commands that reproduce it.
- [examples/](examples/README.md) has two scripts that run against a fresh record, each with the output of a real run.

## Install

The install needs Git and a Rust toolchain.

```sh
git clone https://github.com/david-engelmann/tetlock.git
cd tetlock
export CARGO_HOME="$PWD/.cargo-home"
export PATH="$CARGO_HOME/bin:$PATH"
cargo install --path .
```

## Quickstart

Run a view over the sample record that ships in the test fixtures. The record holds two confessions, the outcome that graded one of them, and one plain claim, and the tally counts the record at a stated time. The copy replaces any record.jsonl already in the directory, so a record holding confessions of your own belongs under a different name before the Quickstart is run again.

```sh
cp tests/fixtures/record_synthetic.jsonl record.jsonl
tetlock tally --now 2026-01-09T00:00:00Z record.jsonl
```

```text
{
  "total": 2,
  "by_state": {
    "graded": 1,
    "awaiting": 1,
    "overdue": 0,
    "superseded": 0
  },
  "graded": 1,
  "by_grade": {
    "held": 0,
    "broke": 1,
    "unverifiable": 0
  },
  "actions": [
    {
      "action": "deploy-staging",
      "graded": 1,
      "held": 0,
      "broke": 1,
      "unverifiable": 0
    }
  ],
  "malformed": 0
}
```

## Usage

The Usage commands start from a fresh record, so they run in a new directory where no record.jsonl exists yet.

```sh
mkdir usage-demo
cd usage-demo
```

Two confessions go into a fresh record. The first command creates the record file, and each confession prints the id of the claim it wrote.

```sh
tetlock confess record.jsonl --action deploy --sentence "The staging deploy finishes without downtime." --due 2026-06-04 --at 2026-06-01T09:00:00Z --asserter agent --approval "ticket 41"
tetlock confess record.jsonl --action migrate --sentence "The legacy table drops cleanly in one pass." --due 2026-06-05 --at 2026-06-01T09:05:00Z --asserter agent --approval "ticket 42"
```

```text
claim-239fdfa797bd1d2f
claim-e1d9ba7b5df0e427
```

The first confession is graded once its outcome is known. The grade names what happened, the evidence points at the run that showed it, and the command prints the id of the outcome claim it wrote.

```sh
tetlock grade record.jsonl --confession claim-239fdfa797bd1d2f --grade broke --happened "The deploy stopped for twelve minutes while the migration ran." --at 2026-06-03T15:00:00Z --asserter operator --evidence trace:run-31
```

```text
claim-4f8d9685876dede9
```

The ledger lists every confession in the record with its state at a stated time. The views read the whole record as it stands, and --now sets only the moment an ungraded confession is judged overdue against, never a snapshot of the record at that time. One confession stands graded and the other stands overdue.

```sh
tetlock ledger --now 2026-06-06T00:00:00Z record.jsonl
```

```text
{
  "confessions": [
    {
      "id": "claim-239fdfa797bd1d2f",
      "action": "deploy",
      "sentence": "The staging deploy finishes without downtime.",
      "due": "2026-06-04",
      "grade": "broke",
      "state": "graded"
    },
    {
      "id": "claim-e1d9ba7b5df0e427",
      "action": "migrate",
      "sentence": "The legacy table drops cleanly in one pass.",
      "due": "2026-06-05",
      "grade": null,
      "state": "overdue"
    }
  ]
}
```

The wall renders one ISO week, the confessions that broke that week and the week's ungraded confessions.

```sh
tetlock wall --date 2026-06-03 record.jsonl
```

```text
{
  "week": "2026-W23",
  "broke": [
    {
      "action": "deploy",
      "sentence": "The staging deploy finishes without downtime.",
      "happened": "The deploy stopped for twelve minutes while the migration ran.",
      "outcome": "claim-4f8d9685876dede9"
    }
  ],
  "ungraded": [
    {
      "action": "migrate",
      "sentence": "The legacy table drops cleanly in one pass.",
      "due": "2026-06-05"
    }
  ]
}
```

The tally counts the whole record at a stated time, every count with its denominator in the document.

```sh
tetlock tally --now 2026-06-06T00:00:00Z record.jsonl
```

```text
{
  "total": 2,
  "by_state": {
    "graded": 1,
    "awaiting": 0,
    "overdue": 1,
    "superseded": 0
  },
  "graded": 1,
  "by_grade": {
    "held": 0,
    "broke": 1,
    "unverifiable": 0
  },
  "actions": [
    {
      "action": "deploy",
      "graded": 1,
      "held": 0,
      "broke": 1,
      "unverifiable": 0
    }
  ],
  "malformed": 0
}
```

A grade can be corrected when a fuller picture replaces the first reading. Grading the same confession a second time, without naming the outcome the correction replaces, refuses. The error names the outcome a correction must supersede.

```sh
tetlock grade record.jsonl --confession claim-239fdfa797bd1d2f --grade held --happened "A fuller trace shows the deploy never stopped. The twelve minutes were the migration waiting on its own health check." --at 2026-06-07T11:00:00Z --asserter operator --evidence trace:run-33
```

```text
error, confession claim-239fdfa797bd1d2f is already graded; a correction must supersede outcome claim-4f8d9685876dede9
```

The same grade with --supersedes naming that outcome lands, and the command prints the id of the new outcome claim.

```sh
tetlock grade record.jsonl --confession claim-239fdfa797bd1d2f --grade held --happened "A fuller trace shows the deploy never stopped. The twelve minutes were the migration waiting on its own health check." --at 2026-06-07T11:00:00Z --asserter operator --evidence trace:run-33 --supersedes claim-4f8d9685876dede9
```

```text
claim-ca37878353a2cedd
```

The tally after the correction counts the deploy confession once, under its new grade, and the replaced outcome counts nowhere. The superseded count stands at zero here, because that count is for a confession superseded while ungraded, a state a later claim in the record brings about and no command in this tool writes.

```sh
tetlock tally --now 2026-06-08T00:00:00Z record.jsonl
```

```text
{
  "total": 2,
  "by_state": {
    "graded": 1,
    "awaiting": 0,
    "overdue": 1,
    "superseded": 0
  },
  "graded": 1,
  "by_grade": {
    "held": 1,
    "broke": 0,
    "unverifiable": 0
  },
  "actions": [
    {
      "action": "deploy",
      "graded": 1,
      "held": 1,
      "broke": 0,
      "unverifiable": 0
    }
  ],
  "malformed": 0
}
```

Each view also takes -o, or --output in full, and writes its document to the named file instead of printing it. The command prints nothing. The ledger written this way, after the correction above, opens with the deploy confession under its corrected grade.

```sh
tetlock ledger --now 2026-06-08T00:00:00Z -o ledger.json record.jsonl
```

```text
{
  "confessions": [
    {
      "id": "claim-239fdfa797bd1d2f",
      "action": "deploy",
      "sentence": "The staging deploy finishes without downtime.",
      "due": "2026-06-04",
      "grade": "held",
      "state": "graded"
    },
```

## Status

All five commands are built and run as a Rust binary, with the Python of the first two rounds standing as the behavior reference the port is pinned against. The record layer is consumed from the onrecord crate at a pinned revision, and the tape values the views read come from the flighttape crate at a pinned revision. The grade on an outcome is supplied by the grader. Classifying what kind of wrong a false confession was is not built, and nothing here guesses at it.

## License

MIT. See LICENSE.
