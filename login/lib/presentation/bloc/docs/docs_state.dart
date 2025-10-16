part of 'docs_cubit.dart';

enum DocsStatus { initial, loading, loaded, uploading, error }

class DocsState extends Equatable {
  final DocsStatus status;
  final List<PdfDocument> documents;
  final String? error;
  final String? openUrl;

  const DocsState({
    required this.status,
    this.documents = const [],
    this.error,
    this.openUrl,
  });

  const DocsState.initial() : this(status: DocsStatus.initial);

  DocsState copyWith({
    DocsStatus? status,
    List<PdfDocument>? documents,
    String? error,
    String? openUrl,
  }) {
    return DocsState(
      status: status ?? this.status,
      documents: documents ?? this.documents,
      error: error,
      openUrl: openUrl,
    );
  }

  @override
  List<Object?> get props => [status, documents, error, openUrl];
}