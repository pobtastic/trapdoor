#!/usr/bin/env python3
# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
"""HtmlWriter for The Trap Door, which draws the messages and the map."""

from skoolkit.graphics import Frame, Udg, font_udgs, scr_udgs
from skoolkit.simulator import Simulator
from skoolkit.skoolmacro import parse_brackets, parse_ints

from linking import PiranhaHtmlWriter


class TrapDoorHtmlWriter(PiranhaHtmlWriter):
    """Draw the map, and add the #MESSAGE macro."""

    # The rooms on the map: name, left and right camera edges, column and row.
    # The five rooms in the loop go across the page, and the Swamp is below the
    # Weight room.
    MAP_ROOMS = (
        ('Storage Cupboard', 0x40, 0x60, 0, 0),
        ('Trap Door', 0x60, 0x80, 1, 0),
        ('Kitchen', 0x80, 0xA0, 2, 0),
        ('Weight', 0xA0, 0xC0, 3, 0),
        ('Patio', 0x20, 0x40, 4, 0),
        ('Swamp', 0xE0, 0xFF, 3, 1),
    )
    # The size of a room, and the space around it, in characters.
    ROOM_WIDTH = 32
    ROOM_HEIGHT = 20
    MAP_GAP = 2

    def _draw_room(self, left, right):
        """Draw what the camera can see, in the same way as #ROOM in td.ref."""
        self.push_snapshot()
        mem = self.snapshot
        mem[0x4000:0x5B00] = [0] * 0x1B00
        mem[0x72F5:0x72F7] = [0xA0, 0x63]
        mem[0x72EA] = 0
        mem[0x72FB:0x72FD] = [left, right]
        for routine in (0xEA3C, 0xE6DB, 0xE991):
            mem[0x5BFC:0x5BFE] = [0, 0]
            simulator = Simulator(mem, {'SP': 0x5BFC})
            simulator.run(routine, 0)
            mem[:] = simulator.memory
        udgs = scr_udgs(mem, 0, 0, self.ROOM_WIDTH, self.ROOM_HEIGHT)
        self.pop_snapshot()
        return udgs

    def castle_map(self, cwd, fname):
        """Draw every room on one map, for use with the #CALL macro.

        :param fname: The name of the image file.
        """
        cell_width = self.ROOM_WIDTH + self.MAP_GAP
        cell_height = self.ROOM_HEIGHT + self.MAP_GAP + 2
        columns = max(room[3] for room in self.MAP_ROOMS) + 1
        rows = max(room[4] for room in self.MAP_ROOMS) + 1
        blank = Udg(0, [0] * 8)
        udgs = [[blank] * (columns * cell_width + self.MAP_GAP)
                for _ in range(rows * cell_height + self.MAP_GAP)]
        for name, left, right, column, row in self.MAP_ROOMS:
            x = self.MAP_GAP + column * cell_width
            y = self.MAP_GAP + row * cell_height
            udgs[y][x:x + len(name)] = font_udgs(self.snapshot, 0x3D00, 0x46, name)[0]
            for i, line in enumerate(self._draw_room(left, right), y + 2):
                udgs[i][x:x + self.ROOM_WIDTH] = line
        frame = Frame(udgs, 2, name=fname)
        return self.handle_image(frame, fname, cwd, 'Map of the castle')

    # $E300 uses the message font from one byte further on than $E42A.
    MESSAGE_FONT = 0xE42B
    # The punctuation comes after "9" (see $E385).
    MESSAGE_PUNCTUATION = {'.': 0x14, ',': 0x16, "'": 0x18, '!': 0x1A, ' ': 0x20}
    # A line ends with "+" (new line), "$" (another message follows) or "]".
    MESSAGE_LINE_ENDS = '+$]'

    def _message_lines(self, addr):
        """Return the lines of the message whose text starts at addr."""
        lines = ['']
        while True:
            char = chr(self.snapshot[addr])
            addr += 1
            if char not in self.MESSAGE_LINE_ENDS:
                lines[-1] += char
            elif char == '+':
                lines.append('')
            else:
                # Some messages start with blank lines to move them down.
                while len(lines) > 1 and not lines[0]:
                    lines.pop(0)
                return lines

    def _message_half(self, char, half, attr):
        """Return the top (0) or bottom (1) half of a character."""
        entry = self.MESSAGE_PUNCTUATION.get(char, (ord(char) - 0x30) * 2)
        addr = self.MESSAGE_FONT + (entry + half) * 8
        return Udg(attr, self.snapshot[addr:addr + 8])

    def expand_message(self, text, index, cwd):
        """#MESSAGEaddr[,attr,scale][(fname)] - draw a message in the big font.

        The lines are three rows apart and centred, as they are at $E300.
        """
        end, addr, attr, scale = parse_ints(text, index, 3, (0x47, 2))
        end, fname = parse_brackets(text, end, f'message-{addr:04x}')
        lines = self._message_lines(addr)
        lefts = [(0x20 - len(line)) // 2 for line in lines]
        left = min(lefts)
        width = max(x + len(line) for x, line in zip(lefts, lines)) - left
        udgs = []
        for x, line in zip(lefts, lines):
            if udgs:
                udgs.append([Udg(attr, [0] * 8)] * width)
            row = (' ' * (x - left) + line).ljust(width)
            for half in (0, 1):
                udgs.append([self._message_half(c, half, attr) for c in row])
        frame = Frame(udgs, scale, name=fname)
        return end, self.handle_image(frame, fname, cwd, ' '.join(' '.join(lines).split()))

    @staticmethod
    def _xml10_safe(text):
        # XML 1.0 forbids most C0/C1 controls; #STR bytes can emit them.
        # Replace so check-links (minidom) can parse published HTML.
        out = []
        for ch in text:
            o = ord(ch)
            ok = (
                o in (0x9, 0xA, 0xD)
                or 0x20 <= o <= 0xD7FF
                or 0xE000 <= o <= 0xFFFD
                or 0x10000 <= o <= 0x10FFFF
            )
            out.append(ch if ok else '?')
        return ''.join(out)

    def write_file(self, fname, contents):
        super().write_file(fname, self._xml10_safe(contents))
