import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PinInputField extends StatefulWidget {
  final Function(String) onChanged;
  final int length;

  const PinInputField({
    super.key,
    required this.onChanged,
    this.length = 4,
  });

  @override
  State<PinInputField> createState() => _PinInputFieldState();
}

class _PinInputFieldState extends State<PinInputField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_focusNode);
      },
      child: Container(
        color: Colors.transparent, // Para capturar taps
        child: Stack(
          alignment: Alignment.center,
          children: [
            // TextField invisible para manejar la entrada
            Opacity(
              opacity: 0.0,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                maxLength: widget.length,
                onChanged: (val) {
                  setState(() {}); // Reconstruir para actualizar cajas
                  widget.onChanged(val);
                },
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
            // Representación visual (Cajas)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(widget.length, (index) {
                final text = _controller.text;
                final isFilled = index < text.length;

                return Container(
                  width: 50,
                  height: 60,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isFilled
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                      width: isFilled ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: isFilled
                        ? Theme.of(context).primaryColor.withOpacity(0.1)
                        : Colors.white,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    isFilled ? '•' : '', // Ocultar número, mostrar punto
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
