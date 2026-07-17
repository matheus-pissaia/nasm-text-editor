%include "include/system.asm"

section .data
    ; Key codes
    ESCAPE_KEY  equ 27

section .bss
    character resb 1                    ; Buffer to store a single character

section .text
    global _start

    extern terminal_clear
    extern terminal_enable_raw_mode
    extern terminal_disable_raw_mode

_start:
    call terminal_clear
    call terminal_enable_raw_mode

.input_loop:
    call .read_key

    cmp byte [character], ESCAPE_KEY
    je .exit

    call .print_character
    jmp .input_loop

.exit:
    call terminal_disable_raw_mode
    call terminal_clear

    mov rax, SYS_EXIT           ; System call number for sys_exit
    xor rdi, rdi                ; Exit code 0
    syscall

.print_character:
    mov rax, SYS_WRITE          ; System call number for sys_write
    mov rdi, STDOUT             ; File descriptor 1 (stdout)
    mov rsi, character          ; Pointer to the character buffer
    mov rdx, 1                  ; Length of the character (1 byte)
    syscall

    ret

.read_key:
    mov rax, SYS_READ           ; System call number for sys_read
    mov rdi, STDIN              ; File descriptor 0 (stdin)
    mov rsi, character          ; Buffer to store the character
    mov rdx, 1                  ; Number of bytes to read
    syscall

    ret
