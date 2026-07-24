# prebuilt/

Drop the following file here **before pushing to GitHub**:

## `resetprop-rs`

- Download the arm64 (`aarch64`) binary from
  <https://github.com/nyabkun/resetprop-rs/releases>.
- Rename it to **exactly** `resetprop-rs` (no extension, no version suffix).
- Copy it here: `prebuilt/resetprop-rs`.

The GitHub Actions workflow will hard-fail with a clear error if this file is
missing.

During install, `customize.sh` copies this binary to
`/data/adb/dyn_env/bin/resetprop-rs` and every `common/*.sh` helper uses it in
preference to Magisk's built-in `resetprop`. If the file is absent, the module
silently falls back to `resetprop` from Magisk.

## `envctl`

Built automatically by the workflow from `jni/envctl.c` and copied here as
`prebuilt/envctl` inside the release zip. You don't need to drop this one
yourself.
