const io = @import("arch/atmega328p.zig").IO;

pub const MODE = enum {
    IN,
    OUT,

    inline fn getNumericalValue(self: MODE) u8 {
        return @intCast(@intFromEnum(self));
    }
};

// TODO: Fix this
// Might be the worst code I ever had to write
const std = @import("std");

pub fn setPinMode(pin: u8, mode: MODE) void {
    const one: u8 = 1;
    const pin_mode = mode.getNumericalValue();
    switch (pin) {
        0...7 => {
            const n: u3 = @intCast(pin);
            io.PORTD.DDRD.* = (io.PORTD.DDRD.* & ~(one << n)) | (pin_mode << n);
        },
        8...13 => {
            const n: u3 = @intCast(pin - 8);
            io.PORTB.DDRB.* = (io.PORTB.DDRB.* & ~(one << n)) | (pin_mode << n);
        },
        14...19 => {
            const n: u3 = @intCast(pin - 14);
            io.PORTC.DDRC.* = (io.PORTC.DDRC.* & ~(one << n)) | (pin_mode << n);
        },
        else => {},
    }
}

pub fn writePin(pin: u8, value: bool) void {
    const one: u8 = 1;
    const casted_val: u8 = @intCast(@intFromBool(value));
    switch (pin) {
        0...7 => {
            const n: u3 = @intCast(pin);
            io.PORTD.PORTD.* = (io.PORTD.PORTD.* & ~(one << n)) | (casted_val << n);
        },
        8...13 => {
            const n: u3 = @intCast(pin - 8);
            io.PORTB.PORTB.* = (io.PORTB.PORTB.* & ~(one << n)) | (casted_val << n);
        },
        14...19 => {
            const n: u3 = @intCast(pin - 14);
            io.PORTC.PORTC.* = (io.PORTC.PORTC.* & ~(one << n)) | (casted_val << n);
        },
        else => {},
    }
}

pub fn readPin(pin: u8) bool {
    const one: u8 = 1;
    return switch (pin) {
        0...7 => (io.PORTD.PIND.* & (one << @intCast(pin))) != 0,
        8...13 => (io.PORTB.PINB.* & (one << @intCast(pin - 8))) != 0,
        14...19 => (io.PORTC.PINC.* & (one << @intCast(pin - 14))) != 0,
        else => {},
    };
}

pub fn togglePin(pin: u8) void {
    const one: u8 = 1;
    switch (pin) {
        0...7 => {
            const n: u3 = @intCast(pin);
            io.PORTD.PORTD.* = (io.PORTD.PORTD.* ^ (one << n));
        },
        8...13 => {
            const n: u3 = @intCast(pin - 8);
            io.PORTB.PORTB.* = (io.PORTB.PORTB.* ^ (one << n));
        },
        14...19 => {
            const n: u3 = @intCast(pin - 14);
            io.PORTC.PORTC.* = (io.PORTC.PORTC.* ^ (one << n));
        },
        else => {},
    }
}
