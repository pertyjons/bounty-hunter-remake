mod assets;
mod audio;
mod cli;
mod collision;
mod combat;
mod debug;
mod effects;
mod enemy;
mod hud;
mod input;
mod intro;
mod level;
mod player;
mod renderer;
mod sprites;
mod states;
mod types;

use macroquad::prelude::*;

use audio::AudioEngine;
use collision::{ScreenCollision, TileCollisionData};
use hud::{Hud, HudState};
use input::InputState;
use level::Level;
use player::{Player, PlayerSprites};
use states::GameState;
use types::{
    FRAMEBUFFER_HEIGHT, GAME_HEIGHT, GAME_WIDTH, MAX_LIVES, MusicId, MusicStartPos, TARGET_FPS,
    WINDOW_SCALE,
};

/// Screen transition thresholds (from MissionAD40+.asm TestNextScreen, line 1002).
const TRANSITION_RIGHT_X: i32 = 320 - 6;
const TRANSITION_LEFT_X: i32 = 0 - 10;
const TRANSITION_UP_Y: i32 = 0 - 21;
const TRANSITION_DOWN_Y: i32 = 200 - 21;

const ENTER_FROM_LEFT_X: i32 = 0;
const ENTER_FROM_RIGHT_X: i32 = 320 - 16;
const ENTER_FROM_BOTTOM_DY: i32 = 200 - 1;
const ENTER_FROM_TOP_DY: i32 = -(200 - 2);

fn window_conf() -> Conf {
    let args = cli::parse();
    let default_w = (GAME_WIDTH * WINDOW_SCALE) as i32;
    let default_h = (FRAMEBUFFER_HEIGHT * WINDOW_SCALE) as i32;
    Conf {
        window_title: "Bounty Hunter".to_string(),
        window_width: args.width.map_or(default_w, |w| w as i32),
        window_height: args.height.map_or(default_h, |h| h as i32),
        fullscreen: args.fullscreen,
        window_resizable: true,
        ..Default::default()
    }
}

