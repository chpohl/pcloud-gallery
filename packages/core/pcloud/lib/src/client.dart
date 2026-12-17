import 'dart:convert';

import 'package:http/http.dart' as http;

/// Where pCloud keeps an account. Every call for an account goes to its
/// region's host, which the login answer names.
enum Region {
  us('api.pcloud.com'),
  eu('eapi.pcloud.com');

  const Region(this.hostname);

  final String hostname;

  /// The region of the `hostname` in pCloud's login answer. Any other host is
  /// refused, so a token is never sent anywhere but to pCloud.
  static Region fromHostname(String hostname) => values.firstWhere(
    (region) => region.hostname == hostname,
    orElse: () => throw ArgumentError.value(
      hostname,
      'hostname',
      'not one of ${values.map((region) => region.hostname).join(', ')}',
    ),
  );
}

/// pCloud refused a call, or answered with something that cannot be read.
class PCloudException implements Exception {
  PCloudException(this.code, this.message);

  /// The [code] of an answer that is not what pCloud documents. pCloud's own
  /// error numbers start at 1000.
  static const unreadableAnswer = 0;

  /// pCloud's error number, or [unreadableAnswer].
  final int code;

  final String message;

  @override
  String toString() => 'PCloudException $code: $message';
}

class RemoteFile {
  RemoteFile(this.id, this.name);

  final int id;
  final String name;
}

class RemoteFolder {
  RemoteFolder(this.id, this.name, this.folders, this.files);

  final int id;
  final String name;

  /// Both empty when the listing did not ask for what lies inside.
  final List<RemoteFolder> folders;
  final List<RemoteFile> files;
}

/// Calls pCloud's HTTP interface for one logged-in account.
class PCloudClient {
  PCloudClient(this.region, String accessToken, {http.Client? httpClient})
    : _accessToken = accessToken,
      _ownsHttp = httpClient == null,
      _http = httpClient ?? http.Client();

  final Region region;
  final String _accessToken;
  final http.Client _http;
  final bool _ownsHttp;

  /// Calls [method] and returns pCloud's answer. The token travels in a
  /// header, so it is in no address that a log or an error could show.
  Future<Map<String, dynamic>> call(
    String method, [
    Map<String, String> parameters = const {},
  ]) async {
    final response = await _http.get(
      Uri.https(region.hostname, '/$method', parameters),
      headers: {'Authorization': 'Bearer $_accessToken'},
    );
    final Object? answer;
    try {
      answer = jsonDecode(response.body);
    } on FormatException {
      throw _unreadable('HTTP status ${response.statusCode}, no JSON');
    }
    switch (answer) {
      case {'result': 0}:
        return answer as Map<String, dynamic>;
      case {'result': final int result}:
        final error = answer['error'];
        throw PCloudException(result, error is String ? error : '');
      default:
        throw _unreadable('HTTP status ${response.statusCode}, no result');
    }
  }

  /// The folder with pCloud's number [folderId] (0 is the top folder) and
  /// what lies directly in it, or with [recursive] everything below it.
  Future<RemoteFolder> listFolder(
    int folderId, {
    bool recursive = false,
  }) async {
    final answer = await call('listfolder', {
      'folderid': '$folderId',
      if (recursive) 'recursive': '1',
    });
    return _folder(answer['metadata']);
  }

  /// Ends the connection to pCloud, unless it was handed in.
  void close() {
    if (_ownsHttp) _http.close();
  }

  RemoteFolder _folder(Object? metadata) {
    if (metadata case {
      'isfolder': true,
      'folderid': final int id,
      'name': final String name,
    }) {
      final folders = <RemoteFolder>[];
      final files = <RemoteFile>[];
      final contents = metadata['contents'];
      for (final entry in contents is List ? contents : const []) {
        if (entry case {
          'isfolder': false,
          'fileid': final int id,
          'name': final String name,
        }) {
          files.add(RemoteFile(id, name));
        } else {
          folders.add(_folder(entry));
        }
      }
      return RemoteFolder(id, name, folders, files);
    }
    throw _unreadable('listfolder: not a folder listing');
  }

  PCloudException _unreadable(String what) =>
      PCloudException(PCloudException.unreadableAnswer, what);
}
