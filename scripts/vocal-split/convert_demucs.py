import sys

import numpy as np
import torch
from demucs.pretrained import get_model
from einops import rearrange
import demucs.transformer as transformer

LENGTH = 343980
FRAMES = 336
BINS = 2048
FFT = 4096
HOP = 1024
PAD = HOP // 2 * 3


class Core(torch.nn.Module):
    def __init__(self, model):
        super().__init__()
        self.m = model
        self.vocals = model.sources.index("vocals")

    def forward(self, mix, spec):
        m = self.m
        x = spec
        B, Fq, T = 1, BINS, FRAMES
        mean = x.mean(dim=(1, 2, 3), keepdim=True)
        std = x.std(dim=(1, 2, 3), keepdim=True)
        x = (x - mean) / (1e-5 + std)
        xt = mix
        meant = xt.mean(dim=(1, 2), keepdim=True)
        stdt = xt.std(dim=(1, 2), keepdim=True)
        xt = (xt - meant) / (1e-5 + stdt)
        saved, saved_t, lengths, lengths_t = [], [], [], []
        for idx, encode in enumerate(m.encoder):
            lengths.append(x.shape[-1])
            inject = None
            if idx < len(m.tencoder):
                lengths_t.append(xt.shape[-1])
                tenc = m.tencoder[idx]
                xt = tenc(xt)
                if not tenc.empty:
                    saved_t.append(xt)
                else:
                    inject = xt
            x = encode(x, inject)
            if idx == 0 and m.freq_emb is not None:
                frs = torch.arange(x.shape[-2], device=x.device)
                emb = m.freq_emb(frs).t()[None, :, :, None].expand_as(x)
                x = x + m.freq_emb_scale * emb
            saved.append(x)
        if m.bottom_channels:
            f = BINS // 4 ** len(m.encoder)
            x = rearrange(x, "b c f t-> b c (f t)")
            x = m.channel_upsampler(x)
            x = rearrange(x, "b c (f t)-> b c f t", f=f)
            xt = m.channel_upsampler_t(xt)
        x, xt = m.crosstransformer(x, xt)
        if m.bottom_channels:
            x = rearrange(x, "b c f t-> b c (f t)")
            x = m.channel_downsampler(x)
            x = rearrange(x, "b c (f t)-> b c f t", f=f)
            xt = m.channel_downsampler_t(xt)
        for idx, decode in enumerate(m.decoder):
            skip = saved.pop(-1)
            x, pre = decode(x, skip, lengths.pop(-1))
            offset = m.depth - len(m.tdecoder)
            if idx >= offset:
                tdec = m.tdecoder[idx - offset]
                length_t = lengths_t.pop(-1)
                if tdec.empty:
                    pre = pre[:, :, 0]
                    xt, _ = tdec(pre, None, length_t)
                else:
                    skip = saved_t.pop(-1)
                    xt, _ = tdec(xt, skip, length_t)
        S = len(m.sources)
        x = x.view(B, S, -1, Fq, T)[:, self.vocals] * std + mean
        xt = xt.view(B, S, -1, LENGTH)[:, self.vocals] * stdt + meant
        return x, xt


def fixed(original):
    cache = {}

    def made(*args, **kwargs):
        key = (args, tuple(sorted((k, str(v)) for k, v in kwargs.items())))
        if key not in cache:
            with torch.no_grad():
                cache[key] = original(*args, **kwargs).detach().clone()
        return cache[key]

    return made


def attention(self, query, key, value, key_padding_mask=None, need_weights=True, attn_mask=None,
              average_attn_weights=True, is_causal=False):
    assert self.batch_first and key_padding_mask is None and attn_mask is None
    embed, heads = self.embed_dim, self.num_heads
    size = embed // heads
    weight, bias = self.in_proj_weight, self.in_proj_bias
    q = torch.nn.functional.linear(query, weight[:embed], bias[:embed])
    k = torch.nn.functional.linear(key, weight[embed:2 * embed], bias[embed:2 * embed])
    v = torch.nn.functional.linear(value, weight[2 * embed:], bias[2 * embed:])
    q = q.reshape(1, -1, heads, size).transpose(1, 2)
    k = k.reshape(1, -1, heads, size).transpose(1, 2)
    v = v.reshape(1, -1, heads, size).transpose(1, 2)
    scores = torch.softmax(torch.matmul(q, k.transpose(2, 3)) * (1.0 / size ** 0.5), dim=-1)
    out = torch.matmul(scores, v).transpose(1, 2).reshape(1, -1, embed)
    return self.out_proj(out), None


