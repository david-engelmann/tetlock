#!/bin/sh
# Correcting a grade without editing the record.
#
# Run from the repo root after `cargo build`:
#
#   TETLOCK=target/debug/tetlock sh examples/correct-a-grade.sh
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

# Two confessions before a migration and a cache flush.
step confess record.jsonl --action migrate-orders --sentence "The orders table keeps every row and gains one nullable column." \
  --due 2026-05-12 --at 2026-05-11T09:00:00Z --asserter agent --approval "change 41"
step confess record.jsonl --action flush-cache --sentence "Read latency returns to normal within ten minutes." \
  --due 2026-05-11 --at 2026-05-11T09:30:00Z --asserter agent --approval "change 42"

migrate="$(sed -n 's/^{"id":"\([^"]*\)".*/\1/p' record.jsonl | sed -n 1p)"

# The migration is first graded held.
step grade record.jsonl --confession "$migrate" --grade held \
  --happened "Row counts matched before and after." \
  --at 2026-05-11T12:00:00Z --asserter operator --evidence check:rowcount-1
held="$(sed -n 's/^{"id":"\([^"]*\)".*/\1/p' record.jsonl | sed -n 3p)"

# A second grade without --supersedes is refused, and the error names the
# outcome that a correction has to supersede.
step grade record.jsonl --confession "$migrate" --grade broke \
  --happened "A trigger dropped soft-deleted rows during the copy." \
  --at 2026-05-12T08:00:00Z --asserter operator

# The correction supersedes the live outcome. The first grade stays in the
# record, and the views read only the live one.
step grade record.jsonl --confession "$migrate" --grade broke \
  --happened "A trigger dropped soft-deleted rows during the copy." \
  --at 2026-05-12T08:00:00Z --asserter operator --evidence audit:orders-diff --supersedes "$held"

printf '\n$ wc -l < record.jsonl\n'
wc -l < record.jsonl | tr -d ' '

# The ledger the next day. The cache flush was never graded and its due
# date has passed, so it is overdue.
step ledger --now 2026-05-12T12:00:00Z record.jsonl
