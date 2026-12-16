import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'dev_logger.dart';

/// Intercepts all `dart:io` HTTP requests (including `package:http`) in dev
/// flavor and records method, URL, status code, duration, and error body
/// snippets into [DevLogger].
class DevHttpOverrides extends HttpOverrides {
  DevHttpOverrides({HttpOverrides? previous}) : super() {
    _previous = previous;
  }

  late final HttpOverrides? _previous;

  static void install() {
    final current = HttpOverrides.current;
    if (current is DevHttpOverrides) return;
    HttpOverrides.global = DevHttpOverrides(previous: current);
    DevLogger.instance.log('DevHttpOverrides (HTTP inspector) installed');
  }

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final inner = _previous != null
        ? _previous.createHttpClient(context)
        : super.createHttpClient(context);
    return _LoggingHttpClient(inner);
  }
}

class _LoggingHttpClient implements HttpClient {
  _LoggingHttpClient(this._inner);

  final HttpClient _inner;

  Future<HttpClientRequest> _wrapOpen(
    String method,
    Uri url,
    Future<HttpClientRequest> Function() opener,
  ) async {
    final stopwatch = Stopwatch()..start();
    try {
      final request = await opener();
      return _LoggingHttpClientRequest(
        request,
        method: method,
        url: url,
        stopwatch: stopwatch,
      );
    } catch (e) {
      stopwatch.stop();
      DevLogger.instance.log(
        'HTTP $method $url -> ERROR (${stopwatch.elapsedMilliseconds}ms): $e',
        level: DevLogLevel.error,
      );
      rethrow;
    }
  }

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      _wrapOpen(method, url, () => _inner.openUrl(method, url));

  @override
  Future<HttpClientRequest> open(
    String method,
    String host,
    int port,
    String path,
  ) => _wrapOpen(
    method,
    Uri(host: host, port: port, path: path),
    () => _inner.open(method, host, port, path),
  );

  @override
  Future<HttpClientRequest> get(String host, int port, String path) =>
      open('GET', host, port, path);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> post(String host, int port, String path) =>
      open('POST', host, port, path);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  Future<HttpClientRequest> put(String host, int port, String path) =>
      open('PUT', host, port, path);

  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);

  @override
  Future<HttpClientRequest> delete(String host, int port, String path) =>
      open('DELETE', host, port, path);

  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);

  @override
  Future<HttpClientRequest> head(String host, int port, String path) =>
      open('HEAD', host, port, path);

  @override
  Future<HttpClientRequest> headUrl(Uri url) => openUrl('HEAD', url);

  @override
  Future<HttpClientRequest> patch(String host, int port, String path) =>
      open('PATCH', host, port, path);

  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);

  @override
  bool get autoUncompress => _inner.autoUncompress;
  @override
  set autoUncompress(bool value) => _inner.autoUncompress = value;

  @override
  Duration? get connectionTimeout => _inner.connectionTimeout;
  @override
  set connectionTimeout(Duration? value) => _inner.connectionTimeout = value;

  @override
  Duration get idleTimeout => _inner.idleTimeout;
  @override
  set idleTimeout(Duration value) => _inner.idleTimeout = value;

  @override
  int? get maxConnectionsPerHost => _inner.maxConnectionsPerHost;
  @override
  set maxConnectionsPerHost(int? value) => _inner.maxConnectionsPerHost = value;

  @override
  String? get userAgent => _inner.userAgent;
  @override
  set userAgent(String? value) => _inner.userAgent = value;

  @override
  void addCredentials(
    Uri url,
    String realm,
    HttpClientCredentials credentials,
  ) => _inner.addCredentials(url, realm, credentials);

  @override
  void addProxyCredentials(
    String host,
    int port,
    String realm,
    HttpClientCredentials credentials,
  ) => _inner.addProxyCredentials(host, port, realm, credentials);

  @override
  set authenticate(
    Future<bool> Function(Uri url, String scheme, String? realm)? f,
  ) => _inner.authenticate = f;

  @override
  set authenticateProxy(
    Future<bool> Function(String host, int port, String scheme, String? realm)?
    f,
  ) => _inner.authenticateProxy = f;

  @override
  set badCertificateCallback(
    bool Function(X509Certificate cert, String host, int port)? callback,
  ) => _inner.badCertificateCallback = callback;

  @override
  set connectionFactory(
    Future<ConnectionTask<Socket>> Function(
      Uri url,
      String? proxyHost,
      int? proxyPort,
    )?
    f,
  ) => _inner.connectionFactory = f;

  @override
  set findProxy(String Function(Uri url)? f) => _inner.findProxy = f;

  @override
  set keyLog(Function(String line)? callback) => _inner.keyLog = callback;

  @override
  void close({bool force = false}) => _inner.close(force: force);
}

class _LoggingHttpClientRequest implements HttpClientRequest {
  _LoggingHttpClientRequest(
    this._inner, {
    required this.method,
    required this.url,
    required this.stopwatch,
  });

  final HttpClientRequest _inner;
  @override
  final String method;
  final Uri url;
  final Stopwatch stopwatch;

