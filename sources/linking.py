# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
#
# This program is free software: you can redistribute it and/or modify it under
# the terms of the GNU General Public License as published by the Free Software
# Foundation, either version 3 of the License, or (at your option) any later
# version.
#
# This program is distributed in the hope that it will be useful, but WITHOUT
# ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS
# FOR A PARTICULAR PURPOSE. See the GNU General Public License for more
# details.
#
# You should have received a copy of the GNU General Public License along with
# this program. If not, see <http://www.gnu.org/licenses/>.


# The Trap Door and Flunky disassemblies each have a copy of this file, as each
# one also has its own repository. Keep them the same.

from skoolkit.skoolasm import AsmWriter
from skoolkit.skoolhtml import HtmlWriter
from skoolkit.skoolmacro import parse_r

SITE = 'https://skoolkit.arcadegeek.co.uk'


class PiranhaHtmlWriter(HtmlWriter):
    def init(self):
        self._type = '' if self.base == 16 else 'dec/'
        # The other game isn't in a release (when SkoolKit's tools/mkdtarball
        # sets 'pub' to 1 or 3), so link to the website from there.
        self._root = SITE if self.fields['vars']['pub'] in (1, 3) else ''

    def _link_game(self, game, default_text, text, index):
        end, addr_str, address, code_id, anchor, link_text = parse_r(self.fields, text, index)
        href = f"{self._root}/{game}/{self._type}asm/{self.asm_fname(address)}"
        if anchor:
            href += '#' + self.asm_anchor(int(anchor[2:], 16))
        return end, self.format_link(href, link_text or default_text)

    def expand_flunky(self, text, index, cwd):
        # #FLUNKYaddress[#anchor][(link text)]
        return self._link_game("flunky", "Flunky", text, index)

    def expand_trapdoor(self, text, index, cwd):
        # #TRAPDOORaddress[#anchor][(link text)]
        return self._link_game("trapdoor", "The Trap Door", text, index)


class PiranhaAsmWriter(AsmWriter):
    def _link_text(self, default_text, text, index):
        end, addr_str, address, code_id, anchor, link_text = parse_r(self.fields, text, index)
        return end, link_text or default_text

    def expand_flunky(self, text, index):
        return self._link_text("Flunky", text, index)

    def expand_trapdoor(self, text, index):
        return self._link_text("The Trap Door", text, index)
