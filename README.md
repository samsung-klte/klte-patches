# LineageOS 24.0 (Android 17) Patches & Local Manifest for Samsung Galaxy S5 (`klte`)

Full (non-Go) LineageOS 24.0 build manifest and AOSP platform patchset for Samsung Galaxy S5 (`klte` / SM-G900F, Qualcomm MSM8974PRO / Linux 3.4.113).

## Reproducible Build Instructions

1. **Initialize LineageOS 24.0 tree**:
   ```bash
   mkdir -p ~/lineage-24 && cd ~/lineage-24
   repo init -u https://github.com/LineageOS/android.git -b lineage-24.0 --git-lfs
   ```

2. **Install local manifest**:
   ```bash
   curl -fsSL --create-dirs -o .repo/local_manifests/roomservice.xml https://raw.githubusercontent.com/samsung-klte/klte-patches/lineage-24.0/roomservice.xml
   ```

3. **Sync sources** (this also fetches these patches into `patches/`):
   ```bash
   repo sync -c --no-clone-bundle --no-tags -j$(nproc)
   ```

4. **Apply platform patches & create MSM8974 CAF symlinks**:
   ```bash
   patches/apply.sh
   ```

5. **Build**:
   ```bash
   source build/envsetup.sh
   lunch lineage_klte-cp2a-userdebug
   WITH_GMS=true m bacon
   ```

## Notes
- **SELinux Enforcing**: `external/selinux` and `system/core/init/selinux.cpp` are untouched upstream AOSP (`restorecon`, `/dev` labeling, per-app SELinux domains, and `getenforce == Enforcing` are all active). `system/sepolicy` includes the ION sepolicy revert plus `system_server_startup` ashmem JIT and `mediacodeclist_generator` rules; `bionic` allows `renameat`/`rename` in `SECCOMP_ALLOWLIST_SYSTEM.TXT` for Linux 3.4 `system_server` seccomp.
- **Boot image & DTB**: `dtbToolLineage` is built from source (`system/tools/dtbtool`), `mkbootimg` uses AOSP `system/tools/mkbootimg` patched with `--dt`, and `device/samsung/msm8974-common/mkbootimg.mk` appends `SEANDROIDENFORCE`.
- **Kernel 3.4**: includes `olddefconfig` alias, Android 17 `AVTAB_XPERMS_NLMSG` handling, `rtnetlink` unknown-attribute tolerance, `DM_VERITY`, `TMPFS_XATTR`, `IKCONFIG_PROC`, and binder/cgroups/USB backports.

## Camera
`device/samsung/msm8974-common/camera/hal3on1` provides the HAL3 module (`camera.msm8974`) on top of the HAL1 wrapper (`camera.legacy.msm8974`), so the framework stays HAL3-only and Aperture is used. Video recording is experimental in HAL3on1.

## Credits
- `acroreiser` (HAL3on1 adapter)
- LineageOS & LineageOS-UL (`msm8974` CAF HALs, `sepolicy-legacy`, `dtbtool`)
- `marcogiannetta-pi` (MSM8974 LineageOS 24 platform & kernel backports)
- `rINanDO` (`bionic` linker shim/SDK override & legacy kernel patches)
- `Yanny57` (`klte` LineageOS 24 fixes: `IRadio 1.4`, `mkbootimg --dt`, `tombstoned`, `olddefconfig`, `avtab`/`rtnetlink`)
- `Khalvat-M` (base `klte` / `msm8974-common` / `vendor_samsung` trees)
