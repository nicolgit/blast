import 'dart:convert';
import 'dart:typed_data';

import 'package:blastmodel/Cloud/google_cloud.dart';
import 'package:blastmodel/settings_service.dart';
import 'package:blastmodel/specific/blastoauth/blastoauth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oauth2/oauth2.dart' as oauth2;
import 'package:shared_preferences/shared_preferences.dart';

class _OAuth extends BlastOAuth {
  _OAuth(this.httpClient);

  final http.Client httpClient;
  bool canceled = false;

  @override
  Future<oauth2.Client> createClient() async =>
      oauth2.Client(oauth2.Credentials('test-token'), httpClient: httpClient);

  @override
  void cancelAuthorization() => canceled = true;

  @override
  void dispose() {}

  @override
  Future<bool> logout() async {
    cachedCredentials = null;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  const timestamp = '2026-01-02T03:04:05Z';
  Map<String, Object> metadata(String id, String name) => {
    'id': id,
    'name': name,
    'mimeType': 'application/octet-stream',
    'modifiedTime': timestamp,
  };

  test('existing providers do not support cloud pickers', () async {
    final clouds = await SettingService().getCloudStoragelist();
    expect(clouds, isNotEmpty);
    for (final cloud in clouds) {
      expect(cloud.hasCloudPicker, isFalse, reason: cloud.id);
      await expectLater(
        cloud.pickFile(),
        throwsUnsupportedError,
        reason: cloud.id,
      );
      await expectLater(
        cloud.pickFolder(),
        throwsUnsupportedError,
        reason: cloud.id,
      );
    }
  });

  test('Google uses a cloud picker instead of directory navigation', () async {
    final oauth = _OAuth(
      MockClient((_) async => fail('Unexpected HTTP request')),
    );
    final cloud = GoogleCloud(oauth);
    expect(cloud.hasCloudPicker, isTrue);
    await expectLater(cloud.getFiles('root'), throwsUnsupportedError);
    await expectLater(
      cloud.goToParentDirectory('root'),
      throwsUnsupportedError,
    );
    await expectLater(cloud.pickFile(), throwsUnimplementedError);
    await expectLater(cloud.pickFolder(), throwsUnimplementedError);
  });

  test('creates, downloads and updates binary vaults by ID', () async {
    final bytes = Uint8List.fromList([0, 1, 128, 255]);
    final requests = <http.Request>[];
    final oauth = _OAuth(
      MockClient((request) async {
        requests.add(request);
        if (request.method == 'POST') {
          final contentType = request.headers['content-type']!;
          expect(contentType, startsWith('multipart/related; boundary='));
          expect(request.url.queryParameters['uploadType'], 'multipart');
          expect(
            utf8.decode(request.bodyBytes, allowMalformed: true),
            contains('"name":"vault ü.blast"'),
          );
          expect(
            utf8.decode(request.bodyBytes, allowMalformed: true),
            contains('"parents":["folder-id"]'),
          );
          expect(request.bodyBytes, containsAllInOrder(bytes));
          return http.Response(
            jsonEncode(metadata('file-id', 'vault ü.blast')),
            200,
          );
        }
        if (request.method == 'PATCH') {
          expect(request.bodyBytes, bytes);
          return http.Response(
            jsonEncode(metadata('file-id', 'vault ü.blast')),
            200,
          );
        }
        if (request.url.queryParameters['alt'] == 'media') {
          return http.Response.bytes(bytes, 200);
        }
        return http.Response(
          jsonEncode(metadata('file-id', 'vault ü.blast')),
          200,
        );
      }),
    );
    final cloud = GoogleCloud(oauth);

    final created = await cloud.createFile('folder-id/vault ü.blast', bytes);
    expect(created.id, 'file-id');
    expect(created.lastModified, DateTime.parse(timestamp));
    expect((await cloud.getFile('file-id')).data, bytes);
    expect((await cloud.setFile('file-id', bytes)).id, 'file-id');
    expect(requests.last.url.path, '/upload/drive/v3/files/file-id');
  });

  test('propagates Drive and metadata errors', () async {
    final oauth = _OAuth(
      MockClient((request) async {
        if (request.url.path.endsWith('/invalid')) {
          return http.Response('{}', 200);
        }
        return http.Response('denied', 403);
      }),
    );
    final cloud = GoogleCloud(oauth);

    await expectLater(cloud.getFileInfo('invalid'), throwsFormatException);
    await expectLater(cloud.getFileInfo('denied'), throwsStateError);
    await expectLater(
      cloud.createFile('invalid', Uint8List(0)),
      throwsArgumentError,
    );
  });

  test('delegates credential lifecycle to its own OAuth instance', () async {
    final oauth = _OAuth(MockClient((_) async => http.Response('', 500)));
    final cloud = GoogleCloud(oauth);
    cloud.cachedCredentials = 'test-credentials';
    expect(oauth.cachedCredentials, 'test-credentials');
    await cloud.cancelAuthorization();
    expect(oauth.canceled, isTrue);
    expect(await cloud.logOut(), isTrue);
    expect(cloud.cachedCredentials, isNull);
  });
}
