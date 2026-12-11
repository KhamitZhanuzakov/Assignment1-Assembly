; Assignment 1: Numeric Data Inspector
; Architecture: x86-64 (NASM Intel syntax)
; Environment: SASM IDE

section .data
    ; Part A: Declaring variables of different sizes
    byte_value      db  0x2A                ; 1 byte (42 in decimal)
    word_value      dw  0x1234              ; 2 bytes (4660 in decimal)
    dword_value     dd  0x12345678          ; 4 bytes
    qword_value     dq  0x1122334455667788  ; 8 bytes

    first_number    dq  125                 ; 8-byte first operand
    second_number   dq  8                   ; 8-byte second operand
    signed_number   dq  -37                 ; 8-byte signed negative number

    ; Symbolic constant (does not take memory)
    MULTIPLIER      equ 3

section .bss
    ; Part B & C: Uninitialized variables to store results in memory
    saved_byte      resq 1
    saved_word      resq 1
    saved_dword     resq 1
    saved_qword     resq 1
    saved_first     resq 1
    saved_second    resq 1

    sum_result      resq 1                  ; 125 + 8 = 133
    sub_result      resq 1                  ; 125 - 8 = 117
    mul_result      resq 1                  ; 125 * 8 = 1000
    div_quotient    resq 1                  ; 125 / 8 = 15
    div_remainder   resq 1                  ; 125 % 8 = 5
    signed_result   resq 1                  ; -37 + 8 = -29

section .text
    global main

main:
    mov rbp, rsp; for correct debugging
    mov ebp, esp; for correct debugging
    ; ==========================================================
    ; Part B - Task 1 & 2: Load into registers and save to .bss
    ; ==========================================================

    ; Load 1-byte value into 64-bit register RAX with zero-extension
    movzx rax, byte [byte_value]
    mov [saved_byte], rax

    ; Load 2-byte value into 64-bit register RBX with zero-extension
    movzx rbx, word [word_value]
    mov [saved_word], rbx

    ; Load 4-byte value into 32-bit EDI (automatically zero-extends to 64-bit RDI)
    mov edi, dword [dword_value]
    mov [saved_dword], rdi

    ; Load 8-byte qword_value into 64-bit RSI
    mov rsi, qword [qword_value]
    mov [saved_qword], rsi

    ; Load first_number and second_number into R8 and R9
    mov r8, qword [first_number]
    mov [saved_first], r8

    mov r9, qword [second_number]
    mov [saved_second], r9

    ; ==========================================================
    ; Part C: Basic Arithmetic Operations
    ; ==========================================================

    ; 1. Addition: 125 + 8 = 133
    mov rax, r8
    add rax, r9
    mov [sum_result], rax

    ; 2. Subtraction: 125 - 8 = 117
    mov rax, r8
    sub rax, r9
    mov [sub_result], rax

    ; 3. Multiplication: 125 * 8 = 1000
    mov rax, r8
    imul rax, r9
    mov [mul_result], rax

    ; 4. Unsigned Division: 125 / 8 -> Quotient = 15, Remainder = 5
    ; DIV divides RDX:RAX by the operand, so we must clear RDX first
    xor rdx, rdx
    mov rax, r8
    div r9
    mov [div_quotient], rax
    mov [div_remainder], rdx

    ; 5. Signed Addition: -37 + 8 = -29
    mov rax, qword [signed_number]
    add rax, r9
    mov [signed_result], rax

    ; Exit program cleanly
    xor eax, eax
    ret