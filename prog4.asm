; BCD to Hex and Hex to BCD Conversion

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
menu db 10,"1. BCD to Hex",10
     db "2. Hex to BCD",10
     db "3. Exit",10
     db "Enter your choice: "
menulen equ $-menu

msg1 db "Enter BCD number (up to 19 digits): "
len1 equ $-msg1

msg2 db 10,"Hex equivalent: "
len2 equ $-msg2

msg3 db "Enter Hex number (up to 16 digits): "
len3 equ $-msg3

msg4 db 10,"BCD equivalent: "
len4 equ $-msg4

msg5 db 10,"Invalid choice!",10
len5 equ $-msg5

msg6 db 10,"Error: Invalid input!",10
len6 equ $-msg6

newline db 10
nllen equ $-newline

section .bss
res       resq 1
num       resq 1
char_buff resb 20
actl      resq 1
choice    resb 2
cnt       resb 1
x         resb 1

section .text
global _start

_start:

printmenu:
    WRITE menu, menulen
    READ choice, 2

    cmp byte [choice], '1'
    je bcdtohex

    cmp byte [choice], '2'
    je hextobcd

    cmp byte [choice], '3'
    je exit

    WRITE msg5, len5
    jmp printmenu

; Convert BCD to Hex
bcdtohex:
    WRITE msg1, len1
    READ char_buff, 20
    dec rax
    cmp rax, 0
    jle bcd_error
    cmp rax, 19
    jg bcd_error
    
    mov [actl], rax
    mov rsi, char_buff
    xor rax, rax
    mov rbx, 10

bcd_loop:
    mul rbx
    mov dl, byte [rsi]
    
    ; Validate BCD digit (0-9)
    cmp dl, '0'
    jb bcd_error
    cmp dl, '9'
    ja bcd_error
    
    sub dl, '0'
    add rax, rdx
    inc rsi
    dec qword [actl]
    jnz bcd_loop

    mov [res], rax
    WRITE msg2, len2
    mov rbx, [res]
    call display
    WRITE newline, nllen
    jmp printmenu

bcd_error:
    WRITE msg6, len6
    jmp printmenu

; Convert Hex to BCD
hextobcd:
    WRITE msg3, len3
    READ char_buff, 17
    call accept
    cmp rax, 0
    je hex_error
    
    mov byte [cnt], 0
    mov [num], rbx
    mov rbx, 10
    mov rax, [num]
    
    ; Handle zero case
    test rax, rax
    jnz convert_loop
    push '0'
    inc byte [cnt]
    jmp display_bcd

convert_loop:
    xor rdx, rdx
    div rbx
    add dl, '0'
    push rdx
    inc byte [cnt]
    test rax, rax
    jnz convert_loop

display_bcd:
    WRITE msg4, len4

bcd_display_loop:
    pop rdx
    mov byte [x], dl
    WRITE x, 1
    dec byte [cnt]
    jnz bcd_display_loop
    
    WRITE newline, nllen
    jmp printmenu

hex_error:
    WRITE msg6, len6
    jmp printmenu

exit:
    EXIT

; Accept hexadecimal input with validation
accept:
    dec rax
    cmp rax, 0
    jle accept_error
    cmp rax, 16
    jg accept_error
    
    mov [actl], rax
    mov rsi, char_buff
    xor rbx, rbx

accept_loop:
    shl rbx, 4
    mov dl, byte [rsi]
    
    ; Validate hex digit
    cmp dl, '0'
    jb accept_error
    cmp dl, '9'
    jbe accept_digit
    cmp dl, 'A'
    jb accept_error
    cmp dl, 'F'
    jbe accept_upper
    cmp dl, 'a'
    jb accept_error
    cmp dl, 'f'
    ja accept_error
    
    ; Lowercase hex
    sub dl, 32
    
accept_upper:
    sub dl, 7
    
accept_digit:
    sub dl, '0'
    add rbx, rdx
    inc rsi
    dec qword [actl]
    jnz accept_loop
    mov rax, 1
    ret

accept_error:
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
