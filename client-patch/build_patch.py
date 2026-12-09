#!/usr/bin/env python3
"""Build the client-side Patch-H.mpq for mod-human-ud-hunters.

The script reads the client's own DBCs from Data/enUS/patch-enUS.MPQ, adds the
module rows, stages them under DBFilesClient/, and packages Patch-H.mpq with
mpqcli. It never writes inside the client directory.

Usage:
  python client-patch/build_patch.py
  python client-patch/build_patch.py --client "C:\\Games\\WOTLK"
"""

from __future__ import annotations

import argparse
import shutil
import struct
import subprocess
import sys
from pathlib import Path

MODULE_DIR = Path(__file__).resolve().parent.parent
REPO_ROOT = MODULE_DIR.parent.parent
DEFAULT_CLIENT = Path(r"C:\Games\WOTLK")
DEFAULT_MPQCLI = REPO_ROOT / ".agents" / "tools" / "mpq" / "mpqcli.exe"

CHAR_BASE_INFO = "DBFilesClient/CharBaseInfo.dbc"
ITEM = "DBFilesClient/Item.dbc"
SKILL_RACE_CLASS_INFO = "DBFilesClient/SkillRaceClassInfo.dbc"
CHAR_START_OUTFIT = "DBFilesClient/CharStartOutfit.dbc"
SPELL = "DBFilesClient/Spell.dbc"
CREATURE_FAMILY = "DBFilesClient/CreatureFamily.dbc"

NEW_RODS = range(900000, 900006)
NEW_LETTERS = (900010, 900011)
TAMING_AURA_BASE = 900100
TAMING_FINAL_BASE = 900200
TAMING_QUEST_IDS = tuple(range(900004, 900010))
TAMING_DESCRIPTIONS = (
    "Tame a Stonetusk Boar with this rod.",
    "Tame a Mangy Wolf with this rod.",
    "Tame a Young Forest Bear with this rod.",
    "Tame a Decrepit Darkhound with this rod.",
    "Tame a Cursed Darkhound with this rod.",
    "Tame a Diseased Black Bear with this rod.",
)


class DBCFile:
    def __init__(self, path: Path):
        data = path.read_bytes()
        if len(data) < 20:
            raise ValueError(f"{path} is too short to be a DBC")
        magic, record_count, field_count, record_size, string_size = struct.unpack_from("<4sIIII", data, 0)
        if magic != b"WDBC":
            raise ValueError(f"{path} is not a WDBC file")
        self.record_count = record_count
        self.field_count = field_count
        self.record_size = record_size
        self.string_block = data[20 + record_count * record_size : 20 + record_count * record_size + string_size]
        if len(self.string_block) != string_size:
            raise ValueError(f"{path} has a truncated string block")
        self.records = [
            bytearray(data[20 + i * record_size : 20 + (i + 1) * record_size])
            for i in range(record_count)
        ]

    def write(self, path: Path) -> None:
        header = struct.pack(
            "<4sIIII",
            b"WDBC",
            len(self.records),
            self.field_count,
            self.record_size,
            len(self.string_block),
        )
        path.write_bytes(header + b"".join(self.records) + self.string_block)

    def find(self, record_id: int) -> bytearray:
        for record in self.records:
            if struct.unpack_from("<I", record, 0)[0] == record_id:
                return record
        raise KeyError(f"record {record_id} not found")

    def append(self, record: bytearray) -> None:
        if len(record) != self.record_size:
            raise ValueError(f"record size {len(record)} != {self.record_size}")
        self.records.append(record)

    def remove_ids(self, ids: set[int]) -> None:
        self.records = [r for r in self.records if struct.unpack_from("<I", r, 0)[0] not in ids]

    def add_string(self, text: str) -> int:
        offset = len(self.string_block)
        self.string_block += text.encode("utf-8") + b"\0"
        return offset


def run(command: list[str], cwd: Path | None = None) -> None:
    print("+", " ".join(str(part) for part in command))
    subprocess.run(command, cwd=cwd, check=True)


def locate_mpqcli(explicit: Path | None) -> Path:
    if explicit:
        if not explicit.is_file():
            raise FileNotFoundError(explicit)
        return explicit
    if DEFAULT_MPQCLI.is_file():
        return DEFAULT_MPQCLI
    found = shutil.which("mpqcli")
    if found:
        return Path(found)
    raise FileNotFoundError(
        "mpqcli not found. Put it at .agents/tools/mpq/mpqcli.exe or pass --mpqcli."
    )


