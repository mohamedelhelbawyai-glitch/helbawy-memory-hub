import 'package:equatable/equatable.dart';

enum ThemePreference { light, dark, system }

enum LanguagePreference { english, arabic, system }

final class AppPreferences extends Equatable {
  const AppPreferences({
    this.theme = ThemePreference.system,
    this.language = LanguagePreference.system,
    this.isWelcomeFinished = false,
  });

  final ThemePreference theme;
  final LanguagePreference language;
  final bool isWelcomeFinished;

  AppPreferences copyWith({
    ThemePreference? theme,
    LanguagePreference? language,
    bool? isWelcomeFinished,
  }) {
    return AppPreferences(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      isWelcomeFinished: isWelcomeFinished ?? this.isWelcomeFinished,
    );
  }

  @override
  List<Object?> get props => [theme, language, isWelcomeFinished];
}
