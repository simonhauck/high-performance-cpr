import 'dart:io';

/// Serves a web build the way GitHub Pages does: under a base path and with
/// `Cache-Control: max-age=600`.
class PagesServer {
  PagesServer._(this._server, this.basePath, this.root) {
    _server.listen(_handle);
  }

  /// Starts serving [root] under [basePath], for example
  /// `/high-performance-cpr/`, on [port] (by default a free local port).
  static Future<PagesServer> start({
    required Directory root,
    required String basePath,
    int port = 0,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    return PagesServer._(server, basePath, root);
  }

  final HttpServer _server;

  /// The path the app lives under; starts and ends with `/`.
  final String basePath;

  /// The build that is currently published. Assign another build to publish
  /// a new version.
  Directory root;

  /// The URL of the app's start page.
  Uri get appUrl => Uri(
    scheme: 'http',
    host: _server.address.address,
    port: _server.port,
    path: basePath,
  );

  /// Stops serving, so that every later request fails like it does offline.
  Future<void> stop() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    final path = request.uri.path;
    var relative = path.startsWith(basePath)
        ? path.substring(basePath.length)
        : null;
    if (relative != null && (relative.isEmpty || relative.endsWith('/'))) {
      relative = '${relative}index.html';
    }
    final file = relative == null || relative.split('/').contains('..')
        ? null
        : File('${root.path}/$relative');

    if (request.method != 'GET' || file == null || !file.existsSync()) {
      response.statusCode = HttpStatus.notFound;
      await response.close();
      return;
    }
    response.headers
      ..set(HttpHeaders.contentTypeHeader, _contentType(file.path))
      ..set(HttpHeaders.cacheControlHeader, 'max-age=600');
    await response.addStream(file.openRead());
    await response.close();
  }
}

String _contentType(String path) {
  final extension = path.substring(path.lastIndexOf('.') + 1);
  return switch (extension) {
    'html' => 'text/html; charset=utf-8',
    'js' || 'mjs' => 'text/javascript; charset=utf-8',
    'json' => 'application/json',
    'wasm' => 'application/wasm',
    'png' => 'image/png',
    'ttf' => 'font/ttf',
    'otf' => 'font/otf',
    'md' || 'txt' => 'text/plain; charset=utf-8',
    _ => 'application/octet-stream',
  };
}
