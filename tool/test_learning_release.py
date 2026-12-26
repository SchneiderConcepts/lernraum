import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import check_learning_release as audit


class LearningReleaseTest(unittest.TestCase):
    def test_blind_export_and_preservation(self):
        rows = list(audit.inventory())
        self.assertEqual(len({r['ID'] for r in rows}), 400)
        with tempfile.TemporaryDirectory() as output:
            folder = Path(output)
            audit.export(rows, folder)
            first = (folder / 'aufgaben.csv').read_text(encoding='utf-8-sig')
            self.assertNotIn('Schlüssel', first)
            self.assertNotIn('Rückmeldung', first)
            self.assertIn('Schlüssel', (folder / 'abgleich.csv').read_text(encoding='utf-8-sig'))
            with self.assertRaises(FileExistsError):
                audit.export(rows, folder)

    def test_broken_practice_reference_and_bridge(self):
        load = audit.load
        for file in ('practice/math', 'paths/bridges'):
            data = load(file)
            if file == 'practice/math':
                data['M1.01'][0]['sourceTask'] = -1
            else:
                data['M1.01']['route'] = 'M1.01/0'
            with patch.object(audit, 'load', lambda name, root: data if name == file else load(name)):
                with self.assertRaisesRegex(ValueError, 'M1.01'):
                    list(audit.inventory())
