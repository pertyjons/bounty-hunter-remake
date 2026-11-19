use macroquad::prelude::*;

use crate::types::{FRAMEBUFFER_HEIGHT, GAME_WIDTH};

// Intro timings copied from ASM counters (50 Hz game tick).
const PRESENTS_END_COUNTER: u32 = (13 * 60) - 30;
const PRESENTS_SWITCH_COUNTER: u32 = (6 * 60) + 20;
const PRESENTS_FADE1_DOWN_COUNTER: u32 = (6 * 60) - (16 * 4);
const PRESENTS_FADE2_DOWN_COUNTER: u32 = (11 * 60) - (16 * 4);
const PRESENTS_COLOR_COUNTER_START: u16 = 17;
const PRESENTS_COLOR_SPEED: u16 = 4;
const PRESENTS_COLOR_POINTER_WRAP: usize = 66;

const PIC_START_DELAY: u32 = 10;
const PIC_LOGO_FRAMES: u32 = 5 * 60;
const PIC_CASE_FRAMES: u32 = 15 * 60;
const PIC_INTRO_FRAMES: u32 = 20 * 60;

const TEXT_CHAR_DELAY: u32 = 2;
const TEXT_WAIT_UNIT: u32 = 64;
const TEXT_AREA_Y: f32 = 142.0;

const CLEAR_TEXT_ROWS: u16 = 113;

// Fixed intro placements from ASM blits.
const LOGO_X: f32 = 0.0;
const LOGO_Y: f32 = 0.0;
const INTROPICTURE_X: f32 = 0.0;
const INTROPICTURE_Y: f32 = 0.0;

const MINICASE_X: f32 = 216.0;
const MINICASE_Y: f32 = 90.0;
const MINICASE_SRC_X: f32 = 8.0;
const MINICASE_SRC_Y: f32 = 8.0;
const MINICASE_SRC_W: f32 = 88.0;
const MINICASE_SRC_H: f32 = 29.0;

const PRESENTS_X: f32 = 64.0;
const PRESENTS_Y: f32 = 78.0;
const PRESENTS_SRC_X: f32 = 8.0;
const PRESENTS_SRC_FIRST_Y: f32 = 1.0;
const PRESENTS_SRC_FIRST_H: f32 = 28.0;
const PRESENTS_SRC_SECOND_Y: f32 = 29.0;
const PRESENTS_SRC_SECOND_H: f32 = 57.0;

const INTRO_FONT_BRIGHT: u16 = 0x0fff;
const INTRO_FONT_MID: u16 = 0x099b;
const INTRO_FONT_DARK: u16 = 0x0556;

const FONT_WIDTHS: [u8; 60] = [
    3, 2, 5, 6, 5, 5, 5, 2, 5, 5, 5, 5, 2, 5, 2, 5, // space - /
    5, 3, 5, 5, 5, 5, 5, 5, 5, 5, 2, 2, 5, 5, 5, 5, 6, // 0 - @
    5, 5, 5, 5, 5, 5, 5, 5, 2, 5, 5, 5, 6, 5, 5, 5, 6, 5, 5, 4, 5, 5, 6, 5, 5, 5, 2,
];

const FONT_CELL_W: f32 = 8.0;
const FONT_CELL_H: f32 = 8.0;
const FONT_ASCII_START: u8 = 32;

// `Färger` in MissionAD40+.asm (used for IntroFontCol+6/+10/+14 during Presents).
// Tables are 32 words each; hardware code reads one extra "cross-row" zero at index 32.
const PRESENTS_BRIGHT_CYCLE: [u16; 33] = [
    0x0000, 0x0000, 0x0222, 0x0333, 0x0444, 0x0444, 0x0666, 0x0777, 0x0888, 0x0888, 0x0aaa, 0x0bbb,
    0x0bbb, 0x0ccc, 0x0eee, 0x0fff, 0x0fff, 0x0eee, 0x0ddd, 0x0ccc, 0x0bbb, 0x0aaa, 0x0999, 0x0888,
    0x0777, 0x0666, 0x0555, 0x0444, 0x0333, 0x0222, 0x0111, 0x0000, 0x0000,
];

