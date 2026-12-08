#!/bin/zsh
set -e
here=${0:A:h}
cover=${${1:?path to the cover picture}:A}
out=${2:?output folder}
ladder=${${3:-$here/ladder.png}:A}
mkdir -p "$out"
cd "$out"
python3 -I "$here/stars.py" "$cover"
magick "$cover" -statistic median 3x3 -depth 8 rgb:ref.rgb
magick "$ladder" -depth 8 RGBA:ladder.rgba
clang++ -std=c++17 -O3 -ffast-math -march=native "$here/cover.cpp" -o cover
rm -f sky.cache
./cover cover.ppm ladder.rgba
magick cover.ppm cover.png
echo "$PWD/cover.png"
