#!/bin/bash

rm -rf ".build"

swift build --disable-sandbox -c release --arch arm64

bin_path=$(swift build --disable-sandbox -c release --arch arm64 --show-bin-path)

rm -rf "../keyput-methoard-scripts"

mkdir "../keyput-methoard-scripts"

cp "$bin_path/move-mouse-to-last-screen" ../keyput-methoard-scripts
cp "$bin_path/move-mouse-to-next-screen" ../keyput-methoard-scripts
cp "$bin_path/move-app" ../keyput-methoard-scripts
