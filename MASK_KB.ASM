; MASK_KB.ASM — Enmascarar/desenmascarar IRQ1 con el PIC 8259A
; Compila: nasm -f bin MASK_KB.ASM -o MASK_KB.COM

[BITS 16]
[ORG 0x100]

start:
    ; Leer IMR actual y guardar en stack
    IN  AL, 21h
    PUSH AX

    ; Enmascarar IRQ1 (bit 1 del IMR = 1)
    OR  AL, 02h
    OUT 21h, AL

    MOV AH, 09h
    MOV DX, msg_mask
    INT 21h

    ; Esperar ~3 segundos (55 ticks a 18.2 ticks/s)
    MOV AH, 00h
    INT 1Ah             ; leer ticks en CX:DX
    MOV BX, DX
    ADD BX, 55          ; objetivo: 55 ticks mas

.wait:
    MOV AH, 00h
    INT 1Ah
    CMP DX, BX
    JL  .wait

    ; Restaurar IMR original
    POP AX
    OUT 21h, AL

    MOV AH, 09h
    MOV DX, msg_unmask
    INT 21h

    MOV AH, 4Ch
    INT 21h

; ── Datos ───────────────────────────────────────────────────────────
msg_mask   DB "IRQ1 enmascarado (teclado deshabilitado)...$"
msg_unmask DB 0Dh, 0Ah, "IRQ1 restaurado.$"