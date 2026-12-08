# VocalSplit model

`AppleMusicReplica/Resources/VocalSplit.mlpackage` is Open-Unmix UMX-HQ (vocals target), converted to Core ML.

- Weights: https://zenodo.org/records/3370489 (MIT license). Code: https://github.com/sigsep/open-unmix-pytorch (MIT).
- Not UMX-L: its weights are CC BY-NC-SA (non-commercial), so they cannot ship.
- Input `mix`: stereo magnitude spectrogram `[1, 2, 2049, 256]` (4096-point FFT, hop 1024, periodic Hann, 44.1 kHz). Output `mask`: vocals = mask × mix, clamp 0…1.
- Rebuild (Linux or Mac): `python3 -m venv venv && . venv/bin/activate && pip install torch openunmix coremltools && python convert.py ../../AppleMusicReplica/Resources/VocalSplit.mlpackage`
