import '../entities/pdf_document.dart';

abstract class StorageRepository {
  Future<List<PdfDocument>> listUserPdfs(String userId);
  Future<PdfDocument> uploadUserPdf({
    required String userId,
    required String fileName,
    required List<int> bytes,
    String? title,
  });
  Future<PdfDocument> renameUserPdf({
    required String userId,
    required String oldPath,
    required String newTitle,
  });
  Future<void> deleteUserPdf({
    required String userId,
    required String path,
  });
  Future<String> getSignedUrl({
    required String path,
    Duration expiresIn,
  });
}