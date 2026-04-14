/// Game state machine matching the original's flow:
/// Intro → Playing → GameOver → Intro (loop)
///                  → Exit → Outro → Intro
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(crate) enum GameState {
    /// Title/intro screen. Press fire to start.
    Intro,
    /// Active gameplay.
    Playing,
    /// Player lost all lives. Shows "GAME OVER", press fire to restart.
    GameOver,
    /// Level completed (Exit enemy triggered). Shows outro image.
    Outro,
}
