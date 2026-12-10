#!/usr/bin/env bash
# QML checks, using the Qt tools of the container (Debian 13 ships Qt 6.8).
# Blocking: every .qml file must parse (qmlformat) and the qmllint error count must not grow.
# qmllint cannot resolve the Quickshell/Hyprland imports, so warnings are not gated. The two
# current errors are duplicate ids in separate inline components (false positives).
set -u
cd "$(dirname "$0")/../.." || exit 1
# shellcheck source=lib.sh
. .github/ci/lib.sh

QB=/usr/lib/qt6/bin
LINT_MAX=2
export LC_ALL=C.UTF-8  # qmlformat warns on a non-UTF-8 locale, which hides the real parse error
LIST=$(files '*.qml')
COUNT=$(printf '%s\n' "$LIST" | grep -c .)

bad=0
while IFS= read -r f; do
    [ -n "$f" ] || continue
    if ! err=$("$QB/qmlformat" "$f" 2>&1 >/dev/null); then echo "parse error in $f: $(printf '%s' "$err" | head -1)"; bad=$((bad + 1)); fi
done <<< "$LIST"
gate "qmlformat parses $COUNT QML files" "$bad"

lint=$(printf '%s\n' "$LIST" | xargs "$QB/qmllint" 2>&1 | grep -c '^Error:')
if [ "$lint" -le "$LINT_MAX" ]; then
    gate "qmllint errors within the ceiling of $LINT_MAX ($lint)" 0
else
    gate "qmllint errors within the ceiling of $LINT_MAX ($lint)" 1
fi
if [ "$lint" -lt "$LINT_MAX" ]; then
    echo "NOTE  qmllint improved to $lint: lower LINT_MAX in .github/ci/check-qml.sh"
fi
summary "- qmllint errors (ceiling **$LINT_MAX**): **$lint**"

finish
