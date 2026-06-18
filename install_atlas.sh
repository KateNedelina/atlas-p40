#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
target="${CODEX_HOME:-$HOME/.codex}/skills/atlas"

mkdir -p "$target/agents"
cp "$repo_dir/SKILL.md" "$target/SKILL.md"
cp -R "$repo_dir/agents/." "$target/agents/"

echo "Installed Atlas skill to $target"
