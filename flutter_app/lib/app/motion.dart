import 'package:flutter/material.dart';

/// Semua transisi dekoratif baru memakai durasi ini.
Duration motionDuration(
  BuildContext context, [
  Duration normal = const Duration(milliseconds: 220),
]) =>
    MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)
    ? Duration.zero
    : normal;
