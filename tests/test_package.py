import hashlib
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class PackageTest(unittest.TestCase):
    def test_installer_is_current_and_reproducible(self):
        target = ROOT / 'Installer.luau'
        before = hashlib.sha256(target.read_bytes()).digest()
        subprocess.run(['python3', 'build.py'], cwd=ROOT, check=True)
        self.assertEqual(before, hashlib.sha256(target.read_bytes()).digest())
        installer = target.read_text(encoding='utf-8')
        for path in (ROOT / 'src').glob('*.luau'):
            self.assertIn(path.read_text(encoding='utf-8'), installer)

    def test_hide_has_independent_exit_and_restoration(self):
        client = (ROOT / 'src/Client.client.luau').read_text(encoding='utf-8')
        server = (ROOT / 'src/Server.server.luau').read_text(encoding='utf-8')
        self.assertIn("Enum.KeyCode.X", client)
        self.assertIn("exitButton.Activated", client)
        self.assertIn('record.visibility[item]=item.Transparency', server)
        self.assertIn('object.Transparency=transparency', server)
        self.assertIn('record.root.Anchored=false', server)

if __name__ == '__main__':
    unittest.main()
