const std = @import("std");

const arch = @import("arch/atmega328p.zig");
const uart = @import("uart.zig");
const gpio = @import("gpio.zig");

export fn _unhandled_vector() callconv(.avr_signal) void {
    while (true) {
        uart.write_ch('!');
    }
}
comptime {
    asm (arch.setup.ISR(struct {}));
}

export fn _main() callconv(.naked) void {
    asm volatile (
        \\ ldi r16, 0x08
        \\ out 0x3E, r16  ; SPH
        \\ ldi r16, 0xFF
        \\ out 0x3D, r16  ; SPL
    );

    arch.setup.copy_data_to_ram();
    arch.setup.clear_bss();

    asm volatile ("jmp main");
}

export fn main() void {
    gpio.setPinMode(13, .OUT);
    uart.init(115200);

    while (true) {
        gpio.togglePin(13);
        delay(1000000);
        uart.write("Hello!\n");
    }
}

fn delay(cycles: u32) void {
    var count: u32 = 0;
    while (count < cycles) : (count += 1) {
        asm volatile ("nop");
    }
}
