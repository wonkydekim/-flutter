String formatDate(String value) {
  return DateTime.parse(value).toLocal().toString().substring(0, 16);
}
