const arch = @import("arch/atmega328p.zig");
const gpio = @import("gpio.zig");
const io = arch.IO;

// TODO: This shit aint working fuck
pub fn init(comptime baud: comptime_int) void {
    gpio.setPinMode(1, .OUT);

    io.UART.UCSR0A.modify(.{ .U2X0 = 1 });

    io.UART.UCSR0C.modify(.{ .UPM0 = 0, .UCSZ0 = 0x3, .USBS0 = 0 });

    // Set baudrate
    io.UART.UBRR0.* = (arch.CPU_FREQ / 4 / baud - 1) / 2;

    // Enable transmitter!
    io.UART.UCSR0B.modify(.{ .TXEN0 = 1, .RXEN0 = 1 });
}

pub fn write(data: []const u8) void {
    io.UART.UCSR0A.modify(.{ .TXC0 = 1 });

    for (data) |ch| {
        write_ch(ch);
    }

    // Wait till we are actually done sending
    while (io.UART.UCSR0A.read().TXC0 != 1) {}
}

pub fn write_ch(ch: u8) void {
    // Wait till the transmit buffer is empty
    while (io.UART.UCSR0A.read().UDRE0 != 1) {}

    io.UART.DATA.* = ch;
}
