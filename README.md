# LineageOS 20.0 (Android 13) Local Manifest for Samsung Galaxy S5 (`klte`)

LineageOS 20.0 build manifest for Samsung Galaxy S5 (`klte` / SM-G900F, Qualcomm MSM8974PRO / Linux 3.4) with a prebuilt Tuned kernel. No platform patches are needed from this branch.

## Reproducible Build Instructions

1. **Initialize LineageOS 20.0 tree**:
   ```bash
   mkdir -p ~/lineage-20 && cd ~/lineage-20
   repo init -u https://github.com/LOSUL-hacker/android -b lineage-20.0-patchset --git-lfs
   ```

2. **Install local manifest**:
   ```bash
   curl -fsSL --create-dirs -o .repo/local_manifests/roomservice.xml https://raw.githubusercontent.com/samsung-klte/klte-patches/lineage-20/roomservice.xml
   ```

3. **Sync sources**:
   ```bash
   repo sync -c --no-clone-bundle --no-tags -j$(nproc)
   ```

4. **Build**:
   ```bash
   source build/envsetup.sh
   lunch lineage_klte-userdebug
   WITH_GMS=true m bacon
   ```

## Notes
- **Kernel**: `device/samsung/klte/prebuilt` holds `zImage` and `dt.img` from `tuned-klte-202612291322`. The kernel source is synced for headers only.

## Credits
- `Khalvat-M` (base `klte` / `msm8974-common` / `vendor_samsung` trees)
