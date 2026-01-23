const gpio = @import("gpio.zig");

const QUICK: u32 = 60000;
const SLOW: u32 = 150000;
const VERY_SLOW: u32 = 300000;

pub const ErrorReason = enum {
    UNHANDLED_VECTOR,
    ASSERT,
    TEST,
};
const UNHANDLED_VECTOR_SEQ: [2]u32 = .{ QUICK, QUICK };
const ASSERT_SEQ: [4]u32 = .{ QUICK, QUICK, QUICK, VERY_SLOW };
const TEST_SEQ: [6]u32 = .{ QUICK, QUICK, QUICK, QUICK, QUICK, VERY_SLOW };

comptime {
    for (@import("std").meta.fields(ErrorReason)) |field| {
        if (!@hasDecl(@This(), field.name ++ "_SEQ")) @compileError("Error sequance for " ++ field.name ++ " is not defined");
    }
}

pub fn panic(comptime reason: ErrorReason) noreturn {
    gpio.setPinMode(13, .OUT);

    const sequance = @field(@This(), @tagName(reason) ++ "_SEQ");
    while (true) {
        inline for (sequance) |delay_amount| {
            gpio.togglePin(13);
            delay(delay_amount);
        }
    }
}

pub inline fn assert(condition: bool) void {
    if (condition) panic(.ASSERT);
}

// TODO: Timer driven delays
pub fn delay(cycles: u32) void {
    var count: u32 = 0;
    while (count < cycles) : (count += 1) {
        asm volatile ("nop");
    }
}
