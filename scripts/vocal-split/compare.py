import sys
import time
from pathlib import Path

import musdb
import numpy as np
import soundfile
import torch
import openunmix
from demucs.apply import apply_model
from demucs.pretrained import get_model

RATE = 44100
FFT = 4096
HOP = 1024
RAMP = 0.03


def umx_vocals(model, mix):
    audio = torch.from_numpy(mix.T.copy()).float()
    window = torch.hann_window(FFT)
    spec = torch.stft(audio, FFT, HOP, window=window, return_complex=True)
    magnitude = spec.abs()
    with torch.no_grad():
        estimate = model(magnitude.unsqueeze(0))
    estimate = estimate.squeeze(0)
    mask = (estimate / (magnitude + 1e-8)).clamp(0, 1)
    vocals = torch.istft(spec * mask, FFT, HOP, window=window, length=audio.shape[1])
    return vocals.numpy().T


def demucs_vocals(model, mix):
    audio = torch.from_numpy(mix.T.copy()).float().unsqueeze(0)
    reference = audio.mean(0)
    mean, std = reference.mean(), reference.std() + 1e-8
    with torch.no_grad():
        sources = apply_model(model, (audio - mean) / std, split=True, overlap=0.25, progress=False)[0]
    sources = sources * std + mean
    return sources[model.sources.index("vocals")].numpy().T


def db(signal, error):
    return 10 * np.log10((np.sum(signal ** 2) + 1e-9) / (np.sum(error ** 2) + 1e-9))


def faded(mix, vocals, start, end):
    gain = np.ones(len(mix))
    ramp = int(RAMP * RATE)
    a, b = int(start * RATE), int(end * RATE)
    gain[a:b] = 0
    gain[max(0, a - ramp):a] = np.linspace(1, 0, a - max(0, a - ramp))
    gain[b:b + ramp] = np.linspace(0, 1, len(gain[b:b + ramp]))
    return mix - vocals * (1 - gain)[:, None]


def main():
    root, out = Path(sys.argv[1]), Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    db_tracks = musdb.DB(root=str(root), subsets="test")
    umx = openunmix.umxhq(targets=["vocals"], device="cpu").target_models["vocals"].eval()
    models = {"Open-Unmix (in the app, 18 MB)": ("umx", umx)}
    for name in ["htdemucs", "htdemucs_ft"]:
        models[name] = ("demucs", get_model(name).eval())
    sizes = {"htdemucs": "Demucs (about 80 MB)", "htdemucs_ft": "Demucs fine-tuned (about 80 MB, vocals model)"}
    results = {key: [] for key in models}
    times = {key: 0.0 for key in models}
    loud = []
    for track in db_tracks:
        mix = track.audio.astype(np.float32)
        vocals = track.targets["vocals"].audio.astype(np.float32)
        music = mix - vocals
        if np.sqrt(np.mean(vocals ** 2)) < 0.01:
            continue
        loud.append((np.sqrt(np.mean(vocals ** 2)), track.name))
        for key, (kind, model) in models.items():
            started = time.time()
            estimate = umx_vocals(model, mix) if kind == "umx" else demucs_vocals(model, mix)
            times[key] += time.time() - started
            n = min(len(estimate), len(mix))
            clean = mix[:n] - estimate[:n]
            results[key].append((db(vocals[:n], vocals[:n] - estimate[:n]), db(music[:n], music[:n] - clean)))
    print(f"{len(loud)} clips with singing (of {len(db_tracks)})\n")
    for key in models:
        voice = np.median([r[0] for r in results[key]])
        beat = np.median([r[1] for r in results[key]])
        label = "Open-Unmix (in the app, 18 MB)" if key.startswith("Open") else sizes[key]
        print(f"{label}: voice removed {voice:.1f} dB, music kept {beat:.1f} dB, {times[key]:.0f} s on this computer")
    picks = [name for _, name in sorted(loud, reverse=True)[:3]]
    for track in db_tracks:
        if track.name not in picks:
            continue
        mix = track.audio.astype(np.float32)
        start, end = 1.5, 5.5
        stem = "".join(c for c in track.name if c.isalnum() or c in " -").strip()
        soundfile.write(out / f"{stem} 1 original.wav", mix, RATE)
        for index, (key, (kind, model)) in enumerate(models.items(), start=2):
            estimate = umx_vocals(model, mix) if kind == "umx" else demucs_vocals(model, mix)
            n = min(len(estimate), len(mix))
            tag = "open-unmix" if kind == "umx" else key
            soundfile.write(out / f"{stem} {index} {tag}.wav", faded(mix[:n], estimate[:n], start, end), RATE)


if __name__ == "__main__":
    main()
