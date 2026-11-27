/// Розмір файлу українською: «84 КБ», «1,2 МБ».
String formatFileSize(int bytes) {
  const kb = 1024;
  const mb = kb * 1024;
  if (bytes >= mb) {
    return '${(bytes / mb).toStringAsFixed(1).replaceAll('.', ',')} МБ';
  }
  if (bytes >= kb) return '${(bytes / kb).round()} КБ';
  return '$bytes Б';
}
