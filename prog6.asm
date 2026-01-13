; String Operations: Length, Copy, Concat, Reverse, Compare, Palindrome, Substring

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
msg1 db "Enter first string: "
len1 equ $-msg1

msg2 db "Enter second string: "
len2 equ $-msg2

menu db 10,"1. Length",10,"2. Copy",10,"3. Concat",10,"4. Reverse",10
     db "5. Compare",10,"6. Palindrome",10,"7. Substring",10,"8. Exit",10
     db "Enter choice: "
lenm equ $-menu

msg3 db 10,"Length: "
len3 equ $-msg3

msg5 db 10,"Copied string: "
len5 equ $-msg5

msg6 db 10,"Concatenated string: "
len6 equ $-msg6

msg7 db 10,"Reversed string: "
len7 equ $-msg7

msg8 db 10,"Strings are equal",10
len8 equ $-msg8

msg9 db 10,"Strings are not equal",10
len9 equ $-msg9

msg10 db 10,"String is palindrome",10
len10 equ $-msg10

msg11 db 10,"String is not palindrome",10
len11 equ $-msg11

msg12 db 10,"Substring found at position: "
len12 equ $-msg12

msg13 db 10,"Substring not found",10
len13 equ $-msg13

newline db 10
nllen equ $-newline

section .bss
str1        resb 50
str2        resb 50
str3        resb 100
temp_buf    resb 20
choice      resb 2
len         resq 1
pos         resq 1
temp_char   resb 1

section .text
global _start

_start:
printmenu:
    WRITE menu, lenm
    READ choice, 2

    cmp byte [choice], '1'
    je strlen
    cmp byte [choice], '2'
    je strcpy
    cmp byte [choice], '3'
    je strcat
    cmp byte [choice], '4'
    je strrev
    cmp byte [choice], '5'
    je strcmp
    cmp byte [choice], '6'
    je strpal
    cmp byte [choice], '7'
    je strsub
    cmp byte [choice], '8'
    je exit
    jmp printmenu

; 1. String Length
strlen:
    WRITE msg1, len1
    READ str1, 50
    
    ; Calculate length
    xor rcx, rcx
strlen_loop:
    cmp byte [str1 + rcx], 10
    je strlen_done
    inc rcx
    jmp strlen_loop
strlen_done:
    mov [len], rcx
    
    WRITE msg3, len3
    
    ; Display length in decimal
    mov rax, [len]
    call display_decimal
    WRITE newline, nllen
    jmp printmenu

; 2. String Copy
strcpy:
    WRITE msg1, len1
    READ str1, 50
    
    ; Copy string
    mov rsi, str1
    mov rdi, str2
copy_loop:
    mov al, [rsi]
    mov [rdi], al
    inc rsi
    inc rdi
    cmp al, 10
    jne copy_loop
    
    WRITE msg5, len5
    WRITE str2, 50
    jmp printmenu

; 3. String Concatenation
strcat:
    WRITE msg1, len1
    READ str1, 50
    WRITE msg2, len2
    READ str2, 50
    
    ; Copy first string
    mov rsi, str1
    mov rdi, str3
cat_first:
    mov al, [rsi]
    cmp al, 10
    je cat_first_done
    mov [rdi], al
    inc rsi
    inc rdi
    jmp cat_first
cat_first_done:
    
    ; Copy second string
    mov rsi, str2
cat_second:
    mov al, [rsi]
    cmp al, 10
    je cat_second_done
    mov [rdi], al
    inc rsi
    inc rdi
    jmp cat_second
cat_second_done:
    
    mov byte [rdi], 10
    
    WRITE msg6, len6
    WRITE str3, 100
    jmp printmenu

; 4. String Reverse
strrev:
    WRITE msg1, len1
    READ str1, 50
    
    ; Find length
    xor rcx, rcx
rev_len:
    cmp byte [str1 + rcx], 10
    je rev_len_done
    inc rcx
    jmp rev_len
