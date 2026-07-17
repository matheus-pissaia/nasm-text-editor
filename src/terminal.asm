%include "include/system.asm"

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

section .data
    ; ioctl target modes
    TCGETS      equ 0x5401
    TCSETS      equ 0x5402

    ; Local mode mask offsets
    ICANON      equ 2
    ECHO        equ 8

    clear_seq db 27, "[2J", 27, "[H"    ; Escape sequence to clear the terminal
    clear_seq_len equ $ - clear_seq     ; Length of the escape sequence

section .bss
    orig_termios resb termios_size      ; Backup space for normal terminal setup
    raw_termios resb termios_size       ; Working space for raw terminal setup

section .text
    global terminal_clear
    global terminal_enable_raw_mode
    global terminal_disable_raw_mode

terminal_clear:
    mov rax, SYS_WRITE          ; System call number for sys_write
    mov rdi, STDOUT             ; File descriptor 1 (stdout)
    mov rsi, clear_seq          ; Pointer to the clear screen escape sequence
    mov rdx, clear_seq_len      ; Length of the escape sequence
    syscall

    ret

terminal_enable_raw_mode:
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

terminal_disable_raw_mode:
    mov rax, SYS_IOCTL
    mov rdi, STDIN
    mov rsi, TCSETS
    mov rdx, orig_termios
    syscall

    ret