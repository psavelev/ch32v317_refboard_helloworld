/*
 * Minimal linker script for CH32V317 (QingKe V4F, RV32IMAFC).
 *
 * The CH32V317 splits its zero-wait memory between flash and SRAM via option
 * bytes. OpenOCD reports this chip as "ROM 128 kbytes RAM 192 kbytes", so that
 * is what we use. If you change the option bytes, change these two numbers.
 *
 * Flash is physically at 0x08000000 and the chip boots from an alias at 0x00000000.
 * WCH's own SDK links at 0x00000000, so we do the same.
 */
ENTRY(_start)

MEMORY
{
    FLASH (rx)  : ORIGIN = 0x00000000, LENGTH = 128K
    RAM   (rwx) : ORIGIN = 0x20000000, LENGTH = 192K
}

_stack_size = 2K;

SECTIONS
{
    .init :
    {
        KEEP(*(.init))          /* reset entry must be first */
    } > FLASH

    /* Keep 0x04..0xFF free: the debugger cannot single-step code placed at 0x04
       (observed with WCH OpenOCD), and this is also where the interrupt vector
       table will go in a later lesson. */
    .text ALIGN(0x100) :
    {
        . = ALIGN(4);
        *(.text .text.*)
        *(.rodata .rodata.* .srodata .srodata.*)
        . = ALIGN(4);
    } > FLASH

    .data :
    {
        . = ALIGN(4);
        _data_vma = .;
        *(.data .data.*)
        . = ALIGN(8);
        PROVIDE(__global_pointer$ = . + 0x800);
        *(.sdata .sdata.*)
        . = ALIGN(4);
        _data_end = .;
    } > RAM AT > FLASH
    _data_lma = LOADADDR(.data);

    .bss (NOLOAD) :
    {
        . = ALIGN(4);
        _bss_start = .;
        *(.sbss .sbss.* .bss .bss.* COMMON)
        . = ALIGN(4);
        _bss_end = .;
    } > RAM

    /* stack grows down from the top of RAM */
    _stack_top = ORIGIN(RAM) + LENGTH(RAM);
    ASSERT(_bss_end + _stack_size <= _stack_top, "RAM overflow: data + bss + stack too big")

    /DISCARD/ : { *(.comment) *(.riscv.attributes) }
}
