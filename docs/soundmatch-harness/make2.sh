f() { ffmpeg -hide_banner -loglevel error -y "$@"; }
f -i squad.flac -c:a aac -b:a 96k squad96.m4a
f -i squad.flac -af "adelay=1500|1500,volume=0.6" -c:a aac -b:a 128k squad_shift.m4a
f -i squad.flac -c:a libmp3lame -b:a 192k squad192.mp3
