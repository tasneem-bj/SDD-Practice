import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The time now. Tests replace it.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// For a screen that asks for a code: the time until a new one can be sent. It
/// starts when the screen opens.
mixin ResendCountdown<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// The API sends one code per minute.
  static const _resendDelay = Duration(minutes: 1);

  late DateTime _resendAt;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Compares with the clock, because timers stop while the parent reads the
  /// email in another app.
  void startCountdown() {
    _resendAt = ref.read(nowProvider)().add(_resendDelay);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (secondsLeft == 0) timer.cancel();
      setState(() {});
    });
  }

  int get secondsLeft {
    final left = _resendAt.difference(ref.read(nowProvider)());
    return left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
  }

  /// Such as "(00:45)", or null when a new code can be sent.
  String? get countdown {
    final left = secondsLeft;
    if (left == 0) return null;
    final minutes = '${left ~/ 60}'.padLeft(2, '0');
    final seconds = '${left % 60}'.padLeft(2, '0');
    return '($minutes:$seconds)';
  }
}
