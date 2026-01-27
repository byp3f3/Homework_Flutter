import 'package:flutter/material.dart';
import '../services/sudoku_service.dart';
import 'sudoku_board.dart';

class SudokuMainScreen extends StatefulWidget {
  const SudokuMainScreen({super.key});

  @override
  State<SudokuMainScreen> createState() => _SudokuMainScreenState();
}

class _SudokuMainScreenState extends State<SudokuMainScreen> {
  final _sudokuService = SudokuService();
  
  List<List<int?>> _puzzle = List.generate(9, (_) => List.filled(9, null));
  List<List<int>> _solution = List.generate(9, (_) => List.filled(9, 0));
  List<List<bool>> _editableCells = List.generate(9, (_) => List.filled(9, false));
  List<List<bool>> _errorCells = List.generate(9, (_) => List.filled(9, false));
  
  String _currentDifficulty = 'medium';
  bool _isLoading = false;
  bool _gameCompleted = false;
  int _selectedRow = -1;
  int _selectedCol = -1;
  int _errorsCount = 0;
  int _movesCount = 0;
  
  final List<Map<String, String>> _difficulties = [
    {'name': 'Простой', 'value': 'easy'},
    {'name': 'Средний', 'value': 'medium'},
    {'name': 'Сложный', 'value': 'hard'},
  ];

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  Future<void> _startNewGame() async {
    setState(() {
      _isLoading = true;
      _gameCompleted = false;
      _errorsCount = 0;
      _movesCount = 0;
      _selectedRow = -1;
      _selectedCol = -1;
    });

    try {
      final puzzleData = await _sudokuService.fetchSudokuPuzzle(
        difficulty: _currentDifficulty,
      );

      final puzzleRaw = puzzleData['puzzle'] as List;
      final solutionRaw = puzzleData['solution'] as List;
      
      final puzzle = List<List<int?>>.generate(9, (i) {
        return List<int?>.generate(9, (j) {
          final cell = puzzleRaw[i][j];

          if (cell == null) return null;
          if (cell is int && cell == 0) return null;

          return cell as int;
        });
      });

      final solution = List<List<int>>.generate(9, (i) =>
        List<int>.generate(9, (j) => solutionRaw[i][j] as int)
      );

      final editableCells = List<List<bool>>.generate(9, (i) =>
          List<bool>.generate(9, (j) => puzzle[i][j] == null));

      final errorCells = List<List<bool>>.generate(9, (i) =>
          List<bool>.generate(9, (j) => false));

      setState(() {
        _puzzle = puzzle;
        _solution = solution;
        _editableCells = editableCells;
        _errorCells = errorCells;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка загрузки: $e')),
        );
      }
    }
  }

  void _selectCell(int index) {
    final row = index ~/ 9;
    final col = index % 9;
    
    if (_editableCells[row][col]) {
      setState(() {
        _selectedRow = row;
        _selectedCol = col;
      });
    }
  }

  void _updateCellValue(int row, int col, String value) {
    // Обновляем только редактируемые ячейки
    if (!_editableCells[row][col]) return;

    if (value.isEmpty) {
      setState(() {
        _puzzle[row][col] = null;
        _errorCells[row][col] = false;
        // Пересчитываем количество ошибок
        _errorsCount = _errorCells
            .expand((r) => r)
            .where((e) => e)
            .length;
      });
      return;
    }

    final intValue = int.tryParse(value);
    if (intValue != null && intValue >= 1 && intValue <= 9) {
      setState(() {
        _puzzle[row][col] = intValue;
        _movesCount++;

        // Мгновенная проверка ошибки для этой ячейки
        _errorCells[row][col] = intValue != _solution[row][col];

        // Пересчитываем общее число ошибок
        _errorsCount = _errorCells
            .expand((r) => r)
            .where((e) => e)
            .length;
      });
    }
  }

  void _changeDifficulty(String difficulty) {
    setState(() {
      _currentDifficulty = difficulty;
    });
    _startNewGame();
  }

  void _validateSolution() {
    bool isComplete = true;
    bool hasErrors = false;
    int errorsFound = 0;
    
    final newErrorCells = List<List<bool>>.generate(9, (i) =>
        List<bool>.generate(9, (j) => false));
    
    for (int i = 0; i < 9; i++) {
      for (int j = 0; j < 9; j++) {
        if (_editableCells[i][j]) {
          if (_puzzle[i][j] == null) {
            isComplete = false;
          } 
          else if (_puzzle[i][j] != _solution[i][j]) {
            hasErrors = true;
            newErrorCells[i][j] = true;
            errorsFound++;
          }
        }
      }
    }
    
    setState(() {
      _errorCells = newErrorCells;
      _errorsCount = errorsFound;
    });
    
    if (!isComplete) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Заполните все ячейки!'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } else if (hasErrors) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Есть ошибки! Найдено: $errorsFound'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      setState(() {
        _gameCompleted = true;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Поздравляем! Судоку решена правильно! 🎉'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Судоку'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _difficulties.map((difficulty) {
                return ChoiceChip(
                  label: Text(difficulty['name']!),
                  selected: _currentDifficulty == difficulty['value'],
                  onSelected: (selected) {
                    if (selected) {
                      _changeDifficulty(difficulty['value']!);
                    }
                  },
                );
              }).toList(),
            ),
            
            const SizedBox(height: 20),
            
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Ходы', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('$_movesCount'),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Ошибки', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('$_errorsCount', style: const TextStyle(color: Colors.red)),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('Статус', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          _gameCompleted ? 'Победа!' : 'В игре',
                          style: TextStyle(
                            color: _gameCompleted ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _puzzle.isEmpty
                      ? const Center(child: Text('Загрузка...'))
                      : SudokuBoard(
                          puzzle: _puzzle,
                          solution: _solution,
                          editableCells: _editableCells,
                          errorCells: _errorCells,
                          selectedRow: _selectedRow,
                          selectedCol: _selectedCol,
                          onCellSelected: _selectCell,
                          onCellValueChanged: _updateCellValue,
                        ),
            ),
            
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _startNewGame,
                  child: const Text('Новая игра'),
                ),
                ElevatedButton(
                  onPressed: _validateSolution,
                  child: const Text('Проверить'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}