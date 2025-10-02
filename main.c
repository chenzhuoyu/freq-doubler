#include <avr/io.h>
#include <avr/interrupt.h>
#include <avr/wdt.h>

static volatile uint32_t tick = 0;
static volatile uint32_t next = 0;
static volatile uint32_t duration = 0;

static inline void update() {
    if (tick < duration * 2) {
        if (!next--) {
            next = duration / 2;
            PORTB ^= 1 << PB0;
        }
    } else {
        PORTB &= ~(1 << PB0);
    }
}

static inline void poll() {
    cli();
    update();
    tick += 1;
    sei();
    wdt_reset();
}

int main() {
    CCP = 0xd8;
    CLKPSR = 0x00;
    PUEB = 1 << PB2;
    DDRB = 1 << PB0;
    EICRA = 1 << ISC00;
    EIMSK = 1 << INT0;
    wdt_enable(WDTO_1S);
    for (;;) poll();
}

ISR(INT0_vect) {
    duration = tick;
    tick = 0;
}
