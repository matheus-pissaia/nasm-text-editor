%ifndef SYSTEM_ASM
%define SYSTEM_ASM

; System call identifiers
%define SYS_READ    0
%define SYS_WRITE   1
%define SYS_IOCTL   16
%define SYS_EXIT    60

; File descriptors 
%define STDIN       0
%define STDOUT      1

%endif