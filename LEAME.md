# Sistema de Gestión de Rutinas de Entrenamiento Personalizadas

## 1. Descripción general

Aplicación de escritorio desarrollada en Java Swing que permite a un
instructor de un centro de entrenamiento deportivo gestionar rutinas
de entrenamiento personalizadas para sus clientes.

La aplicación carga un catálogo de ejercicios desde un archivo de
texto plano (CSV) y permite construir rutinas a partir de él,
respetando un conjunto de restricciones (tipo, nivel de intensidad y
no-repetición en semanas consecutivas).

## 2. Requisitos para ejecutar

- Java JDK 11 o superior (probado con OpenJDK 21).
- Ningún paquete externo. Solo se usa la biblioteca estándar y Swing.

## 3. Estructura del proyecto

```
rutinas/
├── data/
│   └── ejercicios.csv         <-- catálogo de ejercicios de ejemplo
├── src/
│   ├── backend/               <-- lógica de la aplicación
│   │   ├── BusEventos.java
│   │   ├── CargaException.java
│   │   ├── CargadorEjercicios.java
│   │   ├── Ejercicio.java
│   │   ├── Evento.java
│   │   ├── GeneracionException.java
│   │   ├── GestorRutinas.java
│   │   ├── NivelIntensidad.java
│   │   ├── ParametrosGeneracion.java
│   │   ├── Rutina.java
│   │   ├── Suscriptor.java
│   │   └── TipoEjercicio.java
│   └── frontend/              <-- interfaz gráfica
│       ├── Main.java
│       ├── VentanaCarga.java
│       ├── VentanaGeneracion.java
│       ├── VentanaPrincipal.java
│       ├── VentanaResumen.java
│       └── VentanaRevision.java
├── compilar.sh                <-- script de compilación (Linux/Mac)
├── compilar.bat               <-- script de compilación (Windows)
└── LEAME.md                   <-- este archivo
```

## 4. Compilación y ejecución

### En Linux/Mac

```bash
./compilar.sh
java -cp build frontend.Main
```

### En Windows

```bat
compilar.bat
java -cp build frontend.Main
```

### Manualmente (cualquier SO)

```bash
mkdir -p build
javac -d build src/backend/*.java src/frontend/*.java
java -cp build frontend.Main
```

## 5. Formato del archivo de ejercicios

El archivo es un **CSV** (texto plano) cuyos campos están separados
por **punto y coma `;`**. Codificación recomendada: **UTF-8**.

### 5.1 Estructura de cada línea

```
codigo;nombre;tipo;nivel;tiempo_min;descripcion;semana_ultimo_uso
```

| Campo               | Tipo    | Descripción                                                           |
|---------------------|---------|-----------------------------------------------------------------------|
| codigo              | texto   | Identificador único del ejercicio                                     |
| nombre              | texto   | Nombre del ejercicio                                                  |
| tipo                | texto   | `Cardiovascular` o `Fuerza`                                           |
| nivel               | texto   | `Basico`, `Intermedio`, `Avanzado` o `Alto rendimiento`               |
| tiempo_min          | entero  | Tiempo estimado en minutos (debe ser mayor a 0)                       |
| descripcion         | texto   | Descripción clara de cómo ejecutar el ejercicio                       |
| semana_ultimo_uso   | entero  | 0 si nunca se ha usado, o el número de la última semana en que se usó |

### 5.2 Reglas especiales

- La **primera línea** puede ser una cabecera (se detecta porque
  empieza con `codigo` o `código`). Si está, se ignora.
- Las **líneas vacías** se ignoran.
- Las líneas que comienzan con `#` se consideran comentarios y se
  ignoran.
- Los códigos deben ser **únicos** dentro del archivo.
- Las tildes en los nombres de nivel son opcionales (`Basico` y
  `Básico` son aceptados por igual).

### 5.3 Ejemplo mínimo

```
codigo;nombre;tipo;nivel;tiempo_min;descripcion;semana_ultimo_uso
C001;Caminata moderada;Cardiovascular;Basico;15;Caminar a paso constante;0
F001;Sentadillas;Fuerza;Basico;10;Tres series de 15 repeticiones;0
```

### 5.4 Validaciones implementadas

El sistema **lanza una excepción** y muestra un mensaje al usuario
si:

- El archivo seleccionado no existe.
- No se tienen permisos de lectura.
- Una línea tiene menos o más de 7 campos.
- Algún campo está vacío (información incompleta).
- El tipo o nivel de intensidad no corresponde a un valor válido.
- El tiempo estimado no es un entero positivo.
- La semana de último uso no es un entero no-negativo.
- Hay códigos duplicados en el archivo.
- El archivo no contiene ningún ejercicio válido.

## 6. Funcionalidades del sistema

### 6.1 Ventana principal

Al iniciar, muestra el estado del catálogo:

- Cantidad total de ejercicios cargados.
- Tiempo total disponible (suma de tiempos de todos los ejercicios).
- Cantidad de ejercicios por tipo (cardiovascular / fuerza).
- Cantidad de ejercicios por nivel de intensidad.

Y tres botones:

- **Cargar ejercicios** — abre la ventana de carga.
- **Generar rutina** — abre la ventana de generación (solo se
  habilita una vez cargado el catálogo).
- **Revisar rutina actual** — abre la ventana de revisión (solo se
  habilita después de generar una rutina).

### 6.2 Ventana de carga

