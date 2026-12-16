; =============================================================================
; Program: Numeric Data Inspector (numeric_inspector.asm)
; Course:  Assembly Programming - Assignment 1
; Target:  x86-64 (Windows 64-bit, NASM syntax, SASM IDE)
; =============================================================================

default rel

; -----------------------------------------------------------------------------
; Part A: Compile-time constant (substituted by NASM; occupies 0 bytes in RAM)
; -----------------------------------------------------------------------------
MULTIPLIER equ 3

section .data
    ; Part A: Data Declaration and Representation
    byte_value    db 0x2A                   ; 1 byte  (8 bits)  = 42 decimal
    word_value    dw 0x1234                 ; 2 bytes (16 bits) = 4660 decimal
    dword_value   dd 0x12345678             ; 4 bytes (32 bits) = 305419896 decimal
    qword_value   dq 0x1122334455667788     ; 8 bytes (64 bits) = 1234605616436508552 decimal
    first_number  dq 125                    ; 8 bytes (64 bits) = 0x7D
    second_number dq 8                      ; 8 bytes (64 bits) = 0x08
    signed_number dq -37                    ; 8 bytes (64 bits) = 0xFFFFFFFFFFFFFFDB (two's complement)

section .bss
    ; Uninitialized storage variables will be reserved here (Part B & Part C)

section .text
global main

main:
    mov rbp, rsp                    ; align frame pointer for SASM debugger

    xor rax, rax                    ; return 0 (exit success)
    ret
