#!/usr/bin/env python3
"""Extract enemy data from Level1.1.asm and generate screens.ron.

Parses the 68000 assembly enemy structures and movetables,
resolving expressions and mapping type constants to RON enums.
"""

import re
import sys

# EN command constants from mission.i
EN_COMMANDS = {
    -1: 'Seek', -2: 'SetSpeed', -3: 'Move', -4: 'Anim',
    -5: 'AnimSpeed', -6: 'Wait', -8: 'Explode', -9: 'WaitKills',
    -10: 'Kill', -11: 'SetMusicPos', -29: 'Jump', -30: 'End',
}

# Enemy type constants from mission.i
TYPE_MAP = {
    'enemy_Type_Enemy': 'Enemy',
    'enemy_Type_Hurt': 'Hurt',
    'enemy_Type_FollowX': 'FollowX',
    'enemy_Type_FollowY': 'FollowY',
    'enemy_Type_Ride': 'Ride',
    'enemy_Type_Exit': 'Exit',
    'enemy_Type_Jump': 'Jump',
    'enemy_Type_Coin': 'Coin',
    'enemy_Type_Health': 'Health',
    'enemy_Type_Shield': 'Shield',
    'enemy_Type_Firepower': 'Firepower',
    'enemy_Type_Dummy': 'Dummy',
}


def eval_expr(s):
    """Evaluate simple ASM expressions like '208+16' or '-4'."""
    # Strip trailing non-numeric garbage (tab-separated comments without ;)
    s = re.split(r'\s+', s.strip())[0]
    s = s.strip()
    if not s:
        return 0
    try:
        return int(eval(s))  # Safe for simple arithmetic expressions
    except:
        return s


def parse_asm(filename):
    """Parse Level1.1.asm and extract all enemy data."""
    with open(filename, 'rb') as f:
        text = f.read().decode('latin-1')
    lines = text.split('\n')

    # Find screen start lines
    screen_lines = []
    for i, line in enumerate(lines):
        m = re.match(r'Screen(\d+):\s+dc\.l\s+\.ScreenEnemies', line.strip())
        if m:
            screen_lines.append((int(m.group(1)), i))

    screens = {}
    for idx, (screen_num, start_line) in enumerate(screen_lines):
        # End line is the next screen start (or end of file)
        end_line = screen_lines[idx + 1][1] if idx + 1 < len(screen_lines) else len(lines)
        screen_text = lines[start_line:end_line]
        enemies, movetables = parse_screen_enemies(screen_text, start_line)
        screens[screen_num] = enemies
        print(f"Screen {screen_num}: {len(enemies)} enemies", file=sys.stderr)

    return screens


def parse_screen_enemies(screen_lines, base_line):
    """Parse all enemies in a screen section."""
    enemies = []
    movetables = {}  # label -> [commands]

    # First pass: find all movetable labels (any label whose first dc.w contains EN_)
    for i, line in enumerate(screen_lines):
        label_match = re.match(r'(\.\w+)\s*(.*)', line.split(';')[0].strip())
        if not label_match:
            continue
        label, first = label_match.groups()
        j = i
        while not first and j + 1 < len(screen_lines):
            j += 1
            first = screen_lines[j].split(';')[0].strip()
        if re.match(r'dc\.w\s+EN_', first):
            movetables[label] = parse_movetable(screen_lines, j)

    # Second pass: find enemy struct labels and parse them
    for i, line in enumerate(screen_lines):
        stripped = line.strip()
        m = re.match(r'(\.(?:ScreenEnemies|enemy\w*))\s+dc\.l\s+', stripped)
        if m:
            label = m.group(1)
            enemy = parse_enemy_struct(screen_lines, i, movetables)
            if enemy:
                enemies.append(enemy)

    return enemies, movetables


def parse_movetable(lines, start_idx):
    """Parse a movetable starting from the given line index."""
    commands = []
    i = start_idx
    while i < len(lines):
        line = lines[i].split(';')[0].strip()
        # Remove label prefix on first line
        if i == start_idx:
            line = re.sub(r'^\.\w+\s+', '', line)

        for m in re.finditer(r'dc\.w\s+(.*?)(?:\s*$)', line):
            vals_str = m.group(1)
            vals = [eval_expr(v) for v in vals_str.split(',') if v.strip()]

            j = 0
            while j < len(vals):
                cmd_val = vals[j]
                if isinstance(cmd_val, str):
                    # It's a constant name like EN_SEEK
                    cmd_num = {
                        'EN_SEEK': -1, 'EN_MVSPEED': -2, 'EN_MOVE': -3,
                        'EN_ANIM': -4, 'EN_ANSPEED': -5, 'EN_WAIT': -6,
                        'EN_EXPLODE': -8, 'EN_WAITKILLS': -9, 'EN_KILL': -10,
                        'EN_SETMUSPOS': -11, 'EN_JUMP': -29, 'EN_END': -30,
                    }.get(cmd_val, None)
                    if cmd_num is None:
                        j += 1
                        continue
                    cmd_val = cmd_num

                cmd_name = EN_COMMANDS.get(cmd_val)
                if cmd_name is None:
                    j += 1
                    continue

                if cmd_name in ('Explode', 'Kill'):
                    commands.append((cmd_name,))
                    j += 1
                else:
                    # Commands take 2 args (total 3 words including command)
                    arg1 = vals[j + 1] if j + 1 < len(vals) else 0
                    arg2 = vals[j + 2] if j + 2 < len(vals) else 0
                    if cmd_name == "Jump":
                        assert arg1 % 6 == 0
                        arg1 //= 6
                    commands.append((cmd_name, arg1, arg2))
                    j += 3
                    continue
                j += 1

        i += 1
        while i < len(lines) and not lines[i].split(';')[0].strip():
            i += 1
        if i == len(lines) or not lines[i].strip().startswith('dc.w'):
            break

    return commands


