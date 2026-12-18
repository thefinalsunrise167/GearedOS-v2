nasm -f win64 boot.asm -o boot.obj
lld-link /entry:efi_main /subsystem:efi_application /machine:x64 /nodefaultlib boot.obj /out:BOOTX64.EFI
REM      \where the boot/ \  tell com its in uefi  / \code's x64/\tells it this/ \code/    \output file/
REM                                                              doesnt include
REM                                                              any special c
REM                                                              libraries
nasm -f win64 cmdline.asm -o cmdline.obj
lld-link /entry:efi_cmdline /subsystem:efi_application /machine:x64 /nodefaultlib cmdline.obj /out:cmdline.EFI