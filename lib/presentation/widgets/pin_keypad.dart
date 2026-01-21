import 'package:flutter/material.dart';

class PinKeypad extends StatelessWidget {
  final Function(String) onDigit;
  final VoidCallback onBackspace;
  final bool biometricEnabled;
  final VoidCallback? onBiometric;

  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.biometricEnabled = false,
    this.onBiometric,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildRow(['1', '2', '3']),
        _buildRow(['4', '5', '6']),
        _buildRow(['7', '8', '9']),
        _buildRow([biometricEnabled ? 'bio' : '', '0', 'back']),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: keys.map((key) => _buildKey(key)).toList(),
      ),
    );
  }

  Widget _buildKey(String key) {
    if (key.isEmpty) return const SizedBox(width: 70, height: 70);

    if (key == 'back') {
      return InkWell(
        onTap: onBackspace,
        borderRadius: BorderRadius.circular(35),
        child: const SizedBox(
          width: 70,
          height: 70,
          child: Icon(Icons.backspace_outlined, size: 28),
        ),
      );
    }

    if (key == 'bio') {
      return InkWell(
        onTap: onBiometric,
        borderRadius: BorderRadius.circular(35),
        child: const SizedBox(
          width: 70,
          height: 70,
          child: Icon(Icons.fingerprint, size: 32),
        ),
      );
    }

    return InkWell(
      onTap: () => onDigit(key),
      borderRadius: BorderRadius.circular(35),
      child: Container(
        width: 70,
        height: 70,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey.withOpacity(0.1),
        ),
        child: Text(
          key,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
