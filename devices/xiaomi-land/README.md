# Xiaomi Redmi 3S Prime (`xiaomi-land`)

**Experimental early bring-up; not a tested installation or a Cheip OS release.**
A RAM-only boot has reached the mainline postmarketOS debug shell on the target
phone. The full rootfs has not been installed or booted, and display/touch have
only been demonstrated in that debug interface. USB networking, storage,
Mesa/OpenGL acceleration, wireless, modem, audio, camera, charging, suspend, and
other hardware functionality remain unverified.

Cheip OS must not be integrated until native display, touch, USB networking/SSH,
and DRM/KMS/Mesa have been validated independently.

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

## Sources

The local `device-xiaomi-land` package is derived from Barnabas Czeman's
postmarketOS MSM89x7 work:

- Merge request: <https://gitlab.com/postmarketOS/pmaports/-/merge_requests/5603>
- Source branch: `barni2000/pmaports`, `89x7-mainline`
- Inspected device-package revision: `a64092dbec4f5688fce50f91ebeca42ff46be89b`
- Device package: `device-xiaomi-land` 1-r1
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

## Install

**Not available yet.** Do not flash the untested installed-system artifacts.
Before any phone write, the exact-model stock restore path and fresh backups
must be verified and full image/partition installation behavior must be
reviewed. Any temporary boot test, persistent lk2nd installation, partition
flash, erase, or userdata installation needs separate explicit approval. The
already completed RAM-only debug-shell test does not establish a persistent
boot or a recovery/rollback path.

## Remaining milestones

1. Rebuild the exact 7.1.3-r1 definitions and verify the exported kernel release
   and SHA-256 manifests; do not mislabel the older 6.10 reference as tested.
2. Develop and test a storage-preserving installation and rollback plan before
   writing boot, recovery, userdata, or other phone partitions.
3. Boot a full plain-postmarketOS rootfs to its ordinary login console and
   collect kernel/init system logs.
4. Validate native display/touch outside the debug shell and USB networking/SSH.
5. Resolve or explain the Adreno firmware error; validate DRM/KMS, Mesa, storage,
   and only then a basic graphical interface.
6. Integrate the Cheip OS shell and bring up each remaining peripheral one at a
   time with its result recorded honestly.

The experimental maintainer recorded in `device.json` is `altshryskr`. An
eventual upstream device PR must include installation metadata only after actual
installation and rollback tests. Private hardware dumps, logs containing device
identifiers, firmware, credentials, and keys must not be uploaded with this
source folder.
