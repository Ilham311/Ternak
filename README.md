# Dynamic Environment v5.3.1 — One-Click Ternak

Layout modular ala [`yubunus/DeviceSpoofLab-Magisk`](https://github.com/yubunus/DeviceSpoofLab-Magisk)
(`common/`, `config/`, `system/bin/`) tapi **sekali flash langsung apply semua**
dan **`dynenv fresh` = 1 command untuk cycle akun baru** (persona baru + SSAID
rotate sekaligus).

## Yang dilakukan otomatis pas install

Saat kamu flash zip-nya di Magisk / KernelSU / APatch:

1. `customize.sh` sumber semua `common/*.sh`.
2. `common/personas.sh` **pick random persona** dari `config/pool.json`.
3. `common/value_resolver.sh` expand persona itu jadi ~50 baris `key=value` di
   `config/device_identity.conf`.
4. `common/apply.sh` panggil `resetprop_batch` sekarang juga.
5. State disimpan ke `/data/adb/dyn_env/state.json`.
6. `service.sh` + `post-fs-data.sh` re-apply setiap boot.

User tinggal reboot → semuanya udah kepasang.

## Workflow ternak akun (yang bikin v5.3.1 beda dari v5.3)

Dulu di v5.3 kamu harus `dynenv regen && dynenv ssaid && reboot` — 3 command.
Sekarang cukup:

```sh
adb shell dynenv fresh
adb reboot
```

Itu **1 command** yang otomatis:
- Pick persona random baru dari `pool.json`
- Expand ke ~50 prop, apply via resetprop-rs
- Rotate SSAID semua target apps di `identifiers.conf`
- Save state dengan `source="fresh_cycle"`

Setelah reboot: buka target app sekali (biar SSAID entry fresh), `pm clear <pkg>`,
buka lagi, register akun. Done.

## CLI reference

### Command utama (dipakai sehari-hari)

| Command | Fungsi |
|---|---|
| `dynenv fresh` | ⭐ **One-click ternak** — persona baru + SSAID rotate + prompt reboot |
| `dynenv status` | Cek state saat ini + 12 live props |
| `dynenv log` | Tail 200 baris terakhir `install.log` |

### Advanced (jarang dipakai — `dynenv help all` untuk lihat)

| Command | Fungsi |
|---|---|
| `dynenv apply` | Re-apply identity aktif tanpa ganti persona (recovery kalau daemon crash) |
| `dynenv regen` | Pick persona baru **saja** (tanpa rotate SSAID) — device baru, akun sama |
| `dynenv ssaid` | Rotate SSAID semua target apps **saja** (tanpa ganti persona) — device sama, akun baru |
| `dynenv ssaid <pkg>` | Rotate SSAID satu app doang |
| `dynenv show` | Print `device_identity.conf` + `custom.conf` |
| `dynenv rollback` | Kosongkan conf → reboot dgn module OFF untuk balik ori |

> **Kapan pakai advanced?** Hampir gak pernah. Kalau ragu, pakai `fresh`.
> - `apply` — cuma untuk recovery daemon crash
> - `regen` — kalau kamu punya banyak akun aktif di 1 device signature dan mau ganti device tanpa rusak akun yang jalan
> - `ssaid` — kalau kamu mau ganti Android ID 1 app saja tanpa affect app lain

## Struktur

```
env-v5.3-src/
├── module.prop                # v5.3.1-oneclick, code 531
├── update.json
├── customize.sh              # install-time auto-apply
├── service.sh                # late-boot re-apply + SSAID rotate
├── post-fs-data.sh           # early-boot prop injection
├── uninstall.sh
├── common/
│   ├── utils.sh              # logging, resetprop wrapper, RNG
│   ├── state.sh              # state.json get/set
│   ├── prop_safety.sh        # blocklist prop bootloop
│   ├── personas.sh           # pick random dari pool.json
│   ├── value_resolver.sh     # persona JSON → device_identity.conf
│   ├── android_id.sh         # SSAID rotator
│   └── apply.sh              # MASTER + fresh_cycle()
├── config/
│   ├── pool.json             # daftar persona
│   ├── device_identity.conf  # auto-generated
│   ├── build_info.conf       # docs
│   ├── identifiers.conf      # daftar app untuk SSAID rotate
│   └── custom.conf           # override user
├── system/bin/
│   └── dynenv                # CLI (fresh + status primary)
├── jni/                      # Zygisk native (libcam2ext.so)
├── prebuilt/                 # ← drop resetprop-rs di sini
└── .github/workflows/build.yml
```

## Build

1. Extract zip ini, push isinya ke repo `Ilham311/emulate` branch `main`.
2. Download `resetprop-rs` arm64 dari
   <https://github.com/nyabkun/resetprop-rs/releases>, rename jadi persis
   `resetprop-rs`, push ke `prebuilt/`.
3. Push commit — GitHub Actions jalan otomatis.
4. Download `env-v5.3.1-oneclick.zip` dari Actions artifacts.

## Install stack wajib duluan

1. Magisk 27+ (Zygisk **ON**, Enforce DenyList **ON**)
2. [PlayIntegrityFix (chiteroman)](https://github.com/chiteroman/PlayIntegrityFix)
3. [TrickyStore](https://github.com/5ec1cff/TrickyStore) + `keybox.xml` valid
4. [Shamiko](https://github.com/LSPosed/LSPosed.github.io/releases)
5. Enroll target app (Shopee/Tokped/TikTok/DANA/OVO) di **DenyList Enforce**
6. Baru flash `env-v5.3.1-oneclick.zip` → reboot

## Verify setelah reboot

```sh
adb shell dynenv status
```

Harus print `applied_at`, `brand`, `model`, `fingerprint` sesuai persona yang
dipick. Plus live prop `ro.build.fingerprint` udah berubah,
`ro.boot.verifiedbootstate=green`, `ro.debuggable=0`, dst.

Cek Play Integrity di **Play Integrity API Checker** (chiteroman) — harus
**MEETS_DEVICE + BASIC + STRONG**.

## Perbandingan CLI: v5.3 vs v5.3.1

| Task | v5.3 (before) | **v5.3.1 (after)** |
|---|---|---|
| Bikin akun baru | `dynenv regen && dynenv ssaid && reboot` | `dynenv fresh && reboot` |
| Cek status | `dynenv status` | `dynenv status` |
| Tampil di `help` | 7 command sekaligus (bingung) | 3 utama (`fresh`, `status`, `log`) |
| Advanced command | Selalu tampil | Ke-hide, `dynenv help all` untuk lihat |

## License

MIT.
# Ternak