const PRESENTS_MID_CYCLE: [u16; 33] = [
    0x0000, 0x0000, 0x0111, 0x0112, 0x0222, 0x0333, 0x0334, 0x0445, 0x0445, 0x0556, 0x0667, 0x0668,
    0x0778, 0x0779, 0x088a, 0x099b, 0x088a, 0x0779, 0x0778, 0x0668, 0x0667, 0x0556, 0x0556, 0x0445,
    0x0334, 0x0334, 0x0223, 0x0222, 0x0112, 0x0111, 0x0000, 0x0000, 0x0000,
];

const PRESENTS_DARK_CYCLE: [u16; 33] = [
    0x0000, 0x0000, 0x0000, 0x0111, 0x0111, 0x0112, 0x0222, 0x0223, 0x0223, 0x0333, 0x0334, 0x0334,
    0x0445, 0x0445, 0x0446, 0x0556, 0x0556, 0x0556, 0x0445, 0x0445, 0x0445, 0x0334, 0x0334, 0x0333,
    0x0223, 0x0222, 0x0112, 0x0111, 0x0111, 0x0000, 0x0000, 0x0000, 0x0000,
];

#[derive(Clone)]
enum TextCmd {
    Pos(f32, f32),
    Text(&'static str),
    NewLine,
    Wait(u32),
    Clear,
    Reset,
}

const INTRO_SCRIPT: &[TextCmd] = &[
    TextCmd::Pos(0.0, 0.0),
    TextCmd::Text("VERSION 1.0+"),
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text("DEADZOFT ARE PROUD TO PRESENT:"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("                                   BOUNTY HUNTER CHEAT VERSION"),
    TextCmd::NewLine,
    TextCmd::Text("                         CASE 4711: THE WILD MORGAN CHASE"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("MADE BETWEEN AUGUST '95 AND AUGUST '96 BY PER JONSSON & BUSTER BLOM."),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("A TWO-LEVEL DEMO OF THE GAME, COMING SOON IF YOU WANT IT SO!!!"),
    TextCmd::NewLine,
    TextCmd::Text("IF YOU ENJOY THE GAME, SEND US SOME FEEDBACK AND WE WILL EVENTUALLY"),
    TextCmd::NewLine,
    TextCmd::Text("FINISH THIS, THE GREATEST JUMP'N'SHOOTIE OF ALL TIME FOR YOUR"),
    TextCmd::NewLine,
    TextCmd::Text("SATISFACTION IN THE FUTURE."),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("     YOU'LL SEE IN THE DOCUMENT WHERE TO SEND YOUR FEEDBACK."),
    TextCmd::NewLine,
    TextCmd::Text("        OTHERWISE YOU'LL FIND IT HERE, IN THIS INTRO-TEXT."),
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text("               CODING: PER JONSSON"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("               GRAPHICS: PER JONSSON & BUSTER BLOM"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("               MUSIC & SFX: BUSTER BLOM"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("               BETATESTING:"),
    TextCmd::NewLine,
    TextCmd::Text("                            JANNE  'ICEPIC' JOHANSSON"),
    TextCmd::NewLine,
    TextCmd::Text("                            GLENN  'XT600' BJORCKEN  "),
    TextCmd::NewLine,
    TextCmd::Text("                            JONAS  'SUNBUZZ' HOLMBERG"),
    TextCmd::NewLine,
    TextCmd::Text("                            MARCUS 'POLARN' JOHANSSON"),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text("THIS GAME IS A TRIBUTE TO ALL OF YOU AMIGA OWNERS WHO PREVIOUSLY"),
    TextCmd::NewLine,
    TextCmd::Text("OWNED A COMMODORE 64. (ALL VIC-20-OWNERS CAN FEEL INCLUDED TOO.)"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("IT IS ALSO DEDICATED TO THE MEMORY OF JAY MINER"),
    TextCmd::NewLine,
    TextCmd::Text("THE FATHER OF AMIGA,"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("MAY HE REST IN PEACE."),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text(
        "THERE ARE SOME FACTORS WE'D LIKE TO THANK BECAUSE THEY MADE THIS GAME POSSIBLE.",
    ),
    TextCmd::NewLine,
    TextCmd::Text("THEY ARE:"),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Text("-THE GUYS WHO MADE THE FIRST TUNES ON AEGIS SONIX AND PHENOMENA"),
    TextCmd::NewLine,
    TextCmd::Text("   (THE METALBAND:-) FOR BEING ON THE TAPE WE HAVE LISTENED TO"),
    TextCmd::NewLine,
    TextCmd::Text("   CONTINOUSLY DURING THE MAKING OF THIS GAME."),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Text("-GOTHIA TOBAK FOR MAKING SNUS, WHICH WE USED CONTINOUSLY DURING"),
    TextCmd::NewLine,
    TextCmd::Text("   THE MAKING OF THIS GAME."),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Text("-THE WORKERS, FOR MAKING ALL THE LEVELS AND GIVING US TIME TO"),
    TextCmd::NewLine,
    TextCmd::Text("   TAKE CARE OF OTHER THINGS. (YOU'LL KNOW'EM WHEN YOU SEE'EM.)"),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Text("-ALL OF YOU NICE LADS ON #AMIGA & #AMIGASWE ON EFNET."),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Text("-JARNO PAANANEN FOR PLAYER 6.1A."),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Text("-MORTEN ERIKSEN FOR PICCON 2.50."),
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text("SEND YOUR FEEDBACK TO EITHER:"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("PER JONSSON"),
    TextCmd::NewLine,
    TextCmd::Text("MANHEMSGATAN 1, 2 TR"),
    TextCmd::NewLine,
    TextCmd::Text("126 52 HAGERSTEN"),
    TextCmd::NewLine,
    TextCmd::Text("SWEDEN"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("PHONE: +46(0)8-182327"),
    TextCmd::NewLine,
    TextCmd::Text("E-MAIL: PERTY@ODEN.SE"),
    TextCmd::NewLine,
    TextCmd::Text("HTTP://WWW.ODEN.SE/-PERTY"),
    TextCmd::NewLine,
    TextCmd::Text("IRC: PERTY AT #AMIGA & #AMIGASWE"),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text("OR YOU SEND IT TO:"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("BUSTER BLOM"),
    TextCmd::NewLine,
    TextCmd::Text("FOLKUNGAGATAN 98, 2 TR."),
    TextCmd::NewLine,
    TextCmd::Text("116 30 STOCKHOLM"),
    TextCmd::NewLine,
    TextCmd::Text("SWEDEN"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("PHONE: +46(0)8-6416742"),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Pos(0.0, TEXT_AREA_Y),
    TextCmd::Text("THIS IS ALL FROM US FOR NOW, LOOK OUT FOR OTHER DEADZOFT PRODUCTIONS"),
    TextCmd::NewLine,
    TextCmd::Text("IN THE FUTURE."),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("PRESS SPACE, ENTER OR CTRL TO START"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("PRESS ESCAPE AT GAMEOVER TO QUIT"),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("ENJOY THE GAME."),
    TextCmd::NewLine,
    TextCmd::NewLine,
    TextCmd::Text("REGARDS / BURTY & PERTY DEADZOFT 1996."),
    TextCmd::NewLine,
    TextCmd::Wait(4 * TEXT_WAIT_UNIT),
    TextCmd::Clear,
    TextCmd::Reset,
];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum IntroPhase {
    Presents,
    ImageCycle,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum PictureStage {
    None,
    Logo,
    LogoWithCase,
    IntroPicture,
}

#[derive(Clone, Copy)]
struct FontColors {
    bright: Color,
    mid: Color,
    dark: Color,
}

impl FontColors {
    fn black() -> Self {
        Self {
            bright: BLACK,
            mid: BLACK,
            dark: BLACK,
        }
    }

    fn intro_default() -> Self {
        Self {
            bright: amiga_12bit_to_color(INTRO_FONT_BRIGHT),
            mid: amiga_12bit_to_color(INTRO_FONT_MID),
            dark: amiga_12bit_to_color(INTRO_FONT_DARK),
        }
    }
}

struct ClearTextState {
    active: bool,
    clear_pos: u16,
    down_rows_done: u16,
    up_rows_done: u16,
}

impl ClearTextState {
    fn new() -> Self {
        Self {
            active: false,
            clear_pos: 0,
            down_rows_done: 0,
            up_rows_done: 0,
        }
    }

    fn reset(&mut self) {
        self.active = false;
        self.clear_pos = 0;
        self.down_rows_done = 0;
        self.up_rows_done = 0;
    }

    fn start(&mut self) {
        self.reset();
        self.active = true;
    }

    fn update(&mut self) -> bool {
        if !self.active {
            return false;
        }

        // ClearText in ASM uses a big-endian word where:
        // - phase 1 increments the whole word from 0..113 (downward clear).
        // - at 113, the high byte is set to 113 and phase 2 begins (upward clear).
        // - phase 2 decrements the high byte to zero.
        if self.clear_pos == CLEAR_TEXT_ROWS {
            self.clear_pos = (CLEAR_TEXT_ROWS << 8) | (self.clear_pos & 0x00ff);
            return false;
        }

        let high = (self.clear_pos >> 8) as u8;
        if high == 0 {
            self.down_rows_done = self.down_rows_done.saturating_add(1).min(CLEAR_TEXT_ROWS);
            self.clear_pos = self.clear_pos.wrapping_add(1);
            return false;
        }

        self.up_rows_done = self.up_rows_done.saturating_add(1).min(CLEAR_TEXT_ROWS);
        let next_high = high.saturating_sub(1);
        self.clear_pos = ((next_high as u16) << 8) | (self.clear_pos & 0x00ff);

        if next_high == 0 {
            self.reset();
            return true;
        }

        false
    }

    fn draw(&self) {
        if !self.active {
            return;
        }

        let y_start = TEXT_AREA_Y as i32;
        let max_rows_visible = (FRAMEBUFFER_HEIGHT as i32 - y_start).max(0) as u16;
        let rows_visible = CLEAR_TEXT_ROWS.min(max_rows_visible);

        for row in 0..rows_visible {
            let mut clear_even = false;
            let mut clear_odd = false;

            // Phase 1 (down): y = 142 + d0
            if row < self.down_rows_done {
                if row % 2 == 0 {
                    clear_odd = true;
                } else {
                    clear_even = true;
                }
            }

            // Phase 2 (up): d0 runs 113..1, y = 141 + d0 => row = d0 - 1
            let up_from_row = CLEAR_TEXT_ROWS.saturating_sub(self.up_rows_done);
            if row >= up_from_row && row < CLEAR_TEXT_ROWS {
                if row % 2 == 0 {
                    clear_even = true;
                } else {
                    clear_odd = true;
                }
            }

            let y = y_start + row as i32;
            if clear_even {
                for x in (0..GAME_WIDTH as i32).step_by(2) {
                    draw_rectangle(x as f32, y as f32, 1.0, 1.0, BLACK);
                }
            }
            if clear_odd {
                for x in (1..GAME_WIDTH as i32).step_by(2) {
                    draw_rectangle(x as f32, y as f32, 1.0, 1.0, BLACK);
                }
            }
        }
    }
}

pub(crate) struct IntroState {
    phase: IntroPhase,
    seen_presents_once: bool,

    presents_counter: u32,
    presents_second_image: bool,
    presents_color_counter1: u16,
    presents_color_counter2: u16,
    presents_color_pointer: usize,

    pic_counter: u32,
    pic_chose: u8,
    picture_stage: PictureStage,

    cmd_index: usize,
    chars_revealed: usize,
    text_x: f32,
    text_y: f32,
    line_start_x: f32,
    line_start_y: f32,
    text_speed: u32,
    wait_timer: u32,
    visible_lines: Vec<(f32, f32, String)>,
    clear_text: ClearTextState,
    font_colors: FontColors,
}

impl IntroState {
    pub(crate) fn new() -> Self {
        Self {
            phase: IntroPhase::Presents,
            seen_presents_once: false,

            presents_counter: 0,
            presents_second_image: false,
            presents_color_counter1: 0,
            presents_color_counter2: PRESENTS_COLOR_SPEED,
            presents_color_pointer: 0,

            pic_counter: PIC_START_DELAY,
            pic_chose: 0,
            picture_stage: PictureStage::None,

            cmd_index: 0,
            chars_revealed: 0,
            text_x: 0.0,
            text_y: 0.0,
            line_start_x: 0.0,
            line_start_y: 0.0,
            text_speed: 0,
            wait_timer: 0,
            visible_lines: Vec::new(),
            clear_text: ClearTextState::new(),
            font_colors: FontColors::black(),
        }
    }

    pub(crate) fn reset(&mut self) {
        let seen = self.seen_presents_once;
        *self = Self::new();
        self.seen_presents_once = seen;
        if self.seen_presents_once {
            self.enter_image_cycle();
        }
    }

    pub(crate) fn pressed_key() -> Option<KeyCode> {
        [
            KeyCode::Space,
            KeyCode::Enter,
            KeyCode::KpEnter,
            KeyCode::LeftControl,
            KeyCode::RightControl,
        ]
        .into_iter()
        .find(|&key| is_key_pressed(key))
    }

    pub(crate) fn update(&mut self, pressed: Option<KeyCode>) -> bool {
        match self.phase {
            IntroPhase::Presents => {
                self.update_presents_phase();
                if matches!(
                    pressed,
                    Some(KeyCode::Enter | KeyCode::KpEnter | KeyCode::Space)
                ) || self.presents_counter >= PRESENTS_END_COUNTER
                {
                    self.seen_presents_once = true;
                    self.enter_image_cycle();
                }
                false
            }
            IntroPhase::ImageCycle => {
                self.step_intro_text();
                self.step_picture_cycle();

                pressed.is_some()
            }
        }
    }

    fn enter_image_cycle(&mut self) {
        self.phase = IntroPhase::ImageCycle;
        self.font_colors = FontColors::intro_default();
        self.pic_counter = PIC_START_DELAY;
        self.pic_chose = 0;
        self.picture_stage = PictureStage::None;

        self.cmd_index = 0;
        self.chars_revealed = 0;
        self.text_x = 0.0;
        self.text_y = 0.0;
        self.line_start_x = 0.0;
        self.line_start_y = 0.0;
        self.text_speed = 0;
        self.wait_timer = 0;
        self.visible_lines.clear();
        self.clear_text.reset();
    }

    fn update_presents_phase(&mut self) {
        match self.presents_counter {
            0 => self.presents_color_counter1 = PRESENTS_COLOR_COUNTER_START,
            PRESENTS_FADE1_DOWN_COUNTER => {
                self.presents_color_counter1 = PRESENTS_COLOR_COUNTER_START;
            }
            PRESENTS_SWITCH_COUNTER => {
                self.presents_second_image = true;
                self.presents_color_counter1 = PRESENTS_COLOR_COUNTER_START;
            }
            PRESENTS_FADE2_DOWN_COUNTER => {
                self.presents_color_counter1 = PRESENTS_COLOR_COUNTER_START;
            }
            _ => {}
        }

        self.step_presents_colors();
        self.presents_counter = self.presents_counter.saturating_add(1);
    }

    fn step_presents_colors(&mut self) {
        if self.presents_color_counter1 == 0 {
            return;
        }

        self.presents_color_counter2 = self.presents_color_counter2.saturating_sub(1);
        if self.presents_color_counter2 > 0 {
            return;
        }

        let color_idx = (self.presents_color_pointer / 2).min(PRESENTS_BRIGHT_CYCLE.len() - 1);
        self.font_colors = FontColors {
            bright: amiga_12bit_to_color(PRESENTS_BRIGHT_CYCLE[color_idx]),
            mid: amiga_12bit_to_color(PRESENTS_MID_CYCLE[color_idx]),
            dark: amiga_12bit_to_color(PRESENTS_DARK_CYCLE[color_idx]),
        };

        self.presents_color_pointer += 2;
        self.presents_color_counter1 = self.presents_color_counter1.saturating_sub(1);
        self.presents_color_counter2 = PRESENTS_COLOR_SPEED;

        if self.presents_color_pointer == PRESENTS_COLOR_POINTER_WRAP {
            self.presents_color_pointer = 0;
        }
    }

    fn step_intro_text(&mut self) {
        if self.clear_text.active {
            if self.clear_text.update() {
                self.visible_lines.retain(|(_, y, _)| *y < TEXT_AREA_Y);
                if self.line_start_y >= TEXT_AREA_Y {
                    self.chars_revealed = 0;
                }
            }
            return;
        }

        if self.wait_timer > 0 {
            self.wait_timer -= 1;
            return;
        }

        if self.cmd_index >= INTRO_SCRIPT.len() {
            self.cmd_index = 0;
            self.text_x = 0.0;
            self.text_y = 0.0;
            self.chars_revealed = 0;
        }

        match &INTRO_SCRIPT[self.cmd_index] {
            TextCmd::Pos(x, y) => {
                self.text_x = *x;
                self.text_y = *y;
                self.chars_revealed = 0;
                self.cmd_index += 1;
            }
            TextCmd::NewLine => {
                self.text_x = 0.0;
                self.text_y += FONT_CELL_H;
                self.chars_revealed = 0;
                self.cmd_index += 1;
            }
            TextCmd::Wait(frames) => {
                self.wait_timer = *frames;
                self.cmd_index += 1;
            }
            TextCmd::Clear => {
                self.clear_text.start();
                self.chars_revealed = 0;
                self.cmd_index += 1;
            }
            TextCmd::Reset => {
                self.cmd_index = 0;
                self.text_x = 0.0;
                self.text_y = 0.0;
                self.line_start_x = 0.0;
                self.line_start_y = 0.0;
                self.chars_revealed = 0;
                self.text_speed = 0;
                self.wait_timer = 0;
                self.visible_lines.clear();
                self.clear_text.reset();
            }
            TextCmd::Text(text) => {
                self.reveal_text(text);
            }
        }
    }

    fn step_picture_cycle(&mut self) {
        if self.pic_counter > 0 {
            self.pic_counter -= 1;
            if self.pic_counter > 0 {
                return;
            }
        }

        match self.pic_chose {
            0 => {
                self.picture_stage = PictureStage::Logo;
                self.pic_chose = 1;
                self.pic_counter = PIC_LOGO_FRAMES;
            }
            1 => {
                self.picture_stage = PictureStage::LogoWithCase;
                self.pic_chose = 2;
                self.pic_counter = PIC_CASE_FRAMES;
            }
            _ => {
                self.picture_stage = PictureStage::IntroPicture;
                self.pic_chose = 0;
                self.pic_counter = PIC_INTRO_FRAMES;
            }
        }
    }

    fn reveal_text(&mut self, text: &'static str) {
        if self.chars_revealed == 0 {
            self.line_start_x = self.text_x;
            self.line_start_y = self.text_y;
        }

        if self.text_speed > 0 {
            self.text_speed -= 1;
            return;
        }
        self.text_speed = TEXT_CHAR_DELAY.saturating_sub(1);

        let bytes = text.as_bytes();
        while self.chars_revealed < bytes.len() {
            self.chars_revealed += 1;
            if bytes[self.chars_revealed - 1] != b' ' {
                break;
            }
        }

        if self.chars_revealed >= bytes.len() {
            self.visible_lines
                .push((self.line_start_x, self.line_start_y, text.to_string()));
            self.text_x += measure_text_advance(text);
            self.chars_revealed = 0;
            self.cmd_index += 1;
        }
    }

    pub(crate) fn draw(&self, assets: &IntroAssets) {
        match self.phase {
            IntroPhase::Presents => self.draw_presents(assets),
            IntroPhase::ImageCycle => self.draw_image_cycle(assets),
        }
    }

    fn draw_presents(&self, assets: &IntroAssets) {
        if let Some(ref layers) = assets.presents {
            let (src_y, src_h) = if self.presents_second_image {
                (PRESENTS_SRC_SECOND_Y, PRESENTS_SRC_SECOND_H)
            } else {
                (PRESENTS_SRC_FIRST_Y, PRESENTS_SRC_FIRST_H)
            };

            let available_w = (layers.dark.width() - PRESENTS_SRC_X).max(0.0);
            let available_h = (layers.dark.height() - src_y).max(0.0);
            let draw_w = available_w;
            let draw_h = available_h.min(src_h);
            if draw_w > 0.0 && draw_h > 0.0 {
                draw_tone_layers(
                    layers,
                    PRESENTS_X,
                    PRESENTS_Y,
                    Some(Rect::new(PRESENTS_SRC_X, src_y, draw_w, draw_h)),
                    self.font_colors,
                );
            }
        } else if self.presents_second_image
            && let Some(ref tex) = assets.shadowfighter
        {
            draw_texture(tex, PRESENTS_X, PRESENTS_Y, WHITE);
        }
    }

    fn draw_image_cycle(&self, assets: &IntroAssets) {
        match self.picture_stage {
            PictureStage::None => {}
            PictureStage::Logo => {
                if let Some(ref tex) = assets.logo {
                    draw_texture(tex, LOGO_X, LOGO_Y, WHITE);
                }
            }
            PictureStage::LogoWithCase => {
                if let Some(ref tex) = assets.logo {
                    draw_texture(tex, LOGO_X, LOGO_Y, WHITE);
                }
                if let Some(ref tex) = assets.minicase {
                    draw_texture_ex(
                        tex,
                        MINICASE_X,
                        MINICASE_Y,
                        WHITE,
                        DrawTextureParams {
                            source: Some(Rect::new(
                                MINICASE_SRC_X,
                                MINICASE_SRC_Y,
                                MINICASE_SRC_W,
                                MINICASE_SRC_H,
                            )),
                            ..Default::default()
                        },
                    );
                }
            }
            PictureStage::IntroPicture => {
                if let Some(ref tex) = assets.intro_pic {
                    draw_texture(tex, INTROPICTURE_X, INTROPICTURE_Y, WHITE);
                }
            }
        }

        if let Some(ref font) = assets.font {
            for (x, y, text) in &self.visible_lines {
                draw_bitmap_text(font, text, *x, *y, self.font_colors);
            }

            if !self.clear_text.active
                && self.wait_timer == 0
                && let Some(TextCmd::Text(text)) = INTRO_SCRIPT.get(self.cmd_index)
            {
                let revealed_len = self.chars_revealed.min(text.len());
                if revealed_len > 0 {
                    let revealed = &text[..revealed_len];
                    draw_bitmap_text(
                        font,
                        revealed,
                        self.line_start_x,
                        self.line_start_y,
                        self.font_colors,
                    );
                }
            }
        }

        self.clear_text.draw();
    }
}

fn draw_bitmap_text(font: &FontLayers, text: &str, mut x: f32, y: f32, colors: FontColors) {
    for byte in text.bytes() {
        let idx = byte.wrapping_sub(FONT_ASCII_START) as usize;
        if idx < FONT_WIDTHS.len() {
            if idx == 0 {
                x += 3.0;
                continue;
            }

            let src_x = idx as f32 * FONT_CELL_W;
            let params = DrawTextureParams {
                source: Some(Rect::new(src_x, 0.0, FONT_CELL_W, FONT_CELL_H)),
                ..Default::default()
            };

            draw_texture_ex(
                &font.dark,
                x,
                y,
                colors.dark,
                DrawTextureParams {
                    source: params.source,
                    ..Default::default()
                },
            );
            draw_texture_ex(
                &font.mid,
                x,
                y,
                colors.mid,
                DrawTextureParams {
                    source: params.source,
                    ..Default::default()
                },
            );
            draw_texture_ex(&font.bright, x, y, colors.bright, params);

            x += FONT_WIDTHS[idx] as f32;
        } else {
            x += 3.0;
        }
    }
}

fn measure_text_advance(text: &str) -> f32 {
    let mut x = 0.0;
    for byte in text.bytes() {
        let idx = byte.wrapping_sub(FONT_ASCII_START) as usize;
        if idx < FONT_WIDTHS.len() {
            if idx == 0 {
                x += 3.0;
            } else {
                x += FONT_WIDTHS[idx] as f32;
            }
        } else {
            x += 3.0;
        }
    }
    x
}

fn amiga_12bit_to_color(rgb12: u16) -> Color {
    let r = ((rgb12 >> 8) & 0xF) as u8;
    let g = ((rgb12 >> 4) & 0xF) as u8;
    let b = (rgb12 & 0xF) as u8;
    Color::from_rgba(r * 17, g * 17, b * 17, 255)
}

fn draw_tone_layers(
    layers: &PresentsLayers,
    x: f32,
    y: f32,
    source: Option<Rect>,
    colors: FontColors,
) {
    draw_texture_ex(
        &layers.dark,
        x,
        y,
        colors.dark,
        DrawTextureParams {
            source,
            ..Default::default()
        },
    );
    draw_texture_ex(
        &layers.mid,
        x,
        y,
        colors.mid,
        DrawTextureParams {
            source,
            ..Default::default()
        },
    );
    draw_texture_ex(
        &layers.bright,
        x,
        y,
        colors.bright,
        DrawTextureParams {
            source,
            ..Default::default()
        },
    );
}

pub(crate) struct FontLayers {
    bright: Texture2D,
    mid: Texture2D,
    dark: Texture2D,
}

pub(crate) struct PresentsLayers {
    bright: Texture2D,
    mid: Texture2D,
    dark: Texture2D,
}

pub(crate) struct IntroAssets {
    pub(crate) presents: Option<PresentsLayers>,
    pub(crate) shadowfighter: Option<Texture2D>,
    pub(crate) logo: Option<Texture2D>,
    pub(crate) minicase: Option<Texture2D>,
    pub(crate) intro_pic: Option<Texture2D>,
    pub(crate) gameover: Option<Texture2D>,
    pub(crate) outro_pic: Option<Texture2D>,
    pub(crate) font: Option<FontLayers>,
}

impl IntroAssets {
    pub(crate) fn load() -> Self {
        Self {
            presents: Self::load_presents(),
            shadowfighter: Self::load_tex("pics/Shadowfighter.png"),
            logo: Self::load_tex("pics/BountyHunterLogo.png"),
            minicase: Self::load_tex("pics/MiniCase.png"),
            intro_pic: Self::load_tex("pics/IntroPIcture.png"),
            gameover: Self::load_tex("pics/gamover.png"),
            outro_pic: Self::load_tex("pics/OutroPic.png"),
            font: Self::load_font(),
        }
    }

    fn load_presents() -> Option<PresentsLayers> {
        let img = crate::assets::load_image("pics/presents.png").ok()?;
        let (w, h) = (img.width() as u16, img.height() as u16);

        let mut bright = Image::gen_image_color(w, h, Color::new(0.0, 0.0, 0.0, 0.0));
        let mut mid = Image::gen_image_color(w, h, Color::new(0.0, 0.0, 0.0, 0.0));
        let mut dark = Image::gen_image_color(w, h, Color::new(0.0, 0.0, 0.0, 0.0));

        for y in 0..img.height() as u32 {
            for x in 0..img.width() as u32 {
                let p = img.get_pixel(x, y);
                if p.a <= 0.0 {
                    continue;
                }

                let r = (p.r * 255.0).round() as u8;
                let g = (p.g * 255.0).round() as u8;
                let b = (p.b * 255.0).round() as u8;

                if r >= 230 && g >= 230 && b >= 230 {
                    bright.set_pixel(x, y, WHITE);
                } else if r >= 90 && g >= 100 && b >= 120 {
                    mid.set_pixel(x, y, WHITE);
                } else {
                    dark.set_pixel(x, y, WHITE);
                }
            }
        }

        let t_bright = Texture2D::from_image(&bright);
        t_bright.set_filter(FilterMode::Nearest);
        let t_mid = Texture2D::from_image(&mid);
        t_mid.set_filter(FilterMode::Nearest);
        let t_dark = Texture2D::from_image(&dark);
        t_dark.set_filter(FilterMode::Nearest);

        Some(PresentsLayers {
            bright: t_bright,
            mid: t_mid,
            dark: t_dark,
        })
    }

    fn load_font() -> Option<FontLayers> {
        let img = crate::assets::load_image("pics/newfont.png").ok()?;
        let (w, h) = (img.width() as u16, img.height() as u16);

        let mut bright = Image::gen_image_color(w, h, Color::new(0.0, 0.0, 0.0, 0.0));
        let mut mid = Image::gen_image_color(w, h, Color::new(0.0, 0.0, 0.0, 0.0));
        let mut dark = Image::gen_image_color(w, h, Color::new(0.0, 0.0, 0.0, 0.0));

        for y in 0..img.height() as u32 {
            for x in 0..img.width() as u32 {
                let p = img.get_pixel(x, y);
                let v = (p.r * 255.0) as u8;
                if v >= 250 {
                    bright.set_pixel(x, y, WHITE);
                } else if v >= 140 {
                    mid.set_pixel(x, y, WHITE);
                } else if v >= 40 {
                    dark.set_pixel(x, y, WHITE);
                }
            }
        }

        let t_bright = Texture2D::from_image(&bright);
        t_bright.set_filter(FilterMode::Nearest);
        let t_mid = Texture2D::from_image(&mid);
        t_mid.set_filter(FilterMode::Nearest);
        let t_dark = Texture2D::from_image(&dark);
        t_dark.set_filter(FilterMode::Nearest);

        Some(FontLayers {
            bright: t_bright,
            mid: t_mid,
            dark: t_dark,
        })
    }

    fn load_tex(path: &str) -> Option<Texture2D> {
        crate::assets::load_texture(path)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn skipping_the_credits_and_starting_require_separate_presses() {
        for skip in [KeyCode::Space, KeyCode::Enter, KeyCode::KpEnter] {
            for start in [
                KeyCode::Space,
                KeyCode::Enter,
                KeyCode::KpEnter,
                KeyCode::LeftControl,
                KeyCode::RightControl,
            ] {
                let mut intro = IntroState::new();
                assert!(!intro.update(Some(KeyCode::LeftControl)));
                assert_eq!(intro.phase, IntroPhase::Presents);
                assert!(!intro.update(Some(skip)));
                assert_eq!(intro.phase, IntroPhase::ImageCycle);
                assert!(!intro.update(None));
                assert!(intro.update(Some(start)));
            }
        }
    }
}
