#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
SKILL_DIR="$CODEX_HOME/skills/es-query"
CONFIG_DIR="$HOME/.config/es-query"

mkdir -p "$SKILL_DIR/scripts" "$CONFIG_DIR"

install -m 755 "$REPO_ROOT/scripts/es-query" "$SKILL_DIR/scripts/es-query"
install -m 644 "$REPO_ROOT/skills/es-query/SKILL.md" "$SKILL_DIR/SKILL.md"
install -m 644 "$REPO_ROOT/config/connections.example.toml" "$CONFIG_DIR/connections.example.toml"

if [ ! -f "$CONFIG_DIR/connections.toml" ]; then
  install -m 600 "$REPO_ROOT/config/connections.example.toml" "$CONFIG_DIR/connections.toml"
  CREATED_CONFIG=1
else
  chmod 600 "$CONFIG_DIR/connections.toml"
  CREATED_CONFIG=0
fi

cat <<EOF
es-query installed successfully.

Skill:
  $SKILL_DIR/SKILL.md

CLI:
  $SKILL_DIR/scripts/es-query

Config:
  $CONFIG_DIR/connections.toml

Next steps:
  1. Edit $CONFIG_DIR/connections.toml with your Elasticsearch host and auth.
  2. Run: $SKILL_DIR/scripts/es-query -p dev ping
EOF

if [ "$CREATED_CONFIG" -eq 1 ]; then
  cat <<EOF

Note:
  A placeholder config was created. Do not commit real credentials.
EOF
fi
