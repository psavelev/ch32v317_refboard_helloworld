/*
 * Lesson 1: blink an LED with direct register access. No SDK, no HAL.
 *
 * After reset the chip runs from the internal 8 MHz HSI oscillator. That is
 * enough for now; clock setup (PLL to 144 MHz) comes in a later lesson.
 *
 * Set LED_PORT/LED_PIN/LED_PORT_EN for your board. On the WCH EVT board the LEDs
 * are not wired to the MCU: put a jumper wire from an LED header to the pin you pick.
 */
#include "ch32v317.h"

#define LED_PORT     GPIOA
#define LED_PORT_EN  RCC_IOPAEN
#define LED_PIN      0          /* PA0 */

static void delay(volatile uint32_t n)
{
    while (n--)
        __asm__ volatile("nop");
}

static void gpio_set_mode(GPIO_TypeDef *port, unsigned pin, uint32_t mode)
{
    volatile uint32_t *cfg = (pin < 8) ? &port->CFGLR : &port->CFGHR;
    unsigned shift = (pin & 7u) * 4u;
    *cfg = (*cfg & ~(0xFu << shift)) | (mode << shift);
}

int main(void)
{
    RCC_APB2PCENR |= LED_PORT_EN;                  /* 1. clock the GPIO port */
    gpio_set_mode(LED_PORT, LED_PIN, GPIO_OUT_PP_50MHZ); /* 2. make the pin an output */

    for (;;) {
        LED_PORT->BSHR = (1u << LED_PIN);          /* pin high (atomic) */
        delay(400000);
        LED_PORT->BCR  = (1u << LED_PIN);          /* pin low (atomic) */
        delay(200000);
    }
}
