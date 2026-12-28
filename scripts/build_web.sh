#!/usr/bin/env bash
set -euo pipefail
GODOT_VERSION="4.3"
curl -fsSL "https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_linux.x86_64.zip" -o /tmp/godot.zip
unzip -oq /tmp/godot.zip -d /tmp/godot-bin
curl -fsSL "https://github.com/godotengine/godot/releases/download/4.3-stable/Godot_v4.3-stable_export_templates.tpz" -o /tmp/godot-templates.tpz
mkdir -p "$HOME/.local/share/godot/export_templates/4.3.stable" /tmp/godot-templates
unzip -oq /tmp/godot-templates.tpz -d /tmp/godot-templates
cp -r /tmp/godot-templates/templates/. "$HOME/.local/share/godot/export_templates/4.3.stable/"
chmod +x /tmp/godot-bin/Godot_v4.3-stable_linux.x86_64
/tmp/godot-bin/Godot_v4.3-stable_linux.x86_64 --headless --editor --path . --quit --verbose
mkdir -p build/web
/tmp/godot-bin/Godot_v4.3-stable_linux.x86_64 --headless --path . --export-release Web build/web/index.html --verbose
