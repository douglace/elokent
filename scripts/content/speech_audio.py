"""Prepare static speech packs. Without --generate this never calls ElevenLabs."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import urllib.request

ROOT = Path(__file__).resolve().parents[2]


def digest(data):
    return hashlib.sha256(data).hexdigest()


def sentences(content):
    text = re.sub(r"^>.*$|\[(?:respire|pause|silence|…)\]|\*", "", content, flags=re.M)
    text = " ".join(text.split())
    lines = re.split(r"(?<!\bM\.)(?<=[.!?…])\s+(?=[A-ZÀ-ÖØ-Þ«É])", text)

    # Les périodes historiques peuvent occuper un écran entier. Favoriser
    # les respirations naturelles sans changer le texte à synthétiser.
    return [part for line in lines for part in
            (re.split(r"(?<=[;!?]) +", line) if len(line) > 245 else [line])]


def generate(lines, voice, target):
    url = f"https://api.elevenlabs.io/v1/text-to-speech/{voice}/with-timestamps"
    req = urllib.request.Request(url, headers={
        "xi-api-key": os.environ["ELEVENLABS_API_KEY"], "Content-Type": "application/json"
    }, data=json.dumps({"text": " ".join(lines), "model_id": "eleven_multilingual_v2",
                        "language_code": "fr"}).encode())
    with urllib.request.urlopen(req, timeout=180) as response:
        result = json.load(response)
    # Retain the paid response privately before processing. Never retry automatically.
    target.write_text(json.dumps(result))


def timed(result, lines):
    timing = result["alignment"]
    if "".join(timing["characters"]) != " ".join(lines):
        raise ValueError("Alignement différent du texte demandé")
    starts = timing["character_start_times_seconds"]
    ends = timing["character_end_times_seconds"]
    offsets = []
    i = 0
    for line in lines:
        offsets.append([round(starts[i]*1000), round(ends[i+len(line)-1]*1000)])
        i += len(line)+1
    return base64.b64decode(result["audio_base64"]), offsets


def pack(speech, out, sources, voice=None):
    slug = speech["slug"]
    lines = sentences(speech["content"])
    folder = out / slug
    folder.mkdir(parents=True, exist_ok=True)
    def track(data, original):
        key = digest(data)
        (folder / (key+".mp3")).write_bytes(data)
        return {"original": original, "sha256": key}

    version = digest(speech["content"].encode())
    index = {"text": version}
    archive = sources / (slug+".mp3")
    original = None
    if archive.exists():
        info = json.loads((sources / (slug+".json")).read_text())
        if not info.get("source") or not info.get("license") or info.get("redistribution") is not True:
            raise ValueError("Source et droits de téléchargement à vérifier")
        original = track(archive.read_bytes(), True)
        original.update(source=info["source"], license=info["license"])
        index["listen"] = original
    if original and info.get("times") and info.get("text") == version:
        times = info["times"]
        index["practice"] = index.pop("listen")
    else:
        target = sources / f"{slug}-{version}.eleven.json"
        if not target.exists() and voice:
            generate(lines, voice, target)
        if not target.exists():
            print(f"{slug}: narration manquante")
            return False
        audio, times = timed(json.loads(target.read_text()), lines)
        index["practice"] = track(audio, False)
    if len(times) != len(lines):
        raise ValueError("Nombre de phrases incorrect")
    index["cues"] = []
    previous = 0
    for (start,end), line in zip(times,lines):
        if not previous <= start < end:
            raise ValueError("Repères incohérents")
        index["cues"].append([start,end,line])
        previous = end
    (folder / "index.json").write_text(json.dumps(index,ensure_ascii=False))
    return True


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sources",type=Path,required=True)
    parser.add_argument("--out",type=Path,required=True)
    parser.add_argument("--slug")
    parser.add_argument("--generate",metavar="VOICE_ID",help="Génération payante des pistes absentes")
    args=parser.parse_args()
    args.sources.mkdir(exist_ok=True,parents=True)
    selected=[s for s in json.loads((ROOT/"content/fr/speeches.json").read_text())
              if s.get("audio") and (not args.slug or args.slug==s["slug"])]
    if not selected:
        parser.error("Aucun discours sélectionné")
    n=sum(pack(s,args.out,args.sources,args.generate) for s in selected)
    print(f"{n}/{len(selected)} discours prêts")
    if n<len(selected):
        raise SystemExit(1)
