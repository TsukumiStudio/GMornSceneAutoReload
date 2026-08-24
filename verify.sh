#!/bin/sh
set -eu

addon_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
godot_bin=${GODOT_BIN:-$(command -v godot 2>/dev/null || echo /Applications/Godot.app/Contents/MacOS/Godot)}
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

mkdir -p "$work_dir/addons/gmorn_scene_auto_reload"
cp "$addon_dir"/*.gd "$addon_dir"/plugin.cfg "$work_dir/addons/gmorn_scene_auto_reload/"
cp "$addon_dir/verify.gd" "$work_dir/verify.gd"

cat > "$work_dir/project.godot" <<'PROJECT'
config_version=5

[application]

config/name="GMornSceneAutoReload Verify"
config/features=PackedStringArray("4.7")

[editor_plugins]

enabled=PackedStringArray("res://addons/gmorn_scene_auto_reload/plugin.cfg")
PROJECT

editor_log="$work_dir/editor.log"
"$godot_bin" --headless --editor --path "$work_dir" --quit >"$editor_log" 2>&1
if grep -E 'ERROR:|SCRIPT ERROR:|WARNING:|Failed to load' "$editor_log"; then
	exit 1
fi
"$godot_bin" --headless --path "$work_dir" --script verify.gd
