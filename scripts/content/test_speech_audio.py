"""Run with python3 -m unittest discover -s scripts/content."""
import base64
import json
import tempfile
import unittest
from pathlib import Path

from speech_audio import digest, pack, sentences


class SpeechAudioTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.out = self.root / "public"
        self.speech = {"slug": "test", "content":
                       "> [Ton : calme]\n\n[respire] **Bonjour**. […] [pause] À toi !"}
        self.version = digest(self.speech["content"].encode())
        self.lines = sentences(self.speech["content"])
        self.index = self.out / "test" / "index.json"

    def narration(self):
        text = " ".join(self.lines)
        result = {"audio_base64": base64.b64encode(b"audio").decode(),
                  "alignment": {"characters": list(text),
                                "character_start_times_seconds": [i/10 for i in range(len(text))],
                                "character_end_times_seconds": [(i+1)/10 for i in range(len(text))]}}
        (self.root / f"test-{self.version}.eleven.json").write_text(json.dumps(result))

    def archive(self, **metadata):
        (self.root / "test.mp3").write_bytes(b"archive")
        info = dict(source="test", license="test", redistribution=True)
        info.update(metadata)
        (self.root / "test.json").write_text(json.dumps(info))

    def build(self):
        self.assertTrue(pack(self.speech, self.out, self.root))
        return json.loads(self.index.read_text())

    def test_narration(self):
        self.narration()
        data = self.build()
        self.assertEqual(data["cues"], [[0, 800, "Bonjour."], [900, 1600, "À toi !"]])
        self.assertFalse(data["practice"]["original"])
        self.assertNotIn("listen", data)

    def test_distinct_archive(self):
        self.archive()
        self.narration()
        data = self.build()
        self.assertTrue(data["listen"]["original"])
        self.assertFalse(data["practice"]["original"])

    def test_matching_archive(self):
        self.archive(times=[[0, 500], [600, 980]], text=self.version)
        data = self.build()
        self.assertTrue(data["practice"]["original"])
        self.assertNotIn("listen", data)

    def test_refuse_unverified_archive(self):
        self.archive(redistribution=False)
        with self.assertRaises(ValueError):
            self.build()
        self.assertFalse(self.index.exists())
