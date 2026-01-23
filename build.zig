const std = @import("std");

// TODO: Change absoloute paths into something better...

pub fn build(b: *std.Build) void {
    const target = std.Target.Query{
        .abi = .none,
        .os_tag = .freestanding,
        .cpu_arch = .avr,
        .cpu_model = .{ .explicit = &std.Target.avr.cpu.atmega328p },
    };

    const file = b.addObject(.{
        .name = "AVR_Zig",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .optimize = .ReleaseSmall,
            .target = b.resolveTargetQuery(target),
            .strip = true,
        }),
    });

    // Is this even needed?
    file.setLinkerScript(b.path("linker.ld"));

    const emit = b.option(bool, "emit-asm", "Emit compiled asm") orelse false;

    if (emit) {
        const emitted_asm = b.addInstallBinFile(file.getEmittedAsm(), "arduino.s");
        b.default_step.dependOn(&emitted_asm.step);
    }

    const link = b.addSystemCommand(&.{
        "avr-ld",
        "-m",
        "avr5",
        "-T",
        "linker.ld",
        "-o",
        "./zig-out/bin/output.elf",
    });
    link.addFileArg(file.getEmittedBin());

    const hex = b.addSystemCommand(&.{
        "avr-objcopy",
        "-O",
        "ihex",
        "./zig-out/bin/output.elf",
        "./zig-out/bin/output.hex",
    });
    hex.step.dependOn(&link.step);
    b.default_step.dependOn(&hex.step);

    const upload = b.step("upload", "Upload to the board");
    const avrdude = b.addSystemCommand(&.{
        "avrdude",
        "-v",
        "-patmega328p",
        "-cstk500v1",
        "-b19200",
        "-P/dev/ttyUSB0",
        "-Uflash:w:./zig-out/bin/output.hex:i",
        "-Ulfuse:w:0xFF:m",
        "-Uhfuse:w:0xDE:m",
        "-Uefuse:w:0xFD:m",
    });
    upload.dependOn(&avrdude.step);
    avrdude.step.dependOn(&hex.step);
}
