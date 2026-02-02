const arch = @import("arch/atmega328p.zig");
const m = @import("main.zig");
const gpio = @import("gpio.zig");
const utils = @import("utils.zig");
const io = arch.IO;

pub fn init(comptime high_speed: bool, comptime baud: comptime_int) void {
    const speed = if (high_speed) 8 else 16;

    if (high_speed) {
        io.UART.UCSR0A.modify(.{ .U2X0 = 1 });
    }

    const baud_rate = arch.CPU_FREQ / (speed * baud) - 1;

    // Set baudrate
    io.UART.UBRR0.* = baud_rate;

    // Enable transmitter!
    io.UART.UCSR0B.modify(.{ .TXEN0 = 1, .RXEN0 = 1 });
}

pub fn write(data: []const u8) void {
    for (data) |ch| {
        write_ch(ch);
    }
}

// Hacky hack cause Zig can't load slices from flash and tries to load them from memmory
pub inline fn writeComp(comptime data: []const u8) void {
    inline for (data) |ch| {
        write_ch(ch);
    }
}

pub fn write_ch(ch: u8) void {
    while (io.UART.UCSR0A.read().UDRE0 == 0) {}

    io.UART.DATA.* = ch;
}
