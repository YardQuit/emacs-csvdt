#!/usr/bin/env bash
# Runs the differential checks of the front end against a real csvdt.
#
# These are not the test suite. test/run-tests.sh pins behaviour that is
# decided; these ask whether a run from Emacs gives what the binary gives,
# over generated input, and are meant to be run before a release rather than
# on every commit.
#
#   checks/run-checks.sh                     # every check, against the csvdt on the PATH
#   checks/run-checks.sh emacs_selection     # one check, by name
#   CSVDT=/path/to/csvdt checks/run-checks.sh
#
# Exits non-zero if any check finds something.
set -uo pipefail

cd "$(dirname "$0")"
root=$(cd .. && pwd)
emacs=${EMACS:-emacs}

CSVDT=${CSVDT:-$(command -v csvdt || true)}
[ -n "$CSVDT" ] && [ -x "$CSVDT" ] || { echo "No csvdt found. Put one on the PATH, or set CSVDT." >&2; exit 2; }
command -v "$emacs" >/dev/null || { echo "No Emacs found. Set EMACS to its path." >&2; exit 2; }

# A binary that cannot say what it is, or gets one known conversion wrong, is
# not worth running the checks against: refuse it here, where the message can
# name the cause.
version=$("$CSVDT" --version 2>&1 | head -1)
case $version in
    csvdt\ *) ;;
    *) echo "$CSVDT does not answer --version like csvdt: '$version'" >&2
       exit 2 ;;
esac
known=$(printf 'a\n1700000000\n' | "$CSVDT" -H -p -r0 2>&1 | tail -n1)
if [ "$known" != "1700000000,2023-11-14T22:13:20+00:00" ]; then
    echo "$CSVDT converted 1700000000 to '$known', not 2023-11-14T22:13:20+00:00." >&2
    exit 2
fi

echo "== $version"
echo "== $("$emacs" --version | head -1)"

wanted=${1:-}
failed=0
ran=0

run_check() {
    local name=$1
    if [ -n "$wanted" ] && [ "$wanted" != "$name" ]; then return 0; fi
    ran=$((ran + 1))
    local output status messages
    # The check writes its own lines to stdout with princ, and the front
    # end's messages (csvdt's summaries and refusals, some of them several
    # lines long) reach stderr under --batch. Kept apart, so a passing check
    # shows only its own lines and a failing one shows both.
    messages=$(mktemp)
    output=$(CSVDT_ROOT="$root" "$emacs" -Q --batch \
        --eval "(progn (add-to-list 'load-path \"$root\")
                       (setq csvdt-executable \"$CSVDT\"))" \
        -l "$name.el" 2>"$messages")
    status=$?
    if [ $status -eq 0 ]; then
        # A check's summary lines start at the margin; anything it indented is
        # detail about a divergence, and there is none to show.
        printf '%s\n' "$output" | grep -v '^ ' | sed 's/^/   ok  /'
    else
        failed=$((failed + 1))
        printf '  FAIL %s\n' "$name"
        printf '%s\n' "$output" | sed 's/^/       /'
        sed 's/^/       /' "$messages"
    fi
    rm -f "$messages"
    return 0
}

run_check emacs_whole_buffer
run_check emacs_selection
run_check emacs_compat

echo
if [ "$ran" -eq 0 ]; then
    echo "No check named '$wanted'."
    exit 2
fi
if [ "$failed" -eq 0 ]; then
    echo "ALL CLEAR ($ran checks)"
else
    echo "$failed of $ran checks found something"
fi
exit $((failed > 0))
