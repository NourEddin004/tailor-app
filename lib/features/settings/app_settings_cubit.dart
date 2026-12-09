import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends Equatable {
  const AppSettings({this.textSize = 0, this.notifications = true});

  /// 0 normal, 1 large, 2 larger.
  final int textSize;
  final bool notifications;

  double get textScale => const [1.0, 1.12, 1.25][textSize];

  @override
  List<Object?> get props => [textSize, notifications];
}

/// Settings kept on the phone (not in the account).
class AppSettingsCubit extends Cubit<AppSettings> {
  AppSettingsCubit() : super(const AppSettings());

  static const _textKey = 'textSize';
  static const _notifKey = 'notifications';

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      emit(AppSettings(
        textSize: (p.getInt(_textKey) ?? 0).clamp(0, 2),
        notifications: p.getBool(_notifKey) ?? true,
      ));
    } catch (_) {
      // Keep defaults if storage is unavailable.
    }
  }

  Future<void> setTextSize(int size) async {
    emit(AppSettings(textSize: size, notifications: state.notifications));
    try {
      (await SharedPreferences.getInstance()).setInt(_textKey, size);
    } catch (_) {}
  }

  Future<void> setNotifications(bool on) async {
    emit(AppSettings(textSize: state.textSize, notifications: on));
    try {
      (await SharedPreferences.getInstance()).setBool(_notifKey, on);
    } catch (_) {}
  }
}
