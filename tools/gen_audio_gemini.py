"""
Generate German audio for DeutschLern with Gemini TTS (Google AI Studio API key).
Standard library only. Needs ffmpeg on PATH to write MP3 files.

Resumable: files that already exist are skipped. When the free quota runs out
(HTTP 429) or --max is reached, the script stops cleanly. Run it again later
(after the quota resets) and it continues where it stopped.

Setup (once):
  1. Open Google AI Studio, create an API key, and copy it.
  2. Install ffmpeg and make sure `ffmpeg -version` works in a terminal.

Run (Windows PowerShell):
  $env:GEMINI_API_KEY="YOUR_KEY"
  python gen_audio_gemini.py --data assets/data --out assets/audio --max 300

Run (Mac/Linux):
  export GEMINI_API_KEY="YOUR_KEY"
  python3 gen_audio_gemini.py --data assets/data --out assets/audio --max 300

Check the exact model name in AI Studio and pass it with --model if it differs.
"""
import argparse, base64, glob, json, os, re, subprocess, sys, time
import urllib.error, urllib.request

parser = argparse.ArgumentParser()
parser.add_argument('--data', required=True, help='folder with the unit JSON files')
parser.add_argument('--out', required=True, help='output folder for MP3 files')
parser.add_argument('--max', type=int, default=300, help='max API calls per run')
parser.add_argument('--model', default='gemini-2.5-flash-preview-tts')
parser.add_argument('--voice-male', default='Puck')
parser.add_argument('--voice-female', default='Kore')
parser.add_argument('--pause', type=float, default=1.0, help='seconds between calls')
args = parser.parse_args()

KEY = os.environ.get('GEMINI_API_KEY')
if not KEY:
    sys.exit('Set the GEMINI_API_KEY environment variable first.')

URL = f'https://generativelanguage.googleapis.com/v1beta/models/{args.model}:generateContent'
os.makedirs(args.out, exist_ok=True)
calls = 0
written = 0


class Stop(Exception):
    pass


def tts(text, voice):
    """Return (pcm_bytes, sample_rate) for one sentence or paragraph."""
    global calls
    if calls >= args.max:
        raise Stop(f'reached --max {args.max} for this run')
    body = json.dumps({
        'contents': [{'parts': [{'text': text}]}],
        'generationConfig': {
            'responseModalities': ['AUDIO'],
            'speechConfig': {'voiceConfig': {'prebuiltVoiceConfig': {'voiceName': voice}}},
        },
    }).encode('utf-8')
    req = urllib.request.Request(URL, data=body, headers={
        'Content-Type': 'application/json',
        'x-goog-api-key': KEY,
    })
    calls += 1
    try:
        with urllib.request.urlopen(req, timeout=180) as r:
            data = json.load(r)
    except urllib.error.HTTPError as e:
        if e.code == 429:
            raise Stop('quota exhausted (HTTP 429). Run again after it resets.')
        raise
    inline = data['candidates'][0]['content']['parts'][0]['inlineData']
    pcm = base64.b64decode(inline['data'])
    m = re.search(r'rate=(\d+)', inline.get('mimeType', ''))
    rate = int(m.group(1)) if m else 24000
    time.sleep(args.pause)
    return pcm, rate


def to_mp3(pcm, rate, path):
    """Encode raw 16-bit mono PCM to a small MP3 with ffmpeg."""
    cmd = ['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(rate),
           '-ac', '1', '-i', '-', '-codec:a', 'libmp3lame', '-b:a', '40k', path]
    subprocess.run(cmd, input=pcm, check=True)


def silence(rate, seconds=0.4):
    return b'\x00\x00' * int(rate * seconds)


try:
    for path in sorted(glob.glob(os.path.join(args.data, '*.json'))):
        name = os.path.basename(path)[:-5]
        if 'grammar' in name:
            continue
        j = json.load(open(path, encoding='utf-8'))
        if 'words' not in j:
            continue

        # Hören: dialogues alternate male/female voices; monologues use the male voice.
        out_hoeren = os.path.join(args.out, f'hoeren_{name}.mp3')
        if 'hoeren' in j and not os.path.exists(out_hoeren):
            speakers, chunks, rate = [], [], 24000
            for s in j['hoeren']['segments']:
                spk = s['s']
                if spk not in speakers:
                    speakers.append(spk)
                voice = args.voice_male if speakers.index(spk) % 2 == 0 else args.voice_female
                pcm, rate = tts(s['t'], voice)
                chunks.append(pcm)
                chunks.append(silence(rate))
            to_mp3(b''.join(chunks), rate, out_hoeren)
            written += 1
            print('hoeren', name, flush=True)
        elif 'reading' in j and 'hoeren' not in j and not os.path.exists(out_hoeren):
            pcm, rate = tts(j['reading']['text'], args.voice_male)
            to_mp3(pcm, rate, out_hoeren)
            written += 1
            print('reading', name, flush=True)

        # Sprechen: same unique-example order as the app (SpeakingScreen._items).
        seen = []
        for w in j['words']:
            ex = w.get('example', '')
            if ex and ex not in seen:
                seen.append(ex)
        for i, ex in enumerate(seen):
            out_ex = os.path.join(args.out, f'ex_{name}_{i}.mp3')
            if os.path.exists(out_ex):
                continue
            pcm, rate = tts(ex, args.voice_male)
            to_mp3(pcm, rate, out_ex)
            written += 1
        print('done', name, flush=True)
except Stop as e:
    print('STOPPED:', e)
    print('Files written this run:', written, '| API calls:', calls)
    print('Run the same command again later; existing files are skipped.')
    sys.exit(0)

print('All files written this run:', written, '| API calls:', calls)
