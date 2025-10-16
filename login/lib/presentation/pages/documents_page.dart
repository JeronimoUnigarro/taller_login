import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';

import '../../domain/entities/pdf_document.dart';
import '../bloc/auth/auth_cubit.dart';
import '../bloc/docs/docs_cubit.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});

  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> {
  @override
  void initState() {
    super.initState();
    context.read<DocsCubit>().loadDocs();
  }

  Future<void> _pickAndUploadWithTitle() async {
    try {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        withData: true,
      );
      if (res == null || res.files.isEmpty) return;
      final file = res.files.first;
      final bytes = file.bytes;
      final name = file.name;
      if (bytes == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo leer el archivo')));
        return;
      }
      // Dialog para título
      final ctrl = TextEditingController(text: _suggestTitleFromName(name));
      final title = await showDialog<String>(
        context: context,
        barrierDismissible: true,
        builder: (ctx) {
          return AlertDialog(
            title: const Text('Agregar título'),
            content: TextField(
              controller: ctrl,
              decoration: const InputDecoration(hintText: 'Ej. SOAT póliza 2024'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
              ElevatedButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: const Text('Guardar')),
            ],
          );
        },
      );
      if (title == null || title.isEmpty) return;
      await context.read<DocsCubit>().uploadPdfWithTitle(title: title, bytes: bytes, originalName: name);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  String _suggestTitleFromName(String name) {
    final dotIndex = name.lastIndexOf('.');
    final base = dotIndex != -1 ? name.substring(0, dotIndex) : name;
    // Limpiar y acortar
    var t = base.trim();
    t = t.replaceAll(RegExp(r'\s+'), ' ');
    t = t.replaceAll(RegExp(r'[^A-Za-z0-9 _.-]'), '');
    if (t.length > 50) t = t.substring(0, 50);
    return t.isEmpty ? 'Documento' : t;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis documentos PDF'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: () => context.read<DocsCubit>().loadDocs(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              await context.read<AuthCubit>().signOut();
              if (!mounted) return;
              Navigator.of(context).pushReplacementNamed('/');
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickAndUploadWithTitle,
        label: const Text('Subir PDF'),
        icon: const Icon(Icons.upload_file),
      ),
      body: BlocConsumer<DocsCubit, DocsState>(
        listener: (context, state) async {
          if (state.error != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error!)));
          }
          final url = state.openUrl;
          if (url != null) {
            final uri = Uri.parse(url);
            await launchUrl(uri, mode: LaunchMode.externalApplication);
            // clear openUrl to avoid re-open
            context.read<DocsCubit>().clearOpenUrl();
          }
        },
        builder: (context, state) {
          if (state.status == DocsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = state.documents;
          if (docs.isEmpty) {
            return _EmptyView(onUpload: _pickAndUploadWithTitle);
          }
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFFDFCFB), Color(0xFFEAF2F8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 600;
                return Padding(
                  padding: const EdgeInsets.all(12),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                                child: Icon(Icons.folder_shared_outlined, color: Theme.of(context).colorScheme.onSecondaryContainer),
                              ),
                              title: const Text('Tus documentos'),
                              subtitle: Text('${docs.length} archivos guardados'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(child: _DocsList(docs: docs, isWide: isWide)),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _DocsList extends StatelessWidget {
  final List<PdfDocument> docs;
  final bool isWide;
  const _DocsList({required this.docs, required this.isWide});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('yyyy-MM-dd HH:mm');
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemBuilder: (_, i) {
        final d = docs[i];
        return Card(
          child: ListTile(
            onTap: () => context.read<DocsCubit>().openDoc(d),
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: const Icon(Icons.picture_as_pdf, color: Colors.white),
            ),
            title: Text(
              d.title ?? _displayTitleFromName(d.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Archivo: ${_displayFileName(d.name)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      avatar: const Icon(Icons.edit, size: 16),
                      label: Text('Título: ${fmt.format(_titleUpdatedAt(d.name))}'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.schedule, size: 16),
                      label: Text('Subido: ${fmt.format(d.uploadedAt)}'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.data_object, size: 16),
                      label: Text('${(d.size / 1024).round()} KB'),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Wrap(
              spacing: 8,
              children: [
                IconButton(
                  tooltip: 'Ver',
                  onPressed: () => context.read<DocsCubit>().openDoc(d),
                  icon: const Icon(Icons.visibility),
                ),
                IconButton(
                  tooltip: 'Editar título',
                  onPressed: () async {
                    final ctrl = TextEditingController(text: d.title ?? _displayTitleFromName(d.name));
                    final newTitle = await showDialog<String>(
                      context: context,
                      barrierDismissible: true,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Editar título'),
                        content: TextField(
                          controller: ctrl,
                          decoration: const InputDecoration(hintText: 'Nuevo título'),
                        ),
                        actions: [
                          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
                          ElevatedButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: const Text('Guardar')),
                        ],
                      ),
                    );
                    if (newTitle != null && newTitle.isNotEmpty) {
                      await context.read<DocsCubit>().renameDocTitle(d, newTitle);
                    }
                  },
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  onPressed: () => context.read<DocsCubit>().deleteDoc(d),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemCount: docs.length,
    );
  }

  String _displayTitleFromName(String name) {
    final parts = name.split('__');
    if (parts.length >= 2) return parts[1];
    // Sin título explícito: quitar timestamp si existe
    return name.replaceFirst(RegExp(r'^\d+[_]'), '');
  }

  String _displayFileName(String name) {
    final parts = name.split('__');
    if (parts.length >= 3) return parts.last;
    return name.replaceFirst(RegExp(r'^\d+[_]'), '');
  }

  DateTime _titleUpdatedAt(String name) {
    // timestamp es el prefijo numérico antes de '__' o '_'
    final idx = name.indexOf('__');
    String tsStr;
    if (idx != -1) {
      tsStr = name.substring(0, idx);
    } else {
      final idx2 = name.indexOf('_');
      tsStr = idx2 != -1 ? name.substring(0, idx2) : '';
    }
    final ts = int.tryParse(tsStr);
    if (ts == null) return DateTime.now();
    return DateTime.fromMillisecondsSinceEpoch(ts);
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onUpload;
  const _EmptyView({required this.onUpload});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.picture_as_pdf, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text('Aún no tienes documentos'),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: onUpload,
            icon: const Icon(Icons.upload_file),
            label: const Text('Subir tu primer PDF'),
          ),
        ],
      ),
    );
  }
}