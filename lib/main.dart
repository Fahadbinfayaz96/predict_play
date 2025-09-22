import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:predict_play/features/auth/domain/repository/auth_repo.dart';
import 'package:predict_play/features/auth/logic/blocs/auths/login_bloc/login_bloc_bloc.dart';
import 'package:predict_play/features/dashboard/domain/repository/dashboard_repository.dart';
import 'package:predict_play/features/dashboard/logic/blocs/event_bloc/events_bloc.dart';
import 'package:predict_play/features/dashboard/logic/blocs/teams_bloc/team_bloc.dart';
import 'firebase_options.dart';
import 'features/auth/presentation/views/login_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const PredictPlayApp());
}

class PredictPlayApp extends StatelessWidget {
  const PredictPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => LoginBloc(authRepository: AuthRepository()),
        ),
        BlocProvider(
          create: (context) => EventBloc(repo: FirestoreRepository()),
        ),
        BlocProvider(
          create: (context) => TeamBloc(repo: FirestoreRepository()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        // theme: AppTheme.lightTheme,
        // darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: LoginView(),
      ),
    );
  }
}
