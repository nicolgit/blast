import 'dart:typed_data';
import 'package:blastmodel/Cloud/cloud_object.dart';

abstract class Cloud {
  String get id;
  String get name;
  String get description;
  Future<String> get rootpath;

  bool get hasCachedCredentials;
  String? get cachedCredentials;
  set cachedCredentials(String? value);
  Future<void> cancelAuthorization();

  bool get hasCloudPicker;

  /// Returns the selected file, or null if the user cancels.
  Future<CloudObject?> pickFile() async => throw UnsupportedError('$name does not support a cloud file picker');

  /// Returns the selected folder ID, or null if the user cancels.
  Future<String?> pickFolder() async => throw UnsupportedError('$name does not support a cloud folder picker');

  Future<List<CloudObject>> getFiles(String path) async =>
      throw UnsupportedError('$name does not support folder browsing');

  Future<String> goToParentDirectory(String currentPath) async =>
      throw UnsupportedError('$name does not support folder browsing');

  Future<CloudFile> createFile(String path, Uint8List bytes);
  Future<CloudFile> getFile(String id);
  Future<CloudFileInfo> getFileInfo(String id);
  Future<CloudFile> setFile(String id, Uint8List bytes);
  Future<bool> logOut();
}
