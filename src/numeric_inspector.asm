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

    ; Part C: Uninitialized 64-bit storage for arithmetic results
    sum_result    resq 1
    diff_result   resq 1
    prod_result   resq 1
    quot_result   resq 1
    rem_result    resq 1
    signed_result resq 1

section .text
global main

main:
    push rbp                        ; preserve non-volatile RBP (Windows x64 ABI)
    mov  rbp, rsp                   ; establish stack frame pointer (16-byte aligned RSP)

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
    mov qword [stored_byte], rax    ; store 0x2A (42)
    mov qword [stored_word], rcx    ; store 0x1234 (4660)
    mov qword [stored_dword], rdx   ; store 0x12345678 (305419896)
    mov qword [stored_qword], r8    ; store 0x1122334455667788
    mov qword [stored_first], r9    ; store 125
    mov qword [stored_second], r10  ; store 8

    ; -------------------------------------------------------------------------
    ; Part C: Basic Arithmetic Operations (R9 = 125, R10 = 8)
    ; -------------------------------------------------------------------------

    ; 1. Addition (ADD): 125 + 8 = 133
    mov rax, r9
    add rax, r10                    ; RAX = 133 (0x85)
    mov qword [sum_result], rax

    ; 2. Subtraction (SUB): 125 - 8 = 117
    mov rax, r9
    sub rax, r10                    ; RAX = 117 (0x75)
    mov qword [diff_result], rax

    ; 3. Multiplication (IMUL): 125 * 8 = 1000
    mov rax, r9
    imul rax, r10                   ; RAX = 1000 (0x3E8)
    mov qword [prod_result], rax

    ; 4. Unsigned Division (DIV): 125 / 8 -> Quotient: 15, Remainder: 5
    mov rax, r9                     ; low 64 bits of 128-bit dividend RDX:RAX
    xor rdx, rdx                    ; clear high 64 bits (RDX = 0) before DIV
    div r10                         ; RAX = quotient (15), RDX = remainder (5)
    mov qword [quot_result], rax
    mov qword [rem_result], rdx

    ; 5. Signed Arithmetic: (-37) + 8 = -29
    mov r11, qword [signed_number]  ; load -37 (0xFFFFFFFFFFFFFFDB)
    add r11, r10                    ; R11 = -29 (0xFFFFFFFFFFFFFFE3)
    mov qword [signed_result], r11

    xor rax, rax                    ; return 0 (exit success)
    pop rbp                         ; restore non-volatile RBP
    ret