async fn run() -> Result<(), String> {
    let fb_w = GAME_WIDTH as f32;
    let fb_h = FRAMEBUFFER_HEIGHT as f32;

    let render_target = render_target(GAME_WIDTH, FRAMEBUFFER_HEIGHT);
    render_target.texture.set_filter(FilterMode::Nearest);

    // Load all assets
    let tileset_image = assets::load_image("level1/background1.png")?;
    let tileset = Texture2D::from_image(&tileset_image);
    tileset.set_filter(FilterMode::Nearest);
    let tile_collision = TileCollisionData::from_tileset(&tileset_image);

    let hud = Hud::load()?;
    let cli_args = cli::parse();
    let audio = AudioEngine::new(cli_args.audio_device.as_deref()).await;
    let player_sprites = PlayerSprites::load()?;
    let level = Level::load_level1()?;
    let enemy_data = enemy::load_enemy_data("levels/level1/screens.ron")?;
    let sprite_names: Vec<String> = enemy_data
        .screens
        .values()
        .flat_map(|s| s.enemies.iter().map(|e| e.sprite.clone()))
        .collect();
    let sprite_cache = sprites::SpriteCache::load(&sprite_names)?;
    let fire_sprites = effects::FireSprites::load()?;
    let explosion_tex = assets::load_texture("sprites/explosion.png");
    let wall_explosion_tex = assets::load_texture("sprites/wall_explosion.png");

    // Load intro/outro/gameover assets
    let intro_assets = intro::IntroAssets::load();
    let mut intro_state = intro::IntroState::new();

    // Game state
    let mut state = GameState::Intro;
    audio.play_music(MusicId::Intromus, MusicStartPos(0));
    let mut hud_state = HudState::default();
    let mut current_screen = level.start_screen;
    let mut player = Player::new(level.start_x, level.start_y);
    let mut debug_collision = false;
    let mut invulnerable: u16 = 0;
    let mut fire = effects::FireProjectile::new();
    let mut player_fire_pose = false;
    let mut explosions: Vec<effects::Explosion> = Vec::new();
    let mut enemies = spawn_enemies(&enemy_data, current_screen);
    let mut prev_screen = current_screen;
    let mut state_timer: u32 = 0;

    // Fixed timestep accumulator: run game logic at exactly 50 FPS (PAL timing).
    // Rendering happens every frame, but game ticks only when enough time has accumulated.
    let tick_duration = 1.0 / TARGET_FPS as f64;
    let mut accumulator: f64 = 0.0;

    loop {
        let input = InputState::poll();

        if is_key_pressed(KeyCode::Escape) {
            break;
        }

        // Toggle debug overlay
        if is_key_pressed(KeyCode::F12) {
            debug_collision = !debug_collision;
        }

        // Audio mute toggles
        if is_key_pressed(KeyCode::F4) {
            audio.toggle_music_mute();
        }
        if is_key_pressed(KeyCode::F5) {
            audio.toggle_sfx_mute();
        }

        // Accumulate real time, cap to avoid spiral of death
        accumulator = (accumulator + get_frame_time() as f64).min(tick_duration * 3.0);

        // Run game logic ticks at fixed 50 FPS rate
        while accumulator >= tick_duration {
            accumulator -= tick_duration;
            audio.tick();

            // --- State machine ---
            match state {
                GameState::Intro => {
                    let start_game = intro_state.update(input.fire);
                    if start_game {
                        state = GameState::Playing;
                        hud_state = HudState::default();
                        current_screen = level.start_screen;
                        player = Player::new(level.start_x, level.start_y);
                        invulnerable = 0;
                        fire.deactivate();
                        player_fire_pose = false;
                        explosions.clear();
                        enemies = spawn_enemies(&enemy_data, current_screen);
                        prev_screen = current_screen;
                        audio.play_music(MusicId::Level1, MusicStartPos(0));
                    }
                }

                GameState::Playing => {
                    // Debug screen navigation
                    if is_key_pressed(KeyCode::F1) && current_screen > 0 {
                        current_screen -= 1;
                    }
                    if is_key_pressed(KeyCode::F2) && current_screen < level.screens.len() - 1 {
                        current_screen += 1;
                    }

                    // Cheat: F3 grants an extra life (capped at MAX_LIVES).
                    if is_key_pressed(KeyCode::F3) {
                        hud_state.lives.0 = hud_state.lives.0.saturating_add(1).min(MAX_LIVES);
                    }

                    // ASM frame order (lines 171-183):
                    // 1. GetJoystick (input + player movement)
                    // 2. TestMark (ground check — inside player.update)
                    // 3. TestWalls (wall check — inside player.update)
                    // 4. TestJumpFall (vertical movement — inside player.update)
                    // 5. TestCollision (player-enemy collision)
                    // 6. TestShoot (fire system)
                    // 7. MoveEnemies (enemy AI + animation)

                    let screen_collision =
                        ScreenCollision::new(&level.screens[current_screen], &tile_collision);

                    // 1-4. Player input + movement + collision with terrain
                    player.update(&input, &screen_collision, &player_sprites, &audio);

                    // GetJoystick/MoveGubbe parity: fire pose uses Fire flag state before TestShoot.
                    player_fire_pose = fire.active || (input.fire && hud_state.firepower.0 >= 2);

                    // 5. Player-enemy collision (pixel-perfect, first match only)
                    let walk_images = player_sprites.walk_images();
                    let fire_images = player_sprites.fire_images();
                    let duck_images = player_sprites.duck_images();
                    let col_result = combat::check_collisions(
                        &player,
                        &mut enemies,
                        invulnerable,
                        hud_state.lives,
                        &sprite_cache,
                        walk_images,
                        fire_images,
                        duck_images,
                        player_fire_pose,
                        &audio,
                    );
                    let mut gs = combat::GameState {
                        player: &mut player,
                        score: &mut hud_state.score,
                        lives: &mut hud_state.lives,
                        invulnerable,
                        start_x: level.start_x,
                        start_y: level.start_y,
                    };
                    invulnerable = combat::apply_collision_result(&col_result, &mut gs);

                    if let Some((ex, ey)) = col_result.player_explosion {
                        explosions.push(effects::Explosion::large(ex, ey));
                    }

                    if col_result.clear_fall {
                        player.clear_fall();
                    }
                    invulnerable = invulnerable.saturating_sub(1);

                    // 6. Fire system (wall first, then enemies — ASM order)
                    effects::update_fire(
                        input.fire,
                        &player,
                        &mut fire,
                        &mut hud_state.firepower,
                        &audio,
                    );
                    fire.update();
                    let new_explosions = effects::process_fire_collisions(
                        &mut fire,
                        &mut enemies,
                        &screen_collision,
                        &mut hud_state.score,
                        &fire_sprites,
                        &sprite_cache,
                        &audio,
                    );
                    explosions.extend(new_explosions);

                    // 7. Enemy AI + animation (after collision checks)
                    for e in &mut enemies {
                        e.update();
                    }

                    for exp in &mut explosions {
                        exp.update();
                    }
                    explosions.retain(|e| e.is_active());

                    // ASM Misc (MissionAD40+.asm line 246): decrement Time each frame until zero.
                    if hud_state.time > 0 {
                        hud_state.time -= 1;
                    }

                    // 5. Screen transitions
                    if player.x >= TRANSITION_RIGHT_X && level.can_go_right(current_screen) {
                        current_screen += 1;
                        player.x = ENTER_FROM_LEFT_X;
                    } else if player.x <= TRANSITION_LEFT_X && level.can_go_left(current_screen) {
                        current_screen -= 1;
                        player.x = ENTER_FROM_RIGHT_X;
                    } else if player.y <= TRANSITION_UP_Y && level.can_go_up(current_screen) {
                        current_screen -= level.x_size;
                        player.y += ENTER_FROM_BOTTOM_DY;
                    } else if player.y >= TRANSITION_DOWN_Y && level.can_go_down(current_screen) {
                        current_screen += level.x_size;
                        player.y += ENTER_FROM_TOP_DY;
                    }

                    if current_screen != prev_screen {
                        enemies = spawn_enemies(&enemy_data, current_screen);
                        fire.deactivate();
                        player_fire_pose = false;
                        explosions.clear();
                        prev_screen = current_screen;
                    }

                    // 6. State transitions
                    if col_result.game_over {
                        state = GameState::GameOver;
                        state_timer = 0;
                        audio.play_music(MusicId::Intromus, MusicStartPos(44));
                    }
                    if col_result.trigger_exit {
                        state = GameState::Outro;
                        state_timer = 0;
                        audio.play_music(MusicId::Outro, MusicStartPos(0));
                    }
                }

                GameState::GameOver => {
                    state_timer += 1;
                    if state_timer > 60 && (input.fire || input.jump) {
                        state = GameState::Intro;
                        intro_state.reset();
                        state_timer = 0;
                        audio.play_music(MusicId::Intromus, MusicStartPos(0));
                    }
                }

                GameState::Outro => {
                    state_timer += 1;
                    if state_timer > 60 && (input.fire || input.jump) {
                        state = GameState::Intro;
                        intro_state.reset();
                        state_timer = 0;
                        audio.play_music(MusicId::Intromus, MusicStartPos(0));
                    }
                }
            }
        } // end while accumulator >= tick_duration

        // --- Rendering (runs every display frame, independent of game tick rate) ---
        set_camera(&Camera2D {
            render_target: Some(render_target.clone()),
            zoom: vec2(2.0 / fb_w, 2.0 / fb_h),
            target: vec2(fb_w / 2.0, fb_h / 2.0),
            ..Default::default()
        });

        clear_background(BLACK);

        match state {
            GameState::Intro => {
                intro_state.draw(&intro_assets);
            }

            GameState::Playing => {
                renderer::draw_tilemap(&tileset, &level.screens[current_screen]);
                renderer::draw_enemies(&enemies, &sprite_cache);
                effects::draw_fire(&fire, &fire_sprites);
                effects::draw_explosions(
                    &explosions,
                    explosion_tex.as_ref(),
                    wall_explosion_tex.as_ref(),
                );

                let show_player = invulnerable == 0 || invulnerable % 4 < 2;
                if show_player {
                    player_sprites.draw(&player, player_fire_pose);
                }

                if debug_collision {
                    let screen_collision =
                        ScreenCollision::new(&level.screens[current_screen], &tile_collision);
                    debug::draw_collision_overlay(
                        &screen_collision,
                        &player,
                        &player_sprites,
                        &enemies,
                        &fire,
                    );
                }
                hud.draw(&hud_state);
            }

            GameState::GameOver => {
                renderer::draw_tilemap(&tileset, &level.screens[current_screen]);
                draw_rectangle(0.0, 0.0, 320.0, 200.0, Color::new(0.0, 0.0, 0.0, 0.6));
                if let Some(ref tex) = intro_assets.gameover {
                    let x = (GAME_WIDTH as f32 - tex.width()) / 2.0;
                    let y = (GAME_HEIGHT as f32 - tex.height()) / 2.0;
                    draw_texture(tex, x, y, WHITE);
                }
                hud.draw(&hud_state);
            }

            GameState::Outro => {
                if let Some(ref tex) = intro_assets.outro_pic {
                    let y = (GAME_HEIGHT as f32 - tex.height()) / 2.0;
                    draw_texture(tex, 0.0, y, WHITE);
                }
                if state_timer % 40 < 25 {
                    let text = "CONGRATULATIONS!";
                    let w = text.len() as f32 * 5.0;
                    draw_text(text, (GAME_WIDTH as f32 - w) / 2.0, 195.0, 10.0, WHITE);
                }
            }
        }

        // Scale render target to screen
        set_default_camera();
        clear_background(BLACK);

        let screen_w = screen_width();
        let screen_h = screen_height();
        let scale = (screen_w / fb_w).min(screen_h / fb_h).floor().max(1.0);
        let dst_w = fb_w * scale;
        let dst_h = fb_h * scale;
        let offset_x = (screen_w - dst_w) / 2.0;
        let offset_y = (screen_h - dst_h) / 2.0;

        draw_texture_ex(
            &render_target.texture,
            offset_x,
            offset_y,
            WHITE,
            DrawTextureParams {
                dest_size: Some(vec2(dst_w, dst_h)),
                ..Default::default()
            },
        );

        next_frame().await;
    }

    Ok(())
}

/// Create runtime enemy instances for a screen.
fn spawn_enemies(data: &enemy::LevelEnemyData, screen_index: usize) -> Vec<enemy::Enemy> {
    let screen_num = (screen_index + 1) as u32;
    if let Some(screen_data) = data.screens.get(&screen_num) {
        screen_data
            .enemies
            .iter()
            .map(|def| enemy::Enemy::from_def(def.clone()))
            .collect()
    } else {
        Vec::new()
    }
}

#[macroquad::main(window_conf)]
async fn main() {
    if let Err(e) = run().await {
        eprintln!("Fatal error: {e}");
        std::process::exit(1);
    }
}
