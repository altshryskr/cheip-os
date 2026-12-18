# Xiaomi Redmi 3S Prime (`xiaomi-land`)

**Experimental source and build definition; not an installable or tested port.**
No display, touch, USB, graphics, storage, wireless, modem, audio, camera, or
power-management function has been verified with this package on the phone.

The first milestone is a plain postmarketOS console boot. Cheip OS must not be
integrated until native display, touch, USB networking/SSH, and DRM/KMS/Mesa
have been validated independently.

## Sources

The two packages in `pmaports/` are pinned copies from Barnabas Czeman's
postmarketOS MSM89x7 work:

- Merge request: <https://gitlab.com/postmarketOS/pmaports/-/merge_requests/5603>
- Source branch: `barni2000/pmaports`, `89x7-mainline`
- Inspected source revision: `a64092dbec4f5688fce50f91ebeca42ff46be89b`
- Device package: `device-xiaomi-land`
- Kernel package: `linux-postmarketos-qcom-msm89x7`, Linux 6.10
- Kernel source: <https://github.com/msm89x7-mainline/linux>
- Pinned kernel commit: `01a794b0ae1f6237ed29177dd8838d322cfe90db`

The package retains support for all three known land panels: HX8394F BOE,
ILI9881C Tianma, and NT35521S EBBG. That source support is not proof that the
panel in a particular phone will work.

`lk2nd` documents Redmi 3S (`land`) support in its `lk2nd-msm8952` family, but
this initial reference package does not include an lk2nd package or dependency.
The complete boot chain therefore remains an explicit bring-up task; do not
assume that the generated boot image is sufficient or safe to boot.

## Build

An initialized Linux/pmbootstrap environment is required:

```sh
sh devices/xiaomi-land/build.sh "$APORTS" "$PWD"
```

The script stages the pinned packages into pmaports and builds the kernel and
device package for `aarch64`. Before checksumming, a fetch helper obtains the
same pinned commit from the canonical MSM89x7 Codeberg repository and generates
a reproducible archive in pmbootstrap's distfile cache. This avoids depending on
GitHub's rate-limited archive CDN without changing the kernel source or config.
The build does not flash a device or publish a release.

The repository's `land postmarketOS bring-up` GitHub Actions workflow can build
and export a console image, then store it only as a temporary workflow artifact.
It deliberately does not build the Cheip shell, create a release, or provide an
installer download.

## Install

**Not available yet.** Do not flash these untested artifacts. Before any phone
write, the exact-model stock restore path and fresh backups must be verified,
and boot-chain support must be reviewed. Any temporary boot test, partition
flash, erase, or userdata installation needs separate explicit approval.

## Milestones

1. Build the pinned kernel/device packages without modifying their hardware
   assumptions to make a build merely pass.
2. Confirm the lk2nd/DTB boot path and establish a tested restore route.
3. Boot plain postmarketOS to a console; record kernel logs and hardware state.
4. Validate native display, touch, and USB networking/SSH.
5. Validate DRM/KMS, Mesa, storage, and only then a basic graphical interface.
6. Integrate the Cheip OS shell and bring up each remaining peripheral one at a
   time with its result recorded honestly.

The experimental maintainer recorded in `device.json` is `altshryskr`. An
eventual upstream device PR must include installation metadata only after actual
installation and rollback tests. Private hardware dumps and vendor firmware
must not be uploaded with this source folder.