torch.nn.MultiheadAttention.forward = attention
transformer.create_sin_embedding = fixed(transformer.create_sin_embedding)
transformer.create_2d_sin_embedding = fixed(transformer.create_2d_sin_embedding)


def window():
    n = np.arange(FFT)
    return (0.5 - 0.5 * np.cos(2 * np.pi * n / FFT)).astype(np.float64)


def padded(signal):
    tail = PAD + FRAMES * HOP - LENGTH
    return np.concatenate([signal[:, 1:PAD + 1][:, ::-1], signal, signal[:, -tail - 1:-1][:, ::-1]], axis=1)


def spec(signal):
    x = padded(signal.astype(np.float64))
    w = window()
    out = np.zeros((4, BINS, FRAMES))
    for g in range(FRAMES):
        for c in range(2):
            z = np.fft.rfft(x[c, g * HOP:g * HOP + FFT] * w)[:BINS] / np.sqrt(FFT)
            out[2 * c] [:, g] = z.real
            out[2 * c + 1][:, g] = z.imag
    out[1, 0, :] = 0
    out[3, 0, :] = 0
    return out


def ispec(values):
    w = window()
    y = np.zeros((2, PAD + FRAMES * HOP + FFT))
    for g in range(FRAMES):
        for c in range(2):
            z = np.zeros(FFT // 2 + 1, dtype=complex)
            z[:BINS] = values[2 * c, :, g] + 1j * values[2 * c + 1, :, g]
            z[0] = z[0].real
            y[c, g * HOP:g * HOP + FFT] += np.fft.irfft(z, FFT) * np.sqrt(FFT) * w
    return y[:, PAD:PAD + LENGTH] / 1.5


def check(model, core):
    rng = np.random.default_rng(1)
    import musdb
    track = musdb.DB(root=sys.argv[2], subsets="test")[0]
    mix = np.zeros((2, LENGTH), np.float32)
    clip = track.audio.T[:, :LENGTH].astype(np.float32)
    mix[:, :clip.shape[1]] = clip
    with torch.no_grad():
        reference = model(torch.from_numpy(mix)[None])[0, model.sources.index("vocals")].numpy()
        z = model._spec(torch.from_numpy(mix)[None])
        mine = spec(mix)
        theirs = model._magnitude(z)[0].numpy()
        print("spectrogram gap", np.abs(mine - theirs).max(), "of", np.abs(theirs).max())
        x, xt = core(torch.from_numpy(mix)[None], torch.from_numpy(mine.astype(np.float32))[None])
    vocals = ispec(x[0].numpy().astype(np.float64)) + xt[0].numpy()
    gap = np.abs(vocals - reference).max()
    print("vocals gap", gap, "of", np.abs(reference).max())
    return gap


def main():
    model = get_model("htdemucs").models[0].eval()
    core = Core(model).eval()
    if len(sys.argv) > 2:
        assert check(model, core) < 1e-3
    import coremltools as ct
    example = (torch.zeros(1, 2, LENGTH), torch.zeros(1, 4, BINS, FRAMES))
    with torch.no_grad():
        core(*example)
        exported = torch.export.export(core, example, strict=False).run_decompositions({})
    converted = ct.convert(
        exported,
        outputs=[ct.TensorType(name="vocalsSpec"), ct.TensorType(name="vocalsWave")],
        minimum_deployment_target=ct.target.iOS18,
        compute_precision=ct.precision.FLOAT16,
    )
    quantize = ct.optimize.coreml.OptimizationConfig(global_config=ct.optimize.coreml.OpLinearQuantizerConfig(
        mode="linear_symmetric", granularity="per_channel", weight_threshold=2048))
    converted = ct.optimize.coreml.linear_quantize_weights(converted, config=quantize)
    converted.short_description = "HTDemucs vocals (MIT, facebookresearch/demucs), frequency and time branches, 8-bit weights; STFT done by the app"
    converted.save(sys.argv[1])


if __name__ == "__main__":
    main()