  @override
  Future<HttpClientResponse> close() async {
    try {
      final response = await _inner.close();
      stopwatch.stop();
      final status = response.statusCode;
      final duration = stopwatch.elapsedMilliseconds;

      if (status >= 400) {
        return _ErrorBodySpyResponse(
          response,
          onBodyCollected: (bodySnippet) {
            final suffix = bodySnippet.isEmpty ? '' : '\n  body: $bodySnippet';
            DevLogger.instance.log(
              'HTTP $method $url -> $status (${duration}ms)$suffix',
              level: DevLogLevel.error,
            );
          },
        );
      }

      DevLogger.instance.log(
        'HTTP $method $url -> $status (${duration}ms)',
        level: DevLogLevel.network,
      );
      return response;
    } catch (e) {
      stopwatch.stop();
      DevLogger.instance.log(
        'HTTP $method $url -> ERROR (${stopwatch.elapsedMilliseconds}ms): $e',
        level: DevLogLevel.error,
      );
      rethrow;
    }
  }

  @override
  Future<HttpClientResponse> get done => _inner.done;
  @override
  bool get bufferOutput => _inner.bufferOutput;
  @override
  set bufferOutput(bool value) => _inner.bufferOutput = value;
  @override
  int get contentLength => _inner.contentLength;
  @override
  set contentLength(int value) => _inner.contentLength = value;
  @override
  Encoding get encoding => _inner.encoding;
  @override
  set encoding(Encoding value) => _inner.encoding = value;
  @override
  bool get followRedirects => _inner.followRedirects;
  @override
  set followRedirects(bool value) => _inner.followRedirects = value;
  @override
  int get maxRedirects => _inner.maxRedirects;
  @override
  set maxRedirects(int value) => _inner.maxRedirects = value;
  @override
  bool get persistentConnection => _inner.persistentConnection;
  @override
  set persistentConnection(bool value) => _inner.persistentConnection = value;
  @override
  HttpConnectionInfo? get connectionInfo => _inner.connectionInfo;
  @override
  List<Cookie> get cookies => _inner.cookies;
  @override
  HttpHeaders get headers => _inner.headers;
  @override
  Uri get uri => _inner.uri;
  @override
  void abort([Object? exception, StackTrace? stackTrace]) =>
      _inner.abort(exception, stackTrace);
  @override
  void add(List<int> data) => _inner.add(data);
  @override
  void addError(Object error, [StackTrace? stackTrace]) =>
      _inner.addError(error, stackTrace);
  @override
  Future<void> addStream(Stream<List<int>> stream) => _inner.addStream(stream);
  @override
  Future<void> flush() => _inner.flush();
  @override
  void write(Object? object) => _inner.write(object);
  @override
  void writeAll(Iterable<dynamic> objects, [String separator = '']) =>
      _inner.writeAll(objects, separator);
  @override
  void writeCharCode(int charCode) => _inner.writeCharCode(charCode);
  @override
  void writeln([Object? object = '']) => _inner.writeln(object);
}

class _ErrorBodySpyResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _ErrorBodySpyResponse(this._inner, {required this.onBodyCollected});

  final HttpClientResponse _inner;
  final void Function(String bodySnippet) onBodyCollected;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final buffer = <int>[];
    var reported = false;
    void report() {
      if (reported) return;
      reported = true;
      final text = utf8.decode(buffer, allowMalformed: true).trim();
      final snippet = text.length > 300 ? '${text.substring(0, 300)}...' : text;
      onBodyCollected(snippet);
    }

    return _inner.listen(
      (chunk) {
        if (buffer.length < 1024) {
          buffer.addAll(chunk.take(1024 - buffer.length));
        }
        onData?.call(chunk);
      },
      onError: (Object err, StackTrace st) {
        report();
        if (onError is void Function(Object, StackTrace)) {
          onError(err, st);
        } else if (onError is void Function(Object)) {
          onError(err);
        }
      },
      onDone: () {
        report();
        onDone?.call();
      },
      cancelOnError: cancelOnError,
    );
  }

  @override
  X509Certificate? get certificate => _inner.certificate;
  @override
  HttpClientResponseCompressionState get compressionState =>
      _inner.compressionState;
  @override
  HttpConnectionInfo? get connectionInfo => _inner.connectionInfo;
  @override
  int get contentLength => _inner.contentLength;
  @override
  List<Cookie> get cookies => _inner.cookies;
  @override
  Future<Socket> detachSocket() => _inner.detachSocket();
  @override
  HttpHeaders get headers => _inner.headers;
  @override
  bool get isRedirect => _inner.isRedirect;
  @override
  bool get persistentConnection => _inner.persistentConnection;
  @override
  String get reasonPhrase => _inner.reasonPhrase;
  @override
  Future<HttpClientResponse> redirect([
    String? method,
    Uri? url,
    bool? followLoops,
  ]) => _inner.redirect(method, url, followLoops);
  @override
  List<RedirectInfo> get redirects => _inner.redirects;
  @override
  int get statusCode => _inner.statusCode;
}
