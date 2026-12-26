import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/services/api_service.dart';
import 'data/repositories/character_repository_impl.dart';
import 'presentation/cubit/character_cubit.dart';
import 'presentation/screens/home_screen.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(BlocProvider(create: (_) => CharacterCubit(CharacterRepositoryImpl(ApiService(), prefs))..init(), child: const RickApp()));
}
class RickApp extends StatelessWidget {
  const RickApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(debugShowCheckedModeBanner: false,
    title: 'Rick & Morty', theme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xff101820),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffa5e64b), brightness: Brightness.dark),
      cardTheme: const CardThemeData(color: Color(0xff1d2b35)),
      appBarTheme: const AppBarTheme(backgroundColor: Color(0xff101820))), home: const HomeScreen());
}
