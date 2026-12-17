import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:blastapp/blast_router.dart';
import 'package:blastapp/helpers/credit_card_selector_dialog.dart';
import 'package:blastapp/helpers/populate_card_helper.dart';
import 'package:blastmodel/blastcard.dart';
import 'package:blastmodel/blastdocument.dart';
import 'package:blastmodel/currentfile_service.dart';
import 'package:blastmodel/settings_service.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

class CardsBrowserViewModel extends ChangeNotifier {
  final BuildContext context;
  final CurrentFileService fileService = CurrentFileService();
  List<BlastCard> cardsView = [];
  BlastCard? selectedCard;

  SortType sortType = SortType.recentUsed;
  String searchText = "";
  SearchOperator searchOperator = SearchOperator.and;
  SearchWhere searchWhere = SearchWhere.everywhere;
  bool favoritesOnly = false;
  int cardStyle = 0;
  bool isCardStyleLoaded = false;

  CardsBrowserViewModel(this.context) {
    _loadCardStyle();
  }

  Future<void> _loadCardStyle() async {
    cardStyle = await SettingService().cardStyle;
    isCardStyleLoaded = true;
    notifyListeners();
  }

  bool get noCards {
    return fileService.currentFileDocument!.cards.isEmpty;
  }

  /// Check if any search filters are currently active
  bool get hasActiveFilters {
    return searchText.isNotEmpty || favoritesOnly;
  }

  Future<List<BlastCard>>? getCards() async {
    return fileService.currentFileDocument!.search(
        searchText, searchOperator, sortType, searchWhere, favoritesOnly);
  }

  Future selectCard(BlastCard selectedCard,
      {bool openInEditMode = false}) async {
    this.selectedCard = selectedCard;
    await context.router
        .push(CardRoute(card: selectedCard, openInEditMode: openInEditMode));
  }

  void closeCommand() {
    context.router.replaceAll([const SplashRoute()]);
  }

  void refreshCardListCommand() {
    notifyListeners();
  }

  Future<bool> saveCommand() async {
    if (await fileService.saveFile(false)) {
      notifyListeners();
      return true;
    } else {
      // message box: file modified on another device - save or discard
      if (!context.mounted) return false;
      final result = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            title: const Text('File Modified'),
            content: const Text(
                'The file has been modified on another device. Do you want to save your changes or discard them?'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(false); // Discard changes
                },
                child: const Text('Discard'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.of(context).pop(true); // Save changes
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );

      if (result == true) {
        await fileService.saveFile(true);
        notifyListeners();

        return true;
      } else {
        return false;
      }
    }
  }

  bool isFileChanged() => fileService.currentFileDocument!.isChanged;
  Future<bool> isFileChangedAsync() async =>
      fileService.currentFileDocument!.isChanged;

  Future addEmptyCard() async {
    final card = BlastCard();
    fileService.currentFileDocument!.cards.insert(0, card);
    await context.router.push(CardRoute(card: card, openInEditMode: true));
  }

  Future addWebCard() async {
    final card = BlastCard.createWebCard();
    final confirmed = await PopulateCardHelper.populateCard(context, card);

    if (confirmed && context.mounted) {
      fileService.currentFileDocument!.cards.insert(0, card);
      await context.router
          .push(CardRoute(card: fileService.currentFileDocument!.cards[0]));
    }
  }

  Future addFidelityCard() async {
    final card = BlastCard.createFidelityCard();
    final confirmed = await PopulateCardHelper.populateCard(context, card);

    if (confirmed && context.mounted) {
      fileService.currentFileDocument!.cards.insert(0, card);
      await context.router
          .push(CardRoute(card: fileService.currentFileDocument!.cards[0]));
    }
  }

  Future addWifiCredentialsCard() async {
    final card = BlastCard.createWifiCredentialsCard();
    final confirmed = await PopulateCardHelper.populateCard(context, card);

    if (confirmed && context.mounted) {
      fileService.currentFileDocument!.cards.insert(0, card);
      await context.router
          .push(CardRoute(card: fileService.currentFileDocument!.cards[0]));
    }
  }

  Future addCreditCard() async {
    final card = BlastCard.createCreditCard();
    final selected = await CreditCardSelectorDialog.selectIcon(context, card);
    if (!selected || !context.mounted) return;

    final confirmed = await PopulateCardHelper.populateCreditCard(context, card);

    if (confirmed && context.mounted) {
      fileService.currentFileDocument!.cards.insert(0, card);
      await context.router
          .push(CardRoute(card: fileService.currentFileDocument!.cards[0]));
    }
  }

  void deleteCard(BlastCard card) {
    fileService.currentFileDocument!.cards.remove(card);
    fileService.currentFileDocument!.isChanged = true;
    notifyListeners();
  }

  void exportCommand() async {
    if (!context.mounted) return;
    var checkPasswordResult = await context.router.push(TypePasswordRoute());
    if (checkPasswordResult != true) {
      return;
    }

    String? path = await FilePicker.getDirectoryPath();
    if (path == null) {
      // User canceled the picker
      return;
    }

    String name = 'blastapp-export';
    String fileName = '$path/$name.json';

    int i = 0;
    while (await File(fileName).exists()) {
      if (i == 0) {
        fileName = '$path/$name.json';
      } else {
        fileName = '$path/$name-$i.json';
      }

      if (i == 5) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Too many files with the same name. Please delete some files and try again.'),
        ));
        return;
      }

      i++;
    }

    File file = File(fileName);

    String jsonString = fileService.currentFileDocument!.toString();
    file.writeAsStringSync(jsonString);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Data exported to $fileName.'),
    ));
  }

  void clearSearchTextCommand() {
    searchText = "";
    sortType = SortType.recentUsed;
    searchOperator = SearchOperator.and;
    searchWhere = SearchWhere.everywhere;
    favoritesOnly = false;
    notifyListeners();
  }

  bool isFileNotEmpty() {
    return fileService.currentFileDocument!.cards.isNotEmpty;
  }

  void exportMasterKeyCommand() async {
    if (!context.mounted) return;
    var checkPasswordResult = await context.router
        .push(TypePasswordRoute(forceSkipBiometricQuestion: true));
    if (checkPasswordResult != true) {
      return;
    }

    if (!context.mounted) return;
    context.router.push(const CardFileInfoRoute());
  }

  void changePasswordCommand() async {
    if (!context.mounted) return;
    var checkPasswordResult = await context.router
        .push(TypePasswordRoute(forceSkipBiometricQuestion: true));
    if (checkPasswordResult != true) {
      return;
    }

    if (!context.mounted) return;
    var changePasswordResult =
        await context.router.push(const ChangePasswordRoute());
    if (changePasswordResult != true) {
      return;
    }

    fileService.currentFileDocument!.isChanged = true;

    if (!context.mounted) return;
    context.router.push(const CardFileInfoRoute());

    notifyListeners();
  }

  Future<void> goToSettings() async {
    if (!context.mounted) return;
    await context.router.push(const SettingsRoute());
    await _loadCardStyle();
  }

  void goToPasswordGenerator() {
    if (!context.mounted) return;
    context.router.push(PasswordGeneratorRoute(
        allowCopyToClipboard: true, returnsValue: false));
  }

  void goToScanner() {
    if (!context.mounted) return;
    context.router.push(ScannerRoute());
  }
}
