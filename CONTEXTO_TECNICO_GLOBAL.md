# CONTEXTO TÉCNICO GLOBAL: PROYECTO CARTERAS

## 1. PROPÓSITO Y ALCANCE

### Descripción General
El sistema "Carteras" es una aplicación móvil desarrollada en **Flutter** para la gestión de microcréditos. Su arquitectura está evolucionando hacia un modelo híbrido **Offline-First** (Isar) con sincronización en la nube (**Firebase Firestore**).

### Estado Actual del Desarrollo
Se ha completado la implementación de los módulos críticos de operación diaria y administración:
1.  **Cobros del Día:** Flujo operativo para cobradores (Listado, Filtros, Registro).
2.  **Dashboard Global:** Panel administrativo con métricas financieras en tiempo real.
3.  **Gestión de Clientes:** CRUD completo y validaciones.

---

## 2. ARQUITECTURA Y ESTRUCTURA

### Stack Tecnológico
*   **Framework:** Flutter (Dart 3.x).
*   **Gestión de Estado:** **Riverpod** (Migración desde Provider completada en módulos nuevos).
*   **Persistencia Local:** Isar Database (NoSQL) - Para funcionamiento offline.
*   **Persistencia Cloud:** Firebase Firestore - Para sincronización y respaldo.
*   **Autenticación:** Custom PIN + Firebase Auth.

### Diagrama de Flujo de Datos
```mermaid
graph TD
    UI[Screens/Widgets] <-->|Watch/Read| Providers[Riverpod Providers]
    Providers <-->|Fetch/Stream| Repo[Repositories]
    Repo <-->|Sync| Cloud[Firebase Firestore]
    Repo <-->|Cache| Local[Isar DB]
```

### Componentes Clave
1.  **`DatosPrueba` (Clase Estática):** Contenedor de la lógica de generación. Contiene listas estáticas (`_nombres`, `_calles`) y métodos de fábrica.
2.  **`IsarService`:** Singleton que maneja la conexión a la base de datos NoSQL local.
3.  **`generador_test.dart`:** Script de prueba que orquesta la ejecución. No es un test unitario puro, es un test de integración que corre en la VM del host (Windows/Mac).

### Flujo de Ejecución (Test)
1.  `setUpAll`: Inicializa bindings de Flutter, descarga binarios de Isar (`isar.dll/dylib`), mockea el sistema de archivos (`path_provider`) y anula la seguridad SSL.
2.  `test`: Llama a `DatosPrueba.generarClientes` con `soloLocal: true`.
3.  `DatosPrueba`: Itera N veces, genera objetos `Cliente`, calcula campos opcionales y guarda directamente en Isar.
4.  `assert`: Verifica que los datos persistan en la BD y cumplan criterios de unicidad.

---

## 3. FUNCIONES CRÍTICAS

### En `DatosPrueba` (`lib/core/utils/datos_prueba.dart`)
*   **`generarClientes({required cobradorId, int cantidad, bool soloLocal})`**:
    *   *Propósito:* Orquestador principal.
    *   *Lógica Crítica:* Maneja la bandera `soloLocal` para decidir si usa el Repositorio (que intenta conectar a Firebase) o escribe directo en Isar (para tests).
    *   *Dependencia:* Usa `_generarCedula`, `_generarTelefono`, etc.
*   **`_generarCedula()`**: Genera IDs numéricos aleatorios. Se usa como semilla para las URLs de imágenes (Pravatar/Picsum).

### En `FechaUtils` (`lib/core/utils/fecha_utils.dart`)
*   **`calcFechaVenc(DateTime fechaInicio, int diasPlazo)`**:
    *   *Propósito:* Calcula vencimientos saltando domingos y festivos.
    *   *Complejidad:* Depende de listas de festivos fijos y móviles (Ley Emiliani de Colombia) y cálculo de Pascua.
*   **`esFestivo(DateTime fecha)`**: Valida si una fecha específica es feriado.

### En `generador_test.dart`
*   **`DevHttpOverrides` (Clase)**:
    *   *Propósito:* `badCertificateCallback` retorna `true` siempre. Crítico para descargar binarios de Isar en redes corporativas o entornos locales con problemas de certificados.

---

## 4. ESTADO ACTUAL Y PROBLEMAS CONOCIDOS

