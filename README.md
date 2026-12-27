# chuwi-hi10-max-camera

Working front and rear cameras for the **CHUWI Hi10 Max** (Intel N100/N150,
IPU6) on Linux. Both cameras show up as normal video sources in PipeWire, so
GNOME Snapshot, Cheese, Firefox, OBS and other PipeWire/libcamera apps can use
them.

| Camera | Sensor | ACPI | I²C | Lanes |
|---|---|---|---|---|
| Front | GalaxyCore GC5035 (module `CJAK519`) | `GCTI5035` / `\_SB.PC00.LNK1` | i2c-4, `0x3f` | 2 |
| Rear  | GalaxyCore GC8034 | `GCTI8034` / `\_SB.PC00.LNK0` | i2c-1, `0x37` | 4 |

## What this package contains

- **`gc5035`, `gc8034`**: sensor drivers, built with DKMS.
- **`gcti_bridge`**: a small IPU6 bridge module. It builds the sensor fwnode
  graph from the ACPI `SSDB` data, because the in-tree `ipu-bridge` in kernels
  before 7.4 doesn't know the `GCTI` sensors. It only loads on the Hi10 Max
  (DMI check).
- **libcamera tuning** (`/usr/share/libcamera/ipa/simple/gc5035.yaml`,
  `gc8034.yaml`): correct black level, auto white balance and a mild
  colour-saturation matrix for the software ISP.
- **WirePlumber rule**: hides the 32 raw IPU6 `/dev/video*` nodes, so only the
  two real cameras can be selected. USB webcams are not affected.
- **modprobe softdeps**: make sure `gcti_bridge` loads before `intel_ipu6`.

## Install

Arch Linux (package built from the PKGBUILD in `aur/`):

```sh
git clone https://github.com/bonbon08/chuwi-hi10-max-camera
cd chuwi-hi10-max-camera/aur
makepkg -si
sudo reboot
```

An AUR package `chuwi-hi10-max-camera-dkms` is planned.

Manual:

```sh
sudo cp -r . /usr/src/chuwi-hi10-max-camera-1.0.0
sudo sed -i 's/@PKGVER@/1.0.0/' /usr/src/chuwi-hi10-max-camera-1.0.0/dkms.conf
sudo dkms install chuwi-hi10-max-camera/1.0.0
sudo install -Dm644 modprobe.d/*.conf -t /etc/modprobe.d
sudo install -Dm644 libcamera/simple/*.yaml -t /usr/share/libcamera/ipa/simple
sudo install -Dm644 wireplumber/*.conf -t /etc/wireplumber/wireplumber.conf.d
sudo reboot
```

You also need `libcamera`, `libcamera-ipa` and `pipewire-libcamera`.

## Check

```sh
journalctl -k -b | grep -E 'gcti|gc5035|gc8034'
cam -l              # two cameras
wpctl status        # Video -> Sources: front and rear camera
```

## Changes compared to gcti-camera 1.1

- GC5035: the media bus format is now `SRGGB10` instead of `SGRBG10`. Raw
  captures from this module show the green pixels on the anti-diagonal, and
  only RGGB gives correct colours. The wrong order caused a grid pattern and
  wrong colours on the front camera.
- GC5035: exposes the `orientation`/`rotation` controls from firmware, so
  libcamera names it "Internal front camera" instead of "gc5035".
- Added libcamera tuning files and the WirePlumber rule.

## Known limitations

- No colour-chart calibration: colours are noticeably better than with the
  libcamera defaults, but not accurate. The rear camera has a slightly pink
  centre (lens shading), which the libcamera software ISP doesn't correct.
- No autofocus. The rear camera's VCM (`dw9714`, `0x0c`) isn't bound.
- Raw `/dev/video*` nodes can't be used directly (e.g. in VLC). Use
  libcamera/PipeWire apps.

## Credits and licence

GPL-2.0, see `LICENSE`. Tuning files: CC0-1.0.

Based on [matthew11/gcti-camera](https://github.com/matthew11/gcti-camera)
1.1:

- `src/gc5035.c`: GC5035 driver from Intel's `ipu6-drivers` (Bitland, Google,
  Intel; Liang Wang, Hao He, Xingyu Wu, Tomasz Figa), adapted to mainline
  `INT3472` resources.
- `src/gc8034.c`: GC8034 driver by Nicola Fiorillo
  ([nic-fio/chuwi-hi10x1-cameras](https://github.com/nic-fio/chuwi-hi10x1-cameras)),
  register tables from the Rockchip BSP.
- `src/gcti_bridge.c`: based on the kernel's `ipu-bridge.c` (Dan Scally).
