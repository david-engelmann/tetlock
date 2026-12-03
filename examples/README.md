# Examples

## deploy-week.sh

One week of confessions in a fresh record. The script writes two confessions, grades one of them, renders the wall and the tally, and shows two refusals along the way. The record lives in a temporary directory that the script removes on exit, so the checkout is left as it was.

```sh
cargo build
TETLOCK=target/debug/tetlock sh examples/deploy-week.sh
```

`TETLOCK` defaults to `tetlock` on `PATH`, so after `cargo install --path .` the script runs as `sh examples/deploy-week.sh`.

The full output of a real run is in [deploy-week.out](deploy-week.out). Claim ids are derived from each claim's content and its position in the record, so a second run prints the same ids and the same documents.

What the run shows, step by step.

1. A sentence holding two sentences is refused with `error, the sentence holds an internal sentence break` and exit 1, and nothing is written.
2. Two well-formed confessions each print the id of the claim they wrote.
3. The first confession is graded `broke`, and the command prints the outcome's id.
4. The wall for the week of 2026-03-03 lists the broken confession with what happened, and the other confession as ungraded and due that week.
5. The tally at 2026-03-07 counts one confession graded and one overdue, since its due date of 2026-03-06 has passed.
6. A view asked to write its document over the record itself refuses with `error, a view never overwrites the record`.

## correct-a-grade.sh

Correcting a grade by appending, never by editing. The script writes two confessions, grades the first `held`, then corrects that grade to `broke` and prints the ledger the next day. Like the first script, it works in a temporary directory that it removes on exit.

```sh
cargo build
TETLOCK=target/debug/tetlock sh examples/correct-a-grade.sh
```

The full output of a real run is in [correct-a-grade.out](correct-a-grade.out), and a second run prints the same bytes.

What the run shows, step by step.

1. Two confessions, one before a table migration and one before a cache flush, each print the id of the claim they wrote.
2. The migration is graded `held`, and the command prints the outcome's id.
3. A second grade for the same confession without `--supersedes` is refused with exit 1, and the error names the outcome the correction must supersede.
4. The same grade with `--supersedes` set to that outcome succeeds. The record now holds four lines, because the first grade stays in it.
5. The ledger at 2026-05-12T12:00:00Z shows the migration graded `broke`, the live grade, and the cache flush `overdue`, since it was never graded and its due date of 2026-05-11 has passed.
