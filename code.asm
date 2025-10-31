section .text                  ;executable code section
    global display_string
    global get_string_length
    global reverse_string
    global check_palindrome
    global search_character
    extern putchar             ; using C stdio for display
    ;extern → This function is defined somewhere else we call it from here

; display_string
; Prints a string character by character

display_string:
    push rbp                    ;saves the value of old rbp in stack
    mov rbp, rsp                ;rbp = rsp ,This marks the starting point of function’s local stack frame.
    mov r8, rdi                 ;r8 = pointer to string

.next_char:
    mov al, [r8]                ;Load one byte (one character) from the string into the AL register.
    test al, al                 ; performs a bitwise AND of AL with itself.
    jz .done                    ;if al =0 ,end of string
    movzx rdi, al               ;(move with zero extension)It copies AL (8-bit) into RDI (64-bit) and fills upper bits with zeros. 
    call putchar                ; print character
    inc r8                      ; increment pointer to string
    jmp .next_char              ;move to next char

.done:
    pop rbp                     ;Restores saved base pointer.
    ret                         ; returns control to c program

; Returns string length 

get_string_length:
    push rbp                    ;store bp 
    mov rbp, rsp                ; rbp = rsp
    xor rax, rax                ; sets rax = 0 (length = 0)
.len_loop:                      ; start of loop
    mov dl, [rdi + rax]         ;load the char at position rax in dl
    test dl, dl                 ;performs a bitwise AND of dl with itself.
    jz .len_done                ; if zero jump to done
    inc rax                     ;rax++(length++)
    jmp .len_loop               ;jump to start of loop
.len_done:
    pop rbp                     ;restore bp
    ret                         ;returns to c program

; reverse_string
; Reverses string in place
; RDI = pointer, RSI = length
reverse_string:
    push rbp                    ;store bp
    mov rbp, rsp                ; rbp = rsp

    mov r8, rdi                ; start pointer
    lea r9, [rdi + rsi - 1]    ; end pointer

    cmp rsi, 1                 
    jle .rev_done              ; if length <=1 jump to done 

.rev_loop:                      ; start of reverse loop
    cmp r8, r9                  
    jge .rev_done               ; stop when start >= end

    mov al, [r8]                ; start char in al
    mov bl, [r9]                ; end char in bl
    mov [r8], bl                ;put bl in r8
    mov [r9], al                ; al in r9 (opposite places)    
    inc r8                      ; increment start
    dec r9                      ; decrement end 
    jmp .rev_loop               ; jump to start of loop

.rev_done:                      ;loop ended
    pop rbp                     ; restore bp    
    ret                         ; return control to c program

; check_palindrome
; Case-insensitive palindrome check
; RDI = pointer, RSI = length
; Returns RAX = 1 if palindrome, 0 otherwise

check_palindrome:
    push rbp                ; store bp 
    mov rbp, rsp            ; rbp = rsp

    mov r8, rdi             ; r8 = start pointer
    lea r9, [rdi + rsi - 1] ; r9 = end pointer

    cmp rsi, 1              
    jle .is_palindrome      ; if str.len <= 1 already palindrome 

.loop_check:                ; main loop
    cmp r8, r9              
    jge .is_palindrome      ; loop continues while start < end

    mov al, [r8]            ; al = start char
    mov bl, [r9]            ; bl = end char

; This converts uppercase 'A'..'Z' to lowercase 'a'..'z' by adding 32
    cmp al, 'A'             
    jb .skip1              ;jump if below
    cmp al, 'Z'
    ja .skip1              ; jump if above
    add al, 32
.skip1:
; same logic for bl
    cmp bl, 'A'
    jb .skip2
    cmp bl, 'Z'
    ja .skip2
    add bl, 32
    
.skip2:
    cmp al, bl
    jne .not_palindrome         ; if not equal not palindrome
    ; otherwise continue
    inc r8                      ;start++
    dec r9                      ;end--
    jmp .loop_check             ;jump to loop check 

.is_palindrome:
    mov rax, 1                  ; if palindrome rax = 1
    jmp .done_pal               ; done 

.not_palindrome:                
    xor rax, rax                ; rax = 0

.done_pal:
    pop rbp                     ; restore bp
    ret 


; search_character
; Counts how many times a character appears in string
; RDI = pointer, RSI = character (sil)
; Returns RAX = count

search_character:
    push rbp                    ; store bp       
    mov rbp, rsp                ; rbp =rsp
    ; sets up the stack frame 

    mov bl, sil                 ;copies char for search in sil into bl
    xor rax, rax               ; rax=0 --> count = 0
    mov rcx, 0                  ;index = 0

.loop_search:                   ; main loop 
    mov dl, [rdi + rcx]         ;loads next char from string to dl
    test dl, dl                 ; bit wise and to check for zero char
    jz .done_search             ; if zero search done 
    cmp dl, bl                  ; compares curr char dl with target bl 
    jne .cont                   ; if not equal jump to cont 
    inc rax
.cont:
    inc rcx                     ; move to next char 
    jmp .loop_search            ;jump to start of loop 

.done_search:
    pop rbp                     ; restore bp 
    ret                         

; Stack protection flag
section .note.GNU-stack noalloc noexec nowrite progbits


;nasm -f elf64 code.asm -o code.o   
;gcc -no-pie code.c code.o -o code
;./code