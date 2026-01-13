; Quadratic Equation Solver: ax² + bx + c = 0
; Uses C library functions for I/O

extern printf
extern scanf
extern sqrt
extern fabs

section .data
    title      db 10,"=== QUADRATIC EQUATION SOLVER ===",10
               db "Solves: ax² + bx + c = 0",10,10,0
    
    prompt_a   db "Enter coefficient a: ",0
    prompt_b   db "Enter coefficient b: ",0
    prompt_c   db "Enter coefficient c: ",0
    
    disc_msg   db 10,"Discriminant (D = b² - 4ac): %.6f",10,0
    
    real_distinct db 10,"Real and Distinct Roots:",10,0
    real_equal    db 10,"Real and Equal Roots:",10,0
    complex_roots db 10,"Complex Conjugate Roots:",10,0
    
    root1_msg  db "Root 1: ",0
    root2_msg  db "Root 2: ",0
    
    real_part_msg db "Real part: ",0
    imag_part_msg db "Imaginary part: ",0
    
    plus_minus db " ± ",0
    i_symbol   db "i",0
    newline    db 10,0
    
    fmt_float  db "%lf",0
    fmt_result db "%.6f",0
    fmt_complex db "%.6f %s %.6f%s",10,0
    fmt_two    db "%.6f",10,0
    
    two        dq 2.0
    four       dq 4.0
    zero       dq 0.0

section .bss
    a          resq 1
    b          resq 1
    c          resq 1
    disc       resq 1
    sqrt_disc  resq 1
    two_a      resq 1
    root1      resq 1
    root2      resq 1
    real_part  resq 1
    imag_part  resq 1

section .text
global main

main:
    push rbp
    mov rbp, rsp
    
    ; Print title
    mov rdi, title
    xor rax, rax
    call printf
    
    ; Get coefficient a
    mov rdi, prompt_a
    xor rax, rax
    call printf
    
    mov rdi, fmt_float
    mov rsi, a
    xor rax, rax
    call scanf
    
    ; Get coefficient b
    mov rdi, prompt_b
    xor rax, rax
    call printf
    
    mov rdi, fmt_float
    mov rsi, b
    xor rax, rax
    call scanf
    
    ; Get coefficient c
    mov rdi, prompt_c
    xor rax, rax
    call printf
    
    mov rdi, fmt_float
    mov rsi, c
    xor rax, rax
    call scanf
    
    ; Calculate discriminant: D = b² - 4ac
    movsd xmm0, [b]
    mulsd xmm0, xmm0           ; b²
    
    movsd xmm1, [a]
    mulsd xmm1, [c]            ; a*c
    mulsd xmm1, [four]         ; 4ac
    
    subsd xmm0, xmm1           ; b² - 4ac
    movsd [disc], xmm0
    
    ; Print discriminant
    mov rdi, disc_msg
    movsd xmm0, [disc]
    mov rax, 1
    call printf
    
    ; Check discriminant value
    movsd xmm0, [disc]
    movsd xmm1, [zero]
    comisd xmm0, xmm1
    
    je discriminant_zero
    jb discriminant_negative
    
    ; Case 1: D > 0 (Real and distinct roots)
    mov rdi, real_distinct
    xor rax, rax
    call printf
    
    ; Calculate sqrt(D)
    movsd xmm0, [disc]
    call sqrt
    movsd [sqrt_disc], xmm0
    
    ; Calculate 2a
    movsd xmm0, [a]
    addsd xmm0, [a]            ; 2a
    movsd [two_a], xmm0
    
    ; Root 1 = (-b + sqrt(D)) / (2a)
    movsd xmm0, [b]
    xorpd xmm1, xmm1
    subsd xmm1, xmm0           ; -b
    addsd xmm1, [sqrt_disc]    ; -b + sqrt(D)
    divsd xmm1, [two_a]        ; / (2a)
    movsd [root1], xmm1
    
    ; Root 2 = (-b - sqrt(D)) / (2a)
    movsd xmm0, [b]
    xorpd xmm1, xmm1
    subsd xmm1, xmm0           ; -b
    subsd xmm1, [sqrt_disc]    ; -b - sqrt(D)
    divsd xmm1, [two_a]        ; / (2a)
    movsd [root2], xmm1
    
    ; Print root 1
    mov rdi, root1_msg
    xor rax, rax
    call printf
    
    mov rdi, fmt_two
    movsd xmm0, [root1]
    mov rax, 1
    call printf
    
    ; Print root 2
    mov rdi, root2_msg
    xor rax, rax
    call printf
    
    mov rdi, fmt_two
    movsd xmm0, [root2]
    mov rax, 1
    call printf
    
    jmp exit_program

discriminant_zero:
    ; Case 2: D = 0 (Real and equal roots)
    mov rdi, real_equal
    xor rax, rax
    call printf
    
    ; Calculate 2a
    movsd xmm0, [a]
    addsd xmm0, [a]            ; 2a
    movsd [two_a], xmm0
    
    ; Root = -b / (2a)
    movsd xmm0, [b]
    xorpd xmm1, xmm1
    subsd xmm1, xmm0           ; -b
    divsd xmm1, [two_a]        ; / (2a)
    movsd [root1], xmm1
    movsd [root2], xmm1
    
    ; Print root 1
    mov rdi, root1_msg
    xor rax, rax
    call printf
    
    mov rdi, fmt_two
    movsd xmm0, [root1]
    mov rax, 1
    call printf
    
    ; Print root 2
    mov rdi, root2_msg
    xor rax, rax
    call printf
    
    mov rdi, fmt_two
    movsd xmm0, [root2]
    mov rax, 1
    call printf
    
    jmp exit_program

discriminant_negative:
    ; Case 3: D < 0 (Complex conjugate roots)
    mov rdi, complex_roots
    xor rax, rax
    call printf
    
    ; Calculate sqrt(|D|)
    movsd xmm0, [disc]
    call fabs                  ; |D|
    call sqrt                  ; sqrt(|D|)
    movsd [sqrt_disc], xmm0
    
    ; Calculate 2a
    movsd xmm0, [a]
    addsd xmm0, [a]            ; 2a
    movsd [two_a], xmm0
    
    ; Real part = -b / (2a)
    movsd xmm0, [b]
    xorpd xmm1, xmm1
    subsd xmm1, xmm0           ; -b
    divsd xmm1, [two_a]        ; / (2a)
    movsd [real_part], xmm1
    
    ; Imaginary part = sqrt(|D|) / (2a)
    movsd xmm0, [sqrt_disc]
    divsd xmm0, [two_a]        ; / (2a)
    movsd [imag_part], xmm0
    
    ; Print root 1: real + imag*i
    mov rdi, root1_msg
    xor rax, rax
    call printf
    
    mov rdi, fmt_complex
    movsd xmm0, [real_part]
    mov rsi, plus_minus
    movsd xmm1, [imag_part]
    mov rdx, i_symbol
    mov rax, 2
    call printf
    
    ; Print root 2: real - imag*i
    mov rdi, root2_msg
    xor rax, rax
    call printf
    
    mov rdi, fmt_complex
    movsd xmm0, [real_part]
    mov rsi, plus_minus
    movsd xmm1, [imag_part]
    mov rdx, i_symbol
    mov rax, 2
    call printf

exit_program:
    ; Print newline
    mov rdi, newline
    xor rax, rax
    call printf
    
    mov rsp, rbp
    pop rbp
    xor rax, rax
    ret
