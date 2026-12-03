
.section .text
.globl _start

_start:
    addi  x1, x0, 10
    addi  x2, x0, 20
    add   x3, x1, x2
    sub   x4, x2, x1

    # LUI: load upper immediate
    lui   x5, 0x12345

    # AUIPC: add upper immediate to current PC
    auipc x6, 0x00001

done:
    jal   x0, done
