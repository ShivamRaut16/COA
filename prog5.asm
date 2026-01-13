; Multiplication using Successive Addition and Shift-Add Methods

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
menu db 10,"1. Successive Addition",10
     db "2. Shift and Add",10
     db "3. Exit",10
     db "Enter your choice: "
menulen equ $-menu

msg1 db "Enter first number (hex): "
len1 equ $-msg1

msg2 db "Enter second number (hex): "
len2 equ $-msg2

msg3 db 10,"Result: "
len3 equ $-msg3

msg4 db 10,"Invalid choice!",10
len4 equ $-msg4

msg5 db 10,"Error: Invalid hex input!",10
len5 equ $-msg5

newline db 10
nllen equ $-newline

section .bss
p         resq 1
q         resq 1
result    resq 1
temp      resq 1
char_buff resb 17
actl      resq 1
choice    resb 2
counter   resq 1

section .text
global _start

_start:
    WRITE msg1, len1
    call accept_input
    cmp rax, 0
    je _start
    mov [p], rbx

    WRITE msg2, len2
    call accept_input
    cmp rax, 0
    je _start
    mov [q], rbx

printmenu:
    WRITE menu, menulen
    READ choice, 2

    cmp byte [choice], '1'
    je succadd

    cmp byte [choice], '2'
    je shiftnadd

    cmp byte [choice], '3'
    je exit

    WRITE msg4, len4
    jmp printmenu

; Successive Addition Method
succadd:
    mov rax, [p]
    mov rbx, [q]
    xor rdx, rdx
    
    ; Ensure we multiply smaller number of times
    cmp rax, rbx
    jb .smaller_a
    xchg rax, rbx
    
.smaller_a:
    test rbx, rbx
    jz .zero_result
    
    mov rcx, rbx
    xor rbx, rbx
    
.add_loop:
    add rbx, rax
    dec rcx
    jnz .add_loop
    
.done:
    mov [result], rbx
    WRITE msg3, len3
    mov rbx, [result]
    call display
    WRITE newline, nllen
    jmp printmenu
    
.zero_result:
    xor rbx, rbx
    jmp .done

; Shift and Add Method (Booth's algorithm simplified)
shiftnadd:
    mov rax, [p]        ; Multiplicand
    mov rbx, [q]        ; Multiplier
    xor rdx, rdx        ; High part of result
    xor rcx, rcx        ; Result low part
    
    test rbx, rbx
    jz .zero_result
    
    mov r8, 64          ; 64-bit multiplication
    
.shift_loop:
    shr rbx, 1          ; Check LSB
    jnc .no_add
    
    add rdx, rax        ; Add multiplicand to high part
    
.no_add:
    shr rdx, 1          ; Shift right high part
    rcr rcx, 1          ; Shift right low part with carry
    
    dec r8
    jnz .shift_loop
    
    ; rdx:rcx contains the 128-bit result
    mov [temp], rdx
    mov [result], rcx
    
    WRITE msg3, len3
    mov rbx, [temp]
    call display
    WRITE newline, nllen
    mov rbx, [result]
    call display
    WRITE newline, nllen
    jmp printmenu
    
.zero_result:
    xor rbx, rbx
    mov [result], rbx
    WRITE msg3, len3
    mov rbx, [result]
    call display
    WRITE newline, nllen
    jmp printmenu

exit:
    EXIT

; Accept hexadecimal input with validation
accept_input:
    READ char_buff, 17
    dec rax
    cmp rax, 0
    jle input_error
    cmp rax, 16
    jg input_error
    
    mov [actl], rax
    mov rsi, char_buff
    xor rbx, rbx

input_loop:
    shl rbx, 4
    mov dl, byte [rsi]
    
    ; Validate hex digit
    cmp dl, '0'
    jb input_error
    cmp dl, '9'
    jbe input_digit
    cmp dl, 'A'
    jb input_error
    cmp dl, 'F'
    jbe input_upper
    cmp dl, 'a'
    jb input_error
    cmp dl, 'f'
    ja input_error
    
    ; Lowercase hex
    sub dl, 32
    
input_upper:
    sub dl, 7
    
input_digit:
    sub dl, '0'
    add rbx, rdx
    inc rsi
    dec qword [actl]
    jnz input_loop
    mov rax, 1
    ret

input_error:
    WRITE msg5, len5
    mov rax, 0
    ret

; Display hexadecimal output
display:
    push rsi
    push rcx
    push rdx
    mov rsi, char_buff
    mov rcx, 16

display_loop:
    rol rbx, 4
    mov dl, bl
    and dl, 0Fh
    cmp dl, 9
    jbe display_add30
    add dl, 7
display_add30:
    add dl, '0'
    mov byte [rsi], dl
    inc rsi
    dec rcx
    jnz display_loop

    WRITE char_buff, 16
    pop rdx
    pop rcx
    pop rsi
    ret