def clone_outfit(
    dbc: DBCFile,
    source_id: int,
    new_id: int,
    race: int,
    gender: int,
    replacements: tuple[tuple[int, int, int, int], ...] = (),
) -> None:
    record = bytearray(dbc.find(source_id))
    struct.pack_into("<I", record, 0, new_id)
    record[4] = race
    record[5] = 3  # Hunter
    record[6] = gender
    record[7] = 0

    items = list(struct.unpack_from("<24i", record, 8))
    displays = list(struct.unpack_from("<24i", record, 8 + 96))
    inventory = list(struct.unpack_from("<24i", record, 8 + 192))

    for old_item, new_item, display_id, inventory_type in replacements:
        try:
            index = items.index(old_item)
        except ValueError as exc:
            raise ValueError(f"item {old_item} not found in outfit {source_id}") from exc
        items[index] = new_item
        displays[index] = display_id
        inventory[index] = inventory_type

    struct.pack_into("<24i", record, 8, *items)
    struct.pack_into("<24i", record, 8 + 96, *displays)
    struct.pack_into("<24i", record, 8 + 192, *inventory)
    dbc.append(record)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--client", type=Path, default=DEFAULT_CLIENT)
    parser.add_argument("--mpqcli", type=Path, default=None)
    args = parser.parse_args()

    client = args.client.resolve()
    patch_enus = client / "Data" / "enUS" / "patch-enUS.MPQ"
    if not patch_enus.is_file():
        print(f"Client patch not found: {patch_enus}", file=sys.stderr)
        return 2

    mpqcli = locate_mpqcli(args.mpqcli)
    build_dir = MODULE_DIR / "client-patch" / "build"
    source_dir = build_dir / "source"
    staging_dir = build_dir / "staging" / "DBFilesClient"
    output = MODULE_DIR / "client-patch" / "Patch-H.mpq"

    if build_dir.exists():
        shutil.rmtree(build_dir)
    staging_dir.mkdir(parents=True)
    source_dir.mkdir(parents=True)

    files = [CHAR_BASE_INFO, ITEM, SKILL_RACE_CLASS_INFO, CHAR_START_OUTFIT, SPELL, CREATURE_FAMILY]
    run(
        [
            str(mpqcli),
            "extract",
            str(patch_enus),
            *files,
            "-e",
            "enUS",
            "-o",
            str(source_dir),
        ]
    )

    # CharBaseInfo: add Human Hunter (1,3) and Undead Hunter (5,3).
    char_base = DBCFile(source_dir / "DBFilesClient" / "CharBaseInfo.dbc")
    rows = {tuple(record) for record in char_base.records}
    for row in ((1, 3), (5, 3)):
        if row not in rows:
            char_base.append(bytearray(row))
    # Keep the DBC in the same race/class order as the client's original file.
    char_base.records.sort(key=lambda record: (record[0], record[1]))
    char_base.write(staging_dir / "CharBaseInfo.dbc")

    # Item.dbc: six rods and two readable letters.
    item = DBCFile(source_dir / "DBFilesClient" / "Item.dbc")
    item.remove_ids(set(range(900000, 900012)))
    for entry in NEW_RODS:
        item.append(bytearray(struct.pack("<8I", entry, 12, 0, 0xFFFFFFFF, 0xFFFFFFFF, 26595, 0, 0)))
    for entry, display in zip(NEW_LETTERS, (3093, 7798)):
        item.append(bytearray(struct.pack("<8I", entry, 12, 0, 0xFFFFFFFF, 0xFFFFFFFF, display, 0, 0)))
    item.write(staging_dir / "Item.dbc")

    # SkillRaceClassInfo.dbc: Bows/Daggers for both races, Guns for Humans.
    skill = DBCFile(source_dir / "DBFilesClient" / "SkillRaceClassInfo.dbc")
    skill.remove_ids(set(range(900000, 900004)))
    skill.append(bytearray(struct.pack("<8I", 900000, 45, 17, 4, 128, 0, 0, 0)))
    skill.append(bytearray(struct.pack("<8I", 900001, 173, 16, 4, 128, 0, 0, 0)))
    skill.append(bytearray(struct.pack("<8I", 900002, 46, 1, 4, 128, 0, 0, 0)))
    skill.append(bytearray(struct.pack("<8I", 900003, 55, 1, 4, 128, 0, 0, 0)))
    skill.write(staging_dir / "SkillRaceClassInfo.dbc")

    # CharStartOutfit.dbc: preview outfits copied from Dwarf and Orc Hunters.
    outfit = DBCFile(source_dir / "DBFilesClient" / "CharStartOutfit.dbc")
    outfit.remove_ids(set(range(900000, 900004)))
    human_replacements = (
        (12282, 23346, 2380, 17), # Battleworn Claymore
    )
    undead_replacements = (
        (12282, 2092, 6442, 13),  # Worn Dagger
        (2101, 5439, 21328, 18),  # Small Quiver
        (2504, 23347, 10671, 26), # Weathered Crossbow
    )
    clone_outfit(outfit, 21, 900000, 1, 0, human_replacements)
    clone_outfit(outfit, 49, 900001, 1, 1, human_replacements)
    clone_outfit(outfit, 16, 900002, 5, 0, undead_replacements)
    clone_outfit(outfit, 42, 900003, 5, 1, undead_replacements)
    outfit.write(staging_dir / "CharStartOutfit.dbc")

    # Spell.dbc: six custom taming aura spells and six quest-complete spells.
    # The aura spells are copies of 19688; the final spells are copies of 19678
    # with EffectMiscValue_2 changed to the matching custom quest id.
    spell = DBCFile(source_dir / "DBFilesClient" / "Spell.dbc")
    spell.remove_ids(set(range(900100, 900106)) | set(range(900200, 900206)))
    taming_aura = spell.find(19688)
    taming_final = spell.find(19678)
    aura_name = spell.add_string("Taming Rod")
    final_name = spell.add_string("Taming the Beast")
    for index, quest_id in enumerate(TAMING_QUEST_IDS):
        aura = bytearray(taming_aura)
        struct.pack_into("<I", aura, 0, TAMING_AURA_BASE + index)
        struct.pack_into("<I", aura, 136 * 4, aura_name)
        struct.pack_into("<I", aura, 170 * 4, spell.add_string(TAMING_DESCRIPTIONS[index]))
        spell.append(aura)

        final = bytearray(taming_final)
        struct.pack_into("<I", final, 0, TAMING_FINAL_BASE + index)
        struct.pack_into("<i", final, 111 * 4, quest_id)
        struct.pack_into("<I", final, 136 * 4, final_name)
        spell.append(final)
    spell.write(staging_dir / "Spell.dbc")

    # CreatureFamily.dbc: custom spell-less family for the Diseased Black Bear.
    family = DBCFile(source_dir / "DBFilesClient" / "CreatureFamily.dbc")
    family.remove_ids({100})
    bear_family = bytearray(family.find(4))
    struct.pack_into("<I", bear_family, 0, 100)
    struct.pack_into("<f", bear_family, 4, 1.0)   # MinScale
    struct.pack_into("<I", bear_family, 8, 1)     # MinScaleLevel
    struct.pack_into("<f", bear_family, 12, 1.0)  # MaxScale
    struct.pack_into("<I", bear_family, 16, 60)   # MaxScaleLevel
    struct.pack_into("<I", bear_family, 20, 0)    # SkillLine_1
    struct.pack_into("<I", bear_family, 24, 0)    # SkillLine_2
    struct.pack_into("<I", bear_family, 28, 63)   # PetFoodMask
    struct.pack_into("<I", bear_family, 32, 1)    # PetTalentType (Bear)
    struct.pack_into("<I", bear_family, 36, 1)    # CategoryEnumID
    for offset in range(40, 40 + 16 * 4, 4):
        struct.pack_into("<I", bear_family, offset, 0)
    struct.pack_into("<I", bear_family, 40, family.add_string("Diseased Bear"))
    family.append(bear_family)
    family.write(staging_dir / "CreatureFamily.dbc")

    if output.exists():
        output.unlink()

    run(
        [
            str(mpqcli),
            "create",
            "-g",
            "wow-wotlk",
            "-e",
            "enUS",
            str(output),
            str(staging_dir.parent),
        ]
    )
    # The client accepts unsigned patch MPQs. `mpqcli verify` only checks for a
    # digital signature, so validate that each expected DBC is readable instead.
    for archive_path in files:
        print("+", str(mpqcli), "read", str(output), archive_path)
        subprocess.run(
            [str(mpqcli), "read", str(output), archive_path, "-e", "enUS"],
            stdout=subprocess.DEVNULL,
            check=True,
        )
    print(f"Built {output} (unsigned, as expected for a client patch)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
