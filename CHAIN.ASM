; ISR_CHAIN.ASM — ISR con encadenamiento al handler original
; Compila: nasm -f bin ISR_CHAIN.ASM -o ISR_CHAIN.COM

[BITS 16]
[ORG 0x100]

MAX_KEYS EQU 5

start:
    ; Guardar vector original INT 09h
    MOV AX, 3509h
    INT 21h
    MOV [old_off], BX
    MOV [old_seg], ES

    ; Instalar ISR propio
    PUSH DS
    MOV AX, CS
    MOV DS, AX
    MOV DX, mi_isr_chain
    MOV AX, 2509h
    INT 21h
    POP DS

    STI

    ; Mostrar mensaje inicial
    MOV AH, 09h
    MOV DX, msg_inicio
    INT 21h

.esperar:
    CMP BYTE [contador], MAX_KEYS
    JL  .esperar

    ; Restaurar handler original
    CLI
    MOV AX, 2509h
    MOV DX, [old_off]
    PUSH DS
    MOV DS, [old_seg]
    INT 21h
    POP DS
    STI

    MOV AH, 09h
    MOV DX, msg_fin
    INT 21h

    MOV AH, 4Ch
    INT 21h

; ── ISR con chaining ────────────────────────────────────────────────
mi_isr_chain:
    PUSH AX
    PUSH DS

    MOV AX, CS
    MOV DS, AX

    IN  AL, 60h         ; leer scancode (necesario para limpiar buffer)

    TEST AL, 80h        ; ignorar break codes
    JNZ .encadenar

    INC BYTE [contador]

    MOV AH, 09h
    PUSH DX
    MOV DX, msg_tecla
    INT 21h
    POP DX

.encadenar:
    POP DS
    POP AX

    ; Encadenar: simular INT llamando al handler original
    ; PUSHF + CALL FAR equivale a lo que hace INT
    PUSHF
    CALL FAR [old_off]  ; llama al handler original (atiende EOI, eco, etc.)
    IRET

; ── Datos ───────────────────────────────────────────────────────────
contador  DB 0
old_off   DW 0
old_seg   DW 0
msg_inicio DB "Escribe 5 teclas (el eco de DOS debe seguir funcionando):"
           DB 0Dh, 0Ah, "$"
msg_tecla  DB "[ISR propio] $"
msg_fin    DB 0Dh, 0Ah, "ISR restaurado. Fin del programa.$"