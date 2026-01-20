const std = @import("std");

const arch = @import("arch/atmega328p.zig");
const uart = @import("uart.zig");
const gpio = @import("gpio.zig");

export fn _unhandled_vector() callconv(.avr_signal) void {}
comptime {
    asm (arch.setup.ISR(struct {}));
}

export fn _main() noreturn {
    arch.setup.copy_data_to_ram();
    arch.setup.clear_bss();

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
