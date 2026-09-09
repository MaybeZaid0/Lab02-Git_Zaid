.text
.globl main

main:
    addi x20, x0, 3
    addi x22, x0, 4
    addi x23, x0, 5

    li x10, 1
    li x11, 2
    li x12, 3
    li x13, 4

    beq x20, x10, case1
    beq x20, x11, case2
    beq x20, x12, case3
    beq x20, x13, case4
    add x21, x0, x0
    beq x0, x0, end
    
case1:  
    add x21, x22, x23
    beq x0, x0, end

case2:
    sub x21, x22, x23
    beq x0, x0, end

case3:
    slli x21, x22, 1
    beq x0, x0, end

case4:
    srli x21, x22, 1
    beq x0, x0, end

end:
    j end