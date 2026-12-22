import os, subprocess, json

dir_path = 'assets/audio/games/clash-of-geniuses'
files = sorted([f for f in os.listdir(dir_path) if f.endswith('.wav')])
for f in files:
    p = os.path.join(dir_path, f)
    cmd = ['ffprobe', '-v', 'error', '-show_entries', 'format=duration,size', '-of', 'json', p]
    res = subprocess.run(cmd, stdout=subprocess.PIPE, text=True)
    d = json.loads(res.stdout)['format']
    dur = float(d['duration'])
    sz = int(d['size']) / 1024
    print(f"{f:22} | {dur:5.2f}s | {sz:7.1f} KB")
