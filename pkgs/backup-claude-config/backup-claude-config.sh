# Backs up Claude Code's GLOBAL user configuration.
set -euo pipefail

# Usage: backup-claude-config [output-dir]   (default: current directory)

OUT="${1:-$PWD}"
DEST="$OUT/claude-config-backup-$(date +%Y%m%d-%H%M%S).tgz"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp"
jq '{mcpServers}' "$HOME/.claude.json" >"$tmp/.claude.json"

tar czf "$DEST" \
	-C "$tmp" .claude.json \
	-C "$HOME" \
	.claude/CLAUDE.md .claude/settings.json \
	.claude/plugins/installed_plugins.json .claude/plugins/known_marketplaces.json

echo "Wrote $DEST"
