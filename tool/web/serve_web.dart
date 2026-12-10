/// Serves a web release build locally the way GitHub Pages does: under the
/// base path from its `index.html` and with `Cache-Control: max-age=600`.
///
/// Use it to try the installed and offline behaviour of `just web`.
///
/// Usage: dart run tool/web/serve_web.dart [build/web] [port]
library;

import 'dart:io';

import 'pages_server.dart';

Future<void> main(List<String> args) async {
  if (args.length > 2 || (args.length == 2 && int.tryParse(args[1]) == null)) {
    stderr.writeln(
      'Usage: dart run tool/web/serve_web.dart [build/web] [port]',
    );
    exitCode = 64;
    return;
  }
  final buildDir = Directory(args.isEmpty ? 'build/web' : args.first);
  final index = File('${buildDir.path}/index.html');
  if (!index.existsSync()) {
    stderr.writeln(
      "serve_web: no web build in ${buildDir.path}; run 'just web'.",
    );
    exitCode = 1;
    return;
  }
  final basePath =
      RegExp(r'<base href="([^"]+)"')
          .firstMatch(index.readAsStringSync())?[1] ??
      '/';
  final server = await PagesServer.start(
    root: buildDir,
    basePath: basePath,
    port: args.length == 2 ? int.parse(args[1]) : 8080,
  );
  stdout
    ..writeln('Serving ${buildDir.path} at ${server.appUrl}')
    ..writeln('Reload once, then go offline in DevTools. Stop with Ctrl+C.');
}
