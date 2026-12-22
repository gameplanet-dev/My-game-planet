import wave
import numpy as np

def trim_and_save(input_path, output_path, start_sec, dur_sec, fade_out_sec=0.05, max_norm=0.9):
    with wave.open(input_path, 'rb') as w:
        sr = w.getframerate()
        channels = w.getnchannels()
        sampwidth = w.getsampwidth()
        frames = w.getnframes()
        data = np.frombuffer(w.readframes(frames), dtype=np.int16).reshape(-1, channels).astype(np.float64)

    s_idx = int(start_sec * sr)
    e_idx = min(s_idx + int(dur_sec * sr), len(data))
    chunk = data[s_idx:e_idx].copy()

    # Find first significant sound (skip silence at beginning)
    mono = np.abs(chunk).mean(axis=1)
    thresh = mono.max() * 0.05
    start_offset = 0
    for idx in range(len(mono)):
        if mono[idx] > thresh:
            start_offset = max(0, idx - int(0.005 * sr)) # 5ms pre-roll
            break
    chunk = chunk[start_offset:]

    # Apply fade out at end
    fade_frames = int(fade_out_sec * sr)
    if len(chunk) > fade_frames:
        fade = np.linspace(1.0, 0.0, fade_frames).reshape(-1, 1)
        chunk[-fade_frames:] *= fade

    # Normalize
    peak = np.abs(chunk).max()
    if peak > 0:
        chunk = chunk * (32767.0 * max_norm / peak)

    out_int16 = np.clip(chunk, -32768, 32767).astype(np.int16)
    with wave.open(output_path, 'wb') as out_w:
        out_w.setnchannels(channels)
        out_w.setsampwidth(sampwidth)
        out_w.setframerate(sr)
        out_w.writeframes(out_int16.tobytes())

    print(f"Exported {output_path}: duration={len(out_int16)/sr:.3f}s, channels={channels}")

# Correct: 83V8qHEUmQU.wav
trim_and_save("scratch_sfx/83V8qHEUmQU.wav", "scratch_sfx/answer_correct_new.wav", 0.0, 1.8, fade_out_sec=0.2)

# Wrong: -fw-kfKLpgQ.wav
trim_and_save("scratch_sfx/-fw-kfKLpgQ.wav", "scratch_sfx/answer_wrong_new.wav", 0.0, 1.5, fade_out_sec=0.2)

# Single Tick: laajKfUyVGM.wav
# Find first tick in the 10-second file
with wave.open("scratch_sfx/laajKfUyVGM.wav", 'rb') as w:
    sr = w.getframerate()
    frames = w.getnframes()
    data = np.frombuffer(w.readframes(frames), dtype=np.int16).reshape(-1, w.getnchannels())
mono = np.abs(data.astype(np.float64)).mean(axis=1)
# Find highest peak in first 2 seconds
peak_idx = np.argmax(mono[:sr * 2])
tick_start = max(0, peak_idx - int(0.005 * sr))
tick_dur = 0.12 # 120ms crisp tick
trim_and_save("scratch_sfx/laajKfUyVGM.wav", "scratch_sfx/timer_tick_new.wav", tick_start/sr, tick_dur, fade_out_sec=0.03)

# Eliminated: C4vnOWxiGUo.wav
trim_and_save("scratch_sfx/C4vnOWxiGUo.wav", "scratch_sfx/player_eliminated_new.wav", 0.0, 2.5, fade_out_sec=0.3)

# Round Start: wvTDOlUkQBw.wav (opening burst of jingle)
trim_and_save("scratch_sfx/wvTDOlUkQBw.wav", "scratch_sfx/round_start_new.wav", 0.0, 2.0, fade_out_sec=0.3)

# Round End: wvTDOlUkQBw.wav (cadence / resolve)
trim_and_save("scratch_sfx/wvTDOlUkQBw.wav", "scratch_sfx/round_end_new.wav", 2.2, 1.8, fade_out_sec=0.3)
