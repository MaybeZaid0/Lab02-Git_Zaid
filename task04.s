.text
.globl main

main:
    li x7, 0 # i = 0
    li x5, 5 # a = x5
    li x6, 10 # b = x6
    li x10, 0x200

loop1:
    li x29, 0 # j = 0
    
    loop2:
        slli x28, x29, 2
        slli x28, x28, 2
        add x25, x28, x10
        add x24, x7, x29
        sw x24, 0(x25)
        addi x29, x29, 1
        bne x29, x6, loop2
    addi x7, x7, 1
    bne x7, x5, loop1

end:
    j end



