#!/bin/bash
K=~/Downloads/king-1080p-h264.mp4_drumsep_mt_7; S="$HOME/Downloads/16x29/2016 - 2018/Squad.mp3"
f() { ffmpeg -hide_banner -loglevel error -y "$@"; }
f -i "$S" -c:a aac -b:a 96k squad96.m4a
f -i "$S" -c:a flac squad.flac
f -i "$S" -af "adelay=1500|1500,volume=0.6" -c:a aac -b:a 128k squad_shift.m4a
mix() { out=$1; shift; args=(); for p in "$@"; do args+=(-i "${K}_$p.mp3"); done; f "${args[@]}" -filter_complex "amix=inputs=$#:normalize=0" "$out"; }
mix king_full.flac residual kick snare toms hh ride crash
mix king_nohh.flac residual kick snare toms ride crash
mix king_nocrash.flac residual kick snare toms hh ride
mix king_nosnare.flac residual kick toms hh ride crash
f -i king_full.flac -c:a libmp3lame -b:a 128k king_full128.mp3
f -i king_full.flac -af "volume=2dB" -c:a aac -b:a 256k king_loud.m4a
f -i king_full.flac -af "equalizer=f=3000:t=q:w=1:g=2" -c:a flac king_eq2db.flac
f -i king_full.flac -af "pan=stereo|c0=0.9*c0+0.1*c1|c1=0.1*c0+0.9*c1" -c:a flac king_narrow.flac
