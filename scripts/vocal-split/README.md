# VocalSplit model

`AppleMusicReplica/Resources/VocalSplit.mlpackage` is Demucs v4 (`htdemucs`, vocals output), converted to Core ML with 8-bit weights (53 MB).

- Code and weights: https://github.com/facebookresearch/demucs (MIT).
- Chosen over Open-Unmix UMX-HQ (owner, Dec 8) after `compare.py` on the 50 MUSDB18 test clips: voice made 8.8 dB quieter vs 6.5 dB, music kept 13.3 vs 11.1 dB. 8-bit weights cost 0.06 dB (worst 0.29 dB); half precision costs nothing measurable.
- The model holds only the network. The app does the spectrogram both ways (`VocalSplitter` and `DemucsLayout` in Backend/Clean): pieces of 343,980 samples (7.8 s) overlapping by a quarter with triangular weights; each piece reflect-padded by 1536 at the start and 1620 at the end, 336 frames of a 4096-point periodic Hann FFT every 1024 samples, bins 0-2047 scaled by 1/64 (real, imaginary per channel: 4 channels); back the same way, overlap-added and divided by 1.5, then added to the time-branch output.
- Inputs `mix` [1, 2, 343980] and `spec` [1, 4, 2048, 336]; outputs `vocalsSpec` [1, 4, 2048, 336] and `vocalsWave` [1, 2, 343980].
- `convert_demucs.py` checks first that this split, done in numpy, gives the same vocals as Demucs itself (gap about 2e-7), then converts.
- Rebuild (Linux or Mac): `python3 -m venv venv && . venv/bin/activate && pip install torch torchaudio demucs coremltools musdb soundfile && python convert_demucs.py ../../AppleMusicReplica/Resources/VocalSplit.mlpackage [musdb folder for the check]`