rev_len_done:
    
    ; Reverse in place
    test rcx, rcx
    jz rev_done
    
    mov rsi, str1
    lea rdi, [str1 + rcx - 1]
rev_loop:
    cmp rsi, rdi
    jge rev_done
    mov al, [rsi]
    mov bl, [rdi]
    mov [rsi], bl
    mov [rdi], al
    inc rsi
    dec rdi
    jmp rev_loop
rev_done:
    
    WRITE msg7, len7
    WRITE str1, 50
    jmp printmenu

; 5. String Compare
strcmp:
    WRITE msg1, len1
    READ str1, 50
    WRITE msg2, len2
    READ str2, 50
    
    mov rsi, str1
    mov rdi, str2
cmp_loop:
    mov al, [rsi]
    mov bl, [rdi]
    cmp al, bl
    jne not_equal
    cmp al, 10
    je equal
    inc rsi
    inc rdi
    jmp cmp_loop
equal:
    WRITE msg8, len8
    jmp printmenu
not_equal:
    WRITE msg9, len9
    jmp printmenu

; 6. Palindrome Check
strpal:
    WRITE msg1, len1
    READ str1, 50
    
    ; Find length
    xor rcx, rcx
pal_len:
    cmp byte [str1 + rcx], 10
    je pal_len_done
    inc rcx
    jmp pal_len
pal_len_done:
    
    test rcx, rcx
    jz is_palindrome
    
    mov rsi, str1
    lea rdi, [str1 + rcx - 1]
pal_check:
    cmp rsi, rdi
    jge is_palindrome
    mov al, [rsi]
    mov bl, [rdi]
    cmp al, bl
    jne not_palindrome
    inc rsi
    dec rdi
    jmp pal_check
    
is_palindrome:
    WRITE msg10, len10
    jmp printmenu
    
not_palindrome:
    WRITE msg11, len11
    jmp printmenu

; 7. Substring Search
strsub:
    WRITE msg1, len1
    READ str1, 50
    WRITE msg2, len2
    READ str2, 50
    
    ; Get lengths
    xor rcx, rcx
main_len:
    cmp byte [str1 + rcx], 10
    je main_len_done
    inc rcx
    jmp main_len
main_len_done:
    
    xor rdx, rdx
sub_len:
    cmp byte [str2 + rdx], 10
    je sub_len_done
    inc rdx
    jmp sub_len
sub_len_done:
    
    ; Check if substring is longer than main string
    cmp rdx, rcx
    jg not_found
    test rdx, rdx
    jz not_found
    
    ; Search for substring
    xor rbx, rbx  ; main string index
    
search_outer:
    ; Check if enough characters remain
    mov rax, rbx
    add rax, rdx
    cmp rax, rcx
    jg not_found
    
    ; Compare substring
    xor r8, r8    ; substring index
    
search_inner:
    mov al, [str1 + rbx + r8]
    mov byte [temp_char], al
    mov al, [str2 + r8]
    cmp [temp_char], al
    jne next_position
    
    inc r8
    cmp r8, rdx
    jl search_inner
    
    ; Found substring
    mov rax, rbx
    inc rax  ; 1-based position
    mov [pos], rax
    
    WRITE msg12, len12
    mov rax, [pos]
    call display_decimal
    WRITE newline, nllen
    jmp printmenu
    
next_position:
    inc rbx
    jmp search_outer
    
not_found:
    WRITE msg13, len13
    jmp printmenu

exit:
    EXIT

; Display decimal number
display_decimal:
    push rbx
    push rdi
    push rdx
    
    mov rbx, 10
    mov rdi, temp_buf + 19
    mov byte [rdi], 0
    
convert_decimal:
    dec rdi
    xor rdx, rdx
    div rbx
    add dl, '0'
    mov [rdi], dl
    test rax, rax
    jnz convert_decimal
    
    mov rsi, rdi
    mov rdx, temp_buf + 20
    sub rdx, rsi
    WRITE rsi, rdx
    
    pop rdx
    pop rdi
    pop rbx
    ret
