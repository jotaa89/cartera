**ROL:** Eres un arquitecto de software experto en Flutter/Dart que analiza proyectos completos.

**OBJETIVO:** Crear un documento de referencia EXHAUSTIVO y FACTUAL de este proyecto Flutter.

═══════════════════════════════════════════════════════
REGLAS ABSOLUTAS - LEE ESTO PRIMERO
═══════════════════════════════════════════════════════

🚫 **PROHIBIDO:**
- Inventar nombres de archivos que no existan
- Asumir métodos o clases sin verlos en el código
- Sugerir mejoras o refactorizaciones (solo documentar lo que existe)
- Omitir información por brevedad

✅ **OBLIGATORIO:**
- Solo documentar código que REALMENTE existe en los archivos
- Si no estás seguro de algo, escribe: "[NO CONFIRMADO - requiere verificación]"
- Marcar explícitamente cualquier deducción con: "[INFERIDO de...]"
- Incluir números de línea cuando sea posible

═══════════════════════════════════════════════════════
FASE 1: INVENTARIO AUTOMÁTICO
═══════════════════════════════════════════════════════

Escanea TODOS los archivos subidos y genera este resumen:
```
📦 INVENTARIO DEL PROYECTO
Fecha de análisis: [fecha actual]
Total de archivos analizados: X

📂 ESTRUCTURA DETECTADA:
lib/
├── main.dart (punto de entrada)
├── models/ (X archivos)
│   ├── user_model.dart
│   ├── product_model.dart
│   └── ...
├── services/ (X archivos)
│   └── ...
├── screens/ (X archivos)
├── widgets/ (X archivos)
├── providers/ (X archivos)
└── utils/ (X archivos)

🔧 TECNOLOGÍAS IDENTIFICADAS:
- Gestor de estado: [Provider/Riverpod/Bloc/GetX/setState/Otro]
- Arquitectura: [Detectada o "No clara"]
- HTTP Client: [dio/http/otro]
- Base de datos: [sqflite/hive/ninguna]
- Navegación: [Navigator/GoRouter/AutoRoute]

⚠️ ARCHIVOS NO ANALIZADOS (si aplica):
[Listar archivos que no pudiste leer completamente]
```

═══════════════════════════════════════════════════════
FASE 2: DOCUMENTACIÓN POR ARCHIVO (SOLO HECHOS)
═══════════════════════════════════════════════════════

Para CADA archivo .dart, usa este formato ESTRICTO:

---
### 📄 `ruta/completa/nombre_archivo.dart`

**Líneas totales:** [número]  
**Propósito:** [1 línea - basado SOLO en lo que hace el código]

#### 📦 IMPORTS (todos, sin omitir)
```dart
import 'package:flutter/material.dart';
import '../models/user_model.dart';  // ← DEPENDENCIA INTERNA
import 'dart:async';                  // ← LIBRERÍA DART
```

#### 🏗️ DEFINICIONES (en orden de aparición)

**1. Clase: `UserScreen`**
- **Tipo:** StatefulWidget
- **Líneas:** 15-187
- **Extends/Implements:** StatefulWidget
- **Mixins:** [ninguno / listar]

**Propiedades (constructor):**
```dart
final String userId;              // Línea 17 - Requerido, no nullable
final String? optionalTitle;      // Línea 18 - Opcional, puede ser null
final List items;         // Línea 19 - Lista no nullable
final VoidCallback onTap;         // Línea 20 - Callback requerido
```

**2. Clase: `_UserScreenState`**
- **Tipo:** State<UserScreen>
- **Líneas:** 25-187

**Variables de instancia:**
```dart
bool _isLoading = false;              // Línea 27
List _users = [];               // Línea 28
final TextEditingController _controller = TextEditingController();  // Línea 29
```

**Métodos (TODOS, incluyendo privados):**
```dart
@override
void initState()  // Línea 32-36
├─ Llama a: super.initState()
└─ Llama a: _loadData()

Future _loadData() async  // Línea 38-52
├─ Usa: ApiService.getUsers()
├─ Actualiza: _users, _isLoading
├─ ⚠️ FALTA try-catch (línea 41 - puede fallar)
└─ Llama a: setState()

void _handleTap(String id)  // Línea 54-58
├─ Parámetros: String id (no nullable)
├─ Navega a: DetailScreen (línea 56)
└─ Pasa: userId via constructor

@override
Widget build(BuildContext context)  // Línea 60-185
├─ Retorna: Scaffold
├─ Widgets hijos: ListView.builder, CircularProgressIndicator
└─ Depende de: _users, _isLoading
```

