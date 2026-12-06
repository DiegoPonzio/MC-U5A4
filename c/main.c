#include <stdio.h>
#include <stdint.h>
#include <time.h>

#define N 1000

void push(uint16_t *pila, int *tope, uint16_t valor) {
    if (*tope < N - 1) {
        pila[++(*tope)] = valor;
    }
}

uint16_t pop(uint16_t *pila, int *tope) {
    if (*tope >= 0) {
        return pila[(*tope)--];
    }
    return 0;
}

int main(void) {
    uint16_t datos[N];
    uint16_t resultado[N];
    uint16_t pila[N];
    uint16_t checksum = 0;

    for (int i = 0; i < N; i++) {
        datos[i] = (uint16_t)(i % 256);
    }

    clock_t inicio = clock();

    for (int rep = 0; rep < 100; rep++) {
        int tope = -1;
        for (int i = 0; i < N; i++) {
            push(pila, &tope, datos[i]);
        }
        for (int i = 0; i < N; i++) {
            uint16_t val = pop(pila, &tope);
            resultado[i] = val;
            checksum ^= val;
        }
    }

    clock_t fin = clock();
    double tiempo_ms = ((double)(fin - inicio) / CLOCKS_PER_SEC) * 1000.0;
    printf("Checksum: %u | Tiempo: %.3f ms | Memoria estatica pila: %zu bytes\n",
           checksum, tiempo_ms, sizeof(pila));
    return 0;
}