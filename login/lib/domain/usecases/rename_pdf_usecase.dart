import '../entities/pdf_document.dart';
import '../repositories/storage_repository.dart';

class RenamePdfUseCase {
  final StorageRepository repo;
  const RenamePdfUseCase(this.repo);

  Future<PdfDocument> call({
    required String userId,
    required String oldPath,
    required String newTitle,
  }) => repo.renameUserPdf(userId: userId, oldPath: oldPath, newTitle: newTitle);
}