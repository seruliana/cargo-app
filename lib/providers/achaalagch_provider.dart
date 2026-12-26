import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';

// db-ees ugugdul unshdag provider-uudiin niitleg heseg
// ugugdul ba aldaa 2uulaa null bol achaalj baina gesen ug
abstract class AchaalagchProvider<T> extends ChangeNotifier {
  T? _ugugdul;
  String? _aldaa;
  int _dugaar = 0;
  bool _haasan = false;

  T? get ugugdul => _ugugdul;
  String? get aldaa => _aldaa;

  // tus burdee yu unshihaa bichne
  @protected
  Future<T> unshih();

  Future<void> achaalah() async {
    // hurdan bichij haihad huuchin hariu suuld irvel toohgui
    final dugaar = ++_dugaar;
    T? shine;
    String? aldaa;
    try {
      shine = await unshih();
    } catch (e) {
      aldaa = aldaaText(e);
    }
    if (dugaar != _dugaar) return;
    _ugugdul = shine;
    _aldaa = aldaa;
    medegdeh();
  }

  // delgets haagdsanii daraa irsen hariug delgets ruu yavuulahgui
  @protected
  void medegdeh() {
    if (!_haasan) notifyListeners();
  }

  // aldaanii daraa "Дахин оролдох" darahad
  Future<void> dahinOroldoh() {
    _aldaa = null;
    medegdeh();
    return achaalah();
  }

  @override
  void dispose() {
    _haasan = true;
    super.dispose();
  }
}
