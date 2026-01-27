import 'package:flutter/material.dart';

class SudokuCell extends StatelessWidget {
  final int? value;
  final bool isEditable;
  final bool isSelected;
  final bool hasError;
  final bool isRightBlockBorder;
  final bool isBottomBlockBorder;
  final VoidCallback onTap;
  final ValueChanged<String>? onChanged;

  const SudokuCell({
    super.key,
    this.value,
    required this.isEditable,
    required this.isSelected,
    required this.hasError,
    required this.isRightBlockBorder,
    required this.isBottomBlockBorder,
    required this.onTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.blue.withOpacity(0.3)
              : hasError
                  ? Colors.red.withOpacity(0.3)
                  : isEditable
                      ? Colors.white
                      : Colors.grey.withOpacity(0.1),
          border: Border(
            left: const BorderSide(color: Colors.black26, width: 1),
            top: const BorderSide(color: Colors.black26, width: 1),
            right: BorderSide(
              color: isRightBlockBorder ? Colors.black : Colors.black26,
              width: isRightBlockBorder ? 3 : 1,
            ),
            bottom: BorderSide(
              color: isBottomBlockBorder ? Colors.black : Colors.black26,
              width: isBottomBlockBorder ? 3 : 1,
            ),
          ),
        ),
        child: Center(
          child: isEditable
              ? TextFormField(
                  initialValue: value?.toString() ?? '',
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  decoration: const InputDecoration(
                    counterText: '',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  onChanged: onChanged,
                )
              : Text(
                  value?.toString() ?? '',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: hasError ? Colors.red : Colors.black87,
                  ),
                ),
        ),
      ),
    );
  }
}