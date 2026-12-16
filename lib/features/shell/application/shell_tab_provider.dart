import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The shell's tabs, in bottom-bar order.
abstract final class ShellTab {
  static const int home = 0;
  static const int store = 1;
  static const int doctor = 2;
  static const int garden = 3;
  static const int profile = 4;
}

/// Which shell tab is showing; any screen can switch it.
class ShellTabController extends Notifier<int> {
  @override
  int build() => ShellTab.home;

  void go(int index) => state = index;
}

final shellTabProvider =
    NotifierProvider<ShellTabController, int>(ShellTabController.new);
