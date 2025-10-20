#!/bin/bash

# DataBento Skills Installation Script
# Builds and installs DataBento skills to ~/.claude/skills/

set -e

echo "📦 Installing DataBento Skills..."

# Define paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
SKILLS_SRC="$PROJECT_ROOT/skills"
SKILLS_DIST="$PROJECT_ROOT/dist/skills"
CLAUDE_SKILLS_DIR="$HOME/.claude/skills"
TARGET_DIR="$CLAUDE_SKILLS_DIR/databento"

# Ensure Claude skills directory exists
if [ ! -d "$CLAUDE_SKILLS_DIR" ]; then
  echo "⚠️  Creating ~/.claude/skills directory..."
  mkdir -p "$CLAUDE_SKILLS_DIR"
fi

# Remove old installation if exists
if [ -d "$TARGET_DIR" ]; then
  echo "🗑️  Removing old installation..."
  rm -rf "$TARGET_DIR"
fi

# Create target directory
echo "📁 Creating target directory..."
mkdir -p "$TARGET_DIR/scripts"

# Copy compiled scripts
echo "📋 Copying compiled scripts..."
if [ -d "$SKILLS_DIST/skills/databento/scripts" ]; then
  cp -r "$SKILLS_DIST/skills/databento/scripts/"* "$TARGET_DIR/scripts/"
else
  echo "❌ Error: Compiled skills not found. Run 'npm run build:skills' first."
  exit 1
fi

# Copy skill.md
echo "📄 Copying skill.md..."
cp "$SKILLS_SRC/databento/skill.md" "$TARGET_DIR/"

# Copy manifest.json
echo "📋 Copying manifest.json..."
cp "$SKILLS_SRC/manifest.json" "$TARGET_DIR/"

# Copy shared src files (needed at runtime)
echo "📦 Copying shared source files..."
mkdir -p "$TARGET_DIR/src"
cp -r "$SKILLS_DIST/src/"* "$TARGET_DIR/src/" 2>/dev/null || true

# Make scripts executable
echo "🔧 Making scripts executable..."
chmod +x "$TARGET_DIR/scripts/"*.js

# Update master manifest if it exists
MASTER_MANIFEST="$CLAUDE_SKILLS_DIR/manifest.json"
if [ -f "$MASTER_MANIFEST" ]; then
  echo "📝 Updating master manifest..."
  # Backup existing manifest
  cp "$MASTER_MANIFEST" "$MASTER_MANIFEST.backup"

  # Note: This is a simple approach. For production, use jq or node to merge properly
  echo "⚠️  Manual step: Update $MASTER_MANIFEST to include databento skill"
fi

echo "✅ DataBento skills installed successfully!"
echo ""
echo "📍 Installation location: $TARGET_DIR"
echo ""
echo "🔑 Don't forget to set DATABENTO_API_KEY environment variable:"
echo "   export DATABENTO_API_KEY='db-your-api-key-here'"
echo ""
echo "🧪 Test the installation with:"
echo "   node $TARGET_DIR/scripts/get-quote.js ES"
echo ""
