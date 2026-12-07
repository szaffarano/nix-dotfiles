# Backs up pi's GLOBAL user configuration.
set -euo pipefail

# Usage: backup-pi-config [output-dir]   (default: current directory)

OUT="${1:-$PWD}"
DEST="$OUT/pi-config-backup-$(date +%Y%m%d-%H%M%S).tgz"

tar czf "$DEST" -C "$HOME" \
	.pi/agent/AGENTS.md .pi/agent/settings.json \
	.pi/agent/mcp.json \
	.pi/agent/models-store.json \
	.pi/agent/prompts

echo "Wrote $DEST"
