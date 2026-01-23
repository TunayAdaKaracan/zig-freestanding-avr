const std = @import("std");
const arch = @import("atmega328p.zig");

pub inline fn set_stack_pointer() void {
    asm volatile (
        \\ ldi r16, hi8(RAMEND)
        \\ out 62, r16  ; SPH
        \\ ldi r16, lo8(RAMEND)
        \\ out 61, r16  ; SPL
    );
}

pub inline fn copy_data_to_ram() void {
    asm volatile (
        \\  ; load Z register with the address of the data in flash
        \\  ldi r30, lo8(__data_load_start)
        \\  ldi r31, hi8(__data_load_start)
        \\  ; load X register with address of the data in ram
        \\  ldi r26, lo8(__data_start)
        \\  ldi r27, hi8(__data_start)
        \\  ; load address of end of the data in ram
        \\  ldi r24, lo8(__data_end)
        \\  ldi r25, hi8(__data_end)
        \\  rjmp .L2
        \\
        \\.L1:
        \\  lpm r18, Z+ ; copy from Z into r18 and increment Z
        \\  st X+, r18  ; store r18 at location X and increment X
        \\
        \\.L2:
        \\  cp r26, r24
        \\  cpc r27, r25 ; check and branch if we are at the end of data
        \\  brne .L1
        \\ ; DATA Setup End
    );
}

pub inline fn clear_bss() void {
    asm volatile (
        \\  ; load X register with the beginning of bss section
        \\  ldi r26, lo8(__bss_start)
        \\  ldi r27, hi8(__bss_start)
        \\  ; load end of the bss in registers
        \\  ldi r24, lo8(__bss_end)
        \\  ldi r25, hi8(__bss_end)
        \\  ldi r18, 0x00
        \\  rjmp .L4
        \\
        \\.L3:
        \\  st X+, r18
        \\
        \\.L4:
        \\  cp r26, r24
        \\  cpc r27, r25 ; check and branch if we are at the end of bss
        \\  brne .L3
        \\ ; BSS Setup End
    );
}

pub fn ISR(comptime ISR_STRUCT: type) []const u8 {
    const info = @typeInfo(ISR_STRUCT);
    const structt = switch (info) {
        .@"struct" => |v| v,
        else => @compileError("ISR needs to be a struct"),
    };

    if (@hasDecl(ISR_STRUCT, "RESET")) @compileError("RESET interrupt vector can not be overriden");
    for (structt.decls) |decl| {
        if (!@hasField(arch.VectorTableNames, decl.name)) @compileError("Invalid interrupt vector name");
    }

    var asm_instructions: []const u8 = ".section .vectors\njmp _main\n";
    for (std.meta.fields(arch.VectorTableNames)[1..]) |field| {
        asm_instructions = asm_instructions ++ blk: {
            if (!std.meta.hasFn(ISR_STRUCT, field.name)) break :blk "jmp _unhandled_vector";
            const wrapper = struct {
                fn wrap() callconv(.avr_signal) void {
                    @call(.always_inline, @field(ISR_STRUCT, field.name), .{});
                }
            }.wrap;

            @export(&wrapper, .{ .name = field.name, .linkage = .strong });
            break :blk "jmp " ++ field.name;
        } ++ "\n";
    }
    return asm_instructions;
}
