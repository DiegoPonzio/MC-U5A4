import time
import tracemalloc

def procesar_pila_python(datos, repeticiones=100):
    n = len(datos)
    checksum = 0
    for _ in range(repeticiones):
        pila = []  # Asignación dinámica en el Heap
        # Fase 1: Apilar (PUSH)
        for i in range(n):
            pila.append(datos[i])

        # Fase 2: Desapilar e invertir (POP)
        resultado = [0] * n
        for i in range(n):
            val = pila.pop()
            resultado[i] = val
            checksum ^= val  # Operación de verificación
    return checksum


datos_entrada = [i % 256 for i in range(1000)]
tracemalloc.start()
inicio = time.perf_counter()

res = procesar_pila_python(datos_entrada, 100)

fin = time.perf_counter()
_, mem_pico = tracemalloc.get_traced_memory()
tracemalloc.stop()

print(f"Checksum: {res} | Tiempo: {(fin - inicio) * 1000:.3f} ms | Pico RAM: {mem_pico / 1024:.2f} KB")