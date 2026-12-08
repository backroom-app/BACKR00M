import torch, torch.nn as nn, torch.nn.functional as F, coremltools as ct, openunmix, sys
FR, CH, BINS = 256, 2, 2049
m = openunmix.umxhq_spec(targets=["vocals"], device="cpu", pretrained=True)["vocals"].eval()
class Mask(nn.Module):
    def __init__(s, m):
        super().__init__(); s.m = m
    def forward(s, x):
        m = s.m
        x = x.permute(3, 0, 1, 2)
        x = x[..., : m.nb_bins]
        x = (x + m.input_mean) * m.input_scale
        x = m.fc1(x.reshape(FR, CH * m.nb_bins))
        x = m.bn1(x)
        x = torch.tanh(x.reshape(FR, 1, m.hidden_size))
        out, _ = m.lstm(x)
        x = torch.cat([x, out], -1)
        x = F.relu(m.bn2(m.fc2(x.reshape(FR, -1))))
        x = m.bn3(m.fc3(x))
        x = x.reshape(FR, 1, CH, BINS) * m.output_scale + m.output_mean
        return F.relu(x).permute(1, 2, 3, 0)
w = Mask(m).eval()
x = torch.rand(1, CH, BINS, FR) * 2
with torch.no_grad():
    ref = m(x); mine = w(x) * x
    print("wrapper matches original:", float((ref - mine).abs().max()))
    traced = torch.jit.trace(w, x)
ml = ct.convert(traced, inputs=[ct.TensorType(name="mix", shape=x.shape)], outputs=[ct.TensorType(name="mask")],
                convert_to="mlprogram", compute_precision=ct.precision.FLOAT16, minimum_deployment_target=ct.target.iOS17)
ml.short_description = "Open-Unmix UMX-HQ vocals mask (MIT). Input mix: stereo magnitude spectrogram [1,2,2049,256], 4096 FFT, hop 1024, Hann, 44.1 kHz. Output mask: vocals = mask * mix (clamp 0...1)."
ml.license = "MIT. Open-Unmix (Stoter, Uhlich, Liutkus, Mitsufuji 2019), weights zenodo.org/records/3370489"
ml.save(sys.argv[1]); print("saved")
