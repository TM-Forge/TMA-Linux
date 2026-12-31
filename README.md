# TMA-Linux — Time Mini App สำหรับ Linux

เชลล์หน้าต่างแอปสำหรับ Linux ที่ใช้ Chromium Views และ Wayland เท่านั้น

## ภาพรวม

TMA-Linux เป็น binary กลางตัวเดียวที่ TMG-Linux, TML-Linux และ TMS-Linux ใช้เปิดหน้าต่างแอป ทำงานบน Linux แบบ Wayland-only โปรเจกต์นี้ build และ release จากเครื่องจริง (Fedora) แล้วให้แอปอื่นดึงผ่าน GitHub release

## ฟีเจอร์

- ใช้ Chromium `content_shell` + Views และบังคับ Wayland (`is_linux`, `ozone_platform_wayland`)
- ต้องส่ง argument ด้วย `--` เท่านั้น: `--app-id ID`, `--size WxH`, `--open-url URL`
- `--app-id ID` กำหนด Wayland `app_id`, instance lock และ activation socket
- `--size WxH` กำหนดขนาดหน้าต่าง (ต้องระบุ)
- `--open-url URL` กำหนด URL ที่จะเปิด (ต้องระบุ)
- ปลุกหน้าต่างเดิมด้วย `--activate`
- มี network allowlist และ TMS KMS preview/overlay bridge
- ตรึงเวอร์ชัน Chromium ไว้ใน `CHROMIUM_VERSION`

## ความต้องการ

- Linux x86_64 (Fedora) สำหรับ build และ Wayland session สำหรับรัน
- Node.js 18+ สำหรับสคริปต์แพ็กเกจ
- dependency ของ Chromium ติดตั้งอัตโนมัติโดย `local-build-release.sh`

## วิธีรัน

```bash
./tma --version
./tma --app-id tma --size 1280x720 --open-url https://example.com
./tma --app-id TMG --size 1280x720 --open-url http://127.0.0.1:8652/
```

ไม่มี `install.sh` แล้ว — แตกไฟล์ release แล้วรัน `./tma` จากโฟลเดอร์นั้นได้เลย ส่วนแอปที่ใช้ TMA (TMG/TML/TMS) จะมี `tma` ของตัวเองอยู่ใน bundle ของแต่ละแอป ไม่ต้องติดตั้งแยก

## asset ของ release

`tma-linux-<version>.tar.gz` มีโฟลเดอร์ `tma-linux-<version>/` อยู่ด้านบน ภายในประกอบด้วย:

- `tma`, `content_shell.pak`, `icudtl.dat`
- `snapshot_blob.bin`, `v8_context_snapshot.bin`
- `libvulkan.so.1`

## การตั้งค่า

ไม่มีการใช้ `tma.conf` แล้ว — เวอร์ชันของ shell อ่านจาก `APP_VERSION` และชื่อ binary ถูกล็อกเป็น `tma` ส่วน `--app-id`, `--size` และ `--open-url` ต้องส่งตอนรันด้วย `--` ครบทั้งสามค่า ถ้าไม่ส่งจะไม่เปิดหน้าต่างและจบด้วย error

| ตัวแปร | ค่าเริ่มต้น | คำอธิบาย |
|---|---|---|
| `TMA_OUT` | `$CHROMIUM_SRC/out/Default` | โฟลเดอร์ output ของ GN |
| `CHROMIUM_SRC` | `$HOME/chromium/src` | ตำแหน่ง checkout ของ Chromium |
| `TMFORGE_APP_WORK_ROOT` | `.tmforge-local/work/apps` | ตำแหน่ง stage ของ `TMA/stage` ระหว่าง build ในเครื่อง |

## build และ release ในเครื่อง (Fedora)

repo นี้ไม่ใช้ GitHub Actions build แล้ว — build และปล่อย release จากเครื่องจริง (Fedora) โดยตรง

หลัง clone repo นี้มา สามารถรัน:

```bash
./local-build-release.sh
```

สคริปต์จะติดตั้ง dependency ที่ต้องใช้ผ่าน `dnf` (Fedora เท่านั้น) แล้ว build/package แอป จากนั้นจะถาม GitHub token แบบ hidden input (`read -s`) เพื่อสร้าง/อัปเดต release และอัปโหลด asset ขึ้น `TM-Forge/TMA-Linux` ให้อัตโนมัติ (token ไม่ถูกเก็บใน repo)

- asset ที่ได้: `tma-linux-<version>.tar.gz` พร้อม `.sha256`

## repo ที่เกี่ยวข้อง

- [TMA-Windows](https://github.com/TM-Forge/TMA-Windows)
- [TMB-Linux](https://github.com/TM-Forge/TMB-Linux)
- [TMG-Linux](https://github.com/TM-Forge/TMG-Linux)
- [TML-Linux](https://github.com/TM-Forge/TML-Linux)
- [TMS-Linux](https://github.com/TM-Forge/TMS-Linux)
- [TMSystem](https://github.com/TM-Forge/TMSystem)

## สัญญาอนุญาต

GPL-3.0-or-later ดูรายละเอียดได้ที่ [LICENSE](LICENSE)
