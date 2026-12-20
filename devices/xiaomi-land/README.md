# Xiaomi Redmi 3S Prime (`xiaomi-land`)

**Experimental device bring-up; not a tested Cheip OS release.**
The persistent installation from artifact run 50471624780 boots the Cheip shell
through lk2nd. Native display, touchscreen, persistent rootfs storage, USB
networking/SSH, and FemtoVG rendering on the Adreno 505 have been observed on the
target phone. The land-specific user-session and intentional-restart fixes were
validated live and remain local source changes.

Wi-Fi has associated intermittently with HT40 disabled but has no validated
internet access; the HT20-only package workaround is not yet deployed. Modem,
audio, camera output, charging, suspend, and other peripherals remain unverified.
These results do not make the port stable or generally supported.

## Verified hardware bring-up

On 2026-12-18, the phone's unlocked stock fastboot loaded upstream lk2nd 23.1
into RAM. lk2nd identified `Xiaomi Redmi 3S (land)` and its exact NT35521S EBBG
panel. It then loaded the postmarketOS boot image into RAM. Two independent
screen captures from the user confirmed:

- upstream `7.1.3-msm89x7` Linux reaching the postmarketOS debug shell;
- native display output and working debug-shell touch command entry;
- `/dev/dri/card0` and `/dev/dri/renderD128`.

The expected `root partition not found` message appeared because the rootfs was
deliberately not installed. No phone partition was flashed or erased. An Adreno
firmware-load error remains visible, so DRM device-node registration must not
be described as verified Mesa/OpenGL acceleration. The old 6.10 reference
kernel has not completed this hardware test.

## Installed-base validation

On 2026-12-19, the installed `7.1.3-msm89x7` system accepted an ordinary SSH
login as `cheip` over the direct USB link. `sshd`, NetworkManager and USB DHCP
were active, no systemd units failed, and the expanded rootfs and `/boot` were
mounted read-write. The original NCM configuration worked; the unused ECM
experiment was not booted.

The ordinary FT5x06 input device delivered touch tracking, press/release and
changing X/Y coordinates. A temporary, RAM-resident `kmscube` binary completed a
two-frame DRM/KMS test and reported Mesa EGL 1.5, OpenGL ES 3.1, vendor
`freedreno`, renderer `FD505`. The diagnostic package was not installed into the
rootfs. A530 firmware is already packaged in the rootfs; an early initramfs
firmware warning remains. The device package now has an initramfs file list for
the three existing A530 files, but that addition has not been rebuilt or tested.

## Sources

The local `device-xiaomi-land` package is derived from Barnabas Czeman's
postmarketOS MSM89x7 work:

- Merge request: <https://gitlab.com/postmarketOS/pmaports/-/merge_requests/5603>
- Source branch: `barni2000/pmaports`, `89x7-mainline`
- Inspected device-package revision: `a64092dbec4f5688fce50f91ebeca42ff46be89b`
- Device package: `device-xiaomi-land` 1-r3, with a local initramfs A530 firmware list and a 2.4 GHz HT20-only Wi-Fi workaround still awaiting an installed-system test
- Current dependencies pin `linux-postmarketos-qcom-msm89x7=7.1.3-r1` and add
  `lk2nd-msm8952`.

The kernel package is copied byte-for-byte from current upstream pmaports
revision `95f84ce1a9147de12046240998acdb7f96623a36`:

- Kernel package: `linux-postmarketos-qcom-msm89x7` 7.1.3-r1
- Kernel source: <https://codeberg.org/msm89x7-mainline/linux>
- Immutable source tag: `v7.1.3-r1`
- Tag commit: `50f9719b10cef792432485b0139fbcb913316e07`
- Verified exported kernel release expected by CI: `7.1.3-msm89x7`

The package retains drivers for all three known land panels: HX8394F BOE,
ILI9881C Tianma, and NT35521S EBBG. The last variant is the one detected and
tested here. Other panels and hardware variants remain unverified.

Upstream lk2nd 23.1 now includes land support in the generic
`lk2nd-msm8952` package instead of the former land-specific subpackage. The
build includes that dependency and exports `lk2nd.img`; merely including the
binary does not authorize flashing it or prove an installed-system boot.

## Build

An initialized Linux/pmbootstrap environment is required:

```sh
sh devices/xiaomi-land/build.sh "$APORTS" "$PWD"
```

The script stages the exact packages into pmaports and force-builds them for
`aarch64`, so a newer remote binary package cannot silently substitute another
kernel. Before checksumming, a fetch helper obtains the immutable tagged commit
from the canonical MSM89x7 Codeberg repository and generates a reproducible
archive in pmbootstrap's distfile cache. This avoids depending on GitHub's
rate-limited archive CDN without changing the kernel source or configuration.
The build does not flash a device or publish a release.

The repository's manually triggered `land postmarketOS bring-up` GitHub Actions
workflow requires the private `LAND_CONSOLE_PASSWORD` Actions secret. It pins
the kernel package at image-creation time and refuses export if the resulting
release metadata is not exactly `7.1.3-msm89x7`. It exports a matching
`lk2nd.img`, console images, and SHA-256 checksums as a temporary workflow
artifact—not an installer download or Cheip OS release. The console password
must never be written to repository source or public artifact metadata.

A separate, manually triggered `land Cheip OS experimental` workflow cross-builds
the existing shell, installs the land-specific systemd integration, and exports
artifacts only. It uses the same private console-password secret and pinned
kernel. `pkg/APKBUILD` supplies only the direct-KMS session service, its minimal
pre-start and enablement preset; it deliberately does not use the generic
OpenRC boot-fix, charger, storage-growth or world-permission startup paths.

## Install

No new image is offered for installation yet. The plain base was installed only
after separate approval of the exact boot/userdata writes, with raw rollback
backups preserved privately. A complete physical restore has still never been
performed. Any Cheip OS image installation, replacement of the working base,
temporary boot-test/reboot sequence, flash, erase or format requires a new,
separate explicit approval after the exact artifacts are verified.

## Remaining milestones

1. Build the land-specific Cheip artifact manually, verify its initramfs,
   systemd files, source revision, kernel release, nested GPT and hashes.
2. Separately approve and test that exact image, checking that the shell starts
   without disabling USB SSH or corrupting the working boot chain.
3. Test the Cheip shell as an unprivileged user on touch/DRM, and inspect logs
   for crashes or renderer fallback.
4. Bring up Wi-Fi, battery/charging, audio and the remaining peripherals one at
   a time with results recorded honestly. Do not claim a full replacement OS,
   stable status or OTA readiness from shell startup alone.

The experimental maintainer recorded in `device.json` is `altshryskr`. An
eventual upstream device PR must include installation metadata only after actual
installation and rollback tests. Private hardware dumps, logs containing device
identifiers, firmware, credentials, and keys must not be uploaded with this
source folder.
