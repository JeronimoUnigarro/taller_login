import '../entities/pdf_document.dart';
import '../repositories/storage_repository.dart';

class GetUserPdfsUseCase {
  final StorageRepository repo;
  const GetUserPdfsUseCase(this.repo);

  Future<List<PdfDocument>> call(String userId) => repo.listUserPdfs(userId);
}