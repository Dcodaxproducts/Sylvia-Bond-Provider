import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('production source does not ship dummy data paths, factories, or fallbacks', () {
    final RegExp dummyTokenPattern = RegExp(
      r'\b[A-Za-z0-9_]*Dummy[A-Za-z0-9_]*\b|\.dummy\s*\(|\bdummy_[A-Za-z0-9_]*\b|\b[A-Za-z0-9_]*dummy[A-Za-z0-9_]*\b',
      caseSensitive: false,
      multiLine: true,
    );

    final List<String> offenders = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File file) => file.path.endsWith('.dart'))
        .expand((File file) {
          final String relativePath = file.path.replaceFirst('${Directory.current.path}/', '');
          final String source = file.readAsStringSync();
          final List<String> fileOffenders = <String>[];
          if (relativePath.toLowerCase().contains('/dummy/') ||
              relativePath.split('/').last.toLowerCase().contains('dummy')) {
            fileOffenders.add('$relativePath:1 dummy file/path');
          }
          fileOffenders.addAll(
            dummyTokenPattern
                .allMatches(source)
                .map(
                  (RegExpMatch match) => '$relativePath:${_lineFor(source, match.start)} ${match.group(0)}',
                ),
          );
          return fileOffenders;
        })
        .toList(growable: false);

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('production bundle does not ship removed order or rating image folders', () {
    const List<String> removedFolders = <String>['assets/images/orders', 'assets/images/ratings'];
    final List<String> offenders = <String>[];

    for (final String folder in removedFolders) {
      if (Directory(folder).existsSync()) {
        offenders.add('$folder still exists');
      }
    }

    final String pubspec = File('pubspec.yaml').readAsStringSync();
    for (final String folder in removedFolders) {
      if (pubspec.contains(folder)) {
        offenders.add('pubspec.yaml still bundles $folder');
      }
    }

    final Iterable<File> productionFiles = Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>().where((File file) => file.path.endsWith('.dart'));
    for (final File file in productionFiles) {
      final String source = file.readAsStringSync();
      for (final String folder in removedFolders) {
        if (source.contains(folder)) {
          offenders.add('${file.path}:${_lineFor(source, source.indexOf(folder))} still references $folder');
        }
      }
    }

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}

int _lineFor(String source, int offset) {
  return '\n'.allMatches(source.substring(0, offset)).length + 1;
}
