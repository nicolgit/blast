import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';

class ChangeIconViewModel extends ChangeNotifier {
  final BuildContext context;

  ChangeIconViewModel(this.context);

  void closeCommand() {
    context.router.maybePop('');
  }

  void selectIcon(String iconName) {
    context.router.maybePop('simpleicons:$iconName');
  }

  void clearIcon() {
    context.router.maybePop('clear');
  }
}