Permite seleccionar un archivo CSV mediante un explorador de archivos
y delega la carga al backend. Se muestra el resultado (éxito o error
con detalle).

### 6.3 Ventana de generación

Solicita:

- Nombre del cliente.
- Semana actual (entero >= 1).
- Cantidad y nivel de intensidad de **ejercicios cardiovasculares**.
- Cantidad y nivel de intensidad de **ejercicios de fuerza**.

El backend construye la rutina respetando las restricciones. Si no
es posible (porque no hay suficientes ejercicios disponibles para
los parámetros indicados, considerando la restricción de
no-repetición), se muestra un mensaje claro al usuario.

### 6.4 Ventana de revisión

Muestra **un ejercicio a la vez**:

- Nombre.
- Tipo.
- Nivel de intensidad.
- Tiempo estimado.
- Descripción de ejecución.

Botones:

- **Anterior** — deshabilitado en el primer ejercicio.
- **Siguiente** — en el último ejercicio cambia su etiqueta a
  **"Resumen de la rutina"** y abre la ventana de resumen al
  hacer clic.

### 6.5 Ventana de resumen

Muestra:

- Cliente y semana.
- Cantidad total de ejercicios.
- Tiempo total estimado.
- Distribución por tipo.
- Distribución por nivel de intensidad.

## 7. Arquitectura y decisiones de diseño

### 7.1 Modularización

El proyecto está dividido en dos paquetes:

- **`backend`**: lógica de negocio, modelo de datos y persistencia
  en memoria. No tiene ninguna dependencia con Swing salvo
  `SwingUtilities.invokeLater` para publicar eventos en el EDT.
- **`frontend`**: ventanas Swing y manejo de eventos de usuario.
  No accede directamente a la lógica interna; solo invoca métodos
  de la fachada `GestorRutinas` y se suscribe al `BusEventos`.

### 7.2 Comunicación por notificación-suscripción

La comunicación entre frontend y backend está implementada mediante
el patrón **Observer/Publisher-Subscriber**:

- `BusEventos` es el publicador.
- Cualquier componente del frontend implementa la interfaz
  `Suscriptor` y se registra en el bus.
- Cuando el backend completa una operación (carga, generación,
  navegación), publica un objeto `Evento` con un tipo y un payload.
- El bus notifica a los suscriptores de **manera asincrónica** en
  el Event Dispatch Thread (vía `SwingUtilities.invokeLater`),
  garantizando que la actualización de la GUI se haga en el hilo
  correcto sin bloquear al backend.

Las operaciones costosas (lectura de archivo, generación de rutina)
se ejecutan en hilos separados (`Thread` daemon), de modo que la
GUI permanece responsiva.

### 7.3 Persistencia

Los ejercicios cargados se mantienen **en memoria** durante toda
la ejecución, en un `List<Ejercicio>` interno del `GestorRutinas`.
Esto cumple el requisito de "vector" en memoria.

### 7.4 Manejo de errores

Se definieron dos excepciones de dominio:

- `CargaException`: errores durante la carga del archivo.
- `GeneracionException`: errores al construir la rutina.

Ambas se capturan en el backend, se convierten en eventos de error
(`ERROR_CARGA`, `ERROR_GENERACION`) y se entregan al frontend para
que muestre el mensaje apropiado al usuario.

## 8. Alcances y supuestos

- El sistema **no persiste** los cambios en el archivo de ejercicios
  al cerrar. Si se desea que los `semana_ultimo_uso` queden
  guardados, eso requeriría una operación de escritura adicional.
  Durante la ejecución sí se actualizan en memoria los ejercicios
  usados, de modo que generar una segunda rutina **en la misma
  sesión** ya respeta la nueva información.
- La restricción "no repetir en dos semanas consecutivas" se
  interpreta como: un ejercicio usado en la semana N no puede
  aparecer en una rutina de la semana N+1. Sí puede aparecer en
  la semana N+2.
- Si el usuario solicita más ejercicios de un determinado tipo y
  nivel de los que hay disponibles, el sistema rechaza la
  solicitud con un mensaje explicativo (no completa con
  ejercicios de otro nivel).
- El sistema selecciona los ejercicios entre los candidatos válidos
  de manera **aleatoria** (con `Collections.shuffle`). Esto cumple
  el enunciado, que no impone un orden específico.
- La identificación del cliente es opcional desde la GUI (si se
  deja en blanco se usa "Cliente" como placeholder en el resumen).
- El sistema soporta una sola rutina activa a la vez. Al generar
  una nueva, reemplaza la anterior.
- La fuente de datos implementada es archivo CSV. La arquitectura
  permite agregar otros orígenes (base de datos, JSON, etc.)
  implementando una clase paralela a `CargadorEjercicios`.

## 9. Cómo probar rápidamente

1. Compilar (`./compilar.sh` o `compilar.bat`).
2. Ejecutar `java -cp build frontend.Main`.
3. En la ventana principal, hacer clic en **Cargar ejercicios**.
4. Examinar y seleccionar `data/ejercicios.csv`.
5. Hacer clic en **Generar rutina**. Indicar:
   - Cliente: cualquiera.
   - Semana actual: `1`.
   - 3 cardiovasculares, nivel Básico.
   - 3 de fuerza, nivel Intermedio.
6. Se abre automáticamente la ventana de revisión.
7. Navegar con **Anterior** / **Siguiente** entre los ejercicios.
8. En el último, el botón cambia a **Resumen de la rutina** y al
   hacer clic se muestra el resumen.
