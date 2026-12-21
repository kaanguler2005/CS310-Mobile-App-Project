String textField(Object? value, {String fallback = ''}) {
  return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
}

int countField(Object? value) => value is int && value >= 0 ? value : 0;

String storedTextField(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;
