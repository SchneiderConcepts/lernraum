import copy
import hashlib
import unittest
from urllib.error import URLError

from check_curriculum import check, inspect_html, TEXT_ID, ELI_ID, validate_update


ELI = '/eli/bgbl/1963/134/ANL1/NOR40271469'


def page(body, chrome='Date'):
    return (f'<html><header>{chrome}</header>'
            f'<div id="{TEXT_ID}"><h3>Text</h3><div>{body}</div></div>'
            f'<a id="{ELI_ID}" href="{ELI}">ELI</a></html>')


class CurriculumCheckTest(unittest.TestCase):
    def setUp(self):
        self.html = page('<p>Anlage A: Größen</p>')
        self.source = {
            'id': 'annex',
            'part': 'ANL1',
            'url': 'https://ris.bka.gv.at/test',
            'minimumCharacters': 10,
            'markers': ['Anlage A'],
            'baseline': {
                'eli': 'https://ris.bka.gv.at' + ELI,
                'sha256': hashlib.sha256('Text Anlage A: Größen'.encode()).hexdigest(),
            },
        }

    def test_hash_ignores_chrome_spacing_entities_and_unicode_variants(self):
        changed_markup = page('<p>Anlage&nbsp;A: Gro\u0308ßen</p>', chrome='New date')
        self.assertEqual(inspect_html(self.html, self.source), inspect_html(changed_markup, self.source))
        self.assertEqual(check(self.source, lambda _: changed_markup)['status'], 'UNCHANGED')

    def test_changed_text_or_version_requires_review(self):
        for changed in (
            page('<p>Anlage A: Ebene und Raum</p>'),
            self.html.replace('NOR40271469', 'NOR49999999'),
        ):
            self.assertEqual(check(self.source, lambda _: changed)['status'], 'PENDING_REVIEW')

    def test_layout_and_source_errors_are_not_successes(self):
        malformed = self.html.replace(TEXT_ID, 'unknownContainer')
        self.assertEqual(check(self.source, lambda _: malformed)['status'], 'VALIDATION_FAILED')

        def unavailable(_):
            raise URLError('Network unreachable')

        self.assertEqual(check(self.source, unavailable)['status'], 'SOURCE_UNAVAILABLE')

    def test_baseline_changes_require_new_catalog_revision(self):
        previous = {'review': {'catalogRevision': 1}, 'sources': [self.source]}
        changed = copy.deepcopy(previous)
        changed['sources'][0]['baseline']['sha256'] = 'updated'
        with self.assertRaises(ValueError):
            validate_update(previous, changed)
        changed['review']['catalogRevision'] = 2
        validate_update(previous, changed)


if __name__ == '__main__':
    unittest.main()
