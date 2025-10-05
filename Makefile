# ===================================================================================
# Project Settings - YOU CAN MODIFY THIS SECTION
# ===================================================================================

# Microcontroller type
MCU = atmega8
# For ATmega328P: MCU = atmega328p

# Microcontroller clock frequency (in Hertz)
# VERY IMPORTANT for correct operation of functions like _delay_ms()
# NOTE: F_CPU must match the Proteus simulation frequency!
F_CPU = 1000000UL
# For 8 MHz: F_CPU = 8000000UL
# For 16 MHz: F_CPU = 16000000UL

# Output file name (recommended to match your project name)
TARGET = main

# Programmer type (e.g., usbasp, arduino, stk500v1)
PROGRAMMER = usbasp

# Output folder
OUT_DIR = out


# ===================================================================================
# Compiler and tool settings - Usually no need to change
# ===================================================================================

# Compiler commands
CC = avr-gcc
OBJCOPY = avr-objcopy
SIZE = avr-size
AVRDUDE = avrdude

# Your .c files (if multiple, separate with space: main.c uart.c adc.c)
SOURCES = $(TARGET).c

# Compiler flags for C
# -Os: Optimize for size
# -Wall: Show all warnings
# -mmcu: Specify microcontroller type
# -DF_CPU: Define frequency (required for _delay_ms)
CFLAGS = -Os -Wall -mmcu=$(MCU) -DF_CPU=$(F_CPU)

# Object files (.o) will be automatically generated
OBJECTS = $(addprefix $(OUT_DIR)/, $(SOURCES:.c=.o))


# ===================================================================================
# Makefile Rules
# ===================================================================================

# Main rule: for "make all" or simply "make"
all: prepare $(OUT_DIR)/$(TARGET).hex
	@echo "Build completed successfully!"
	@echo "MCU: $(MCU), F_CPU: $(F_CPU)"
	@$(SIZE) $(OUT_DIR)/$(TARGET).elf

# Prepare the output directory (for Windows)
prepare:
	@echo "Preparing build directory..."
	@if exist $(OUT_DIR) rmdir /S /Q $(OUT_DIR)
	@if not exist $(OUT_DIR) mkdir $(OUT_DIR)

# Rule to generate .hex file from .elf
$(OUT_DIR)/$(TARGET).hex: $(OUT_DIR)/$(TARGET).elf
	@echo "Creating HEX file..."
	$(OBJCOPY) -O ihex -R .eeprom $< $@

# Rule to generate .elf from object files
$(OUT_DIR)/$(TARGET).elf: $(OBJECTS)
	@echo "Linking object files..."
	$(CC) $(CFLAGS) $^ -o $@

# Rule to compile .c files into .o object files
$(OUT_DIR)/%.o: %.c
	@echo "Compiling $<..."
	$(CC) $(CFLAGS) -c $< -o $@

# Rule to clean project files ("make clean")
clean:
	@echo "Cleaning project files..."
	@if exist $(OUT_DIR) rmdir /S /Q $(OUT_DIR)


# -----------------------------------------------------------------------------------
# FUSE BIT SETTINGS
# -----------------------------------------------------------------------------------
# IMPORTANT NOTE:
# - Fuse bits define the operating frequency of the microcontroller
# - In Proteus simulation, fuse bits are NOT required (set clock in Proteus)
# - On real hardware, fuse bits must be set ONLY ONCE
# - Incorrect fuse settings may brick your microcontroller!

# -----------------------------------------------------------------------------------
# FUSE settings for ATmega8:
# -----------------------------------------------------------------------------------
# 1 MHz (Factory default, CKDIV8 enabled):
#    LFUSE: 0xE1 (Internal RC 8MHz / 8 = 1MHz)
#    HFUSE: 0xD9
#    Makefile: F_CPU = 1000000UL
#
# 8 MHz (CKDIV8 disabled):
#    LFUSE: 0xE4 (Internal RC 8MHz)
#    HFUSE: 0xD9
#    Makefile: F_CPU = 8000000UL
#
# 16 MHz (External crystal):
#    LFUSE: 0xFF (External Crystal, slow startup)
#    HFUSE: 0xD9
#    Makefile: F_CPU = 16000000UL

