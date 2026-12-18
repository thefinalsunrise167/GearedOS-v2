section .bss
saveuefi: resq 1
parentimage: resq 1
myimg: resq 1
filesystemthingy: resq 1
rootdirectory: resq 1
cmdlinelocation: resq 1
cmdlinesize: resq 1
filesizebuffer: resq 1
cmdlinebuffer: resq 1
readsize: resq 1
stageimg: resq 1

global efi_main ; tells the linker (thing that puts the files together) where the code to put with other code is
bits 64
default rel

section .data
currentstring:
    dw 'R','a','n','d','G','u','y',' ','d','o',' ','s','t','u','f','f',' ','h','e','r','e',0 ; now currentstring is a const containing 22 16 bit numbers

cmdlinedir:
    dw 0x5C, 'E','F','I', 0x5C, 'B','O','O','T', 0x5C, 'c','m','d','l','i','n','e','.','E','F','I', 0

loadedimageguid:
    dd 0x5B1B31A1
    dw 0x9562, 0x11D2
    db 0x8E, 0x3F, 0x00, 0xA0, 0xC9, 0x69, 0x72, 0x3B

simplefsguid:
    dd 0x964E5B22
    dw 0x6459, 0x11D2
    db 0x8E, 0x39, 0x00, 0xA0, 0xC9, 0x69, 0x72, 0x3B

fileinfoguid:
    dd 0x09576E92
    dw 0x6D3F, 0x11D2
    db 0x8E, 0x39, 0, 0xA0, 0xC9, 0x69, 0x72, 0x3B

section .text
efi_main:
    mov [rel parentimage], rcx
    mov [rel saveuefi], rdx
    sub rsp, 40
    call handleprotocol
    add rsp, 40
    sub rsp, 40
    call getfilesystem
    add rsp, 40
    sub rsp, 40
    call openvolume
    call openfile
    add rsp, 40
    sub rsp, 40
    call getfilesize
    add rsp, 40
    sub rsp, 40
    call allocatefilesize
    add rsp, 40
    sub rsp, 40
    call allocatestuffs
    add rsp, 40
    sub rsp, 40
    call readfile
    add rsp, 40
    sub rsp, 40
    call loadstage
    add rsp, 40
    test rax, rax
    jnz hang
    sub rsp, 40
    call startstage
    add rsp, 40


    sub rsp, 40 ; prepare for incoming function
    call print
    add rsp, 40 ; move pointer back up to get ready for new functions

    xor eax, eax
    hang: 
        hlt
        jmp hang

print:
    mov rcx, [rdx + 64]          ; sets 1st perameter to a pointer to the cmd line
    lea rdx, [rel currentstring] ; sends the 2nd perameter the address of the text 
    sub rsp, 40                  ; moves the stack pointer down 40 to get ready for new commands/functions
    call qword [rcx + 8]         ; goes to rcx + 8 reads the 8 bytes after it runs the code at the adress stored there then comes back
    add rsp, 40                  ; moves it back up to get ready for function after
    mov rdx, [rel saveuefi]      ; resets the thing that helps it find the code back to 0 for new functs
    ret                          ; pray that it works

loadstage:
    sub rsp, 56
    mov rdx, [rel readsize]
    mov [rsp + 32], rdx
    lea rdx, [rel stageimg]
    mov [rsp + 40], rdx

    xor ecx, ecx
    mov rdx, [rel parentimage]
    xor r8d, r8d
    mov r9, [rel cmdlinebuffer]

    mov rax, [rel saveuefi]
    mov rax, [rax + 96]
    call qword [rax + 200]
    add rsp, 56
    ret
    
startstage:
    mov rcx, [rel stageimg]
    xor edx, edx
    xor r8d, r8d
    mov rax, [rel saveuefi]
    mov rax, [rax + 96]
    sub rsp, 40
    call qword [rax + 208]
    add rsp, 40
    ret
handleprotocol:
    mov rcx, [rel parentimage]
    lea rdx, [rel loadedimageguid]
    lea r8, [rel myimg]
    mov rax, [rel saveuefi]
    mov rax, [rax + 96]
    sub rsp, 40
    call qword [rax + 152]
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret

getfilesystem:
    mov rax, [rel myimg]
    mov rcx, [rax + 24]
    lea rdx, [rel simplefsguid]
    lea r8, [rel filesystemthingy]
    mov rax, [rel saveuefi]
    mov rax, [rax + 96]
    sub rsp, 40
    call qword [rax + 152]
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret

openvolume:
    mov rcx, [rel filesystemthingy]
    lea rdx, [rel rootdirectory]
    sub rsp, 40
    call qword [rcx + 8]
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret

openfile:
    mov rcx, [rel rootdirectory]
    lea rdx, [rel cmdlinelocation]
    lea r8, [rel cmdlinedir]
    mov r9d, 1
    sub rsp, 40
    mov qword [rsp + 32], 0
    call qword [rcx + 8]
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret

getfilesize:
    mov qword [rel cmdlinesize], 0
    mov rcx, [rel cmdlinelocation]
    lea rdx, [rel fileinfoguid]
    lea r8, [rel cmdlinesize]
    xor r9d, r9d
    sub rsp, 40
    call qword [rcx + 64]
    add rsp, 40
    mov rdx, [rel saveuefi]
    ret

allocatefilesize:
    mov ecx, 2
    mov rdx, [rel cmdlinesize]
    lea r8, [rel filesizebuffer]
    mov rax, [rel saveuefi]
    mov rax, [rax + 96]
    sub rsp, 40
    call qword [rax + 64]
    add rsp, 40
    ret

allocatestuffs:
    mov ecx, 2
    mov rdx, 262144
    lea r8, [rel cmdlinebuffer]
    mov rax, [rel saveuefi]
    mov rax, [rax + 96]
    sub rsp, 40
    call qword [rax + 64]
    add rsp, 40
    ret

readfile:
    mov qword [rel readsize], 262144
    mov rcx, [rel cmdlinelocation]
    lea rdx, [rel readsize]
    mov r8, [rel cmdlinebuffer]
    sub rsp, 40
    call qword [rcx + 32]
    add rsp, 40
    ret