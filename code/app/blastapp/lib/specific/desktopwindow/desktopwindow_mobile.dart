import 'dart:io';
import 'dart:ui';
import 'package:blastapp/specific/desktopwindow/desktopwindow.dart';
import 'package:window_manager/window_manager.dart';

class BlastDesktopWindowMobile extends BlastDesktopWindow {
  @override
  void setMinWindowSize() {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final window = WindowManager.instance.getCurrent()!;
      window.minimumSize = const Size(350, 350).toNative();
    }
  }
}

BlastDesktopWindow getBlastDesktopWindow() => BlastDesktopWindowMobile();
