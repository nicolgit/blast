import 'dart:convert';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:blastmodel/importer.dart';
import 'package:blastmodel/currentfile_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

class ImporterViewModel extends ChangeNotifier {
  final BuildContext context;
  final CurrentFileService fileService = CurrentFileService();

  ImporterViewModel(this.context);

  void closeCommand() {
    context.router.maybePop();
  }

  Future importBlastCommand() async {
    final result = await FilePicker.pickFiles();

    if (result.isNotEmpty) {
      if (kIsWeb) {
        final fileBytes = await result.first.readAsBytes();
        fileService.currentFileJsonString = utf8.decode(fileBytes);
      } else {
        File file = File(result.single.path!);
        fileService.currentFileJsonString = file.readAsStringSync();
      }

      fileService.currentFileDocument = Importer.importBlastJson(fileService.currentFileJsonString!);
    } else {
      throw Exception('User canceled the picker');
    }

    if (context.mounted) {
      context.router.maybePop();
    }
  }

  Future<void> importKeepassXMLCommand() async {
    final result = await FilePicker.pickFiles();

    if (result.isNotEmpty) {
      String xmlString = '';

      if (kIsWeb) {
        final fileBytes = await result.first.readAsBytes();
        xmlString = utf8.decode(fileBytes);
      } else {
        File file = File(result.single.path!);
        xmlString = file.readAsStringSync();
      }

      fileService.currentFileDocument = Importer.importKeepassXML(xmlString);
    } else {
      throw Exception('User canceled the picker');
    }
  }

  Future<void> importPwsafeXMLCommand() async {
    final result = await FilePicker.pickFiles();

    if (result.isNotEmpty) {
      String xmlString = '';

      if (kIsWeb) {
        final fileBytes = await result.first.readAsBytes();
        xmlString = utf8.decode(fileBytes);
      } else {
        File file = File(result.single.path!);
        xmlString = file.readAsStringSync();
      }

      fileService.currentFileDocument = Importer.importPwsafeXML(xmlString);
    } else {
      throw Exception('User canceled the picker');
    }
  }

  Future<void> importCsvCommand() async {
    final result = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: ['csv']);

    if (result.isNotEmpty) {
      String csvString = '';

      if (kIsWeb) {
        final fileBytes = await result.first.readAsBytes();
        csvString = utf8.decode(fileBytes);
      } else {
        File file = File(result.single.path!);
        csvString = file.readAsStringSync();
      }

      fileService.currentFileDocument = Importer.importCsv(csvString);
    } else {
      throw Exception('User canceled the picker');
    }
  }

  String importedCount() {
    return fileService.currentFileDocument!.cards.length.toString();
  }
}
