; 64-bit Arithmetic Operations (Addition, Subtraction, Multiplication, Division)

%macro WRITE 2
    push rax
    push rdi
    push rsi
    push rdx
    mov rax, 1
    mov rdi, 1
    mov rsi, %1
    mov rdx, %2
    syscall
    pop rdx
    pop rsi
    pop rdi
    pop rax
%endmacro

%macro READ 2
    push rdi
    push rsi
    push rdx
    mov rax, 0
    mov rdi, 0
    mov rsi, %1
    mov rdx, %2
    syscall
    pop rdx
    pop rsi
    pop rdi
%endmacro

%macro EXIT 0
    mov rax, 60
    mov rdi, 0
    syscall
%endmacro

section .data
menu db 10,"1-Addition",10
     db "2-Subtraction",10
     db "3-Multiplication",10
     db "4-Division",10
     db "5-Exit",10
     db "Enter your choice: "
menulen equ $-menu

msg1 db 10,"Enter first number (hex, up to 16 digits): "
len1 equ $-msg1

msg2 db "Enter second number (hex, up to 16 digits): "
len2 equ $-msg2

msg3 db 10,"Addition result: "
len3 equ $-msg3

msg4 db 10,"Subtraction result: "
len4 equ $-msg4

msg5 db 10,"Multiplication result (high:low): "
len5 equ $-msg5

msg6 db 10,"Quotient: "
len6 equ $-msg6

msg7 db 10,"Remainder: "
len7 equ $-msg7

msg8 db 10,"Invalid choice!",10
len8 equ $-msg8

msg9 db 10,"Error: Division by zero!",10
len9 equ $-msg9

space db " : "
spacelen equ $-space

newline db 10
nllen equ $-newline

section .bss
a         resq 1
b         resq 1
c         resq 1
d         resq 1
char_buff resb 17
actl      resq 1
choice    resb 2

section .text
global _start

_start:
    WRITE msg1, len1
    call input
    cmp rax, 0
    je _start
    mov [a], rbx

    WRITE msg2, len2
    call input
    cmp rax, 0
    je _start
    mov [b], rbx

printmenu:
    WRITE menu, menulen
    READ choice, 2

    cmp byte [choice], '1'
    je addition
    cmp byte [choice], '2'
    je subtraction
    cmp byte [choice], '3'
    je multiplication
    cmp byte [choice], '4'
    je division
    cmp byte [choice], '5'
    je exit

    WRITE msg8, len8
    jmp printmenu

addition:
    mov rax, [a]
    add rax, [b]
    mov [c], rax
    WRITE msg3, len3
    mov rbx, [c]
    call output
    WRITE newline, nllen
    jmp printmenu

subtraction:
    mov rax, [a]
    sub rax, [b]
    mov [c], rax
    WRITE msg4, len4
    mov rbx, [c]
    call output
    WRITE newline, nllen
    jmp printmenu

multiplication:
    mov rax, [a]
    mul qword [b]
    mov [c], rdx    ; High 64 bits
    mov [d], rax    ; Low 64 bits
    WRITE msg5, len5
    mov rbx, [c]
    call output
    WRITE space, spacelen
    mov rbx, [d]
    call output
    WRITE newline, nllen
    jmp printmenu

division:
    mov rax, [b]
    test rax, rax
    jz division_error
    xor rdx, rdx
    mov rax, [a]
    div qword [b]
    mov [c], rax    ; Quotient
    mov [d], rdx    ; Remainder
    WRITE msg6, len6
    mov rbx, [c]
    call output
    WRITE msg7, len7
    mov rbx, [d]
    call output
    WRITE newline, nllen
    jmp printmenu

division_error:
    WRITE msg9, len9
    jmp printmenu

exit:
    EXIT

; Input hexadecimal number with validation
input:
    READ char_buff, 17
    dec rax
    cmp rax, 0
    jle input_error
    cmp rax, 16
    jg input_error
    
    mov [actl], rax
    mov rsi, char_buff
    xor rbx, rbx

up:
    shl rbx, 4
    mov dl, byte [rsi]
    
    ; Validate hex digit
    cmp dl, '0'
    jb input_error
    cmp dl, '9'
    jbe digit_ok
    cmp dl, 'A'
    jb input_error
    cmp dl, 'F'
    jbe uppercase
    cmp dl, 'a'
    jb input_error
    cmp dl, 'f'
    ja input_error
    
    ; Lowercase hex
    sub dl, 32      ; Convert to uppercase
    
uppercase:
    sub dl, 7
    
digit_ok:
    sub dl, '0'
    add rbx, rdx
    inc rsi
    dec qword [actl]
    jnz up
    mov rax, 1      ; Success flag
    ret

input_error:
    mov rax, 0      ; Error flag
    ret

; Output hexadecimal number
output:
    push rsi
    push rcx
    push rdx
    mov rsi, char_buff
    mov rcx, 16

above:	
    rol rbx, 4
    mov dl, bl
    and dl, 0Fh
    cmp dl, 9
    jbe add30
    add dl, 7
add30:
    add dl, '0'
    mov byte [rsi], dl
    inc rsi
    dec rcx
    jnz above

    WRITE char_buff, 16
    pop rdx
    pop rcx
    pop rsi
    ret
