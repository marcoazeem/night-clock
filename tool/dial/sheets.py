# Packs movement.py's pictures into the app's assets/circuit/:
#   python3 sheets.py <render out dir> assets/circuit
# <out>/<finish>/{base,frame}.png become <finish>_<part>.webp; each wheel's
# frames become one sheet, 6 across. WebP at quality 92, alpha lossless.
import glob, os, sys
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageStat

src, dst = sys.argv[1], sys.argv[2]

def pack(job):
    finish, part = job
    d = f'{src}/{finish}'
    if part in ('base', 'frame'):
        im = Image.open(f'{d}/{part}.png')
    else:
        frames = [Image.open(f).convert('RGBA') for f in sorted(glob.glob(f'{d}/{part}_[0-9][0-9].png'))]
        # The GPU can hand back black frames when it's short of room: a wheel's
        # brightness hardly changes as it turns, so one that differs is bad.
        light = [ImageStat.Stat(f.convert('L'), f.getchannel('A')).mean[0] for f in frames]
        assert min(light) > 8 and max(light) < 1.3 * min(light), f'bad frame: {finish} {part} {light}'
        c = frames[0].width
        im = Image.new('RGBA', (6 * c, -(-len(frames) // 6) * c))
        for k, f in enumerate(frames):
            im.paste(f, (k % 6 * c, k // 6 * c))
    im.save(f'{dst}/{finish}_{part}.webp', quality=92, method=6)

if __name__ == '__main__':
    os.makedirs(dst, exist_ok=True)
    jobs = [(f, p) for f in sorted(os.listdir(src)) for p in ('base', 'A2', 'A1', 'C', 'B', 'frame', 'centre')]
    with ProcessPoolExecutor(4) as pool:
        list(pool.map(pack, jobs))
