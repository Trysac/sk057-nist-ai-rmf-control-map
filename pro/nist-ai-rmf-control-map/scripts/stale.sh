#!/bin/sh
# stale.sh - SK057-R07: is the framework data (verified 2026-12-03) older than 180 days at a date?
# Usage: stale.sh YYYY-MM-DD    Exit: 0 fresh, 1 stale, 2 usage error. Not legal advice.
if [ "$#" -ne 1 ]; then
  echo "usage: stale.sh YYYY-MM-DD" >&2
  exit 2
fi
case $1 in
  [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
  *)
    echo "error: date must be YYYY-MM-DD" >&2
    exit 2
    ;;
esac
awk -v asof="$1" '
function days(text,   p, y, m, d) {
  split(text, p, "-")
  y = p[1] + 0
  m = p[2] + 0
  d = p[3] + 0
  if (m < 3) {
    y = y - 1
    m = m + 12
  }
  return int(365.25 * y) + int(30.6001 * (m + 1)) + d
}
BEGIN {
  age = days(asof) - days("2026-12-03")
  if (age > 180) {
    printf "ai-project.yaml:1: SK057-R07 framework data verified 2026-12-03 is %d days old\n", age
    exit 1
  }
  exit 0
}
'
