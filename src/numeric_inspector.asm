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
    ; Part B, Task 2: Uninitialized 64-bit storage for loaded values
    stored_byte   resq 1
    stored_word   resq 1
    stored_dword  resq 1
    stored_qword  resq 1
    stored_first  resq 1
    stored_second resq 1

section .text
global main

main:
    mov rbp, rsp                    ; align frame pointer for SASM debugger

    ; -------------------------------------------------------------------------
    ; Part B, Task 1: Load values from memory into 64-bit registers
    ; (Memory operands [label] are loaded into CPU register operands)
    ; -------------------------------------------------------------------------
    movzx rax, byte [byte_value]    ; zero-extend 8-bit 0x2A -> 64-bit RAX
    movzx rcx, word [word_value]    ; zero-extend 16-bit 0x1234 -> 64-bit RCX
    mov   edx, dword [dword_value]  ; 32-bit write implicitly zero-extends RDX
    mov   r8, qword [qword_value]   ; load 64-bit 0x1122334455667788 into R8
    mov   r9, qword [first_number]  ; load 64-bit 125 (0x7D) into R9
    mov   r10, qword [second_number]; load 64-bit 8 (0x08) into R10

    ; -------------------------------------------------------------------------
    ; Part B, Task 2: Store loaded register values into separate .bss slots
    ; (x86-64 cannot move memory-to-memory directly; registers act as bridge)
    ; -------------------------------------------------------------------------
    mov [stored_byte], rax          ; store 0x2A (42)
    mov [stored_word], rcx          ; store 0x1234 (4660)
    mov [stored_dword], rdx         ; store 0x12345678 (305419896)
    mov [stored_qword], r8          ; store 0x1122334455667788
    mov [stored_first], r9          ; store 125
    mov [stored_second], r10        ; store 8

    xor rax, rax                    ; return 0 (exit success)
    ret
