# jni/

Native Zygisk source. Built by `.github/workflows/build.yml` into
`libcam2ext.so` (arm64-v8a) + `envctl` (PIE binary).

## Files

| File | Purpose |
|---|---|
| `main.cpp` | Zygisk module entry (`REGISTER_ZYGISK_MODULE(EnvModule)`). Hooks `Build.*` static fields + `Build.getSerial()` + `Build.SUPPORTED_ABIS/64/32` in every targeted app process. |
| `companion.cpp` | Root companion (`REGISTER_ZYGISK_COMPANION(cam2ext_worker)`). Runs in root context, serves identity data via UDS, applies 45+ native props. |
| `envctl.c` | Tiny standalone CLI that talks to `companion.cpp` via abstract UDS `@env.ctrl`. |
| `CMakeLists.txt` | Build recipe. |
| `zygisk.hpp` | **External dependency** — Zygisk API v4 header from [topjohnwu/zygisk-module-sample](https://github.com/topjohnwu/zygisk-module-sample). Committed here as a fallback; CI curl-refreshes from upstream before every build. |

## Updating `zygisk.hpp` manually

If you build locally (not through GH Actions) and want the latest upstream:

```sh
curl -fSL https://raw.githubusercontent.com/topjohnwu/zygisk-module-sample/master/module/jni/zygisk.hpp \
     -o jni/zygisk.hpp
```

The CI workflow does this automatically — look for the step `Refresh zygisk.hpp from upstream` in `build.yml`.

## Do I need LSPlt?

No. `main.cpp` uses JNI reflection (`SetStaticObjectField`, `RegisterNatives`) via the standard `JNIEnv*` — no PLT hooking, no external hook lib. The only external dep is `zygisk.hpp`.
