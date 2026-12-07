class UiUtils {
  static String fmtNum(double v, [int decimals = 1]) => v.toStringAsFixed(decimals).replaceAll('.', ',');
}