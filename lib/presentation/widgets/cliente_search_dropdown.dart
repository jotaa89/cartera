import 'package:carteras/data/models/cliente.dart';
import 'package:carteras/presentation/providers/cliente_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClienteSearchDropdown extends StatelessWidget {
  final Cliente? initialValue;
  final Function(Cliente) onSelected;
  final String? Function(String?)? validator;

  const ClienteSearchDropdown({
    super.key,
    this.initialValue,
    required this.onSelected,
    this.validator,
    required String cobradorId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ClienteProvider>(
      builder: (context, provider, child) {
        // Aseguramos que haya clientes cargados o cargamos una lista base
        // Nota: Idealmente esto se maneja en el initState del padre o del provider

        return LayoutBuilder(builder: (context, constraints) {
          return Autocomplete<Cliente>(
            initialValue: initialValue != null
                ? TextEditingValue(text: initialValue!.nombre)
                : null,
            displayStringForOption: (Cliente option) => option.nombre,
            optionsBuilder: (TextEditingValue textEditingValue) {
              if (textEditingValue.text == '') {
                return const Iterable<Cliente>.empty();
              }
              // Usamos la lista local del provider para filtrar
              return provider.clientes.where((Cliente option) {
                return option.nombre
                        .toLowerCase()
                        .contains(textEditingValue.text.toLowerCase()) ||
                    option.cedula!.contains(textEditingValue.text);
              });
            },
            onSelected: onSelected,
            fieldViewBuilder:
                (context, textEditingController, focusNode, onFieldSubmitted) {
              return TextFormField(
                controller: textEditingController,
                focusNode: focusNode,
                decoration: const InputDecoration(
                  labelText: 'Buscar Cliente',
                  hintText: 'Nombre o Cédula',
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                  border: OutlineInputBorder(),
                ),
                validator: validator,
              );
            },
            optionsViewBuilder: (context, onSelected, options) {
              return Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4.0,
                  child: SizedBox(
                    width: constraints.maxWidth,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 250),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Cliente option = options.elementAt(index);
                          return ListTile(
                            title: Text(option.nombre),
                            subtitle: Text('CC: ${option.cedula}'),
                            onTap: () {
                              onSelected(option);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        });
      },
    );
  }
}
