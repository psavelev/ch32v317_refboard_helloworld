# CH32V317 bare-metal: hello world (LED blink)

There is no vendor SDK here. The project is your own startup code, linker script and register definitions.

| File          | What it is                                                         |
|---------------|--------------------------------------------------------------------|
| `startup.S`   | Reset entry: sets gp/sp, enables the FPU, copies .data, zeroes .bss, calls `main` |
| `link.ld`     | Memory map: flash at 0x0 (alias of 0x08000000), RAM at 0x20000000 |
| `ch32v317.h`  | Hand-written register definitions; add to it as you learn the RM   |
| `main.c`      | Blinks one GPIO pin (set `LED_PORT`/`LED_PIN` for your board)       |
| `Makefile`    | `make`, `make flash`, `make flash-ocd`, `make disasm`, `make clean` |

## Tool setup (Fedora)

1. **Compiler**: xPack `riscv-none-elf-gcc` 15.2 in `~/.local/xPacks/` (already installed).
   Optionally add `~/.local/xPacks/xpack-riscv-none-elf-gcc-15.2.0-1/bin` to `PATH`.
2. **Programmer hardware**: a **WCH-LinkE** (around $5). Connect SWDIO, SWCLK, GND and 3V3.
3. **USB permissions**:
   ```sh
   sudo cp 50-wch-link.rules /etc/udev/rules.d/ && sudo udevadm control --reload && sudo udevadm trigger
   ```
4. **Flasher**, pick one:
   - `wlink` (simple, open source): `cargo install --git https://github.com/ch32-rs/wlink`
     (or a release binary). Then run `make flash`.
   - WCH OpenOCD (needed for **debugging**): download `MRS_Toolchain_Linux_X64_*.tar.xz`
     from mounriver.com/download (the site blocks scripted downloads), then:
     `mkdir -p ~/.local/MRS_Toolchain && tar xJf ~/Downloads/MRS_Toolchain_Linux_X64_*.tar.xz -C ~/.local/MRS_Toolchain --strip-components=1 OpenOCD/OpenOCD`
     Then run `make flash-ocd`. Upstream OpenOCD does **not** support WCH-Link.
5. **Debugging in VS Code**: press F5 ("Debug (WCH OpenOCD + WCH-LinkE)"). It builds,
   flashes with `monitor program` (GDB's `load` fails with WCH's flash driver) and
   stops at `main`. `svd/ch32v30x.svd` (from ch32-rs) gives the XPERIPHERALS register
   view. Code starts at 0x100 because the debugger cannot single-step code at 0x04.
   Only one tool can use the WCH-LinkE at a time.
6. **IDE**: VS Code. Install the recommended extensions (clangd, Cortex-Debug, RISC-V
   syntax). Ctrl+Shift+B builds and F5 debugs. For clangd code navigation, run
   `sudo dnf install bear && bear -- make` once to create `compile_commands.json`.

## Learning path (each lesson can be a new folder)

1. **GPIO out**: this project. Read RM chapters on GPIO and RCC.
2. **GPIO in**: a button with pull-up (`GPIO_IN_PULL`), with debouncing.
3. **Clock tree**: HSE + PLL to 144 MHz, and flash wait states.
4. **SysTick**: accurate `delay_ms()` (the QingKe STK is at 0xE000F000, not ARM's SysTick).
5. **Interrupts**: PFIC, a vectored `mtvec` table, `__attribute__((interrupt))`,
   and the HPE hardware stacking (CSR 0x804 `intsyscr`).
6. **USART**: `printf` over serial (bring in newlib-nano at this point).
7. **Timers / PWM**, then **ADC**, then **DMA**.
8. **SPI / I2C** to external parts.
9. **USB HS / Ethernet**: by this point, look at the WCH EVT examples or Zephyr for reference.

References: CH32V307/V317 Reference Manual (RM) and Datasheet (wch-ic.com),
QingKe V4 Processor Manual, and openwch on GitHub (EVT example code is good for checking register usage).
