import 'dart:convert';
import 'dart:typed_data';

import 'package:blastmodel/Cloud/cloud.dart';
import 'package:blastmodel/Cloud/cloud_object.dart';
import 'package:blastmodel/specific/blastoauth/blastoauth.dart';
import 'package:oauth2/oauth2.dart' as oauth2;
import 'package:uuid/uuid.dart';

/// Drive operations for files to which the application has been granted access.
class GoogleCloud extends Cloud {
  GoogleCloud(this._oauth);

  final BlastOAuth _oauth;
  static const _fileFields = 'id,name,mimeType,modifiedTime,size,parents';

  @override
  String get id => 'GOOGLE';

  @override
  String get name => 'Google Drive (preview)';

  @override
  String get description => 'Google Drive files authorized for Blast';

  @override
  Future<String> get rootpath async => 'root';

  @override
  bool get hasCloudPicker => true;

  @override
  Future<CloudObject?> pickFile() async => throw UnimplementedError(
    'Google Drive file picker is not yet implemented',
  );

  @override
  Future<String?> pickFolder() async => throw UnimplementedError(
    'Google Drive folder picker is not yet implemented',
  );

  @override
  bool get hasCachedCredentials => true;

  @override
  String? get cachedCredentials => _oauth.cachedCredentials;

  @override
  set cachedCredentials(String? value) => _oauth.cachedCredentials = value;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.https('www.googleapis.com', path, query);

  Map<String, dynamic> _jsonResponse(int statusCode, String body) {
    if (statusCode < 200 || statusCode >= 300) {
      throw StateError('Google Drive request failed with HTTP $statusCode');
    }
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid Google Drive response');
    }
    return decoded;
  }

  Future<Map<String, dynamic>> _metadata(
    oauth2.Client client,
    String id,
  ) async {
    final response = await client.get(
      _uri('/drive/v3/files/${Uri.encodeComponent(id)}', {
        'fields': _fileFields,
      }),
    );
    return _jsonResponse(response.statusCode, response.body);
  }

  DateTime _modified(Map<String, dynamic> file) {
    final value = file['modifiedTime'];
    if (value is! String) {
      throw const FormatException(
        'Google Drive response has no modification time',
      );
    }
    return DateTime.parse(value);
  }

  String _id(Map<String, dynamic> file) {
    final value = file['id'];
    if (value is! String || value.isEmpty) {
      throw const FormatException('Google Drive response has no file ID');
    }
    return value;
  }

  @override
  Future<CloudFileInfo> getFileInfo(String id) async {
    final client = await _oauth.createClient();
    final file = await _metadata(client, id);
    return CloudFileInfo(id: _id(file), lastModified: _modified(file));
  }

  @override
  Future<CloudFile> getFile(String id) async {
    final client = await _oauth.createClient();
    final file = await _metadata(client, id);
    final response = await client.get(
      _uri('/drive/v3/files/${Uri.encodeComponent(id)}', {'alt': 'media'}),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Google Drive download failed with HTTP ${response.statusCode}',
      );
    }
    return CloudFile(
      id: _id(file),
      lastModified: _modified(file),
      data: response.bodyBytes,
    );
  }

  @override
  Future<CloudFile> createFile(String path, Uint8List bytes) async {
    final separator = path.lastIndexOf('/');
    if (separator <= 0 || separator == path.length - 1) {
      throw ArgumentError.value(
        path,
        'path',
        'Expected a folder ID and filename',
      );
    }
    final parent = path.substring(0, separator);
    final name = path.substring(separator + 1);
    final boundary = 'blast-${const Uuid().v4()}';
    final body = BytesBuilder(copy: false)
      ..add(
        utf8.encode(
          '--$boundary\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '${jsonEncode({
            'name': name,
            'parents': [parent],
          })}\r\n'
          '--$boundary\r\n'
          'Content-Type: application/octet-stream\r\n\r\n',
        ),
      )
      ..add(bytes)
      ..add(utf8.encode('\r\n--$boundary--\r\n'));
    final client = await _oauth.createClient();
    final response = await client.post(
      _uri('/upload/drive/v3/files', {
        'uploadType': 'multipart',
        'fields': _fileFields,
      }),
      headers: {'Content-Type': 'multipart/related; boundary=$boundary'},
      body: body.takeBytes(),
    );
    final file = _jsonResponse(response.statusCode, response.body);
    return CloudFile(id: _id(file), lastModified: _modified(file), data: bytes);
  }

  @override
  Future<CloudFile> setFile(String id, Uint8List bytes) async {
    final client = await _oauth.createClient();
    final response = await client.patch(
      _uri('/upload/drive/v3/files/${Uri.encodeComponent(id)}', {
        'uploadType': 'media',
        'fields': _fileFields,
      }),
      headers: {'Content-Type': 'application/octet-stream'},
      body: bytes,
    );
    final file = _jsonResponse(response.statusCode, response.body);
    return CloudFile(id: _id(file), lastModified: _modified(file), data: bytes);
  }

  @override
  Future<bool> logOut() => _oauth.logout();

  @override
  Future<void> cancelAuthorization() async => _oauth.cancelAuthorization();
}
