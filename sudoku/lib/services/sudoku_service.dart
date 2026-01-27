import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

final service = GetIt.instance;

class SudokuService {
  Future<Map<String, dynamic>> fetchSudokuPuzzle({String difficulty = 'medium'}) async {
    try {
      final response = await service<Dio>().get(
        '/sudokugenerate',
        queryParameters: {
          'difficulty': difficulty,
        },
      );

      final Map<String, dynamic> data = response.data as Map<String, dynamic>;
      
      if (data.containsKey('puzzle') && data.containsKey('solution')) {
        return data;
      }
      
      throw Exception('Неверный формат данных');
      
    } on DioException catch (e) {
      print('Ошибка API: ${e.message}');
      if (e.response != null) {
        print('Статус: ${e.response?.statusCode}');
        print('Тело: ${e.response?.data}');
      }
      rethrow;
    } catch (e) {
      print('Неожиданная ошибка: $e');
      rethrow;
    }
  }
}