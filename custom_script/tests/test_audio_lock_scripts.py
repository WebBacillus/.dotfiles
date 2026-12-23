"""Run with: python3 -m unittest discover -s custom_script/tests -v."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]


class DesktopScriptsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.home = Path(self.tmp.name)
        self.bin = self.home / "bin"
        self.bin.mkdir()
        self.log = self.home / "events"
        self.env = dict(os.environ, HOME=str(self.home),
                        XDG_RUNTIME_DIR=str(self.home), EVENTS=str(self.log),
                        PATH=f"{self.bin}:{os.environ['PATH']}")
        self.command("loginctl", '#!/bin/sh\nprintf "lock\\n" >> "$EVENTS"\n')
        weather = self.home / ".config/hypr/UserScripts/WeatherWrap.sh"
        weather.parent.mkdir(parents=True)
        weather.write_text('#!/bin/sh\nprintf "weather\\n" >> "$EVENTS"\n')
        sounds = self.home / ".config/hypr/scripts/Sounds.sh"
        sounds.parent.mkdir(parents=True)
        sounds.write_text("#!/bin/sh\nexit 0\n")
        sounds.chmod(0o755)
        self.command("pamixer", '#!/bin/sh\ncase "$*" in\n*--get-mute*) echo false;;\n*--get-volume*) echo 70;;\nesac\n')
        self.command("notify-send", '''#!/usr/bin/env python3
import json, os, sys
from pathlib import Path
args = sys.argv[1:]
r = args[args.index('-r') + 1] if '-r' in args else '0'
p = Path(os.environ['EVENTS'])
with p.open('a') as f:
    f.write(json.dumps({'replace': r, 'args': args}) + '\\n')
print(r if r != '0' else str(100 + len(p.read_text().splitlines())))
''')

    def command(self, name, text):
        path = self.bin / name
        path.write_text(text)
        path.chmod(0o755)

    def run_script(self, name, *args):
        subprocess.run(["bash", str(ROOT / "hypr/scripts" / name), *args],
                       env=self.env, check=True, capture_output=True, timeout=5)

    def events(self):
        return [json.loads(line) for line in self.log.read_text().splitlines()]

    def test_lock_does_not_wait_for_weather(self):
        self.run_script("LockScreen.sh")
        self.assertEqual(self.log.read_text(), "lock\n")

    def test_volume_steps_and_mute_replace_previous_notification(self):
        for arg in ("--dec", "--dec", "--toggle"):
            self.run_script("Volume.sh", arg)
        self.assertEqual([e['replace'] for e in self.events()], ['0', '101', '101'])

    def test_microphone_has_separate_replacement_slot(self):
        for arg in ("--dec", "--mic-dec", "--toggle-mic", "--inc"):
            self.run_script("Volume.sh", arg)
        self.assertEqual([e['replace'] for e in self.events()], ['0', '0', '102', '101'])


if __name__ == "__main__":
    unittest.main()
