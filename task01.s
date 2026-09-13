.text 
.globl main

main:
    bne x22, x23, else
    add x19, x20, x21
    beq x0, x0, loop

else:
    sub x19, x20, x21

loop:
    slli x10, x22, 3
    add x10, x10, x25
    lw x9, 0(x10)
    bne x9, x24, end
    addi x22, x22, 1
    beq x0, x0, loop

end:
    j end