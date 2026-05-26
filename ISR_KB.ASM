; ISR_KB.ASM — ISR personalizado para IRQ1
; Compila: nasm -f bin ISR_KB.ASM -o ISR_KB.COM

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
    MOV DX, mi_isr
    MOV AX, 2509h
    INT 21h
    POP DS

    STI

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

; ── ISR propio ──────────────────────────────────────────────────────
mi_isr:
    PUSH AX
    PUSH DX
    PUSH DS

    MOV AX, CS
    MOV DS, AX

    IN  AL, 60h             ; leer scancode

    TEST AL, 80h            ; bit 7=1 significa "soltar tecla"
    JNZ .fin_isr            ; ignorar break codes

    INC BYTE [contador]

    MOV AH, 09h
    MOV DX, msg_tecla
    INT 21h

.fin_isr:
    MOV AL, 20h             ; EOI al PIC
    OUT 20h, AL

    POP DS
    POP DX
    POP AX
    IRET

; ── Datos ───────────────────────────────────────────────────────────
contador  DB 0
old_off   DW 0
old_seg   DW 0
msg_tecla DB 0Dh, 0Ah, "Tecla detectada por ISR propio$"
msg_fin   DB 0Dh, 0Ah, "ISR restaurado. Fin del programa.$"