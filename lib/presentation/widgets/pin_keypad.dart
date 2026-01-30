import 'package:flutter/material.dart';

class PinKeypad extends StatelessWidget {
  final void Function(String) onKeyPressed;

  const PinKeypad({
    super.key,
    required this.onKeyPressed,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildRow(['1', '2', '3']),
            const SizedBox(height: 15),
            _buildRow(['4', '5', '6']),
            const SizedBox(height: 15),
            _buildRow(['7', '8', '9']),
            const SizedBox(height: 15),
            _buildRow(['', '0', 'DEL']),
          ],
        );
      },
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: keys.map((k) => _buildKey(k)).toList(),
    );
  }

  Widget _buildKey(String value) {
    if (value.isEmpty) {
      // Espaciador para alinear el 0 al centro
      return const SizedBox(width: 70, height: 70);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onKeyPressed(value),
        borderRadius: BorderRadius.circular(35),
        child: Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value == 'DEL'
                ? Colors.red.withOpacity(0.1)
                : Colors.grey.withOpacity(0.1),
          ),
          child: Center(
            child: value == 'DEL'
                ? const Icon(Icons.backspace_outlined, color: Colors.red)
                : Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
