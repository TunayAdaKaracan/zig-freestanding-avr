const std = @import("std");
pub const setup = @import("setup.zig");

pub const CPU_FREQ = 16_000_000;

pub const VectorTableNames = enum {
    /// External Pin, Power-on Reset, Brown-out Reset and Watchdog Reset
    RESET,
    /// External Interrupt Request 0
    INT0,
    /// External Interrupt Request 1
    INT,
    /// Pin Change Interrupt Request 0
    PCINT0,
    /// Pin Change Interrupt Request 1
    PCINT1,
    /// Pin Change Interrupt Request 2
    PCINT2,
    /// Watchdog Time-out Interrupt
    WDT,
    /// Timer/Counter2 Compare Match A
    TIMER2_COMPA,
    /// Timer/Counter2 Compare Match B
    TIMER2_COMPB,
    /// Timer/Counter2 Overflow
    TIMER2_OVF,
    /// Timer/Counter1 Capture Event
    TIMER1_CAPT,
    /// Timer/Counter1 Compare Match A
    TIMER1_COMPA,
    /// Timer/Counter1 Compare Match B
    TIMER1_COMPB,
    /// Timer/Counter1 Overflow
    TIMER1_OVF,
    /// TimerCounter0 Compare Match A
    TIMER0_COMPA,
    /// TimerCounter0 Compare Match B
    TIMER0_COMPB,
    /// Timer/Couner0 Overflow
    TIMER0_OVF,
    /// SPI Serial Transfer Complete
    SPI_STC,
    /// USART Rx Complete
    USART_RX,
    /// USART, Data Register Empty
    USART_UDRE,
    /// USART Tx Complete
    USART_TX,
    /// ADC Conversion Complete
    ADC,
    /// EEPROM Ready
    EE_READY,
    /// Analog Comparator
    ANALOG_COMP,
    /// Two-wire Serial Interface
    TWI,
    /// Store Program Memory Read
    SPM_Ready,
};
pub const IO = struct {
    pub const UART = struct {
        /// address: 0xc6
        /// USART I/O Data Register
        pub const DATA = @as(*volatile u8, @ptrFromInt(0xc6));

        /// address: 0xc0
        /// USART Control and Status Register A
        pub const UCSR0A = @as(*volatile MMIO(8, packed struct {
            /// Multi-processor Communication Mode
            MPCM0: u1,
            /// Double the USART transmission speed
            U2X0: u1,
            /// Parity Error
            UPE0: u1,
            /// Data overRun
            DOR0: u1,
            /// Framing Error
            FE0: u1,
            /// USART Data Register Empty
            UDRE0: u1,
            /// USART Transmitt Complete
            TXC0: u1,
            /// USART Receive Complete
            RXC0: u1,
        }), @ptrFromInt(0xc0));

        /// address: 0xc1
        /// USART Control and Status Register B
        pub const UCSR0B = @as(*volatile MMIO(8, packed struct {
            /// Transmit Data Bit 8
            TXB80: u1,
            /// Receive Data Bit 8
            RXB80: u1,
            /// Character Size - together with UCSZ0 in UCSR0C
            UCSZ02: u1,
            /// Transmitter Enable
            TXEN0: u1,
            /// Receiver Enable
            RXEN0: u1,
            /// USART Data register Empty Interrupt Enable
            UDRIE0: u1,
            /// TX Complete Interrupt Enable
            TXCIE0: u1,
            /// RX Complete Interrupt Enable
            RXCIE0: u1,
        }), @ptrFromInt(0xc1));

        /// address: 0xc2
        /// USART Control and Status Register C
        pub const UCSR0C = @as(*volatile MMIO(8, packed struct {
            /// Clock Polarity
            UCPOL0: u1,
            /// Character Size - together with UCSZ2 in UCSR0B
            UCSZ0: u2,
            /// Stop Bit Select
            ///
            /// 0x0: 1-bit
            /// 0x1: 2-bit
            USBS0: u1,
            /// Parity Mode Bits
            ///
            /// 0x0: Disabled
            /// 0x1: Reserved
            /// 0x2: Enabled, Even Parity
            /// 0x3: Enabled, Odd Parity
            UPM0: u2,
            /// USART Mode Select
            ///
            /// 0x0: Asynchronous USART
            /// 0x1: Synchronous USART
            /// 0x3: Master SPI
            UMSEL0: u2,
        }), @ptrFromInt(0xc2));

        /// address: 0xc4
        /// USART Baud Rate Register Bytes
        pub const UBRR0 = @as(*volatile u12, @ptrFromInt(0xc4));
    };

    /// I/O Port
    pub const PORTB = struct {
        /// address: 0x25
        /// Port B Data Register
        pub const PORTB = @as(*volatile u8, @ptrFromInt(0x25));

        /// address: 0x24
        /// Port B Data Direction Register
        pub const DDRB = @as(*volatile u8, @ptrFromInt(0x24));

        /// address: 0x23
        /// Port B Input Pins
        pub const PINB = @as(*volatile u8, @ptrFromInt(0x23));
    };

    /// I/O Port
    pub const PORTC = struct {
        /// address: 0x28
        /// Port C Data Register
        pub const PORTC = @as(*volatile u8, @ptrFromInt(0x28));

        /// address: 0x27
        /// Port C Data Direction Register
        pub const DDRC = @as(*volatile u8, @ptrFromInt(0x27));

        /// address: 0x26
        /// Port C Input Pins
        pub const PINC = @as(*volatile u8, @ptrFromInt(0x26));
    };

    /// I/O Port
    pub const PORTD = struct {
        /// address: 0x2b
        /// Port D Data Register
        pub const PORTD = @as(*volatile u8, @ptrFromInt(0x2b));

        /// address: 0x2a
        /// Port D Data Direction Register
        pub const DDRD = @as(*volatile u8, @ptrFromInt(0x2a));

        /// address: 0x29
        /// Port D Input Pins
        pub const PIND = @as(*volatile u8, @ptrFromInt(0x29));
    };
};

fn MMIO(comptime size: u8, comptime T: type) type {
    if ((size % 8) != 0) @compileError("Size must be divisible by 8");
    if (!std.math.isPowerOfTwo(size)) @compileError("Size must be power of two");

    return extern struct {
        const Self = @This();

        raw: std.meta.Int(.unsigned, size),

        pub inline fn read(addr: *volatile Self) T {
            return @as(T, @bitCast(addr.raw));
        }

        pub inline fn write(addr: *volatile Self, val: T) void {
            const tmp = @as(@TypeOf(addr.raw), @bitCast(val));
            addr.raw = tmp;
        }

        pub inline fn modify(addr: *volatile Self, fields: anytype) void {
            var val = read(addr);
            inline for (@typeInfo(@TypeOf(fields)).@"struct".fields) |field| {
                if (!@hasField(@TypeOf(val), field.name)) @compileError(field.name ++ " is not a valid field name!");
                @field(val, field.name) = @field(fields, field.name);
            }
            write(addr, val);
        }
    };
}
