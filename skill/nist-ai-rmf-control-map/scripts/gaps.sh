#!/bin/sh
# gaps.sh - list SK057 gaps (R01-R06) in an ai-project.yaml. Not legal advice.
# Usage: gaps.sh ai-project.yaml
# Output: file:line: RULE message. Exit: 0 no gaps, 1 gaps, 2 usage error.
if [ "$#" -ne 1 ]; then
  echo "usage: gaps.sh ai-project.yaml" >&2
  exit 2
fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then
  echo "error: cannot read input file" >&2
  exit 2
fi
# awk -v expands backslash escapes, so double each backslash first to keep Windows paths intact.
shown=$(printf '%s' "$file" | sed 's/\\/\\\\/g')
awk -v file="$shown" '
function value(line,   v) {
  v = line
  sub(/^[ ]*[A-Za-z_]+:[ ]*/, "", v)
  sub(/(^|[ ])#.*$/, "", v)
  sub(/[ ]+$/, "", v)
  if (v ~ /^""$/) v = ""
  return v
}
function report(rule, key, text,   line) {
  line = (key in hline) ? hline[key] : 1
  printf "%s:%d: %s %s\n", file, line, rule, text
  count++
}
/^[[:space:]]*(#|$)/ { next }
/^[A-Za-z_]+:/ {
  top = $0
  sub(/:.*$/, "", top)
  sec = ""
  hline[top] = NR
  if (value($0) != "") has[top] = 1
  next
}
/^[ ]+-[ ]+[^ ]/ {
  key = (sec == "") ? top : (top "." sec)
  has[key] = 1
  has[top] = 1
  next
}
/^[ ]+[A-Za-z_]+:/ {
  sec = $0
  sub(/^[ ]+/, "", sec)
  sub(/:.*$/, "", sec)
  if (value($0) != "") {
    has[top "." sec] = 1
    has[top] = 1
  }
  next
}
END {
  if (!(("governance.owner") in has)) report("SK057-R01", "governance", "no governance owner declared")
  if (!(("context.intended_use") in has)) report("SK057-R02", "context", "context and intended uses are not documented")
  if (!(("risks") in has)) report("SK057-R03", "risks", "no risks identified")
  if (!(("metrics") in has)) report("SK057-R04", "metrics", "no evaluation metrics defined")
  if (!(("incident_response") in has)) report("SK057-R05", "incident_response", "no incident response plan")
  if (!(("monitoring") in has)) report("SK057-R06", "monitoring", "no post-deployment monitoring")
  exit (count > 0 ? 1 : 0)
}
' "$file"
