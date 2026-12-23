import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'world and domain stay portable, widgets stay independent of storage',
    () {
      final allowed = {
        'world': {'world'},
        'domain': {'world', 'domain'},
        'application': {'application', 'domain', 'world'},
        'infrastructure': {'infrastructure', 'application', 'domain', 'world'},
        'ui': {'ui', 'world', 'domain'},
      };
      final imports = RegExp(
        r'''^(?:import|export|part) ['"]([^'"]+)['"]''',
        multiLine: true,
      );
      for (final layer in allowed.keys) {
        for (final file in Directory(
          'lib/$layer',
        ).listSync(recursive: true).whereType<File>()) {
          if (!file.path.endsWith('.dart')) continue;
          for (final match in imports.allMatches(file.readAsStringSync())) {
            final path = match.group(1)!;
            if (path.startsWith('dart:')) continue;
            if (path.startsWith('package:') &&
                !path.startsWith('package:sanguo/')) {
              expect(
                layer,
                isNot(anyOf('domain', 'world')),
                reason: '${file.path} imports $path',
              );
              if (layer == 'ui') expect(path, startsWith('package:flutter/'));
              continue;
            }
            final dependency = Uri.parse(
              'package:sanguo/${file.path.substring(4)}',
            ).resolve(path).pathSegments[1];
            expect(
              allowed[layer],
              contains(dependency),
              reason: '${file.path} imports $path',
            );
          }
        }
      }
    },
  );
}
