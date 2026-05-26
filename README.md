# Post-Contenido 2 — Unidad 9: ISR Personalizado para IRQ1

**Curso:** Arquitectura de Computadores  
**Programa:** Ingeniería de Sistemas — UFPS  
**Año:** 2026

## Objetivo
Implementar una Rutina de Servicio de Interrupción (ISR) personalizada en
ensamblador x86 que reemplaza temporalmente el handler del IRQ1 (teclado),
programa el PIC 8259A para enmascarar y desenmascarar interrupciones, y
verifica el flujo completo de atención de interrupción hardware en DOSBox.

## Prerrequisitos
- DOSBox 0.74 o superior
- NASM 2.x accesible desde el prompt de DOS
- Carpeta de trabajo: C:\U9P2\

## Conceptos clave
- El PIC 8259A maestro traduce IRQ1 (teclado) al vector INT 09h
- El IMR (puerto 21h) permite enmascarar IRQs individuales
- El EOI (End Of Interrupt) se envia al puerto 20h al finalizar el ISR
- INT 21h AH=35h obtiene el vector actual; AH=25h instala uno nuevo

## Programas

### ISR_KB.ASM — ISR personalizado para IRQ1
Guarda el vector original de INT 09h, instala un handler propio que muestra
un mensaje por cada pulsacion, cuenta 5 teclas y restaura el handler original.

**Compilar y ejecutar:**
nasm -f bin ISR_KB.ASM -o ISR_KB.COM
ISR_KB

**Resultado esperado:** Muestra "Tecla detectada por ISR propio" 5 veces,
luego "ISR restaurado. Fin del programa."

### MASK_KB.ASM — Enmascaramiento IRQ1 con PIC 8259A
Lee el IMR actual (puerto 21h), activa el bit 1 para enmascarar IRQ1,
espera ~3 segundos usando el timer BIOS (INT 1Ah), y restaura el IMR original.

**Compilar y ejecutar:**
nasm -f bin MASK_KB.ASM -o MASK_KB.COM
MASK_KB

**Resultado esperado:** Muestra mensaje de enmascarado, durante ~3 segundos
el teclado no responde, luego muestra "IRQ1 restaurado." y termina.

### CHAIN.ASM — ISR con encadenamiento (chaining)
Instala un ISR propio que registra la tecla en un contador y luego llama
al handler original mediante PUSHF + CALL FAR, permitiendo que DOS siga
procesando normalmente las pulsaciones (eco en pantalla funciona).

**Compilar y ejecutar:**
nasm -f bin CHAIN.ASM -o CHAIN.COM
CHAIN

**Resultado esperado:** Por cada tecla aparece "[ISR propio]" seguido del
caracter normal en pantalla. Tras 5 teclas muestra "ISR restaurado." y termina.

## Comportamiento del encadenamiento
El chaining es esencial cuando el ISR no debe reemplazar completamente el
handler original. Al hacer PUSHF + CALL FAR [old_isr] se simula exactamente
lo que hace una instruccion INT, preservando flags y permitiendo que el
handler anterior ejecute su logica (EOI, buffer de teclado, eco de DOS).

## Capturas de pantalla
Ver carpeta /CAPTURAS con evidencia de cada checkpoint.