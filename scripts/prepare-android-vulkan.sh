#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
vendor=node_modules/llama.rn/vendor/llama.cpp
ref=b12292
commit=af6b5243d6871923dfecbe06814bd566d9dc383b

# The npm package omits the upstream Vulkan source and shaders. Use the exact
# revision bundled by llama.rn; never mix different GGML backend ABIs.
grep -q "BUILD_COMMIT = '${commit:0:7}'" node_modules/llama.rn/src/version.ts
source_dir=$(mktemp -d)
trap 'rm -rf "$source_dir"' EXIT
git clone --quiet --depth 1 --branch "$ref" https://github.com/ggml-org/llama.cpp.git "$source_dir"
test "$(git -C "$source_dir" rev-parse HEAD)" = "$commit"
cp -R "$source_dir/ggml/src/ggml-vulkan" "$vendor/ggml/src/"
