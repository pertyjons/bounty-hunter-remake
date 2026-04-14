use macroquad::prelude::*;

use crate::types::{FirePower, GAME_HEIGHT, GAME_WIDTH, Lives, MAX_FIREPOWER, MAX_LIVES, Score};

/// Height of the HUD bar in pixels.
const HUD_HEIGHT: u32 = 18;

/// Gap between play area and HUD (pixels).
const HUD_GAP: u32 = 1;

/// Y position of the HUD in game coordinates (below the 200px play area).
const HUD_Y: f32 = (GAME_HEIGHT + HUD_GAP) as f32;

/// Digit font: each character is 9px wide, 8px tall in the sprite sheet.
const DIGIT_WIDTH: f32 = 9.0;
const DIGIT_HEIGHT: f32 = 8.0;

/// Number of digits displayed for score and time.
const NUM_DIGITS: u32 = 5;

/// HUD element positions (x, y) relative to game coordinates.
/// Derived from assembly offsets into InfoFrame2 (40 bytes/row).
const POINTS_X: f32 = 40.0;
const POINTS_Y: f32 = HUD_Y + 2.0;

const TIME_X: f32 = 144.0;
const TIME_Y: f32 = HUD_Y + 10.0;

const LIVES_X: f32 = 40.0;
const LIVES_Y: f32 = HUD_Y + 10.0;

const FIREBAR_X: f32 = 144.0;
const FIREBAR_Y: f32 = HUD_Y + 3.0;
const FIREBAR_MAX_WIDTH: f32 = 63.0;

/// Index of the heart character in the digit font sprite sheet.
const HEART_CHAR: u32 = 10;

/// Game state visible to the HUD.
pub(crate) struct HudState {
    pub(crate) score: Score,
    pub(crate) lives: Lives,
    pub(crate) time: u32,
    pub(crate) firepower: FirePower,
}

impl Default for HudState {
    fn default() -> Self {
        Self {
            score: Score(0),
            lives: Lives(3),
            time: 30000,
            firepower: FirePower(MAX_FIREPOWER),
        }
    }
}

pub(crate) struct Hud {
    background: Texture2D,
    digits: Texture2D,
}

impl Hud {
    pub(crate) fn load() -> Result<Self, String> {
        let background = crate::assets::load_texture("pics/Scoreboard.png")
            .ok_or("Failed to load HUD background")?;
        let digits =
            crate::assets::load_texture("pics/points.png").ok_or("Failed to load digit font")?;

        Ok(Self { background, digits })
    }

    pub(crate) fn draw(&self, state: &HudState) {
        // Draw scoreboard background
        draw_texture_ex(
            &self.background,
            0.0,
            HUD_Y,
            WHITE,
            DrawTextureParams {
                dest_size: Some(vec2(GAME_WIDTH as f32, HUD_HEIGHT as f32)),
                ..Default::default()
            },
        );

        // Draw score (5 digits)
        self.draw_number(state.score.0, POINTS_X, POINTS_Y);

        // Draw time (5 digits)
        self.draw_number(state.time, TIME_X, TIME_Y);

        // Draw firepower bar
        self.draw_firebar(state.firepower);

        // Draw lives as hearts
        self.draw_lives(state.lives);
    }

    fn draw_number(&self, value: u32, x: f32, y: f32) {
        let mut remaining = value;
        for i in (0..NUM_DIGITS).rev() {
            let digit = remaining % 10;
            remaining /= 10;
            let char_x = x + i as f32 * DIGIT_WIDTH;
            self.draw_digit_char(digit, char_x, y);
        }
    }

    fn draw_digit_char(&self, char_index: u32, x: f32, y: f32) {
        let src_y = char_index as f32 * DIGIT_HEIGHT;
        draw_texture_ex(
            &self.digits,
            x,
            y,
            WHITE,
            DrawTextureParams {
                source: Some(Rect::new(0.0, src_y, DIGIT_WIDTH, DIGIT_HEIGHT)),
                ..Default::default()
            },
        );
    }

    fn draw_firebar(&self, firepower: FirePower) {
        let ratio = firepower.0.min(MAX_FIREPOWER) as f32 / MAX_FIREPOWER as f32;
        let filled_width = FIREBAR_MAX_WIDTH * ratio;
        let empty_width = FIREBAR_MAX_WIDTH - filled_width;

        // Copper gradient colors per scanline (symmetric: dark -> bright -> dark)
        // Filled part = blue gradient, empty part = red gradient
        let bar_colors_blue: [Color; 5] = [
            Color::from_hex(0x0022ff),
            Color::from_hex(0x0044ff),
            Color::from_hex(0x0066ff),
            Color::from_hex(0x0044ff),
            Color::from_hex(0x0022ff),
        ];
        let bar_colors_red: [Color; 5] = [
            Color::from_hex(0xff2222),
            Color::from_hex(0xff4444),
            Color::from_hex(0xff6666),
            Color::from_hex(0xff4444),
            Color::from_hex(0xff2222),
        ];

        for (i, (blue, red)) in bar_colors_blue.iter().zip(&bar_colors_red).enumerate() {
            let y = FIREBAR_Y + i as f32;

            // Filled portion (blue)
            if filled_width > 0.0 {
                draw_rectangle(FIREBAR_X, y, filled_width, 1.0, *blue);
            }

            // Empty portion (red)
            if empty_width > 0.0 {
                draw_rectangle(FIREBAR_X + filled_width, y, empty_width, 1.0, *red);
            }
        }
    }

    fn draw_lives(&self, lives: Lives) {
        for i in 0..lives.0.min(MAX_LIVES) {
            let x = LIVES_X + i as f32 * DIGIT_WIDTH;
            self.draw_digit_char(HEART_CHAR, x, LIVES_Y);
        }
    }
}
