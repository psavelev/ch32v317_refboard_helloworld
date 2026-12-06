# Bare-metal CH32V317 build: make | make flash | make clean | make disasm

TARGET   := hello
BUILD    := build

# Toolchain: xPack riscv-none-elf-gcc (override: make TOOLCHAIN=/path/bin/riscv-none-elf-)
TOOLCHAIN ?= $(HOME)/.local/xPacks/xpack-riscv-none-elf-gcc-15.2.0-1/bin/riscv-none-elf-
CC       := $(TOOLCHAIN)gcc
OBJCOPY  := $(TOOLCHAIN)objcopy
OBJDUMP  := $(TOOLCHAIN)objdump
SIZE     := $(TOOLCHAIN)size

# QingKe V4F = RV32IMAFC (+ Zicsr/Zifencei), single-precision hard float
ARCH     := -march=rv32imafc_zicsr_zifencei -mabi=ilp32f

CFLAGS   := $(ARCH) -Os -g3 -Wall -Wextra -std=c11 \
            -ffunction-sections -fdata-sections -ffreestanding -msmall-data-limit=8
ASFLAGS  := $(ARCH) -g3
LDFLAGS  := $(ARCH) -T link.ld -nostartfiles -nostdlib -Wl,--gc-sections \
            -Wl,-Map=$(BUILD)/$(TARGET).map -Wl,--print-memory-usage
LDLIBS   := -lgcc

SRCS_C   := main.c
SRCS_S   := startup.S
OBJS     := $(SRCS_C:%.c=$(BUILD)/%.o) $(SRCS_S:%.S=$(BUILD)/%.o)

all: $(BUILD)/$(TARGET).elf $(BUILD)/$(TARGET).bin $(BUILD)/$(TARGET).hex
	@$(SIZE) $(BUILD)/$(TARGET).elf

$(BUILD)/%.o: %.c | $(BUILD)
	$(CC) $(CFLAGS) -MMD -c $< -o $@

$(BUILD)/%.o: %.S | $(BUILD)
	$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD)/$(TARGET).elf: $(OBJS) link.ld
	$(CC) $(LDFLAGS) $(OBJS) $(LDLIBS) -o $@

$(BUILD)/%.bin: $(BUILD)/%.elf
	$(OBJCOPY) -O binary $< $@

$(BUILD)/%.hex: $(BUILD)/%.elf
	$(OBJCOPY) -O ihex $< $@

$(BUILD):
	mkdir -p $@

disasm: $(BUILD)/$(TARGET).elf
	$(OBJDUMP) -d -S $< | less

# ---- Flashing with a WCH-LinkE ------------------------------------------
# Option A: wlink (https://github.com/ch32-rs/wlink)
flash: all
	wlink flash $(BUILD)/$(TARGET).bin

# Option B: WCH's patched OpenOCD from the MounRiver toolchain tarball
WCH_OPENOCD ?= $(HOME)/.local/MRS_Toolchain/OpenOCD/bin/openocd
WCH_OCD_CFG ?= $(dir $(WCH_OPENOCD))wch-riscv.cfg
flash-ocd: all
	$(WCH_OPENOCD) -f $(WCH_OCD_CFG) -c init -c halt \
	  -c "program $(BUILD)/$(TARGET).elf verify" -c wlink_reset_resume -c exit

debug-server:
	$(WCH_OPENOCD) -f $(WCH_OCD_CFG)

clean:
	rm -rf $(BUILD)

-include $(OBJS:.o=.d)
.PHONY: all clean disasm flash flash-ocd debug-server
