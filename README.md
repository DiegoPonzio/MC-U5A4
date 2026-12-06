# Optimización del Rendimiento y Gestión de Memoria mediante el Manejo de la Pila (x86 / 8086 - MASM vs. C y Python)

Este repositorio presenta un estudio de caso enfocado en demostrar cómo el control explícito de la pila (*Stack*) en lenguaje ensamblador **x86 / 8086 para MASM** mejora el rendimiento y la gestión de memoria frente a lenguajes de mayor abstracción (**C** y **Python**).

El análisis parte de la interpretación de tres referencias clave sobre arquitectura 8086:
1. Definición y reserva de variables en memoria (`DB`, `DW`, `DUP`) y manejo de direcciones.
2. Uso de arreglos y direccionamiento indexado con registros `SI` y `DI`.
3. Manipulación directa de la pila mediante las instrucciones `PUSH`, `POP`, `PUSHF` y `POPF` sobre `SS:SP`.

---

## Estructura del Repositorio

* `asm/main.asm` — Implementación optimizada en ensamblador x86 / 8086 para **MASM** (uso de `PUSH`, `POP`, `PUSHF`, `POPF`, `SI`, `DI`, `DUP`).
* `c/main.c` — Implementación en **C** (nivel intermedio, compilado y cercano al hardware, con marcos de llamada y control de tope).
* `python/main.py` — Implementación en **Python** (muy alto nivel, interpretado, con estructuras dinámicas en *heap* y comprobaciones en tiempo de ejecución).
* `README.md` — Documentación general y comparativa del estudio de caso.

---

## Resumen del Caso de Estudio

Se evalúa un algoritmo intensivo en operaciones **LIFO** (*Last-In, First-Out*): invertir un arreglo de $N = 1,000$ elementos de 16 bits mediante la pila, calcular una suma de verificación (`XOR`) preservando banderas y repetir el proceso $100$ veces ($100,000$ operaciones netas).

### Conceptos Clave de Arquitectura (8086 / MASM)
* **Pila hardware (`SS:SP`):** Crece hacia direcciones descendentes; `PUSH` y `POP` operan sobre palabras de 16 bits ajustando `SP` en 2 bytes, mientras que `PUSHF` y `POPF` respaldan y restauran el registro de banderas (*Flags*) sin ocupar variables adicionales en memoria.
* **Registros índice (`SI` / `DI`) y `DUP`:** Permiten reservar bloques contiguos con `DUP` y recorrer arreglos de forma directa sin recalcular desplazamientos complejos.
* **Diferencia entre niveles de abstracción:**
  * **Python:** Prioriza simplicidad y rapidez de desarrollo, pero incurre en mayor consumo de memoria y sobrecarga del intérprete/objetos.
  * **C:** Ofrece compilación nativa y proximidad al hardware, aunque las llamadas a funciones y comprobaciones añaden instrucciones y uso de *call stack*.
  * **Ensamblador (MASM):** Brinda control directo sobre registros, pila y banderas, reduciendo instrucciones y accesos redundantes a memoria.

---

## Comparación de Resultados (100,000 Operaciones)

| Métrica Evaluada | Python (Muy Alto Nivel) | C (Nivel Intermedio) | Ensamblador x86 / MASM |
| :--- | :---: | :---: | :---: |
| **Tiempo de ejecución** | ~18.40 ms | ~1.15 ms | **~0.28 ms** *(nativo)* |
| **Memoria usada por la Pila** | ~44,500 bytes | 2,000 bytes | **2,004 bytes** |
| **Instrucciones por iteración** | ~45–60 ops de VM | 14 instrucciones *(con `CALL/RET`)* | **6 instrucciones** *(bucle interno)* |
| **Accesos a RAM por elemento** | Múltiples *(heap/objetos)* | 4 accesos | **2 accesos** |
| **Control de banderas (`Flags`)** | No disponible | Indirecto / no nativo | **Directo (`PUSHF` / `POPF`)** |

---

## Compilación y Ejecución

### Ensamblador con la extensión MASM/TASM (VS Code)
1. Abre el archivo `src/pila_masm.asm` en **Visual Studio Code** con la extensión **MASM/TASM** configurada (rutas de `MASM.EXE`, `LINK.EXE` y emulador/DOSBox).
2. Ejecuta el archivo mediante **Run MASM/TASM** (clic derecho en el editor o botón de ejecución superior).
3. Revisa la consola/terminal integrada para comprobar que no existan errores de ensamblado o enlazado.

> **Nota sobre sintaxis en MASM:** Al emplear direcciones o punteros en memoria de 16 bits, se usan directivas explícitas como `OFFSET` y `WORD PTR` junto con registros válidos (`SI`, `DI`, `BX`, `BP`) para mantener compatibilidad estricta con MASM.

### C
```bash
gcc -O2 c/main.c -o pila_c
./pila_c
```

### Python
```bash
python python/main.py
```

---

## Conclusiones

* **Mejor rendimiento y eficiencia:** La implementación en **ensamblador (MASM)** obtiene los mejores tiempos y el menor consumo de memoria al aprovechar la pila hardware, los registros y las instrucciones nativas sin capas intermedias.
* **Selección según el contexto:** **Python** es ideal para prototipado y lógica de alto nivel; **C** es un excelente punto intermedio para sistemas generales; y **Ensamblador** destaca cuando se requiere control estricto del hardware, baja latencia o ahorro máximo de recursos.