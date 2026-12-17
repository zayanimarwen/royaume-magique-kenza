import parselmouth, sys, json, os, subprocess, numpy as np
from parselmouth.praat import call
raw, out = sys.argv[1], sys.argv[2]
# id: (personnage, source, formant_ratio, pitch_median(0=keep), range_factor, duration_factor, label)
C = json.load(open(sys.argv[3]))
os.makedirs(out, exist_ok=True)
for cid, (who, src, fr, pm, rf, df, label) in C.items():
    s = parselmouth.Sound(f'{raw}/{src}__{who}.wav')
    if fr != 1 or pm or rf != 1 or df != 1:
        floor, ceil = (60, 300) if src in ('tom','pierre','gilles','css10','miro','mms') else (100, 500)
        s = call(s, "Change gender", floor, ceil, fr, pm, rf, df)
    s.scale_peak(0.89)
    wav = f'/tmp/{cid}.wav'; s.save(wav, 'WAV')
    subprocess.run(['ffmpeg','-v','error','-y','-i',wav,'-ar','22050','-ac','1','-b:a','64k',f'{out}/{cid}.mp3'],check=True)
    p = s.to_pitch(pitch_floor=70, pitch_ceiling=600).selected_array['frequency']; p = p[p>0]
    print(f'{cid:28s} {label:60s} f0 {np.median(p):4.0f} Hz')
