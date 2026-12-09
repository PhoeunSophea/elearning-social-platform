import 'package:flutter/material.dart';

// Global singleton — ធានាថាមានតែ picker តែមួយប៉ុណ្ណោះលេចនៅពេលណាមួយ
// ហើយអាចបិទបាននៅពីខាងក្រៅ (ឧ. ពេល scroll)
class ReactionPickerController {
  static OverlayEntry? _current;

  static void dismiss() {
    _current?.remove();
    _current = null;
  }

  static void show(BuildContext context, OverlayEntry entry) {
    dismiss(); // បិទ picker ចាស់ (បើមាន) មុននឹងបើកថ្មី
    _current = entry;
    Overlay.of(context).insert(entry);
  }
}