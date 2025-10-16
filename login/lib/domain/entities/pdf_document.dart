class PdfDocument {
  final String path; // storage path
  final String name; // storage object name
  final String? title; // optional user-provided title
  final int size;
  final DateTime uploadedAt;

  const PdfDocument({
    required this.path,
    required this.name,
    this.title,
    required this.size,
    required this.uploadedAt,
  });
}