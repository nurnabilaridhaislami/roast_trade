import 'dart:html' as html;

void printReport(String document) {
  final blob = html.Blob([document], 'text/html');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final openedWindow = html.window.open(url, '_blank');
  if (openedWindow == null) {
    html.Url.revokeObjectUrl(url);
    throw StateError('Browser memblokir jendela cetak laporan.');
  }
}
