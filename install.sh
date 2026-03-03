#!/usr/bin/env bash
# Multi-Model Adversarial Plan Debate — Installer for OpenCode
# Usage: curl -fsSL https://raw.githubusercontent.com/juanloaiza21/agents-debate/main/install.sh | bash

set -euo pipefail

REPO="https://github.com/juanloaiza21/agents-debate.git"
TMP_DIR=$(mktemp -d)
AGENTS_DIR="${HOME}/.config/opencode/agents"
THEMES_DIR="${HOME}/.config/opencode/themes"

cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo "Installing Multi-Model Plan Debate agents for OpenCode..."
echo ""

# Clone
if command -v git &>/dev/null; then
  git clone --depth 1 "$REPO" "$TMP_DIR" 2>/dev/null
else
  echo "Error: git is required. Install it and try again."
  exit 1
fi

# Install agents
mkdir -p "$AGENTS_DIR"
cp "$TMP_DIR"/agents/*.md "$AGENTS_DIR/"
echo "Agents installed to $AGENTS_DIR"

# Install theme (optional)
mkdir -p "$THEMES_DIR"
cp "$TMP_DIR"/themes/*.json "$THEMES_DIR/" 2>/dev/null || true
echo "Theme installed to $THEMES_DIR"

echo ""
echo "Done! Restart OpenCode and press Tab to see the plan-debate agent."
echo ""
echo "Prerequisites:"
echo "   You need at least 2 model providers configured."
echo "   Default setup uses:"
echo "     - google/gemini-3-pro-preview  (GOOGLE_API_KEY)"
echo "     - anthropic/claude-opus-4-6    (ANTHROPIC_API_KEY)"
echo "     - anthropic/claude-sonnet-4-6  (ANTHROPIC_API_KEY)"
echo ""
echo "   Configure via /connect in OpenCode or set env vars."
echo "   See: https://github.com/juanloaiza21/agents-debate#readme"
