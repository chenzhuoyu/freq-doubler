MCU     = attiny10
FREQ	= 8000000

TARGET  = freq-doubler
OBJECTS = main.o

CFLAGS	 = -std=c11 -Wall -Wextra -Wno-array-bounds -O3 -fdata-sections -ffunction-sections -DF_CPU=${FREQ}
LDFLAGS  = -flto -Wl,--gc-sections -Wl,--print-gc-sections -Wl,-Map,${TARGET}.map

.PHONY: all flash clean wait-device

all: flash size

size: ${TARGET}.elf
	avr-size --format=avr --mcu=${MCU} ${TARGET}.elf

flash: ${TARGET}.hex wait-device
	avrdude -c usbasp -p ${MCU} -B 5 -U flash:w:${TARGET}.hex

clean:
	rm -vf ${OBJECTS} ${TARGET}.elf ${TARGET}.hex ${TARGET}.map

${TARGET}.hex: ${TARGET}.elf
	avr-objcopy -R .eeprom -R .fuse -R .lock -R .signature -O ihex ${TARGET}.elf ${TARGET}.hex

${TARGET}.elf: ${OBJECTS}
	avr-gcc -mmcu=${MCU} ${LDFLAGS} -o ${TARGET}.elf ${OBJECTS}

%.o: %.c
	avr-gcc -mmcu=${MCU} ${CFLAGS} -c -o $@ $<
