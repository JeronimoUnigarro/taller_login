import '../repositories/storage_repository.dart';

class DeletePdfUseCase {
  final StorageRepository repo;
  const DeletePdfUseCase(this.repo);

  Future<void> call({required String userId, required String path}) =>
      repo.deleteUserPdf(userId: userId, path: path);
}