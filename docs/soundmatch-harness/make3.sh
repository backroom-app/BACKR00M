f() { ffmpeg -hide_banner -loglevel error -y "$@"; }
f -i squad.flac squad_src.wav; f -i king_full.flac king_src.wav
f -i squad.flac -af "adelay=1500|1500,volume=0.6" squad_shift.wav
afconvert -f m4af -d aac -b 128000 squad_src.wav squad_apple128.m4a
afconvert -f m4af -d aac -b 256000 squad_src.wav squad_apple256.m4a
afconvert -f m4af -d aac -b 128000 king_src.wav king_apple128.m4a
afconvert -f m4af -d aac -b 256000 squad_shift.wav squad_shift256.m4a
f -i king_src.wav -c:a libmp3lame -b:a 320k king320.mp3