### Puntos Frágiles (Deuda Técnica)
1.  **Dependencia de Binarios Nativos:** El test falla en Windows si no se descarga `isar.dll`. Esto se parcheó con `Isar.initializeIsarCore(download: true)`, pero hace el test lento y dependiente de internet.
2.  **Duplicidad de Archivos:** Existe un `datos_prueba.dart` en la raíz y otro en `lib/core/utils/`. El test estaba importando el incorrecto, causando errores de compilación por falta de parámetros (`soloLocal`).
3.  **Lógica "Hardcoded":** Las listas de nombres (`_nombres`) son muy cortas (20 items). Si se piden 50 clientes, el bucle actual se detiene o repite nombres, limitando la utilidad de la prueba de carga.
4.  **Bypass de Repositorio:** La bandera `soloLocal` es un "code smell". La lógica de prueba no debería conocer detalles de implementación (Isar vs Firebase), debería usar una interfaz o Mock del Repositorio.

### Errores Recientes (Solucionados pero Latentes)
*   **`HandshakeException`:** Fallo SSL al descargar Isar. Solucionado con `DevHttpOverrides`.
*   **`MissingPluginException`:** Fallo de `path_provider` en tests. Solucionado con `MethodChannel` mock.
*   **`FirebaseApp not initialized`:** Fallo al instanciar `ClienteRepository` en tests. Solucionado con `soloLocal: true`.

---

## 5. DATOS Y VARIABLES GLOBALES

### Estructuras de Datos
*   **Modelo `Cliente`:**
    > ⚠️ **ESTRUCTURA FIJA:** Los campos del modelo Cliente son DEFINITIVOS y NO deben modificarse sin aprobación explícita. Esta estructura está sincronizada con Firebase y la base de datos local Isar.
    > ⚠️ **ESTRUCTURA FIJA:** Los campos del modelo Cliente son DEFINITIVOS (16 campos) y NO deben modificarse sin aprobación explícita. Esta estructura está sincronizada con Firebase Firestore y la base de datos local Isar.
    
    *   `id` (String): UUID o Timestamp.
    *   `nombre` (String)
    *   `telefono` (String)
    *   `cedula` (String): Única.
    *   `cedulaFrenteUrl` (String?)
    *   `cedulaDorsoUrl` (String?)
    *   **DATOS DEL TITULAR:**
    *   `nombre` (String) - Requerido
    *   `telefono` (String) - Requerido
    *   `cedula` (String) - Requerido, Único
    *   `direccion` (String) - Requerido
    *   `barrio` (String) - Requerido
    *   `cedulaFrenteUrl` (String?) - Opcional
    *   `cedulaDorsoUrl` (String?) - Opcional
    *
    *   **DATOS DEL CODEUDOR (OPCIONALES):**
    *   `nombreCodeudor` (String?)
    *   `telefonoCodeudor` (String?)
    *   `cedulaCodeudor` (String?)
    *   `cedulaCodeudorFrenteUrl` (String?)
    *   `cedulaCodeudorDorsoUrl` (String?)
    *
    *   **REFERENCIAS PERSONALES (OPCIONALES):**
    *   `nombreReferencia1` (String?)
    *   `telefonoReferencia1` (String?)
    *   `nombreReferencia2` (String?)
    *   `telefonoReferencia2` (String?)

*   **Listas Estáticas (`DatosPrueba`):**
    *   `_nombres`: Lista finita de ~20 nombres completos.

### Estado Global
*   **Base de Datos Isar:** Mantiene el estado persistente entre ejecuciones del test si no se limpia explícitamente.
*   **Semilla Random:** `_random` es estático, lo que garantiza cierta aleatoriedad, pero no es determinista (no se usa semilla fija), lo que dificulta reproducir bugs específicos.

---

## 6. CONSIDERACIONES TÉCNICAS

*   **Lenguaje:** Dart 3.4.0
*   **Framework:** Flutter (Test Environment)
*   **Base de Datos:** Isar v3.1.0+1 (Requiere binarios nativos para tests de VM).
*   **Librerías Externas:**
    *   `flutter_test`: Runner.
    *   `path_provider`: Gestión de directorios (Mockeado).
    *   `http`: Cliente web (Overrideado).
*   **Configuración de Entorno:**
    *   El archivo `generador_test.dart` debe ejecutarse con `flutter test`, NO con `flutter run`.
    *   Requiere acceso a internet en la primera ejecución para descargar `isar.dll`.

---