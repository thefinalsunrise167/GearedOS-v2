# **GearedOS V2**

###### 

#### 

## **current requirements**

The following architectures are supported:
64 bit x86



the following firmware are supported:

UEFI



## **how to install**

1. Grab an empty USB drive, CD, or any other storage format. (limit 2 TB maximum)
2. Format the storage to Fat32.
3. Make a folder titled "EFI". Inside that folder make another one titled "BOOT".
4. Download the file "BOOTX64.EFI" from this repository, and put it inside the BOOT folder.
5. Reboot your computer and enter your BIOS/UEFI settings.
6. Find the option to change your boot order and make your Fat32 storage device first in line.
7. Find the option to turn off secure boot and turn it off.
8. Reboot. Currently this does not have the capability to overwite disks, but id still be careful and turn secure boot back on after.



