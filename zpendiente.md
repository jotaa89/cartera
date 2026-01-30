# 📝 CONTROL DE TAREAS

## ✅ COMPLETADO (Verificado en Documentación)
- [x] Crea el widget `EstadoEspecialCard` para visualizar los estados en la lista de detalles del cliente. (Ver `zprompt 3.md`)
- [x] Implementa la lógica para generar el código único (CLT-XXXX) en `ClienteRepository`. (Ver `zprompt 2.md`)
- [x] Implementa la pantalla `CrearPrestamoScreen`. (Ver `zprompt 3.md`)
- [x] Implementa la lógica de navegación en `ClientesScreen`.
- [x] Implementa el widget `ClienteSearchDropdown`.
- [x] Genera el código para el widget `EmptyStateWidget`.
- [x] Implementa la pantalla `CrearClienteScreen` con `Validators` y IDs String.
- [x] Revisa `backup_screen.dart` (Manejo de archivos abiertos). (Ver `IsarService.restaurarBackup`)
- [x] Analiza validación en `registrar_abono_screen.dart`.
- [x] Implementar `ListaDiaScreen`.
- [x] Implementar `ClientesScreen`.
- [x] Implementar lógica de `ReporteProvider`.
- [x] Implementar `ImagePickerWidget`.

## ❓ CONSULTAS / DUDAS TÉCNICAS (Pendientes de respuesta)
1. Explícame cómo funcionan los filtros de Isar con los `IsarLink` y por qué `q.idEqualTo(stringValue)` funciona correctamente.
2. Ahora que los IDs son Strings, ¿cómo puedo modificar la pantalla `CrearPrestamoScreen` para generar y asignar el ID al crear un nuevo préstamo?

## ⏳ PENDIENTE / POR VERIFICAR
- [ ] Implementa la función de ordenamiento en `ClientesScreen` (La búsqueda existe, verificar si el ordenamiento explícito por fecha/nombre está implementado en la UI).
