import os, subprocess, json

files = sorted(os.listdir('scratch_sfx'))
for f in files:
    if f.endswith('.wav'):
        p = os.path.join('scratch_sfx', f)
        res = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration,size', '-of', 'json', p], stdout=subprocess.PIPE, text=True)
        d = json.loads(res.stdout)['format']
        dur = float(d['duration'])
        print(f"{f:15} | duration={dur:5.2f}s | size={int(d['size'])/1024:6.1f} KB")
