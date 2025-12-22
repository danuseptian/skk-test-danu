import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Light-only theme provider.
/// Use `appThemeModeProvider` when a `ThemeMode` value is needed from Riverpod.
final appThemeModeProvider = Provider<ThemeMode>((ref) => ThemeMode.light);

/// Convenience getter for non-Riverpod code.
ThemeMode get appThemeMode => ThemeMode.light;
