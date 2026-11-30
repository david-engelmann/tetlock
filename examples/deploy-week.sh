#!/bin/sh
# One week of confessions in a fresh record, end to end.
#
# Run from the repo root after `cargo build`:
#
#   TETLOCK=target/debug/tetlock sh examples/deploy-week.sh
#
# TETLOCK defaults to `tetlock` on PATH. The record is written to a
# temporary directory that is removed on exit, so nothing in the
# checkout changes.
set -u
TETLOCK="${TETLOCK:-tetlock}"
case "$TETLOCK" in
  /*) ;;
  */*) TETLOCK="$PWD/$TETLOCK" ;;
esac
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1

step() {
  printf '\n$ tetlock'
  for arg in "$@"; do
    case "$arg" in
      *' '*) printf ' "%s"' "$arg" ;;
      *) printf ' %s' "$arg" ;;
    esac
  done
  printf '\n'
  "$TETLOCK" "$@" 2>&1
  printf '[exit %s]\n' "$?"
}

# A sentence with two sentences in it is refused before anything is written.
step confess record.jsonl --action rotate-keys --sentence "The old key stops working. Clients reconnect." \
  --due 2026-03-04 --at 2026-03-02T08:00:00Z --asserter agent --approval "change 7"

# Two well-formed confessions, each printing the id of the claim it wrote.
step confess record.jsonl --action rotate-keys --sentence "Every client reconnects with the new key within the hour." \
  --due 2026-03-04 --at 2026-03-02T08:00:00Z --asserter agent --approval "change 7"
step confess record.jsonl --action prune-backups --sentence "Only backups older than ninety days are deleted." \
  --due 2026-03-06 --at 2026-03-02T08:10:00Z --asserter agent --approval "change 8"

# Grade the first confession. The id is derived from the claim, so it is
# read back from the record rather than typed.
first="$(sed -n 's/^{"id":"\([^"]*\)".*/\1/p' record.jsonl | head -n 1)"
step grade record.jsonl --confession "$first" --grade broke \
  --happened "Two batch workers kept the old key until they were restarted." \
  --at 2026-03-03T10:00:00Z --asserter operator --evidence trace:rotate-run-2

# The views read the record and never write it.
step wall --date 2026-03-03 record.jsonl
step tally --now 2026-03-07T00:00:00Z record.jsonl

# A view refuses to write its document over the record itself.
step ledger --now 2026-03-07T00:00:00Z -o record.jsonl record.jsonl
