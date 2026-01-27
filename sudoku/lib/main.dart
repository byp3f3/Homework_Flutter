import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'widgets/sudoku_main_screen.dart';
import 'interceptors/logging_interceptor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupService();
  runApp(const SudokuApp());
}

void setupService() {
  GetIt.instance.registerLazySingleton(() => Dio(
        BaseOptions(
          baseUrl: 'https://api.api-ninjas.com/v1/',
          headers: {'X-Api-Key': 'cPsZ5ibb5FWQG1iyv2TEVysSoF0IlbhZ4lb6BNXJ'},
        ),
      )..interceptors.addAll([
          LoggingInterceptor(),
          PrettyDioLogger(),
        ]));
}

class SudokuApp extends StatelessWidget {
  const SudokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Судоку',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const SudokuMainScreen(),
    );
  }
}