import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/app_env.dart';
import 'core/theme/app_theme.dart';
import 'presentation/bloc/auth/auth_cubit.dart';
import 'presentation/bloc/docs/docs_cubit.dart';
import 'presentation/pages/documents_page.dart';
import 'presentation/pages/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');
  final env = AppEnv.fromDotEnv(dotenv.env);

  await Supabase.initialize(
    url: env.supabaseUrl,
    anonKey: env.supabaseAnonKey,
  );

  runApp(MyApp(env: env));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.env});

  final AppEnv env;

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthCubit(client)),
        BlocProvider(create: (_) => DocsCubit(client, env.bucket, env.maxUploadMb)),
      ],
      child: MaterialApp(
        title: env.appName,
        theme: AppTheme.light,
        initialRoute: client.auth.currentUser == null ? '/' : '/docs',
        routes: {
          '/': (_) => const LoginPage(),
          '/docs': (_) => const DocumentsPage(),
        },
      ),
    );
  }
}
