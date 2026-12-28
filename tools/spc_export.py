"""One .spc file per sequence, for SPC players (standard library only).

The file is the audio chip's memory before the driver starts, with two changes:
the driver reads its command from RAM instead of the I/O ports, and it
starts with the volumes that the game sends after booting.
"""
import struct

DRIVER = 0x1000
COMMAND = 0x0f00                # unused RAM: counter, command, slot, sequence
# address of a port read in the driver -> (opcode, port, byte of COMMAND)
PORT_READS = {0x10d3: (0xe5, 0xf5, 0), 0x10df: (0xe5, 0xf4, 1),
              0x121c: (0xe9, 0xf6, 2), 0x121f: (0xe5, 0xf7, 3)}
# The driver starts by copying ten volumes ("mov dp,dp", 3 bytes each). Each copy
# becomes "mov dp,#value": master left and right, then the four slots' two.
VOLUME_COPIES = 0x1025
VOLUMES = [(0x84, 0x7f), (0x85, 0x7f)] + [(a, 0xff) for a in (0x8e, 0x92, 0x8f, 0x93,
                                                             0x90, 0x94, 0x91, 0x95)]


def spc_file(aram, slot, number, title, seconds):
    ram = bytearray(aram)
    for address, (opcode, port, i) in PORT_READS.items():
        assert ram[address:address + 3] == bytes((opcode, port, 0)), "unexpected driver"
        struct.pack_into("<H", ram, address + 1, COMMAND + i)
    ram[COMMAND:COMMAND + 4] = bytes((1, 0, slot, number))
    for i, (target, value) in enumerate(VOLUMES):
        a = VOLUME_COPIES + 3 * i
        assert ram[a] == 0xfa and ram[a + 2] == target, "unexpected driver"
        ram[a:a + 3] = bytes((0x8f, value, target))

    header = bytearray(0x100)
    header[:0x25] = b"SNES-SPC700 Sound File Data v0.30\x1a\x1a\x1a\x1e"     # with a tag
    struct.pack_into("<HBBBBB", header, 0x25, DRIVER, 0, 0, 0, 0, 0xef)
    header[0x2e:0x4e] = title.encode("ascii")[:32].ljust(32, b"\0")
    header[0x4e:0x6e] = b"Puzzle Bobble".ljust(32, b"\0")
    header[0xa9:0xac] = b"%03d" % seconds                                   # play time
    header[0xac:0xb1] = b"02000"                                            # fade, ms
    return bytes(header) + bytes(ram) + bytes(0x100)    # DSP and extra RAM
