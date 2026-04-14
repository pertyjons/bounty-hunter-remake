use macroquad::prelude::*;

/// Abstracted input state for the current frame.
pub(crate) struct InputState {
    pub(crate) left: bool,
    pub(crate) right: bool,
    #[allow(dead_code)]
    pub(crate) up: bool,
    pub(crate) down: bool,
    pub(crate) jump: bool,
    pub(crate) fire: bool,
}

impl InputState {
    pub(crate) fn poll() -> Self {
        Self {
            left: is_key_down(KeyCode::Left),
            right: is_key_down(KeyCode::Right),
            up: is_key_down(KeyCode::Up),
            down: is_key_down(KeyCode::Down),
            jump: is_key_down(KeyCode::Space),
            fire: is_key_down(KeyCode::LeftControl) || is_key_down(KeyCode::RightControl),
        }
    }
}
