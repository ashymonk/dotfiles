#!/bin/sh
# Run with: sh i3/PKG/tests/i3exit.sh [path-to-shell]
set -eu

shell=${1:-/bin/sh}
i3exit=$(dirname "$0")/../../bin/i3exit
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Only these commands are visible to i3exit. Never touch a display or power state.
cat > "$tmp/stub" <<'EOF'
#!/bin/sh
case "${0##*/}" in
    dm-tool)   echo "dm-tool $*" >> "$LOG"; exit "$LOCK_RC" ;;
    i3lock)    echo i3lock >> "$LOG"; exit "$LOCK_RC" ;;
    rm)        echo cleanup >> "$LOG"; exit "$CLEANUP_RC" ;;
    systemctl) echo "systemctl $*" >> "$LOG"; exit "$POWER_RC" ;;
    import|convert) exit 0 ;;
    *) exit 127 ;;
esac
EOF
chmod +x "$tmp/stub"
for command in i3lock import convert rm systemctl; do
    ln -s stub "$tmp/$command"
done

failures=0
checks=0
check() {
    action=$1 lock_rc=$2 cleanup_rc=$3 power_rc=$4 expected_rc=$5
    expected_calls=$6
    : > "$tmp/log"
    rc=0
    env -i PATH="$tmp" LOG="$tmp/log" LOCK_RC="$lock_rc" CLEANUP_RC="$cleanup_rc" POWER_RC="$power_rc" \
        "$shell" "$i3exit" "$action" || rc=$?
    calls=$(cat "$tmp/log")
    checks=$((checks + 1))
    if [ "$rc" -ne "$expected_rc" ] || [ "$calls" != "$expected_calls" ]; then
        printf 'FAIL %s (lock=%s cleanup=%s power=%s)\n' "$action" "$lock_rc" "$cleanup_rc" "$power_rc" >&2
        printf 'expected %s [%s]\n     got %s [%s]\n' "$expected_rc" "$expected_calls" "$rc" "$calls" >&2
        failures=$((failures + 1))
    fi
}

# A cleanup failure must neither hide a lock failure nor veto a successful lock.
for locker in i3lock dm-tool; do
    if [ "$locker" = i3lock ]; then
        lock_calls='i3lock
cleanup'
    else
        ln -s stub "$tmp/dm-tool"
        lock_calls='dm-tool lock'
    fi
    for action in lock suspend hibernate; do
        check "$action" 42 0 0 42 "$lock_calls"
        success_calls=$lock_calls
        if [ "$action" != lock ]; then
            success_calls="$lock_calls
systemctl $action"
            check "$action" 0 0 7 7 "$success_calls"
        fi
        check "$action" 0 0 0 0 "$success_calls"
        if [ "$locker" = i3lock ]; then
            check "$action" 42 9 0 42 "$lock_calls"
            check "$action" 0 9 0 0 "$success_calls"
        fi
    done
done

printf '%s checks, %s failures\n' "$checks" "$failures"
[ "$failures" -eq 0 ]
