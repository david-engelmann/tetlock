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
