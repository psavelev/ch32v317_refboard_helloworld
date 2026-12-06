/*
 * Minimal startup for CH32V317 (QingKe V4F).
 * The CPU starts at 0x00000000 (aliased flash) in machine mode.
 */
    .section .init, "ax"
    .globl _start
_start:
    j       reset_handler           /* first word in flash = jump to reset code */

    .section .text.reset_handler, "ax"
reset_handler:
    /* global pointer (needed for gp-relative addressing) and stack */
    .option push
    .option norelax
    la      gp, __global_pointer$
    .option pop
    la      sp, _stack_top

    /* enable the FPU: mstatus.FS = Initial (0b01 << 13). With -mabi=ilp32f the
       compiler can emit float instructions, and these trap while the FPU is off. */
    li      t0, (1 << 13)
    csrs    mstatus, t0

    /* trap handler in direct mode (no interrupts yet; a later lesson) */
    la      t0, trap_handler
    csrw    mtvec, t0

    /* copy .data from flash to RAM */
    la      a0, _data_lma
    la      a1, _data_vma
    la      a2, _data_end
1:  bgeu    a1, a2, 2f
    lw      t0, 0(a0)
    sw      t0, 0(a1)
    addi    a0, a0, 4
    addi    a1, a1, 4
    j       1b
2:
    /* zero .bss */
    la      a0, _bss_start
    la      a1, _bss_end
3:  bgeu    a0, a1, 4f
    sw      zero, 0(a0)
    addi    a0, a0, 4
    j       3b
4:
    call    main
5:  j       5b                      /* main returned: spin */

    /* Any exception ends up here. Look at mcause/mepc in the debugger. */
    .section .text.trap_handler, "ax"
    .balign 4
    .weak trap_handler
trap_handler:
    j       trap_handler
