; =============================================================================
; Program: Numeric Data Inspector (numeric_inspector.asm)
; Course:  Assembly Programming - Assignment 1
; Target:  x86-64 (Windows 64-bit, NASM syntax, SASM IDE)
; =============================================================================

default rel

section .data
    ; Initialized variables will be declared here (Part A)

section .bss
    ; Uninitialized storage variables will be reserved here (Part B & Part C)

section .text
global main

main:
    mov rbp, rsp                    ; align frame pointer for SASM debugger

    xor rax, rax                    ; return 0 (exit success)
    ret
