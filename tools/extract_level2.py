"""Convert the shipped Level 2 screen and enemy records (layout in mission.i)."""
from pathlib import Path
import struct

from extract_enemies import EN_COMMANDS, generate_ron

SOURCE = Path("Original")
OUTPUT = Path("assets/levels/level2")
TYPES = ("", "Enemy", "Hurt", "FollowX", "FollowY", "Ride", "Exit", "Jump",
         "Coin", "Health", "Shield", "Firepower", "ThiefMoney", "ThiefPoints",
         "ThiefWeapon", "Dummy", "RideAndFollow")


def commands(data, offset):
    if not offset:
        return []
    result = []
    while True:
        opcode, a, b = struct.unpack_from(">hhh", data, offset + 6 * len(result))
        name = EN_COMMANDS[opcode]
        if name == "Jump":
            assert a % 6 == 0 and 0 <= a // 6 < len(result)
            a //= 6  # The interpreter indexes commands, the Amiga indexes bytes.
        result.append((name,) if name in ("Explode", "Kill") else (name, a, b))
        if name in ("End", "Jump", "Kill"):
            return result


def main():
    binary = (SOURCE / "level1.2.dat").read_bytes()
    # Locate the data and graphics segments using the entry stub and first sprite.
    base = binary.index(bytes.fromhex("203c000000084e75"))
    data = memoryview(binary)[base:]
    graphics = binary.index((SOURCE / "level1/tango.r").read_bytes())
    sprite_names = {}
    for path in (SOURCE / "level1").glob("*.r"):
        pos = binary.find(path.read_bytes(), graphics)
        if pos >= 0:
            sprite_names[pos - graphics] = path.stem

    grid, = struct.unpack_from(">I", data, 12)
    screens = {}
    (OUTPUT / "maps").mkdir(parents=True, exist_ok=True)
    for slot, screen in enumerate(struct.unpack_from(">24I", data, grid)):
        if not screen:
            continue
        number = 13 if slot == 4 else slot - 11
        enemy, _, _, tilemap, kills = struct.unpack_from(">4IH", data, screen)
        assert kills == 0
        tiles = struct.unpack_from(">1000H", data, tilemap + 20)
        assert data[tilemap:tilemap + 2020] == (SOURCE / f"level1/map2.{number}").read_bytes()
        rows = ["        " + ", ".join(map(str, tiles[i:i + 40])) + "," for i in range(0, 1000, 40)]
        (OUTPUT / f"maps/screen{number}.ron").write_text(
            "(\n    tile_width: 8, tile_height: 8, map_width: 40, map_height: 25,\n"
            "    tiles: [\n" + "\n".join(rows) + "\n    ],\n)\n")
        enemies = []
        while enemy:
            (enemy, gfx, _, moves, pc, start, frames, speed, frame, counter,
             kind, value, flags, _, width, height, x, y, xs, ys, hits
             ) = struct.unpack_from(">4I6H4B7h", data, enemy)
            assert pc == counter == 0 and flags & 0x10 == 0
            if kind in (3, 4) and value >= 128:
                value -= 256
            enemies.append(dict(sprite=sprite_names[gfx], enemy_type=TYPES[kind],
                                type_data=value, width_words=width, height=height,
                                x=x, y=y, x_speed=xs, y_speed=ys, hits=hits,
                                start_frame=start, frame_count=frames, anim_speed=speed,
                                initial_frame=frame, move_table=commands(data, moves)))
        screens[number] = enemies
    assert set(screens) == set(range(1, 14))
    (OUTPUT / "screens.ron").write_text(generate_ron(screens, "Level 2", "level1.2.dat"))


if __name__ == "__main__":
    main()
