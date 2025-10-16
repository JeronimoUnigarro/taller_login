class AppEnv {
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String bucket;
  final int maxUploadMb;
  final String appName;

  const AppEnv({
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.bucket,
    required this.maxUploadMb,
    required this.appName,
  });

  factory AppEnv.fromDotEnv(Map<String, String> env) {
    final url = env['SUPABASE_URL'] ?? '';
    final key = env['SUPABASE_ANON_KEY'] ?? '';
    final bucket = env['SUPABASE_BUCKET'] ?? 'bucket_login';
    final maxMb = int.tryParse(env['MAX_UPLOAD_MB'] ?? '10') ?? 10;
    final appName = env['APP_NAME'] ?? 'Gestor personal de documentos PDF';
    return AppEnv(
      supabaseUrl: url,
      supabaseAnonKey: key,
      bucket: bucket,
      maxUploadMb: maxMb,
      appName: appName,
    );
  }
}