def parse_enemy_struct(lines, start_idx, movetables):
    """Parse an enemy struct starting at the given line."""
    # Collect all values from consecutive dc.l/dc.w/dc.b lines
    values = []
    sizes = []
    i = start_idx

    while i < len(lines) and len(values) < 25:
        line = lines[i].split(';')[0]  # strip comments

        # Remove label prefix on first line
        if i == start_idx:
            line = re.sub(r'^\.\w+\s+', '', line.strip())
        else:
            line = line.strip()

        if not line:
            i += 1
            continue

        found_dc = False
        for m in re.finditer(r'dc\.([lwb])\s+(.*?)(?:\s*$)', line):
            found_dc = True
            size = m.group(1)
            vals_str = m.group(2)
            for v in vals_str.split(','):
                v = v.strip()
                if not v:
                    continue
                if v.startswith('.') or (size == 'l' and not v.replace('-', '').replace('+', '').isdigit()):
                    values.append(v)
                elif v.startswith('enemy_Type_'):
                    values.append(v)
                else:
                    values.append(eval_expr(v))
                sizes.append(size)

        if not found_dc and i > start_idx:
            break

        i += 1

    if len(values) < 21:
        return None

    # Map values to enemy fields
    # [0] next, [1] gfx, [2] mask, [3] movetable
    # [4] tablecnt, [5] startframe, [6] frames, [7] speedanim
    # [8] currframe, [9] speedcnt
    # [10] type, [11] typedata
    # [12] flags, [13] direction
    # [14] width, [15] height
    # [16] xpos, [17] ypos
    # [18] addx, [19] addy
    # [20] hits

    sprite_raw = str(values[1])
    # Clean sprite name: remove .mask suffix, path prefix
    sprite = sprite_raw.split('.')[0].strip()

    # Handle special sprite names with encoding issues
    if 'kt' in sprite.lower() or '\xe4' in sprite:
        sprite = 'Fläkt'
    if sprite == 'Fl':
        sprite = 'Fläkt'

    etype = TYPE_MAP.get(str(values[10]), str(values[10]))
    typedata = values[11] if isinstance(values[11], int) else 0
    movetable_label = values[3]

    # Get movetable commands
    move_cmds = []
    if isinstance(movetable_label, str) and movetable_label != '0':
        move_cmds = movetables.get(movetable_label, [])

    return {
        'sprite': sprite,
        'enemy_type': etype,
        'type_data': typedata,
        'width_words': values[14],
        'height': values[15],
        'x': values[16],
        'y': values[17],
        'x_speed': values[18],
        'y_speed': values[19],
        'hits': values[20],
        'start_frame': values[5],
        'frame_count': values[6],
        'anim_speed': values[7],
        'initial_frame': values[8],  # CurrFrame initial value
        'move_table': move_cmds,
    }


def generate_ron(screens, level="Level 1", source="Level1.1.asm"):
    """Generate screens.ron from parsed data."""
    out = []
    out.append(f'// {level} - All screens with enemies and AI tables')
    out.append(f'// Auto-generated from {source}')
    out.append('(')
    out.append('    screens: {')

    for screen_num in sorted(screens.keys()):
        enemies = screens[screen_num]
        out.append(f'        {screen_num}: (')
        out.append(f'            enemies: [')

        for enemy in enemies:
            out.append(f'                (')
            out.append(f'                    sprite: "{enemy["sprite"]}",')
            out.append(f'                    enemy_type: {enemy["enemy_type"]},')
            out.append(f'                    type_data: {enemy["type_data"]},')
            out.append(f'                    width_words: {enemy["width_words"]},')
            out.append(f'                    height: {enemy["height"]},')
            out.append(f'                    x: {enemy["x"]},')
            out.append(f'                    y: {enemy["y"]},')
            out.append(f'                    x_speed: {enemy["x_speed"]},')
            out.append(f'                    y_speed: {enemy["y_speed"]},')
            out.append(f'                    hits: {enemy["hits"]},')
            out.append(f'                    start_frame: {enemy["start_frame"]},')
            out.append(f'                    frame_count: {enemy["frame_count"]},')
            out.append(f'                    anim_speed: {enemy["anim_speed"]},')
            out.append(f'                    initial_frame: {enemy["initial_frame"]},')

            # Move table
            if enemy['move_table']:
                out.append(f'                    move_table: [')
                for cmd in enemy['move_table']:
                    if len(cmd) == 1:
                        out.append(f'                        {cmd[0]},')
                    elif cmd[0] == 'End':
                        out.append(f'                        End({cmd[1]}, {cmd[2]}),')
                    else:
                        out.append(f'                        {cmd[0]}({cmd[1]}, {cmd[2]}),')
                out.append(f'                    ],')
            else:
                out.append(f'                    move_table: [],')

            out.append(f'                ),')

        out.append(f'            ],')
        out.append(f'        ),')

    out.append('    },')
    out.append(')')
    return '\n'.join(out) + '\n'


if __name__ == '__main__':
    screens = parse_asm('Original/Level1.1.asm')
    ron = generate_ron(screens)
    with open('assets/levels/level1/screens.ron', 'w') as f:
        f.write(ron)
    print(f"Generated screens.ron with {sum(len(e) for e in screens.values())} enemies across {len(screens)} screens", file=sys.stderr)
