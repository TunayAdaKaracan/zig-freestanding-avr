const std = @import("std");

const arch = @import("arch/atmega328p.zig");
const uart = @import("uart.zig");
const gpio = @import("gpio.zig");
const utils = @import("utils.zig");

export fn _unhandled_vector() callconv(.avr_signal) void {
    utils.panic(.UNHANDLED_VECTOR);
}
comptime {
    asm (arch.setup.ISR(struct {}));
}

export fn _main() callconv(.naked) void {
    asm volatile (
        \\ cli ; Disable interrupts for start logic
        \\ eor r1, r1 ; Set r1 to 0
    );

    arch.setup.set_stack_pointer();
    arch.setup.copy_data_to_ram();
    arch.setup.clear_bss();

    // TODO: See how LLVM handles jump to function
    asm volatile (
        \\ sei ; Enable interrupts back
        \\ jmp main ; Jump to main function
    );
}

export fn main() void {
    gpio.setPinMode(13, .OUT);
    uart.init(true, 115200);

    while (true) {
        gpio.togglePin(13);
        utils.delay(100000);
        uart.writeComp("Hello World");
    }
}
