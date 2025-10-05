# ===================================================================================
# Loyiha Sozlamalari - BU YERNI O'ZGARTIRISHINGIZ MUMKIN
# ===================================================================================

# Mikrokontroller turi
MCU = atmega8
# ATmega328P uchun: MCU = atmega328p

# Mikrokontrollerning ishlash chastotasi (Gerslarda)
# _delay_ms() kabi funksiyalar to'g'ri ishlashi uchun JUDA MUHIM!
# DIQQAT: F_CPU qiymati Proteus sozlamalari bilan bir xil bo'lishi SHART!
F_CPU = 1000000UL
# 8 MHz uchun: F_CPU = 8000000UL
# 16 MHz uchun: F_CPU = 16000000UL

# Hosil bo'ladigan fayllarning nomi (loyihangiz nomi bilan bir xil bo'lishi tavsiya etiladi)
TARGET = main

# Dasturchi (programmer) turi (masalan, usbasp, arduino, stk500v1)
PROGRAMMER = usbasp

# Chiqish papkasi
OUT_DIR = out


# ===================================================================================
# Kompilyator va vositalar sozlamalari - Odatda o'zgartirish shart emas
# ===================================================================================

# Kompilyator buyruqlari
CC = avr-gcc
OBJCOPY = avr-objcopy
SIZE = avr-size
AVRDUDE = avrdude

# .c fayllaringiz (agar ko'p bo'lsa, probel bilan ajratib yozing: main.c uart.c adc.c)
SOURCES = $(TARGET).c

# C kompilyatori uchun flaglar (sozlamalar)
# -Os: Kod hajmini optimallashtirish
# -Wall: Barcha ogohlantirishlarni ko'rsatish
# -mmcu: Mikrokontroller turini belgilash
# -DF_CPU: Chastotani belgilash (_delay_ms uchun zarur)
CFLAGS = -Os -Wall -mmcu=$(MCU) -DF_CPU=$(F_CPU)

# Obyekt fayllari (.o) ro'yxati avtomatik hosil qilinadi
OBJECTS = $(addprefix $(OUT_DIR)/, $(SOURCES:.c=.o))


# ===================================================================================
# Makefile Qoidalari (Rules)
# ===================================================================================

# Asosiy qoida: "make all" yoki shunchaki "make" buyrug'i uchun
all: prepare $(OUT_DIR)/$(TARGET).hex
	@echo "Build completed successfully!"
	@echo "MCU: $(MCU), F_CPU: $(F_CPU)"
	@$(SIZE) $(OUT_DIR)/$(TARGET).elf

# Out papkasini tayyorlash va tozalash (Windows uchun)
prepare:
	@echo "Preparing build directory..."
	@if exist $(OUT_DIR) rmdir /S /Q $(OUT_DIR)
	@if not exist $(OUT_DIR) mkdir $(OUT_DIR)

# .hex faylini .elf faylidan yaratish qoidasi
$(OUT_DIR)/$(TARGET).hex: $(OUT_DIR)/$(TARGET).elf
	@echo "Creating HEX file..."
	$(OBJCOPY) -O ihex -R .eeprom $< $@

# .elf faylini obyekt fayllaridan (.o) yaratish qoidasi
$(OUT_DIR)/$(TARGET).elf: $(OBJECTS)
	@echo "Linking object files..."
	$(CC) $(CFLAGS) $^ -o $@

# .c fayllaridan .o fayllarini yaratish qoidasi
$(OUT_DIR)/%.o: %.c
	@echo "Compiling $<..."
	$(CC) $(CFLAGS) -c $< -o $@

# Loyihani tozalash qoidasi ("make clean")
clean:
	@echo "Cleaning project files..."
	@if exist $(OUT_DIR) rmdir /S /Q $(OUT_DIR)