# -----------------------------------------------------------------------------------
# FUSE settings for ATmega328P:
# -----------------------------------------------------------------------------------
# 1 MHz (CKDIV8 enabled):
#    LFUSE: 0x62 (Internal RC 8MHz / 8 = 1MHz)
#    HFUSE: 0xD9
#    EFUSE: 0xFF
#    Makefile: F_CPU = 1000000UL
#
# 8 MHz (CKDIV8 disabled):
#    LFUSE: 0xE2 (Internal RC 8MHz)
#    HFUSE: 0xD9
#    EFUSE: 0xFF
#    Makefile: F_CPU = 8000000UL
#
# 16 MHz (External crystal):
#    LFUSE: 0xFF (External Crystal)
#    HFUSE: 0xD9
#    EFUSE: 0xFF
#    Makefile: F_CPU = 16000000UL

# -----------------------------------------------------------------------------------
# To set fuse bits, uncomment the lines below and run: make fuse
# -----------------------------------------------------------------------------------
# fuse:
#	@echo "Setting fuse bits for $(MCU)..."
# ifeq ($(MCU),atmega8)
# ifeq ($(F_CPU),1000000UL)
#	@echo "Configuring ATmega8 for 1 MHz (Internal RC with CKDIV8)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U lfuse:w:0xE1:m -U hfuse:w:0xD9:m
# else ifeq ($(F_CPU),8000000UL)
#	@echo "Configuring ATmega8 for 8 MHz (Internal RC)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U lfuse:w:0xE4:m -U hfuse:w:0xD9:m
# else ifeq ($(F_CPU),16000000UL)
#	@echo "Configuring ATmega8 for 16 MHz (External Crystal)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U lfuse:w:0xFF:m -U hfuse:w:0xD9:m
# endif
# else ifeq ($(MCU),atmega328p)
# ifeq ($(F_CPU),1000000UL)
#	@echo "Configuring ATmega328P for 1 MHz (Internal RC with CKDIV8)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U lfuse:w:0x62:m -U hfuse:w:0xD9:m -U efuse:w:0xFF:m
# else ifeq ($(F_CPU),8000000UL)
#	@echo "Configuring ATmega328P for 8 MHz (Internal RC)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U lfuse:w:0xE2:m -U hfuse:w:0xD9:m -U efuse:w:0xFF:m
# else ifeq ($(F_CPU),16000000UL)
#	@echo "Configuring ATmega328P for 16 MHz (External Crystal)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U lfuse:w:0xFF:m -U hfuse:w:0xD9:m -U efuse:w:0xFF:m
# endif
# else
#	@echo "Fuse settings for $(MCU) are not defined. Please configure manually."
# endif


# -----------------------------------------------------------------------------------
# FLASHING THE PROGRAM TO MICROCONTROLLER
# -----------------------------------------------------------------------------------
# To upload the program to a real microcontroller, uncomment the lines below
# and run "make flash"
# Note: AVRDUDE must be installed and the programmer must be connected
# -----------------------------------------------------------------------------------
# flash: all
#	@echo "Flashing firmware to $(MCU)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U flash:w:$(OUT_DIR)/$(TARGET).hex:i

.PHONY: all clean prepare
# Uncomment the following line if using flash or fuse commands
# .PHONY: all clean prepare flash fuse


# ===================================================================================
# IMPORTANT NOTES FOR PROTEUS SIMULATION
# ===================================================================================
# For _delay_ms and timing functions to work correctly in Proteus:
#
# 1. Set the correct F_CPU value in Makefile (e.g., 8000000UL)
# 2. Compile using "make"
# 3. In Proteus, select your microcontroller
# 4. Right-click the microcontroller and choose "Edit Properties"
# 5. Set the "Processor Clock Frequency" to match F_CPU
#    - If F_CPU = 8000000UL, set 8MHz in Proteus
#    - If F_CPU = 1000000UL, set 1MHz in Proteus
# 6. Load the generated `out/main.hex` file into the microcontroller
#
# If these settings do not match, _delay_ms(1000) will not equal 1 second!
# ===================================================================================
