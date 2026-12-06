.MODEL SMALL
.STACK 1000h                    ; 4096 bytes

N EQU 1000
STACK_BYTES EQU 4096

.DATA

    DATOS       DW N DUP(00AAh)
    RESULTADO   DW N DUP(0000h)
    CHECKSUM    DW 0000h

    T_INI_SEC   DB 0
    T_INI_HUN   DB 0

    TIEMPO_MS   DW 0

    MSG_CHK     DB 'Checksum: $'
    MSG_TIME    DB ' | Tiempo: $'
    MSG_MS      DB ' ms$'
    MSG_STK     DB ' | Memoria estatica pila: $'
    MSG_BYTES   DB ' bytes', 0Dh, 0Ah, '$'

    HEX_CHARS   DB '0123456789ABCDEF'

.CODE

MAIN PROC

    MOV AX, @DATA
    MOV DS, AX

    ; ==================================
    ; CAPTURAR TIEMPO INICIAL
    ; ==================================

    MOV AH, 2Ch
    INT 21h

    MOV T_INI_SEC, DH
    MOV T_INI_HUN, DL

    ; ==================================
    ; INICIALIZAR REPETICIONES
    ; ==================================

    MOV BX, 100
    XOR DX, DX

CICLO_EXTERNO:

    ; ==================================
    ; FASE 1: APILAR DATOS
    ; ==================================

    MOV SI, OFFSET DATOS
    MOV CX, N

APILAR_DATOS:

    PUSH WORD PTR [SI]
    ADD SI, 2
    LOOP APILAR_DATOS

    ; ==================================
    ; FASE 2: DESAPILAR DATOS
    ; ==================================

    MOV DI, OFFSET RESULTADO
    MOV CX, N

DESAPILAR_DATOS:

    POP AX
    MOV WORD PTR [DI], AX

    ; Calcular checksum XOR
    XOR DX, AX

    ADD DI, 2
    LOOP DESAPILAR_DATOS

    ; ==================================
    ; SIGUIENTE REPETICION
    ; ==================================

    DEC BX
    JNZ CICLO_EXTERNO

    MOV CHECKSUM, DX

    ; ==================================
    ; CAPTURAR TIEMPO FINAL
    ; ==================================

    MOV AH, 2Ch
    INT 21h

    ; ==================================
    ; CALCULAR TIEMPO TRANSCURRIDO
    ; ==================================

    ; final = DH * 100 + DL
    MOV AL, DH
    XOR AH, AH
    MOV BX, 100
    MUL BX

    MOV BL, DL
    XOR BH, BH
    ADD AX, BX

    MOV CX, AX              ; CX = centesimas finales

    ; inicial = T_INI_SEC * 100 + T_INI_HUN
    MOV AL, T_INI_SEC
    XOR AH, AH
    MOV BX, 100
    MUL BX

    MOV BL, T_INI_HUN
    XOR BH, BH
    ADD AX, BX              ; AX = centesimas iniciales

    SUB CX, AX              ; diferencia en centesimas
    JNC TIEMPO_OK
    ADD CX, 6000            ; ajuste si cruzo el minuto

TIEMPO_OK:

    MOV AX, CX
    MOV BX, 10
    MUL BX                  ; centesimas * 10 = milisegundos
    MOV TIEMPO_MS, AX

    ; ==================================
    ; MOSTRAR CHECKSUM
    ; ==================================

    MOV AH, 09h
    MOV DX, OFFSET MSG_CHK
    INT 21h

    MOV AX, CHECKSUM
    CALL PRINT_HEX16

    MOV DL, 'h'
    MOV AH, 02h
    INT 21h

    ; ==================================
    ; MOSTRAR TIEMPO
    ; ==================================

    MOV AH, 09h
    MOV DX, OFFSET MSG_TIME
    INT 21h

    MOV AX, TIEMPO_MS
    CALL PRINT_DEC16

    MOV AH, 09h
    MOV DX, OFFSET MSG_MS
    INT 21h

    ; ==================================
    ; MOSTRAR MEMORIA DE PILA
    ; ==================================

    MOV AH, 09h
    MOV DX, OFFSET MSG_STK
    INT 21h

    MOV AX, STACK_BYTES
    CALL PRINT_DEC16

    MOV AH, 09h
    MOV DX, OFFSET MSG_BYTES
    INT 21h

    ; ==================================
    ; FINALIZAR PROGRAMA
    ; ==================================

    MOV AH, 4Ch
    INT 21h

MAIN ENDP


; ==========================================
; PRINT_HEX16
; Imprime AX en formato hexadecimal
; ==========================================

PRINT_HEX16 PROC

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV DX, AX
    MOV BX, OFFSET HEX_CHARS
    MOV CX, 4

HEX_LOOP:

    ROL DX, 1
    ROL DX, 1
    ROL DX, 1
    ROL DX, 1

    MOV SI, DX
    AND SI, 000Fh

    ; Direccionamiento correcto: tabla + indice
    MOV AL, [BX+SI]

    ; Guardar DX porque INT 21h usa DL para imprimir
    PUSH DX

    MOV AH, 02h
    MOV DL, AL
    INT 21h

    POP DX

    LOOP HEX_LOOP

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX

    RET

PRINT_HEX16 ENDP


; ==========================================
; PRINT_DEC16
; Imprime AX como entero decimal
; ==========================================

PRINT_DEC16 PROC

    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    XOR CX, CX
    MOV BX, 10

    CMP AX, 0
    JNE DIV_LOOP

    MOV DL, '0'
    MOV AH, 02h
    INT 21h

    JMP DEC_DONE

DIV_LOOP:

    XOR DX, DX
    DIV BX

    ADD DL, '0'
    PUSH DX

    INC CX

    CMP AX, 0
    JNE DIV_LOOP

PRINT_LOOP:

    POP DX
    MOV AH, 02h
    INT 21h

    LOOP PRINT_LOOP

DEC_DONE:

    POP DX
    POP CX
    POP BX
    POP AX

    RET

PRINT_DEC16 ENDP

END MAIN