section .data
    ; System call identifiers
    SYS_READ    equ 0
    SYS_WRITE   equ 1
    SYS_EXIT    equ 60

    clear_seq db 27, "[2J", 27, "[H"    ; Escape sequence to clear the terminal
    clear_seq_len equ $ - clear_seq     ; Length of the escape sequence

    message db "Hello, World!", 10      ; Message to display when escape is pressed
    message_len equ $ - message

section .text
    global _start

_start:
    call .clear_terminal
    call .print_hello_world

.exit:
    mov rax, SYS_EXIT           ; System call number for sys_exit
    xor rdi, rdi                ; Exit code 0
    syscall

.clear_terminal:
    mov rax, SYS_WRITE          ; System call number for sys_write
    mov rdi, 1                  ; File descriptor 1 (stdout)
    mov rsi, clear_seq          ; Pointer to the clear screen escape sequence
    mov rdx, clear_seq_len      ; Length of the escape sequence
    syscall

    ret

.print_hello_world:
    mov rax, SYS_WRITE          ; System call number for sys_write
    mov rdi, 1                  ; File descriptor 1 (stdout)
    mov rsi, message            ; Pointer to the message
    mov rdx, message_len        ; Length of the message
    syscall

    ret
