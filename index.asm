section .data
    ; System call identifiers
    SYS_READ    equ 0
    SYS_WRITE   equ 1
    SYS_IOCTL   equ 16
    SYS_EXIT    equ 60

    ; File descriptors 
    STDIN       equ 0
    STDOUT      equ 1

    ; ioctl target modes
    TCGETS      equ 0x5401
    TCSETS      equ 0x5402

    ; Local mode mask offsets
    ICANON      equ 2
    ECHO        equ 8

    clear_seq db 27, "[2J", 27, "[H"    ; Escape sequence to clear the terminal
    clear_seq_len equ $ - clear_seq     ; Length of the escape sequence

    message db "Exiting program", 10    ; Message to display when escape is pressed
    message_len equ $ - message

    ; Key codes
    ESCAPE_KEY  equ 27

struc termios
    .c_iflag resd 1
    .c_oflag resd 1
    .c_cflag resd 1
    .c_lflag resd 1
    .c_line  resb 1
    .c_cc    resb 19
    .c_ispeed resd 1
    .c_ospeed resd 1
endstruc

section .bss
    character resb 1                    ; Buffer to store a single character
    orig_termios resb termios_size      ; Backup space for normal terminal setup
    raw_termios resb termios_size       ; Working space for raw terminal setup

section .text
    global _start

_start:
    call .clear_terminal
    call .terminal_enable_raw_mode

.input_loop:
    call .read_key

    cmp byte [character], ESCAPE_KEY
    je .exit

    call .print_character
    jmp .input_loop

.exit:
    call .print_exiting_message
    call .terminal_disable_raw_mode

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

.print_exiting_message:
    mov rax, SYS_WRITE          ; System call number for sys_write
    mov rdi, 1                  ; File descriptor 1 (stdout)
    mov rsi, message            ; Pointer to the message
    mov rdx, message_len        ; Length of the message
    syscall

    ret

.print_character:
    mov rax, SYS_WRITE          ; System call number for sys_write
    mov rdi, 1                  ; File descriptor 1 (stdout)
    mov rsi, character          ; Pointer to the character buffer
    mov rdx, 1                  ; Length of the character (1 byte)
    syscall

    ret

.read_key:
    mov rax, SYS_READ           ; System call number for sys_read
    mov rdi, 0                  ; File descriptor 0 (stdin)
    mov rsi, character          ; Buffer to store the character
    mov rdx, 1                  ; Number of bytes to read
    syscall

    ret

.terminal_enable_raw_mode:
    ; 1. Get current terminal settings
    mov rax, SYS_IOCTL
    mov rdi, STDIN
    mov rsi, TCGETS
    mov rdx, orig_termios
    syscall

    ; 2. Copy original settings to raw_termios
    mov rcx, termios_size
    mov rsi, orig_termios
    mov rdi, raw_termios
    rep movsb

    ; 3. Modify raw_termios to disable canonical mode and echo
    mov eax, dword [raw_termios + termios.c_lflag]
    ; TODO also turn off output processing and other flags as needed
    and eax, ~(ICANON | ECHO)
    mov dword [raw_termios + termios.c_lflag], eax

    ; 4. Apply raw mode settings
    mov rax, SYS_IOCTL
    mov rdi, STDIN
    mov rsi, TCSETS
    mov rdx, raw_termios
    syscall

    ret

.terminal_disable_raw_mode:
    mov rax, SYS_IOCTL
    mov rdi, STDIN
    mov rsi, TCSETS
    mov rdx, orig_termios
    syscall

    ret

