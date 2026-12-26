#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

target=wasm32-unknown-unknown
cargo build --locked --release --target "$target"

# Use the JS runtime shipped with the exact Miniquad version in Cargo.lock.
metadata=$(cargo metadata --locked --format-version 1 --filter-platform "$target")
runtime=$(jq -er '.packages[] | select(.name == "miniquad") | .manifest_path' <<< "$metadata")
out=$(jq -er '.target_directory' <<< "$metadata")
site="$out/web"
mkdir -p "$site"
wasm-bindgen --target bundler --no-typescript --out-dir "$out/bindings" \
    "$out/$target/release/bounty-hunter.wasm"
cp "$out"/bindings/bounty-hunter_bg.{wasm,js} web/index.html web/game.js "$site/"
cp "${runtime%/*}/js/gl.js" "${runtime%/*}/LICENSE-MIT" "$site/"
cp assets/pics/BountyHunterLogo.png "$site/logo.png"
