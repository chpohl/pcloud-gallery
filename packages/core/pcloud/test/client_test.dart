import 'dart:convert';

import 'package:cumuvue_pcloud/cumuvue_pcloud.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const token = 'secret-token';

PCloudClient clientAnswering(
  Object? answer, {
  int status = 200,
  Region region = Region.eu,
  void Function(http.Request)? onRequest,
}) {
  return PCloudClient(
    region,
    token,
    httpClient: MockClient((request) async {
      onRequest?.call(request);
      return http.Response(
        answer is String ? answer : jsonEncode(answer),
        status,
      );
    }),
  );
}

void main() {
  test('a region is found by the host name of the login answer', () {
    expect(Region.fromHostname('api.pcloud.com'), Region.us);
    expect(Region.fromHostname('eapi.pcloud.com'), Region.eu);
    expect(() => Region.fromHostname('example.com'), throwsArgumentError);
  });

  test('a call goes to the region with the token in the header only', () async {
    late http.Request sent;
    final client = clientAnswering(
      {'result': 0, 'answer': 42},
      region: Region.us,
      onRequest: (request) => sent = request,
    );

    final answer = await client.call('somemethod', {'folderid': '7'});

    expect(answer['answer'], 42);
    expect(sent.url.scheme, 'https');
    expect(sent.url.host, 'api.pcloud.com');
    expect(sent.url.path, '/somemethod');
    expect(sent.url.queryParameters, {'folderid': '7'});
    expect(sent.headers['authorization'], 'Bearer $token');
    expect(sent.url.toString(), isNot(contains(token)));
  });

  test('a folder listing is read with its folders and files', () async {
    late http.Request sent;
    final client = clientAnswering({
      'result': 0,
      'metadata': {
        'isfolder': true,
        'folderid': 0,
        'name': '/',
        'contents': [
          {
            'isfolder': true,
            'folderid': 5,
            'name': 'Photos',
            'contents': [
              {'isfolder': false, 'fileid': 9, 'name': 'a.jpg'},
            ],
          },
          {'isfolder': false, 'fileid': 8, 'name': 'b.mp4'},
        ],
      },
    }, onRequest: (request) => sent = request);

    final folder = await client.listFolder(0, recursive: true);

    expect(sent.url.path, '/listfolder');
    expect(sent.url.queryParameters, {'folderid': '0', 'recursive': '1'});
    expect(folder.id, 0);
    expect(folder.files.single.id, 8);
    expect(folder.files.single.name, 'b.mp4');
    expect(folder.folders.single.id, 5);
    expect(folder.folders.single.name, 'Photos');
    expect(folder.folders.single.files.single.id, 9);
  });

  test('a listing that is not recursive does not ask for the tree', () async {
    late http.Request sent;
    final client = clientAnswering({
      'result': 0,
      'metadata': {'isfolder': true, 'folderid': 3, 'name': 'x'},
    }, onRequest: (request) => sent = request);

    final folder = await client.listFolder(3);

    expect(sent.url.queryParameters, {'folderid': '3'});
    expect(folder.folders, isEmpty);
    expect(folder.files, isEmpty);
  });

  test("pCloud's error number is reported, the token is not", () async {
    final client = clientAnswering({
      'result': 2005,
      'error': 'Directory does not exist.',
    });

    await expectLater(
      client.listFolder(1),
      throwsA(
        isA<PCloudException>()
            .having((e) => e.code, 'code', 2005)
            .having((e) => e.message, 'message', 'Directory does not exist.')
            .having((e) => '$e', 'text', isNot(contains(token))),
      ),
    );
  });

  test('an answer that cannot be read is reported the same way', () async {
    for (final client in [
      clientAnswering('<html>gateway timeout</html>', status: 504),
      clientAnswering('not json'),
      clientAnswering({'result': 0, 'metadata': 'unexpected'}),
      clientAnswering({
        'result': 0,
        'metadata': {
          'isfolder': true,
          'folderid': 1,
          'name': 'x',
          'contents': [
            {'isfolder': false, 'name': 'no number'},
          ],
        },
      }),
    ]) {
      await expectLater(
        client.listFolder(1),
        throwsA(
          isA<PCloudException>().having(
            (e) => e.code,
            'code',
            PCloudException.unreadableAnswer,
          ),
        ),
      );
    }
  });
}
