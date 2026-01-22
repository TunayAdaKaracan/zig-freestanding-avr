const std = @import("std");

const arch = @import("arch/atmega328p.zig");
const uart = @import("uart.zig");
const gpio = @import("gpio.zig");

export fn _unhandled_vector() callconv(.naked) noreturn {
    gpio.setPinMode(13, .OUT);
    while (true) {
        gpio.togglePin(13);
        delay(10000);
    }
}
comptime {
    // TODO: See if LLVM handles register saving storing properly
    asm (arch.setup.ISR(struct {}));
}

export fn _main() callconv(.naked) void {
    // TODO: Fix magic RAMEND
    // TODO: Hope that LLVM is smart enough to clear r1 after using
    asm volatile (
        \\ eor r1, r1 ; Set r1 to 0
        \\ ldi r16, 0x08
        \\ out 0x3E, r16  ; SPH
        \\ ldi r16, 0xFF
        \\ out 0x3D, r16  ; SPL
    );

    // TODO: Check this works
    arch.setup.copy_data_to_ram();
    arch.setup.clear_bss();

    // TODO: See how LLVM handles jump to function
    asm volatile ("jmp main");
}

export fn main() void {
    gpio.setPinMode(13, .OUT);

    while (true) {
        gpio.togglePin(13);
        delay(100000);
    }
}

// TODO: Timer driven delays
fn delay(cycles: u32) void {
    var count: u32 = 0;
    while (count < cycles) : (count += 1) {
        asm volatile ("nop");
    }
}
