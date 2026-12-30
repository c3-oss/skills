#!/usr/bin/env bash
# Runs the project-board scripts against a stub of gh that records every write.
set -euo pipefail
skill=$(cd "$(dirname "$0")/../skills/project-board" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/repo"
export WRITES=$tmp/writes FIELDS=$tmp/fields.json

cat > "$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
case "$*" in
  *mutation* | *"-X PATCH"* | *"-X POST"* | *"-X DELETE"*)
    echo "$*" >> "$WRITES"
    case "$*" in
      *addProjectV2ItemById*) echo 77 ;;
      *"--input -"*) cat >> "$WRITES" ;;
    esac ;;
  *"repos/{owner}/{repo}"*) echo "${REPO:-acme/app} ${PRIVATE:-false}" ;;
  *user/memberships/*) [ "${ROLE:-admin}" != none ] || exit 1; echo "${ROLE:-admin}" ;;
  *"/fields?"*) cat "$FIELDS" ;;
  *"/items"*) printf '1\tA\t12\tfinished\n2\tB\t13\tarchived\n' ;;
  *orgs/acme/projectsV2/3*) [ "${SCOPE:-yes}" = yes ] || exit 1; echo "${PUBLIC:-true} BOARD" ;;
  *repos/acme/app/issues/12*) echo "NODE P1" ;;
  *) echo "unexpected: gh $*" >&2; exit 9 ;;
esac
STUB
chmod +x "$tmp/bin/gh"
PATH=$tmp/bin:$PATH
cat > "$FIELDS" <<'JSON'
[{"id":1,"name":"Status","options":[{"id":"s1","name":{"raw":"Ready"}},{"id":"s2","name":{"raw":"Done"}}]},
 {"id":2,"name":"Priority","options":[{"id":"p1","name":{"raw":"P1"}}]},
 {"id":3,"name":"Agent"}]
JSON

cd "$tmp/repo"
git init -q
failed=0

# check <name> <exit code> <text in the output> <text in the writes, or "none"> <command...>
check() {
  local name=$1 code=$2 text=$3 write=$4 out got=0
  shift 4
  : > "$WRITES"
  out=$("$@" 2>&1) || got=$?
  if [ "$got" = "$code" ] && [[ $out == *"$text"* ]] &&
    if [ "$write" = none ]; then [ ! -s "$WRITES" ]; else grep -qF -- "$write" "$WRITES"; fi; then
    echo "ok   $name"
  else
    echo "FAIL $name: exit $got, output: $out, writes: $(cat "$WRITES")"
    failed=1
  fi
}
board=$skill/scripts/board.sh

check "no board file" 0 "skipped" none "$board" move 12 Ready
"$skill/scripts/setup.sh" https://github.com/orgs/acme/projects/3 "make a && b/c" > /dev/null
check "member" 0 "skipped, not an admin" none env ROLE=member "$board" move 12 Ready
check "outsider" 0 "skipped, not an admin" none env ROLE=none "$board" sync
check "fork" 0 "skipped, someone/app is outside acme" none env REPO=someone/app "$board" move 12 Ready
check "token without the scope" 0 "skipped, the token" none env SCOPE=no "$board" move 12 Ready
check "private repository, public board" 0 "is private" none env PRIVATE=true "$board" move 12 Ready
check "private repository, private board" 0 "12 is in Ready" '"value":"s1"' env PRIVATE=true PUBLIC=false "$board" move 12 Ready
check "admin" 0 "you may write" none "$board" can
check "move sets the column" 0 "12 is in Ready" '{"id":1,"value":"s1"}' "$board" move 12 Ready me
check "move sets the priority of the label" 0 "" '{"id":2,"value":"p1"}' "$board" move 12 Ready me
check "move sets the agent" 0 "" '{"id":3,"value":"me"}' "$board" move https://github.com/acme/app/pull/12 Ready me
check "unknown column writes nothing" 5 "no column named Nope" none "$board" move 12 Nope
check "issue of another repository" 2 "not an issue" none "$board" move https://github.com/acme/other/issues/12 Ready
check "sync finishes completed work" 0 "12 finished" '"value":"s2"' "$board" sync
check "sync archives dropped work" 0 "13 archived" "archiveProjectV2Item" "$board" sync

check "setup writes the project of the forms" 0 'projects: ["acme/3"]' none cat .github/ISSUE_TEMPLATE/bug.yml
check "setup writes the check" 0 "make a && b/c\`" none cat .github/pull_request_template.md
echo "- name: own" > .github/labels.yml
"$skill/scripts/setup.sh" https://github.com/orgs/acme/projects/3 "make check" > /dev/null
check "setup keeps the labels" 0 "- name: own" none cat .github/labels.yml
check "setup refuses another address" 2 "setup: the board is" none "$skill/scripts/setup.sh" https://example.com "make check"

headings() { printf '### %s\n\nText.\n\n' "$@"; }
{ printf '> **One sentence.**\n\n'; headings Evidence Why "What changed" Checked "Review notes"; } > "$tmp/good.md"
{ printf '> **One sentence.**\n\n'; headings Why Evidence "What changed" Checked "Review notes"; } > "$tmp/order.md"
headings Evidence Why "What changed" Checked "Review notes" > "$tmp/plain.md"
{ printf '> **One sentence.**\n\n'; headings Impact "Steps to reproduce" "Expected and actual" "Done when" Evidence; } > "$tmp/bug.md"
body=$skill/scripts/check-body.sh
check "good pull request" 0 "check-body: ok" none "$body" pr "$tmp/good.md"
check "good bug" 0 "check-body: ok" none "$body" bug "$tmp/bug.md"
check "headings in another order" 1 "headings differ" none "$body" pr "$tmp/order.md"
check "no opening sentence" 1 "open with" none "$body" pr "$tmp/plain.md"
check "untouched template" 1 "still there" none "$body" pr .github/pull_request_template.md

exit "$failed"
