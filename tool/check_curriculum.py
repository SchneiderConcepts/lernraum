"""Read-only comparison of current Austrian primary curriculum documents."""

import argparse
from datetime import datetime, timezone
import hashlib
from html.parser import HTMLParser
import json
from pathlib import Path
import re
import sys
import unicodedata
from urllib.error import URLError
from urllib.parse import urlparse
from urllib.request import build_opener, HTTPRedirectHandler, Request


ROOT = Path(__file__).resolve().parents[1]
BASELINE = ROOT / 'tool/curriculum_baseline.json'
MAX_BYTES = 8 * 1024 * 1024
TEXT_ID = 'MainContent_DocumentRepeater_BundesnormenDocumentData_0_TextContainer_0'
ELI_ID = 'MainContent_DocumentRepeater_BundesnormenDocumentData_0_EliLink_0'
BLOCKS = {'p', 'div', 'br', 'li', 'td', 'th', 'tr', 'h3', 'h4', 'h5', 'h6'}


class RisDocument(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.depth = 0
        self.matches = 0
        self.eli = None
        self.parts = []
        self.table_depth = 0

    def handle_starttag(self, tag, attributes):
        attributes = dict(attributes)
        if attributes.get('id') == ELI_ID and tag == 'a':
            self.eli = attributes.get('href')
        if tag == 'div':
            if attributes.get('id') == TEXT_ID:
                self.matches += 1
                self.depth = 1
            elif self.depth:
                self.depth += 1
        if not self.depth:
            return
        if tag == 'table':
            self.table_depth += 1
            self.parts.append(' <table> ')
        elif tag in {'tr', 'th', 'td'} and self.table_depth:
            self.parts.append(f' <{tag}> ')
        elif tag in BLOCKS:
            self.parts.append(' ')
        elif tag == 'img':
            self.parts.append(f" [Bild: {attributes.get('src', '')} {attributes.get('alt', '')}] ")

    def handle_endtag(self, tag):
        if not self.depth:
            return
        if tag == 'table':
            self.table_depth -= 1
            self.parts.append(' </table> ')
        elif tag in BLOCKS:
            self.parts.append(' ')
        if tag == 'div':
            self.depth -= 1

    def handle_data(self, data):
        if self.depth:
            self.parts.append(data)


def inspect_html(html, source):
    document = RisDocument()
    document.feed(html)
    document.close()
    normalized = ' '.join(unicodedata.normalize('NFC', ''.join(document.parts)).split())
    expected_eli = r'/eli/bgbl/1963/134/' + re.escape(source['part']) + r'/NOR[0-9]+'
    if (document.matches != 1 or document.depth or document.table_depth or
            not re.fullmatch(expected_eli, document.eli or '') or
            len(normalized) < source['minimumCharacters'] or
            any(marker not in normalized for marker in source['markers'])):
        raise ValueError('RIS document content or format did not match the expected source')
    return {
        'eli': 'https://ris.bka.gv.at' + document.eli,
        'sha256': hashlib.sha256(normalized.encode('utf-8')).hexdigest(),
        'characters': len(normalized),
    }


def trusted_url(url):
    parsed = urlparse(url)
    return parsed.scheme == 'https' and parsed.netloc in {'ris.bka.gv.at', 'www.ris.bka.gv.at'}


class RisRedirects(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        if not trusted_url(newurl):
            raise ValueError('Unexpected redirect outside the official RIS hosts')
        return super().redirect_request(req, fp, code, msg, headers, newurl)


def fetch(url):
    if not trusted_url(url):
        raise ValueError('Unexpected RIS URL')
    request = Request(url, headers={'User-Agent': 'Lernraum curriculum monitoring/1.0'})
    with build_opener(RisRedirects()).open(request, timeout=30) as response:
        if response.headers.get_content_type() != 'text/html':
            raise ValueError('Unexpected RIS response content type')
        payload = response.read(MAX_BYTES + 1)
        if len(payload) > MAX_BYTES:
            raise ValueError('RIS response exceeds size limit')
        return payload.decode(response.headers.get_content_charset() or 'utf-8')


def check(source, fetch_html=fetch):
    result = {'id': source['id'], 'url': source['url'], 'baseline': source['baseline']}
    try:
        observed = inspect_html(fetch_html(source['url']), source)
    except (OSError, URLError) as error:
        return {**result, 'status': 'SOURCE_UNAVAILABLE', 'error': str(error)}
    except (ValueError, LookupError) as error:
        return {**result, 'status': 'VALIDATION_FAILED', 'error': str(error)}
    baseline = source['baseline']
    unchanged = all(observed[key] == baseline[key] for key in ('eli', 'sha256'))
    return {**result, 'status': 'UNCHANGED' if unchanged else 'PENDING_REVIEW', 'observed': observed}


def validate_review(baseline, catalog_path):
    catalog_bytes = catalog_path.read_bytes()
    catalog = json.loads(catalog_bytes)
    review = baseline['review']
    if (baseline['normalizationVersion'] != 1 or
            catalog['revision'] != review['catalogRevision'] or
            hashlib.sha256(catalog_bytes).hexdigest() != review['catalogSha256'] or
            catalog['reviewStatus'] != review['status']):
        raise ValueError('Curriculum baseline and catalog review record disagree')
    expected_sources = {source['id']: source['baseline']['eli'] for source in baseline['sources']}
    catalog_sources = {source['id']: source['url'] for source in catalog['sources']}
    if any(catalog_sources.get(source_id) != url for source_id, url in expected_sources.items()):
        raise ValueError('Catalog references differ from the monitored RIS baseline')
    if review['status'] == 'pending' and review['catalogRevision'] == 1:
        return
    if (review['status'] != 'approved' or
            any(not review.get(key) for key in ('reviewer', 'reviewedAt', 'reference', 'scope')) or
            review.get('sourceSha256') != {
                source['id']: source['baseline']['sha256'] for source in baseline['sources']
            }):
        raise ValueError('An updated source or catalog requires a bound review record')
    datetime.fromisoformat(review['reviewedAt'])



def validate_update(previous, current):
    if previous != current and current['review']['catalogRevision'] <= previous['review']['catalogRevision']:
        raise ValueError('A baseline or review change must increase the catalog revision')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path)
    parser.add_argument('--validate-only', action='store_true')
    parser.add_argument('--previous-baseline', type=Path)
    args = parser.parse_args()
    report = {'checkedAt': datetime.now(timezone.utc).isoformat()}
    try:
        baseline = json.loads(BASELINE.read_text(encoding='utf-8'))
        validate_review(baseline, ROOT / 'assets/knowledge/catalog.json')
        if args.previous_baseline:
            previous = json.loads(args.previous_baseline.read_text(encoding='utf-8'))
            validate_update(previous, baseline)
        if args.validate_only:
            return 0
        sources = [check(source) for source in baseline['sources']]
        unchanged = all(source['status'] == 'UNCHANGED' for source in sources)
        report.update(
            status='UNCHANGED' if unchanged else 'CHECK_REQUIRES_ATTENTION',
            normalizationVersion=baseline['normalizationVersion'],
            review=baseline['review'],
            sources=sources,
        )
    except (OSError, ValueError, KeyError, TypeError) as error:
        unchanged = False
        report.update(status='PIPELINE_FAILED', error=str(error))
    encoded = json.dumps(report, ensure_ascii=False, indent=2) + '\n'
    if args.output:
        args.output.write_text(encoded, encoding='utf-8')
    print(encoded, end='')
    return 0 if unchanged else 1


if __name__ == '__main__':
    sys.exit(main())
