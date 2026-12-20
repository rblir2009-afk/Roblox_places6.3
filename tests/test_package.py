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

    def test_hud_and_animation_packaged(self):
        client = (ROOT / 'src/Client.client.luau').read_text(encoding='utf-8')
        animation = (ROOT / 'src/Animation.client.luau').read_text(encoding='utf-8')
        installer = (ROOT / 'Installer.luau').read_text(encoding='utf-8')
        self.assertIn("makeCard(other)", client)
        self.assertIn("GetAttribute('Completed')", client)
        self.assertIn('RunService.PreSimulation', animation)
        self.assertIn("'SilenceAnimation'".replace("'", '"'), installer)

    def test_combat_and_repair_wiring(self):
        server = (ROOT / 'src/Server.server.luau').read_text(encoding='utf-8')
        monster = (ROOT / 'src/Monster.luau').read_text(encoding='utf-8')
        self.assertIn('attacker~=killer', server)
        self.assertIn('workspace:Raycast(root.Position,delta,params)', server)
        self.assertIn("player:SetAttribute('Status','Downed')", server)
        self.assertIn('guardedPrompt(pr,function(helper)', server)
        self.assertIn('Config.RepairSegments', server)
        self.assertIn("emit('attack',nearest)", monster)

if __name__ == '__main__':
    unittest.main()
