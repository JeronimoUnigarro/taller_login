import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../data/storage/supabase_storage_repository.dart';
import '../../../domain/entities/pdf_document.dart';
import '../../../domain/usecases/delete_pdf_usecase.dart';
import '../../../domain/usecases/get_download_url_usecase.dart';
import '../../../domain/usecases/get_user_pdfs_usecase.dart';
import '../../../domain/usecases/upload_pdf_usecase.dart';
import '../../../domain/usecases/rename_pdf_usecase.dart';

part 'docs_state.dart';

class DocsCubit extends Cubit<DocsState> {
  final GetUserPdfsUseCase _getUserPdfs;
  final UploadPdfUseCase _uploadPdf;
  final DeletePdfUseCase _deletePdf;
  final GetDownloadUrlUseCase _getDownloadUrl;
  final RenamePdfUseCase _renamePdf;
  final int maxUploadMb;

  DocsCubit(SupabaseClient client, String bucket, this.maxUploadMb)
      : _getUserPdfs = GetUserPdfsUseCase(SupabaseStorageRepository(client, bucket)),
        _uploadPdf = UploadPdfUseCase(SupabaseStorageRepository(client, bucket)),
        _deletePdf = DeletePdfUseCase(SupabaseStorageRepository(client, bucket)),
        _getDownloadUrl = GetDownloadUrlUseCase(SupabaseStorageRepository(client, bucket)),
        _renamePdf = RenamePdfUseCase(SupabaseStorageRepository(client, bucket)),
        super(const DocsState.initial());

  String? get _userId => Supabase.instance.client.auth.currentUser?.id;

  Future<void> loadDocs() async {
    final uid = _userId;
    if (uid == null) {
      emit(state.copyWith(status: DocsStatus.error, error: 'Sesión inválida'));
      return;
    }
    emit(state.copyWith(status: DocsStatus.loading));
    try {
      final docs = await _getUserPdfs(uid);
      emit(state.copyWith(status: DocsStatus.loaded, documents: docs));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: DocsStatus.error, error: msg));
    }
  }

  Future<void> pickAndUploadPdf() async {
    final uid = _userId;
    if (uid == null) {
      emit(state.copyWith(status: DocsStatus.error, error: 'Sesión inválida'));
      return;
    }
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final file = res.files.first;
      final bytes = file.bytes;
      final name = file.name;
      if (bytes == null) {
        emit(state.copyWith(status: DocsStatus.error, error: 'No se pudo leer el archivo'));
        return;
      }
      if (bytes.length > maxUploadMb * 1024 * 1024) {
        emit(state.copyWith(status: DocsStatus.error, error: 'El archivo supera ${maxUploadMb}MB'));
        return;
      }
      emit(state.copyWith(status: DocsStatus.uploading));
      final doc = await _uploadPdf(userId: uid, fileName: name, bytes: bytes);
      final updated = [doc, ...state.documents];
      emit(state.copyWith(status: DocsStatus.loaded, documents: updated));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: DocsStatus.error, error: msg));
    }
  }

  Future<void> uploadPdfWithTitle({
    required String title,
    required List<int> bytes,
    required String originalName,
  }) async {
    final uid = _userId;
    if (uid == null) {
      emit(state.copyWith(status: DocsStatus.error, error: 'Sesión inválida'));
      return;
    }
    try {
      if (!originalName.toLowerCase().endsWith('.pdf')) {
        emit(state.copyWith(status: DocsStatus.error, error: 'Solo se permiten archivos PDF (.pdf).'));
        return;
      }
      emit(state.copyWith(status: DocsStatus.uploading));
      final doc = await _uploadPdf(userId: uid, fileName: originalName, bytes: bytes, title: title);
      final updated = [doc, ...state.documents];
      emit(state.copyWith(status: DocsStatus.loaded, documents: updated));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: DocsStatus.error, error: msg));
    }
  }

  Future<void> deleteDoc(PdfDocument doc) async {
    final uid = _userId;
    if (uid == null) {
      emit(state.copyWith(status: DocsStatus.error, error: 'Sesión inválida'));
      return;
    }
    try {
      await _deletePdf(userId: uid, path: doc.path);
      final updated = state.documents.where((d) => d.path != doc.path).toList();
      emit(state.copyWith(status: DocsStatus.loaded, documents: updated));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: DocsStatus.error, error: msg));
    }
  }

  Future<void> openDoc(PdfDocument doc) async {
    try {
      final url = await _getDownloadUrl(path: doc.path);
      emit(state.copyWith(openUrl: url));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: DocsStatus.error, error: msg));
    }
  }

  void clearOpenUrl() => emit(state.copyWith(openUrl: null));

  Future<void> renameDocTitle(PdfDocument doc, String newTitle) async {
    final uid = _userId;
    if (uid == null) {
      emit(state.copyWith(status: DocsStatus.error, error: 'Sesión inválida'));
      return;
    }
    try {
      emit(state.copyWith(status: DocsStatus.uploading));
      final updatedDoc = await _renamePdf(userId: uid, oldPath: doc.path, newTitle: newTitle);
      final updatedList = state.documents.map((d) => d.path == doc.path ? updatedDoc : d).toList();
      emit(state.copyWith(status: DocsStatus.loaded, documents: updatedList));
    } catch (e) {
      final msg = e is AppFailure ? e.message : e.toString();
      emit(state.copyWith(status: DocsStatus.error, error: msg));
    }
  }
}