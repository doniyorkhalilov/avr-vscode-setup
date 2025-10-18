# AVR Makefile Project Template

This project contains a ready-to-use `Makefile` setup for compiling, simulating, and flashing AVR microcontroller projects using **avr-gcc** and **AVRDUDE**.
```
https://github.com/doniyorkhalilov/avr-vscode-setup.git
```
## 📦 Features

- Supports **ATmega8** and **ATmega328P**
- Supports different clock frequencies (1 MHz, 8 MHz, 16 MHz)
- Automatic `.hex` file generation
- Simple fuse bit configuration
- Compatible with **Proteus simulation** and **real hardware**

---

## ⚙️ Configuration

Edit the top section of the `Makefile` to match your setup:

```makefile
MCU = atmega8              # or atmega328p
F_CPU = 1000000UL          # or 8000000UL, 16000000UL
PROGRAMMER = usbasp        # or arduino, stk500v1
TARGET = main              # name of your main .c file (main.c)
