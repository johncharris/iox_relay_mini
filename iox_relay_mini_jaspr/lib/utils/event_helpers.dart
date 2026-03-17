import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Mixin providing type-safe event handler helpers for Jaspr components
mixin EventHelpers {
  String getInputValue(dynamic event) {
    try {
      final jsEvent = event as JSObject;
      final target = jsEvent['target'] as JSObject?;
      if (target != null) {
        final value = target['value'];
        if (value != null) {
          return (value as JSString).toDart;
        }
      }
    } catch (_) {}
    return '';
  }

  bool getCheckboxValue(dynamic event) {
    try {
      final jsEvent = event as JSObject;
      final target = jsEvent['target'] as JSObject?;
      if (target != null) {
        final checked = target['checked'];
        if (checked != null) {
          return (checked as JSBoolean).toDart;
        }
      }
    } catch (_) {}
    return false;
  }

  String getSelectValue(dynamic event) {
    try {
      final jsEvent = event as JSObject;
      final target = jsEvent['target'] as JSObject?;
      if (target != null) {
        final value = target['value'];
        if (value != null) {
          return (value as JSString).toDart;
        }
      }
    } catch (_) {}
    return '';
  }

  int? getIntValue(dynamic event) {
    final stringValue = getInputValue(event);
    if (stringValue.isEmpty) return null;
    return int.tryParse(stringValue);
  }

  double? getDoubleValue(dynamic event) {
    final stringValue = getInputValue(event);
    if (stringValue.isEmpty) return null;
    return double.tryParse(stringValue);
  }
}
