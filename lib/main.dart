import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:teinte/blocs/analysis/analysis_bloc.dart';
import 'package:teinte/blocs/auth/auth_bloc.dart';
import 'package:teinte/core/theme/app_theme.dart';
import 'package:teinte/data/repositories/analysis_repository.dart';
import 'package:teinte/data/repositories/user_repository.dart';
import 'package:teinte/data/services/face_detection_service.dart';
import 'package:teinte/data/repositories/chat_repository.dart';
import 'package:teinte/data/services/firebase_auth_service.dart';
import 'package:teinte/data/services/groq_api_service.dart';
import 'package:teinte/data/services/groq_chat_service.dart';
import 'package:teinte/data/services/skin_analysis_service.dart';
import 'package:teinte/data/services/skin_issue_service.dart';
import 'package:teinte/firebase_options.dart';
import 'package:teinte/routes/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const TeinteApp());
}

class TeinteApp extends StatefulWidget {
  const TeinteApp({super.key});

  @override
  State<TeinteApp> createState() => _TeinteAppState();
}

class _TeinteAppState extends State<TeinteApp> {
  late final FirebaseAuthService _authService;
  late final AuthBloc _authBloc;
  late final AnalysisBloc _analysisBloc;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authService = FirebaseAuthService();
    _authBloc = AuthBloc(
      authService: _authService,
      userRepository: UserRepository(),
    );

    _analysisBloc = AnalysisBloc(
      faceDetectionService: FaceDetectionService(),
      skinAnalysisService: SkinAnalysisService(),
      skinIssueService: SkinIssueService(),
      groqApiService: GroqApiService(),
      analysisRepository: AnalysisRepository(),
    );

    _appRouter = AppRouter(
      authBloc: _authBloc,
      analysisBloc: _analysisBloc,
    );

    _authBloc.add(const AuthStarted());
  }

  @override
  void dispose() {
    _authBloc.close();
    _analysisBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => ChatRepository()),
        RepositoryProvider(create: (_) => GroqChatService()),
      ],
      child: MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<AnalysisBloc>.value(value: _analysisBloc),
      ],
      child: MaterialApp.router(
        title: 'Teinte',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: _appRouter.router,
      ),
      ),
    );
  }
}
