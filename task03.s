.text
.globl main

main:
    li x22, 0 # x22 = i
    li x23, 0 # x23 = sum
    li x3, 10 # i < 10
    li x7, 0x200 # base address

loop1:
    slli x10, x22, 2
    add x15, x10, x7
    lw x20, 0(x15)
    add x20, x0, x22
    sw x20, 0(x15)
    addi x22, x22, 1
    bne x22, x3, loop1

int:
    li x22, 0

loop2:
    slli x10, x22, 2
    add x15, x10, x7
    lw x20, 0(x15)
    add x23, x23, x20
    addi x22, x22, 1
    bne x22, x3, loop2

end:
    j end