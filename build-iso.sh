#!/bin/sh
set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
repo_root=$(CDPATH= cd -- "$script_dir" && pwd)

builder_image=${BOOTC_BUILDER_IMAGE:-quay.io/centos-bootc/bootc-image-builder:latest}
registry_prefix=${REGISTRY_PREFIX:-ghcr.io/korasino/bootc-selinux-repro}
build_env_ref=${BUILD_ENV_REF:-$registry_prefix/repro-bootc-bound-image-selinux-installer-env:latest}
payload_ref=${PAYLOAD_REF:-$registry_prefix/repro-bootc-bound-image-selinux:latest}
installer_payload_ref=${INSTALLER_PAYLOAD_REF:-$registry_prefix/repro-bootc-bound-image-selinux-installer:latest}
output_dir=${OUTPUT_DIR:-"$repo_root/artifacts/repro/bound-image-selinux"}

sudo mkdir -p "$output_dir"

sudo podman run \
  --rm \
  -it \
  --privileged \
  --pull=newer \
  --security-opt label=type:unconfined_t \
  -v "$script_dir/config.toml:/config.toml:ro" \
  -v "$output_dir:/output" \
  -v /var/lib/containers/storage:/var/lib/containers/storage \
  "$builder_image" \
  --progress debug \
  --verbose \
  --type bootc-installer \
  --build-container "$build_env_ref" \
  --installer-payload-ref "$installer_payload_ref" \
  --rootfs btrfs \
  --use-librepo=True \
  "$build_env_ref"
