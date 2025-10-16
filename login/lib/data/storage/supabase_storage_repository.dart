import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_failure.dart';
import '../../domain/entities/pdf_document.dart';
import '../../domain/repositories/storage_repository.dart';

class SupabaseStorageRepository implements StorageRepository {
  final SupabaseClient client;
  final String bucket;

  const SupabaseStorageRepository(this.client, this.bucket);

  @override
  Future<List<PdfDocument>> listUserPdfs(String userId) async {
    try {
      final res = await client.storage.from(bucket).list(path: userId);
      return res
          .map((obj) => PdfDocument(
                path: '$userId/${obj.name}',
                name: obj.name,
                title: _extractTitleFromName(obj.name),
                size: _extractSize(obj.metadata),
                uploadedAt: _parseDate(obj.createdAt) ?? _parseDate(obj.updatedAt) ?? DateTime.now(),
              ))
          .toList();
    } catch (e) {
      throw AppFailure('No fue posible listar tus documentos. ${_msg(e)}');
    }
  }

  @override
  Future<PdfDocument> uploadUserPdf({
    required String userId,
    required String fileName,
    required List<int> bytes,
    String? title,
  }) async {
    // Validaciones de seguridad: tipo y tamaño
    final lower = fileName.toLowerCase();
    if (!lower.endsWith('.pdf')) {
      throw const AppFailure('Solo se permiten archivos PDF (.pdf).');
    }
    final sizeBytes = bytes.length;
    if (sizeBytes > 10 * 1024 * 1024) {
      throw const AppFailure('El archivo supera el límite de 10 MB.');
    }

    // Sanitizar nombre y título para evitar caracteres inválidos en Storage
    final baseName = _sanitizeFileName(fileName); // asegura .pdf
    final ts = DateTime.now().millisecondsSinceEpoch;
    final safeTitle = title != null && title.trim().isNotEmpty ? _slugifyTitle(title) : null;
    final safeName = safeTitle != null ? '${ts}__${safeTitle}__${baseName}' : '${ts}_${baseName}';
    final path = '$userId/$safeName';

    try {
      await client.storage.from(bucket).uploadBinary(
            path,
            Uint8List.fromList(bytes),
            fileOptions: const FileOptions(
              contentType: 'application/pdf',
              upsert: true,
            ),
          );
      // Obtener metadata mínima para la lista
      return PdfDocument(
        path: path,
        name: safeName,
        title: safeTitle,
        size: sizeBytes,
        uploadedAt: DateTime.now(),
      );
    } catch (e) {
      throw AppFailure('No fue posible subir el PDF. ${_msg(e)}');
    }
  }

  @override
  Future<PdfDocument> renameUserPdf({
    required String userId,
    required String oldPath,
    required String newTitle,
  }) async {
    try {
      final safeTitle = _slugifyTitle(newTitle);
      // extraer nombre antiguo
      final oldName = oldPath.split('/').last;
      // extraer basename (última parte cuando hay título), si no hay, quitar timestamp
      String baseName;
      final parts = oldName.split('__');
      if (parts.length >= 3) {
        baseName = parts.last; // basename.pdf
      } else {
        baseName = oldName.replaceFirst(RegExp(r'^\d+[_]'), '');
      }
      final ts = DateTime.now().millisecondsSinceEpoch;
      final newName = '${ts}__${safeTitle}__${baseName}';
      final newPath = '$userId/$newName';
      await client.storage.from(bucket).move(oldPath, newPath);
      return PdfDocument(
        path: newPath,
        name: newName,
        title: safeTitle,
        size: 0,
        uploadedAt: DateTime.now(),
      );
    } catch (e) {
      throw AppFailure('No fue posible renombrar el documento. ${_msg(e)}');
    }
  }

  @override
  Future<void> deleteUserPdf({required String userId, required String path}) async {
    try {
      await client.storage.from(bucket).remove([path]);
    } catch (e) {
      throw AppFailure('No fue posible eliminar el documento. ${_msg(e)}');
    }
  }

  @override
  Future<String> getSignedUrl({required String path, Duration expiresIn = const Duration(minutes: 60)}) async {
    try {
      final url = await client.storage.from(bucket).createSignedUrl(path, expiresIn.inSeconds);
      return url;
    } catch (e) {
      throw AppFailure('No fue posible generar el enlace de descarga. ${_msg(e)}');
    }
  }

  String _uniqueName(String fileName) {
    final ts = DateTime.now().millisecondsSinceEpoch;
    return '${ts}_$fileName';
  }

  String _msg(Object e) => e.toString();

  int _extractSize(dynamic metadata) {
    try {
      if (metadata is Map && metadata['size'] is int) {
        return metadata['size'] as int;
      }
    } catch (_) {}
    return 0;
  }

  DateTime? _parseDate(Object? v) {
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    return null;
  }

  // Reemplaza espacios por guiones bajos y elimina caracteres no permitidos
  // Permitidos: letras, números, punto, guion y guion bajo
  String _sanitizeFileName(String fileName) {
    var name = fileName.trim();
    // separar base y extensión
    final dotIndex = name.lastIndexOf('.');
    String base = dotIndex != -1 ? name.substring(0, dotIndex) : name;
    String ext = dotIndex != -1 ? name.substring(dotIndex + 1) : '';
    // normalizar espacios
    base = base.replaceAll(RegExp(r'\s+'), '_');
    // eliminar caracteres no permitidos
    base = base.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '');
    if (base.isEmpty) base = 'documento';
    // por seguridad, aseguramos extensión pdf
    ext = 'pdf';
    return '$base.$ext';
  }

  // Convierte un título libre en un slug corto y seguro
  String _slugifyTitle(String title) {
    var t = title.trim();
    if (t.isEmpty) return 'titulo';
    // normalizar espacios
    t = t.replaceAll(RegExp(r'\s+'), '_');
    // eliminar caracteres no permitidos
    t = t.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '');
    if (t.isEmpty) t = 'titulo';
    return t;
  }

  // Extrae el título desde el nombre del objeto si sigue el patrón ts__titulo__basename
  String? _extractTitleFromName(String name) {
    final parts = name.split('__');
    if (parts.length >= 2) {
      // parts[0] puede ser ts o ts_basename; parts[1] es el título slug
      return parts[1];
    }
    return null;
  }
}