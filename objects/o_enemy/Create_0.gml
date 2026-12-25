wp_init();enemy_kind=clamp(enemy_kind,0,array_length(global.enemies)-1);
// Strength follows the wave plus the chapter offset and the HP multiplier of the rules (both neutral in standard survival).
var _def=global.enemies[enemy_kind];
max_hp=wp_enemy_hp(enemy_kind,instance_exists(o_game)?wp_wave_eff(o_game.wave):1);hp=max_hp;
move_speed=_def.speed;reward=round(_def.reward*global.rules.reward);breach_damage=_def.breach;
path_i=0;progress=0;slow_t=0;slow_factor=1;hit_flash=0;walk_time=0;face=1;spawn_t=0;image_speed=0;
// 1.5 states: frozen or stunned, cursed, inside a blizzard, heal and phase clocks, second phase of the Colossus.
freeze_t=0;curse_t=0;aura_t=0;heal_t=2.2;phase_t=0;enraged=false;
sprite_index=_def.sprite;depth=-y;
uid=instance_exists(o_game)?o_game.next_uid++:1;
