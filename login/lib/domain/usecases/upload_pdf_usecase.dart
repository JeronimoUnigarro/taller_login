import '../entities/pdf_document.dart';
import '../repositories/storage_repository.dart';

class UploadPdfUseCase {
  final StorageRepository repo;
  const UploadPdfUseCase(this.repo);

  Future<PdfDocument> call({
    required String userId,
    required String fileName,
    required List<int> bytes,
    String? title,
  }) => repo.uploadUserPdf(userId: userId, fileName: fileName, bytes: bytes, title: title);
}