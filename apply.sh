#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PATCH_ROOT="${SCRIPT_DIR}/patches"

MODE="apply"
TOP="${PWD}"

for arg in "$@"; do
    case "$arg" in
        --revert) MODE="revert" ;;
        --check)  MODE="check" ;;
        *)        TOP="$arg" ;;
    esac
done

if [[ ! -d "${TOP}/build/make" ]]; then
    echo "ERROR: '${TOP}' does not look like an Android source tree root." >&2
    echo "Usage: $0 [--check|--revert] [/path/to/lineage-24]" >&2
    exit 1
fi

declare -A REPO_MAP=(
    ["art"]="art"
    ["bionic"]="bionic"
    ["build_make"]="build/make"
    ["build_soong"]="build/soong"
    ["device_lineage_sepolicy"]="device/lineage/sepolicy"
    ["external_skia"]="external/skia"
    ["frameworks_av"]="frameworks/av"
    ["frameworks_base"]="frameworks/base"
    ["frameworks_native"]="frameworks/native"
    ["frameworks_opt_telephony"]="frameworks/opt/telephony"
    ["hardware_interfaces"]="hardware/interfaces"
    ["hardware_libhardware"]="hardware/libhardware"
    ["hardware_lineage_compat"]="hardware/lineage/compat"
    ["hardware_qcom-caf_common"]="hardware/qcom-caf/common"
    ["hardware_qcom-caf_msm8974_audio"]="hardware/qcom-caf/msm8974/audio"
    ["hardware_ril"]="hardware/ril"
    ["libcore"]="libcore"
    ["packages_apps_Settings"]="packages/apps/Settings"
    ["packages_modules_Bluetooth"]="packages/modules/Bluetooth"
    ["packages_modules_Connectivity"]="packages/modules/Connectivity"
    ["packages_modules_CrashRecovery"]="packages/modules/CrashRecovery"
    ["packages_modules_DnsResolver"]="packages/modules/DnsResolver"
    ["packages_modules_NetworkStack"]="packages/modules/NetworkStack"
    ["packages_modules_Permission"]="packages/modules/Permission"
    ["packages_modules_adb"]="packages/modules/adb"
    ["system_core"]="system/core"
    ["system_hwservicemanager"]="system/hwservicemanager"
    ["system_libvintf"]="system/libvintf"
    ["system_netd"]="system/netd"
    ["system_sepolicy"]="system/sepolicy"
    ["system_tools_mkbootimg"]="system/tools/mkbootimg"
    ["system_vold"]="system/vold"
    ["vendor_lineage"]="vendor/lineage"
    ["vendor_qcom_opensource_power"]="vendor/qcom/opensource/power"
    ["vendor_samsung"]="vendor/samsung"
)

# Ensure qcom-caf msm8974 pickup symlinks exist
if [[ "${MODE}" == "apply" ]]; then
    ln -sf ../common/os_pickup.bp "${TOP}/hardware/qcom-caf/msm8974/Android.bp"
    ln -sf ../common/os_pickup.mk "${TOP}/hardware/qcom-caf/msm8974/Android.mk"
fi

APPLIED=0
SKIPPED=0

for slug in $(printf '%s\n' "${!REPO_MAP[@]}" | sort); do
    rel="${REPO_MAP[$slug]}"
    target="${TOP}/${rel}"
    pdir="${PATCH_ROOT}/${slug}"
    [[ -d "${pdir}" ]] || continue
    [[ -d "${target}" ]] || { echo "MISSING repo: ${rel}"; exit 1; }

    for patch in "${pdir}"/*.patch; do
        [[ -f "${patch}" ]] || continue
        case "${MODE}" in
            apply)
                if git -C "${target}" apply --reverse --check "${patch}" 2>/dev/null; then
                    echo "[SKIP]    ${rel} (already applied)"
                    SKIPPED=$((SKIPPED + 1))
                else
                    echo "[APPLY]   ${rel}"
                    git -C "${target}" apply "${patch}"
                    APPLIED=$((APPLIED + 1))
                fi
                ;;
            check)
                if git -C "${target}" apply --reverse --check "${patch}" 2>/dev/null; then
                    echo "[OK]      ${rel} (applied)"
                elif git -C "${target}" apply --check "${patch}" 2>/dev/null; then
                    echo "[READY]   ${rel} (cleanly applicable)"
                else
                    echo "[FAIL]    ${rel}" >&2
                    exit 1
                fi
                ;;
            revert)
                if git -C "${target}" apply --reverse --check "${patch}" 2>/dev/null; then
                    echo "[REVERT]  ${rel}"
                    git -C "${target}" apply --reverse "${patch}"
                else
                    echo "[SKIP]    ${rel} (not applied)"
                fi
                ;;
        esac
    done
done

echo "Done (${MODE}): applied=${APPLIED}, skipped=${SKIPPED}"
