import json, os, sys, numpy as np, soundfile as sf
P=os.path.expanduser('~/piper')
def pv(d,f,**k): return dict(engine='piper',model=f'{P}/{d}/{f}.onnx',**k)
V={
 'siwis':pv('vits-piper-fr_FR-siwis-medium','fr_FR-siwis-medium'),
 'jessica':pv('vits-piper-fr_FR-upmc-medium','fr_FR-upmc-medium',spk=0),
 'pierre':pv('vits-piper-fr_FR-upmc-medium','fr_FR-upmc-medium',spk=1),
 'tom':pv('vits-piper-fr_FR-tom-medium','fr_FR-tom-medium'),
 'gilles':pv('vits-piper-fr_FR-gilles-low','fr_FR-gilles-low'),
 'miro':pv('vits-piper-fr_FR-miro-high','fr_FR-miro-high',ls=0.8),
 'css10':dict(engine='sherpa',model=f'{P}/vits-coqui-fr-css10/model.onnx',tokens=f'{P}/vits-coqui-fr-css10/tokens.txt'),
 'mms':dict(engine='sherpa',model=f'{P}/vits-mms-fra/model.onnx',tokens=f'{P}/vits-mms-fra/tokens.txt'),
}
T=json.load(open(sys.argv[1])); out=sys.argv[2]
only=sys.argv[3].split(',') if len(sys.argv)>3 else list(V)
for name in only:
    c=V[name]
    if c['engine']=='piper':
        import onnxruntime
        from piper_tts import PiperVoice, SynthesisConfig
        from piper_tts.config import PiperConfig
        cfg=PiperConfig.from_dict(json.load(open(c['model']+'.json')))
        v=PiperVoice(config=cfg,session=onnxruntime.InferenceSession(c['model'],providers=['CPUExecutionProvider']))
        syn=SynthesisConfig(speaker_id=c.get('spk'),length_scale=c.get('ls',1.0))
        for k,t in T.items():
            x=np.concatenate([ch.audio_float_array for ch in v.synthesize(t,syn)])
            sf.write(f'{out}/{name}__{k}.wav',x,cfg.sample_rate)
    else:
        import sherpa_onnx
        vc=sherpa_onnx.OfflineTtsVitsModelConfig(model=c['model'],tokens=c['tokens'])
        tts=sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(vits=vc,num_threads=4)))
        for k,t in T.items():
            tt=t.lower() if name=='mms' else t
            a=tts.generate(tt,sid=0,speed=1.0)
            sf.write(f'{out}/{name}__{k}.wav',np.array(a.samples),a.sample_rate)
    print(name,flush=True)
