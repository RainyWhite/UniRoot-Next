# DEFEX direct-exec test (evidence for the PR #12 review)

The review on PR #12 noted that the `mkdir` gate does not serialise the shared
`/system/bin/atrace` mount, and suggested executing ksud directly instead of binding
it over `/system/bin/atrace`.

`ksud-once-next.instrumented.sh` is the launcher used for the test. After the gate it
detaches `/system/bin/atrace` and execs the real ksud straight from `/data`, logs the
result, and falls back to the atrace bind if the direct exec fails, so root succeeds
either way.

`s25-run.log` is the on-device result. Galaxy S25 Edge (SM-S937B, KMI android15-6.6,
KernelSU-Next 3.5.0), clean reboot with DEFEX in its stock state. The direct exec
returned 0 and root came up with no atrace bind, so DEFEX did not block the `/data`
exec on this target.
