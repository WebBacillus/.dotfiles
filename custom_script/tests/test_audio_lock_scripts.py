"""Run with: python3 -m unittest discover -s custom_script/tests -v."""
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

    def command(self, name, text):
        path = self.bin / name
        path.write_text(text)
        path.chmod(0o755)

    def run_script(self, name, *args):
        subprocess.run(["bash", str(ROOT / "hypr/scripts" / name), *args],
                       env=self.env, check=True, capture_output=True, timeout=5)

    def test_lock_does_not_wait_for_weather(self):
        self.run_script("LockScreen.sh")
        self.assertEqual(self.log.read_text(), "lock\n")



if __name__ == "__main__":
    unittest.main()
