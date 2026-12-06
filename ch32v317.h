/*
 * Hand-written register definitions: just enough for the first lessons.
 * Addresses come from the CH32V30x/V317 reference manual (RM), which has the same
 * layout as the STM32F1. Add registers here as you need them; that is how you learn the RM.
 */
#ifndef CH32V317_H
#define CH32V317_H

#include <stdint.h>

#define REG32(addr) (*(volatile uint32_t *)(addr))

/* ---- RCC (reset & clock control) -------------------------------------- */
#define RCC_BASE        0x40021000u
#define RCC_CTLR        REG32(RCC_BASE + 0x00)
#define RCC_CFGR0       REG32(RCC_BASE + 0x04)
#define RCC_APB2PCENR   REG32(RCC_BASE + 0x18)   /* APB2 peripheral clock enable */
#define RCC_APB1PCENR   REG32(RCC_BASE + 0x1C)

#define RCC_AFIOEN      (1u << 0)
#define RCC_IOPAEN      (1u << 2)
#define RCC_IOPBEN      (1u << 3)
#define RCC_IOPCEN      (1u << 4)
#define RCC_IOPDEN      (1u << 5)
#define RCC_IOPEEN      (1u << 6)

/* ---- GPIO --------------------------------------------------------------- */
typedef struct {
    volatile uint32_t CFGLR;   /* 0x00 config, pins 0..7  (4 bits per pin) */
    volatile uint32_t CFGHR;   /* 0x04 config, pins 8..15 */
    volatile uint32_t INDR;    /* 0x08 input data */
    volatile uint32_t OUTDR;   /* 0x0C output data */
    volatile uint32_t BSHR;    /* 0x10 bit set (low 16) / reset (high 16) */
    volatile uint32_t BCR;     /* 0x14 bit reset */
    volatile uint32_t LCKR;    /* 0x18 lock */
} GPIO_TypeDef;

#define GPIOA ((GPIO_TypeDef *)0x40010800u)
#define GPIOB ((GPIO_TypeDef *)0x40010C00u)
#define GPIOC ((GPIO_TypeDef *)0x40011000u)
#define GPIOD ((GPIO_TypeDef *)0x40011400u)
#define GPIOE ((GPIO_TypeDef *)0x40011800u)

/* 4-bit pin configuration = (CNF << 2) | MODE */
#define GPIO_OUT_PP_50MHZ   0x3u   /* CNF=00 push-pull, MODE=11 50 MHz */
#define GPIO_IN_FLOATING    0x4u   /* CNF=01, MODE=00 */
#define GPIO_IN_PULL        0x8u   /* CNF=10, MODE=00; OUTDR bit picks up/down */

#endif
