import 'package:flutter/material.dart';
import 'tokens.dart';

/// White menu panel: 12 radius, g3 border, soft navy shadow.
MenuStyle kMenuStyle() => MenuStyle(
      backgroundColor: const WidgetStatePropertyAll(K.g0),
      surfaceTintColor: const WidgetStatePropertyAll(K.g0),
      elevation: const WidgetStatePropertyAll(8),
      padding: const WidgetStatePropertyAll(EdgeInsets.all(6)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), side: const BorderSide(color: K.g3))),
      shadowColor: WidgetStatePropertyAll(K.shell.withAlpha(0x40)),
    );
