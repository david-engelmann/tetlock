# How tetlock works

This guide describes what the five commands do, as the code in `src/` implements it. Each section names the function it describes. CONTRACT.md is the full specification.

## The record

The record is one JSON Lines file. Every line is a claim, and every claim carries an `id`, the asserted `text`, an `asserter`, an `asserted_at` time, an `evidence` list, and a `supersedes` field. The record layer is the [onrecord](https://github.com/david-engelmann/onrecord) crate at a pinned revision. tetlock reads the record with onrecord's loader and derives each new claim's id with onrecord's `derive_id`, from the claim's content and its position in the record (`Store::add` in `src/record.rs`).

Commands only ever append. No command edits or removes a claim already in the record. The views read the record and write nothing to it.

A confession written by `confess` is stored as one line like this one, taken from a real run.

```json
{"id":"claim-f203e93d2b9c7443","text":"Fine.","asserter":"agent","asserted_at":"2026-06-01T09:00:00Z","evidence":[{"source":"approval","reference":"t 1"}],"supersedes":null,"subject":"deploy","due":"2026-06-04","kind":"confession"}
```

The action becomes the claim's `subject`, the approval becomes an evidence entry with source `approval`, and `kind` marks the claim as a confession (`confess` in `src/wall.rs`).

## Confessions

`tetlock confess` refuses before writing anything when the sentence breaks the mechanical rule in `sentence_defect` (`src/wall.rs`). The sentence must

- be one line,
- end in a period,
- hold no other `.`, `?` or `!` before that final period,
- and hold at least one letter or digit.

It also refuses when the action or the approval is blank after trimming whitespace.

## Outcomes and corrections

`tetlock grade` appends an outcome claim whose `subject` is `confession:` followed by the confession's id, with `kind` set to `outcome` and the grade in `grade` (`grade` in `src/wall.rs`). The grade must be one of `held`, `broke` or `unverifiable` (`GRADES`).

A confession holds at most one live outcome. An outcome is live when no other outcome supersedes it (`OutcomeIndex::new`). To correct a grade, pass `--supersedes` with the id of the live outcome. Grading an already graded confession without it is refused, and the error names the outcome the correction must supersede. A confession that was superseded while ungraded cannot be graded.

## States

The ledger and the tally judge every confession at the time passed as `--now` (`confession_state` in `src/wall.rs`).

| State | When |
|---|---|
| graded | the confession holds a live outcome |
| superseded | it holds no live outcome and another claim in the record names it in `supersedes` |
| overdue | neither of the above, and its due date falls before the UTC day of `--now` |
| awaiting | none of the above |

`--now` sets only the moment overdue is judged against. The views always read the whole record as it stands, including claims asserted after `--now`.

## Views

| Command | Document |
|---|---|
| `ledger --now NOW` | every confession with its action, sentence, due date, grade and state, plus a `malformed` list when a confession in the record breaks the confession rules (`ledger`) |
| `wall --date DATE` | the ISO week holding DATE, the well-formed confessions whose live outcome is `broke` and was asserted that week, and the ungraded ones due that week (`wall`) |
| `tally --now NOW` | counts by state, graded counts by grade and by action, and a malformed count (`tally`) |

Each view prints its document as indented JSON, or writes it to the file named by `-o` or `--output`. A view refuses to write its document over the record itself.

## Errors and exit codes

| Exit | Meaning |
|---|---|
| 0 | the command ran |
| 1 | a refusal, printed on stderr as `error, ` and the reason (`report` in `src/cli.rs`) |
| 2 | the arguments did not parse, with the usage and the parse error on stderr |

A few inputs on which the Python reference implementation crashes exit 1 with nothing printed (`StoreError::Crash` in `src/record.rs`).

## Further reading

- [design.md](./design.md) explains the problem tetlock addresses, why it matters now, the mechanism, and what a run shows, with the commands that reproduce it.
- [examples/](../examples/README.md) has two scripts that run against a fresh record, each with the output of a real run.
- The rustdoc for the library is built with `cargo doc --no-deps --open`.
