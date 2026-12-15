#!/bin/zsh
set -e
here=${0:A:h}
python=${1:?path to a python that has bpy}
out=${2:?output folder}
for shot in highway exit ladder door; do
  "$python" "$here/scene.py" "$shot" --out "$out" --samples 128 --scale 0.5
done
echo "$out"
