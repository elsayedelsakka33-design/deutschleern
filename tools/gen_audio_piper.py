"""
Generate natural German audio for DeutschLern with Piper (neural TTS, offline).

Run this on YOUR computer (it needs internet only once, to download voices).

Setup (once):
  pip install piper-tts
  Install ffmpeg (https://ffmpeg.org) and make sure `ffmpeg` works in a terminal.
  Only ONE voice is used (thorsten, male) to keep the download small.
Download this voice from
  https://huggingface.co/rhasspy/piper-voices/tree/main/de/de_DE
    - thorsten/high  -> de_DE-thorsten-high.onnx and de_DE-thorsten-high.onnx.json
  Put both files in a folder named "voices" next to this script.

Run:
  python gen_audio_piper.py --data path/to/assets/data --out path/to/assets/audio

It writes the same file names the app expects:
  hoeren_<unit>.mp3 and ex_<unit>_<n>.mp3
"""
import argparse, glob, json, os, subprocess, tempfile, wave
from piper import PiperVoice

parser = argparse.ArgumentParser()
parser.add_argument('--data', required=True)
parser.add_argument('--out', required=True)
parser.add_argument('--voices', default='voices')
args = parser.parse_args()

MALE = PiperVoice.load(os.path.join(args.voices, 'de_DE-thorsten-high.onnx'))
FEMALE = MALE  # single voice for everything
os.makedirs(args.out, exist_ok=True)
tmp = tempfile.mkdtemp()


def synth(voice, text, path):
    with wave.open(path, 'wb') as wf:
        if hasattr(voice, 'synthesize_wav'):
            voice.synthesize_wav(text, wf)
        else:
            voice.synthesize(text, wf)


def concat(parts, out_path, gap_s=0.5):
    frames, params = b'', None
    for p in parts:
        with wave.open(p) as w:
            if params is None:
                params = (w.getnchannels(), w.getsampwidth(), w.getframerate())
            frames += w.readframes(w.getnframes())
            frames += b'\x00' * int(gap_s * params[2]) * params[1] * params[0]
    with wave.open(out_path, 'wb') as w:
        w.setnchannels(params[0]); w.setsampwidth(params[1]); w.setframerate(params[2])
        w.writeframes(frames)


def to_mp3(wav, mp3):
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', wav,
                    '-codec:a', 'libmp3lame', '-b:a', '48k', mp3], check=True)


count = 0
for path in sorted(glob.glob(os.path.join(args.data, '*.json'))):
    name = os.path.basename(path)[:-5]
    if 'grammar' in name:
        continue
    j = json.load(open(path, encoding='utf8'))
    if 'words' not in j:
        continue

    # Hören: one voice for everything (dialogue turns are separated by pauses).
    if 'hoeren' in j:
        segs = [(s['s'], s['t']) for s in j['hoeren']['segments']]
    elif 'reading' in j:
        segs = [(None, j['reading']['text'])]
    else:
        segs = []
    if segs:
        speakers, parts = [], []
        for k, (spk, text) in enumerate(segs):
            if spk is None:
                voice = MALE
            else:
                if spk not in speakers:
                    speakers.append(spk)
                voice = MALE if speakers.index(spk) % 2 == 0 else FEMALE
            wav = os.path.join(tmp, f'h_{name}_{k}.wav')
            synth(voice, text, wav)
            parts.append(wav)
        full = os.path.join(tmp, f'hoeren_{name}.wav')
        concat(parts, full)
        to_mp3(full, os.path.join(args.out, f'hoeren_{name}.mp3'))
        count += 1

    # Sprechen: same unique-example order as the app.
    seen = []
    for w in j['words']:
        ex = w.get('example', '')
        if ex and ex not in seen:
            seen.append(ex)
    for i, ex in enumerate(seen):
        wav = os.path.join(tmp, 'ex.wav')
        synth(MALE, ex, wav)
        to_mp3(wav, os.path.join(args.out, f'ex_{name}_{i}.mp3'))
        count += 1
    print('done', name)

print('files written:', count)
