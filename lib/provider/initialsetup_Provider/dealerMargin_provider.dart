import 'package:flutter_riverpod/flutter_riverpod.dart';

class DealerMargins {
  final String ms;
  final String xp95;
  final String hsd;
  final String xg;
  final String cng;
  final String lpg;

  DealerMargins({
    this.ms = '',
    this.xp95 = '',
    this.hsd = '',
    this.xg = '',
    this.cng = '',
    this.lpg = '',
  });

  DealerMargins copyWith({
    String? ms,
    String? xp95,
    String? hsd,
    String? xg,
    String? cng,
    String? lpg,
  }) {
    return DealerMargins(
      ms: ms ?? this.ms,
      xp95: xp95 ?? this.xp95,
      hsd: hsd ?? this.hsd,
      xg: xg ?? this.xg,
      cng: cng ?? this.cng,
      lpg: lpg ?? this.lpg,
    );
  }
}


class DealerMarginNotifier extends StateNotifier<DealerMargins> {
  DealerMarginNotifier() : super(DealerMargins());

  void update(String key, String value) {
    switch (key) {
      case 'MS':
        state = state.copyWith(ms: value);
        break;
      case 'XP 95':
        state = state.copyWith(xp95: value);
        break;
      case 'HSD':
        state = state.copyWith(hsd: value);
        break;
      case 'XG':
        state = state.copyWith(xg: value);
        break;
      case 'CNG':
        state = state.copyWith(cng: value);
        break;
      case 'LPG':
        state = state.copyWith(lpg: value);
        break;
    }
  }
}

final dealerMarginProvider = StateNotifierProvider<DealerMarginNotifier, DealerMargins>(
  (ref) => DealerMarginNotifier(),
);
