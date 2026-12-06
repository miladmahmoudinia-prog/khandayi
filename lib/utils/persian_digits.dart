String toPersianDigits(Object input) {
  const en = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
  const fa = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  var out = input.toString();
  for (var i = 0; i < 10; i++) {
    out = out.replaceAll(en[i], fa[i]);
  }
  return out;
}

extension PersianDigitsString on String {
  String get fa => toPersianDigits(this);
}

extension PersianDigitsNum on num {
  String get fa => toPersianDigits(this);
}
