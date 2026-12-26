"""Check authored Dart layer dependencies and native permission declarations."""

from pathlib import Path
import plistlib
import re
import sys
import xml.etree.ElementTree as ET


ROOT = Path(__file__).resolve().parents[1]
LIB = ROOT / 'lib'
DIRECTIVES = re.compile(r'^\s*(?:import|export|part)\s+([\'"][^;]+);', re.MULTILINE)
URIS = re.compile(r'''['"]([^'"]+)['"]''')
LAYERS = {
    'model': {'model'},
    'controller': {'controller', 'model', 'services', 'infrastructure'},
    'services': {'services', 'model'},
    'infrastructure': {'infrastructure', 'model', 'services'},
    'view': {'view', 'model', 'controller', 'services'},
}
MODEL_DART = {'dart:async', 'dart:collection', 'dart:convert', 'dart:math', 'dart:typed_data'}
VIEW_ADAPTERS = {
    ('companion_panel.dart', 'companion_api.dart'),
    ('companion_settings.dart', 'companion_api.dart'),
    ('read_aloud.dart', 'local_speech.dart'),
}
OS_APIS = {'dart:ffi', 'dart:io', 'dart:isolate', 'package:path_provider', 'package:local_auth'}
ANDROID_NAME = '{http://schemas.android.com/apk/res/android}name'
ANDROID_SHARED = {'android.permission.INTERNET'}
APPLE_ENTITLEMENTS = {
    'macos/Runner/Release.entitlements': {
        'com.apple.security.app-sandbox', 'com.apple.security.network.client',
    },
    'macos/Runner/DebugProfile.entitlements': {
        'com.apple.security.app-sandbox', 'com.apple.security.network.client',
        'com.apple.security.cs.allow-jit', 'com.apple.security.network.server',
    },
}


def imports():
    for path in LIB.rglob('*.dart'):
        source = path.relative_to(LIB)
        layer = source.parts[0]
        if layer not in LAYERS:
            continue
        for match in DIRECTIVES.finditer(path.read_text(encoding='utf-8')):
            for uri in URIS.findall(match.group(1)):
                if uri.startswith('package:lernraum/'):
                    target = LIB / uri.removeprefix('package:lernraum/')
                elif uri.startswith(('dart:', 'package:')):
                    if layer == 'model' and uri not in MODEL_DART:
                        yield f'{source}: model imports {uri}'
                    elif layer in {'controller', 'services', 'view'} and uri.split('/')[0] in OS_APIS:
                        yield f'{source}: {uri} belongs to infrastructure'
                    elif layer in {'controller', 'services', 'infrastructure'} and uri in {
                        'package:flutter/material.dart', 'package:flutter/widgets.dart',
                        'package:flutter/cupertino.dart',
                    }:
                        yield f'{source}: {uri} belongs to the view'
                    continue
                else:
                    target = path.parent / uri
                target = target.resolve()
                target_layer = target.relative_to(LIB).parts[0] if target.is_relative_to(LIB) else ''
                if layer == 'view' and target.parent == LIB / 'infrastructure' and (
                    source.name, target.name
                ) in VIEW_ADAPTERS:
                    continue
                if target_layer not in LAYERS[layer]:
                    yield f'{source}: layer dependency on {uri}'


def permissions():
    for manifest in (ROOT / 'android/app/src').rglob('AndroidManifest.xml'):
        allowed = ANDROID_SHARED | (
            {'android.permission.USE_BIOMETRIC'} if manifest.parent.name == 'main' else set()
        )
        for node in ET.parse(manifest).getroot():
            if node.tag.startswith('uses-permission') and node.get(ANDROID_NAME) not in allowed:
                yield f'{manifest.relative_to(ROOT)}: unexpected permission {node.get(ANDROID_NAME)}'
    for platform in ('ios', 'macos'):
        for entitlement in (ROOT / platform).rglob('*.entitlements'):
            if any(part in {'Pods', 'Flutter', 'ephemeral'} for part in entitlement.parts):
                continue
            name = entitlement.relative_to(ROOT).as_posix()
            unexpected = plistlib.loads(entitlement.read_bytes()).keys() - APPLE_ENTITLEMENTS.get(name, set())
            for key in sorted(unexpected):
                yield f'{name}: unexpected entitlement {key}'
        info = ROOT / platform / 'Runner/Info.plist'
        properties = plistlib.loads(info.read_bytes())
        allowed_usage = {'NSFaceIDUsageDescription'} if platform == 'ios' else set()
        for key in properties:
            if key.endswith('UsageDescription') and key not in allowed_usage:
                yield f'{info.relative_to(ROOT)}: unexpected usage description {key}'
        if 'UIBackgroundModes' in properties:
            yield f'{info.relative_to(ROOT)}: unexpected background modes'


if __name__ == '__main__':
    errors = [*imports(), *permissions()]
    for error in errors:
        print(error, file=sys.stderr)
    sys.exit(bool(errors))