# -----------------------------------------------------------------------------------
# FUSE BITLARINI SOZLASH
# -----------------------------------------------------------------------------------
# MUHIM ESLATMA:
# - Fuse bitlar mikrokontrollerning ishlash chastotasini belgilaydi
# - Proteus simulyatsiyasida fuse bitlar kerak emas (Proteusda chastotani o'zi sozlaysiz)
# - Haqiqiy qurilmada fuse bitlarni faqat BIR MARTA sozlash kerak
# - Noto'g'ri fuse sozlamalari mikrokontrollerni ishlamay qolishiga olib kelishi mumkin!
#
# -----------------------------------------------------------------------------------
# ATmega8 uchun FUSE sozlamalari:
# -----------------------------------------------------------------------------------
# 1 MHz (zavod sozlamasi, CKDIV8 yoqilgan):
#    LFUSE: 0xE1 (Internal RC 8MHz / 8 = 1MHz)
#    HFUSE: 0xD9
#    Makefile da: F_CPU = 1000000UL
#
# 8 MHz (CKDIV8 o'chirilgan):
#    LFUSE: 0xE4 (Internal RC 8MHz)
#    HFUSE: 0xD9
#    Makefile da: F_CPU = 8000000UL
#
# 16 MHz (tashqi kristal):
#    LFUSE: 0xFF (External Crystal, slow startup)
#    HFUSE: 0xD9
#    Makefile da: F_CPU = 16000000UL
#
# -----------------------------------------------------------------------------------
# ATmega328P uchun FUSE sozlamalari:
# -----------------------------------------------------------------------------------
# 1 MHz (CKDIV8 yoqilgan):
#    LFUSE: 0x62 (Internal RC 8MHz / 8 = 1MHz)
#    HFUSE: 0xD9
#    EFUSE: 0xFF
#    Makefile da: F_CPU = 1000000UL
#
# 8 MHz (CKDIV8 o'chirilgan):
#    LFUSE: 0xE2 (Internal RC 8MHz)
#    HFUSE: 0xD9
#    EFUSE: 0xFF
#    Makefile da: F_CPU = 8000000UL
#
# 16 MHz (tashqi kristal):
#    LFUSE: 0xFF (External Crystal)
#    HFUSE: 0xD9
#    EFUSE: 0xFF
#    Makefile da: F_CPU = 16000000UL
#
# -----------------------------------------------------------------------------------
# Fuse bitlarni yozish uchun quyidagi kommentariyani oching va "make fuse" bajaring:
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
# DASTURNI YUKLASH (UPLOAD) QOIDASI
# -----------------------------------------------------------------------------------
# Haqiqiy mikrokontrollerga dastur yuklash uchun quyidagi kommentariyani oching
# va "make flash" buyrug'ini bajaring.
# Eslatma: AVRDUDE o'rnatilgan va programmer ulangan bo'lishi kerak.
# -----------------------------------------------------------------------------------
# flash: all
#	@echo "Flashing firmware to $(MCU)..."
#	$(AVRDUDE) -c $(PROGRAMMER) -p $(MCU) -U flash:w:$(OUT_DIR)/$(TARGET).hex:i

.PHONY: all clean prepare
# Agar flash va fuse dan foydalanmoqchi bo'lsangiz, quyidagi qatorni oching:
# .PHONY: all clean prepare flash fuse


# ===================================================================================
# PROTEUS SOZLAMALARI UCHUN MUHIM ESLATMA
# ===================================================================================
# Proteus simulyatsiyasida delay funksiyalari to'g'ri ishlashi uchun:
#
# 1. Makefile da F_CPU qiymatini to'g'ri kiriting (masalan, 8000000UL)
# 2. "make" buyrug'i bilan kompilyatsiya qiling
# 3. Proteus da mikrokontrollerni tanlang
# 4. Mikrokontrollerga o'ng tugma bosib "Edit Properties" ni tanlang
# 5. "Processor Clock Frequency" ni Makefile dagi F_CPU bilan bir xil qiling
#    - Agar F_CPU = 8000000UL bo'lsa, Proteusda ham 8MHz qo'ying
#    - Agar F_CPU = 1000000UL bo'lsa, Proteusda ham 1MHz qo'ying
# 6. out/main.hex faylini mikrokontrollerga yuklang
#
# Bu sozlamalar bir xil bo'lmasa, _delay_ms(1000) 1 sekunddan farq qiladi!
# ===================================================================================