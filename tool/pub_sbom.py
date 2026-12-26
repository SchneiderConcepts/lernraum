"""Generate a CycloneDX SBOM from the locked Dart dependency graph."""

import json
import sys
from urllib.parse import quote


def generate(graph, sdk):
    packages = {package['name']: package for package in graph['packages']}
    root = packages[graph['root']]
    runtime = set()
    remaining = list(root['directDependencies'])
    while remaining:
        name = remaining.pop()
        if name not in runtime:
            runtime.add(name)
            remaining.extend(packages[name]['dependencies'])

    def reference(package):
        name = package['name']
        if package['source'] == 'hosted':
            return f"pkg:pub/{name}@{quote(package['version'], safe='')}"
        return f"{package['source']}:{name}"

    def component(package):
        return {
            'type': 'application' if package is root else 'library',
            'bom-ref': reference(package),
            'name': package['name'],
            'version': package['version'],
        }

    components = []
    dependencies = []
    for name in sorted(packages):
        package = packages[name]
        entry = component(package)
        dependencies.append({
            'ref': entry['bom-ref'],
            'dependsOn': sorted(reference(packages[child]) for child in package['dependencies']),
        })
        if package is root:
            continue
        entry['scope'] = 'required' if name in runtime else 'excluded'
        if package['source'] == 'hosted':
            entry['purl'] = entry['bom-ref']
        components.append(entry)

    return {
        '$schema': 'https://cyclonedx.org/schema/bom-1.6.schema.json',
        'bomFormat': 'CycloneDX',
        'specVersion': '1.6',
        'version': 1,
        'metadata': {
            'component': component(root),
            'properties': [
                {'name': 'lernraum:flutter:version', 'value': sdk['frameworkVersion']},
                {'name': 'lernraum:flutter:revision', 'value': sdk['frameworkRevision']},
                {'name': 'lernraum:dart:version', 'value': sdk['dartSdkVersion']},
            ],
        },
        'components': components,
        'dependencies': dependencies,
    }


if __name__ == '__main__':
    with open(sys.argv[1], encoding='utf-8') as graph_file:
        with open(sys.argv[2], encoding='utf-8') as sdk_file:
            print(json.dumps(generate(json.load(graph_file), json.load(sdk_file)), indent=2))
