#!/system/bin/sh
# INSTRUMENTED (DEFEX test build): try executing the real ksud directly from /data first, log whether
# Samsung DEFEX permits it, and fall back to the proven /system/bin/atrace bind so root still succeeds.
# Revert to the normal ksud-once-next.sh after the test.
ONCE=/dev/dfll
REAL=/data/data/com.example.universalsystemporter/ksud-next-real
LOG=/data/local/tmp/defex-test.log

if [ -d "$ONCE" ]; then
    /system/bin/umount -l /system/bin/atrace
    exit 0
fi
[ -f "$REAL" ] || exit 1
if ! /system/bin/mkdir "$ONCE" 2>/dev/null; then
    /system/bin/umount -l /system/bin/atrace
    exit 0
fi

# Detach the launcher's atrace bind (we run via it), then attempt a DIRECT exec of $REAL from /data.
/system/bin/umount -l /system/bin/atrace
echo "=== defex-test run ===" >> "$LOG"
echo "id=$(id) ctx=$(cat /proc/self/attr/current 2>/dev/null) real=$REAL" >> "$LOG"
"$REAL" "$@" >> "$LOG" 2>&1
drc=$?
echo "DIRECT_EXEC rc=$drc" >> "$LOG"
if [ "$drc" -eq 0 ]; then
    echo "RESULT: DIRECT_EXEC_OK (DEFEX did NOT block /data exec)" >> "$LOG"
    exit 0
fi

# Fall back to the proven atrace-bind method so root succeeds regardless.
echo "RESULT: DIRECT_EXEC_FAILED rc=$drc -> fallback atrace bind" >> "$LOG"
if ! /system/bin/mount -o bind "$REAL" /system/bin/atrace; then
    /system/bin/rmdir "$ONCE" 2>/dev/null
    exit 1
fi
/system/bin/atrace "$@"
rc=$?
echo "FALLBACK atrace rc=$rc" >> "$LOG"
if [ "$rc" -ne 0 ]; then
    /system/bin/umount -l /system/bin/atrace
    /system/bin/rmdir "$ONCE" 2>/dev/null
fi
exit "$rc"
