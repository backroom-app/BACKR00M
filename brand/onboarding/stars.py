import subprocess
import sys
cmd = ["magick", sys.argv[1], "-crop", "1000x500+0+0", "+repage", "-colorspace", "gray", "-gaussian-blur", "0x0.6", "(", "+clone", "-statistic", "median", "9x9", ")", "-compose", "minus_src", "-composite", "-depth", "8", "gray:-"]
raw = subprocess.run(cmd, capture_output=True, check=True).stdout
W, H = 1000, 500
assert len(raw) == W * H
seen = bytearray(W * H)
found = []
for start in sorted(range(W * H), key=lambda i: -raw[i]):
    peak = raw[start]
    if peak < 22:
        break
    if seen[start]:
        continue
    y, x = divmod(start, W)
    stack, cells = [start], []
    seen[start] = 1
    while stack:
        i = stack.pop()
        cells.append(i)
        cy, cx = divmod(i, W)
        for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
            j = ny * W + nx
            if 0 <= nx < W and 0 <= ny < H and not seen[j] and raw[j] >= max(14, peak * 0.5) and abs(nx - x) < 5 and abs(ny - y) < 5:
                seen[j] = 1
                stack.append(j)
    if 365 < x < 590 and 250 < y:
        continue
    total = sum(raw[i] for i in cells)
    sx = sum((i % W) * raw[i] for i in cells) / total + 0.5
    sy = sum((i // W) * raw[i] for i in cells) / total + 0.5
    found.append((sx, sy, peak / 255, len(cells)))
with open("stars.txt", "w") as f:
    for s in found:
        f.write("%.2f %.2f %.3f %d\n" % s)
bands = [sum(1 for s in found if a <= s[1] < a + 100) for a in range(0, 500, 100)]
print(len(found), bands, sum(1 for s in found if s[2] > 0.25))