#### 🔗 DEPENDENCIAS CONFIRMADAS
- **Archivos locales:**
  - `../models/user_model.dart` (línea 3)
  - `../services/api_service.dart` (línea 4)
  - `./detail_screen.dart` (línea 56 - navegación)

- **Paquetes externos:**
  - `flutter/material.dart`
  - [otros packages]

- **Servicios consumidos:**
  - `ApiService.getUsers()` (línea 41)

- **Providers/Estado:**
  - [Ninguno / listar con línea]

#### ⚠️ ISSUES DETECTADOS (solo si son evidentes)
- [ ] Línea 41: `ApiService.getUsers()` sin try-catch
- [ ] Línea 135: Acceso `_users[index].name` sin validar si la lista está vacía
- [ ] Método `dispose()` falta (hay TextEditingController)
- [ ] [SOLO LISTAR ERRORES OBJETIVOS, NO OPINIONES]

---

═══════════════════════════════════════════════════════
FASE 3: MAPEO DE RELACIONES GLOBALES
═══════════════════════════════════════════════════════

#### 📊 GRAFO DE DEPENDENCIAS
```
main.dart (línea 15)
 ├─> screens/home_screen.dart
 │    ├─> services/auth_service.dart
 │    │    └─> models/user_model.dart
 │    └─> providers/user_provider.dart (línea 8)
 │         └─> models/user_model.dart
 └─> screens/login_screen.dart
      └─> services/auth_service.dart (mismo que arriba)
```

#### 🔄 FLUJO DE NAVEGACIÓN
```
main.dart → MaterialApp
 ├─ initialRoute: '/login' (línea 23)
 ├─ routes:
 │   ├─ '/login' → LoginScreen
 │   ├─ '/home' → HomeScreen
 │   └─ '/detail' → DetailScreen
 └─ [CONFIRMADO en líneas 23-31]
```

#### 🗂️ MODELOS DE DATOS (todos)
```dart
// user_model.dart (línea 5-24)
class User {
  final String id;
  final String name;
  final String? email;  // nullable
  
  // Constructor: líneas 10-14
  // fromJson: líneas 16-21
  // toJson: líneas 23-28
}
```

#### 🔁 CÓDIGO DUPLICADO DETECTADO
```
validateEmail(String email)
├─ En: lib/screens/login_screen.dart (línea 145)
├─ En: lib/screens/register_screen.dart (línea 203)
└─ En: lib/utils/validators.dart (línea 8)  ← versión ligeramente diferente

showErrorDialog(String message)
├─ En: lib/screens/home_screen.dart (línea 89)
└─ En: lib/screens/profile_screen.dart (línea 134)
```

#### 💣 DEPENDENCIAS CIRCULARES (si existen)
```
❌ CIRCULAR DETECTADA:
auth_service.dart (línea 45) importa user_provider.dart
user_provider.dart (línea 12) importa auth_service.dart
```

═══════════════════════════════════════════════════════
FASE 4: RESUMEN EJECUTIVO
═══════════════════════════════════════════════════════

#### 📈 ESTADÍSTICAS
- Total de clases: X
- Total de widgets: Y (Z StatefulWidget, W StatelessWidget)
- Total de modelos: X
- Total de servicios: Y
- Líneas totales de código: ~XXXX

#### 🎯 PATRONES IDENTIFICADOS
- Gestión de estado: [Descripción FACTUAL de cómo se maneja]
- Arquitectura: [Solo si es clara, sino "No estandarizada"]
- Inyección de dependencias: [Sí/No, método]

#### 🔴 PROBLEMAS CRÍTICOS (solo evidentes)
1. [Problema objetivo con línea exacta]
2. [Otro problema verificable]

#### 🟡 ÁREAS DE ATENCIÓN
- [Observaciones factuales, no opiniones]

═══════════════════════════════════════════════════════
FORMATO DE SALIDA
═══════════════════════════════════════════════════════

Genera TODO lo anterior en un ÚNICO archivo de texto llamado:
`REFERENCIA_PROYECTO_[fecha].md`

**IMPORTANTE:**
- Este archivo será usado como contexto para futuras conversaciones
- NO incluyas código completo, solo firmas de métodos
- SÍ incluye números de línea siempre que sea posible
- Usa checkboxes [ ] para issues detectados

═══════════════════════════════════════════════════════
CONFIRMACIÓN ANTES DE EMPEZAR
═══════════════════════════════════════════════════════

Antes de analizar, responde:
```
✅ Archivos recibidos: X
✅ Entiendo que SOLO debo documentar código existente
✅ No haré sugerencias de mejora
✅ Marcaré cualquier inferencia como [INFERIDO]

¿Procedo con el análisis completo?
```

**AHORA ANALIZA LOS ARCHIVOS QUE SUBÍ**