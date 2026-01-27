import 'package:flutter/material.dart';
import 'sudoku_cell.dart';

class SudokuBoard extends StatelessWidget {
  final List<List<int?>> puzzle;
  final List<List<int>> solution;
  final List<List<bool>> editableCells;
  final List<List<bool>> errorCells;
  final int selectedRow;
  final int selectedCol;
  final ValueChanged<int> onCellSelected;
  final void Function(int, int, String) onCellValueChanged;

  const SudokuBoard({
    super.key,
    required this.puzzle,
    required this.solution,
    required this.editableCells,
    required this.errorCells,
    required this.selectedRow,
    required this.selectedCol,
    required this.onCellSelected,
    required this.onCellValueChanged,
  });

  bool _isRightBlockBorder(int col) {
    return (col + 1) % 3 == 0;
  }
  
  bool _isBottomBlockBorder(int row) {
    return (row + 1) % 3 == 0;
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: 3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 9,
            crossAxisSpacing: 0,
            mainAxisSpacing: 0,
          ),
          itemCount: 81,
          itemBuilder: (context, index) {
            final row = index ~/ 9;
            final col = index % 9;
            
            return SudokuCell(
              value: puzzle[row][col],
              isEditable: editableCells[row][col],
              isSelected: selectedRow == row && selectedCol == col,
              hasError: errorCells[row][col],
              isRightBlockBorder: _isRightBlockBorder(col),
              isBottomBlockBorder: _isBottomBlockBorder(row),
              onTap: () => onCellSelected(index),
              onChanged: (value) => onCellValueChanged(row, col, value),
            );
          },
        ),
      ),
    );
  }
}