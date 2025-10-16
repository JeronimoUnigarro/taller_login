import '../repositories/storage_repository.dart';

class GetDownloadUrlUseCase {
  final StorageRepository repo;
  const GetDownloadUrlUseCase(this.repo);

  Future<String> call({required String path, Duration expiresIn = const Duration(minutes: 60)}) =>
      repo.getSignedUrl(path: path, expiresIn: expiresIn);
}