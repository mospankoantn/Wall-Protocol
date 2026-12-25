function wp_sound(_sound,_volume=1,_pitch_var=0) {
    if (global.sfx_volume<=0 || !instance_exists(o_audio)) return;
    // Limit overlapping repetitive sounds without muting other sound categories.
    var _key=string(_sound);
    if(variable_struct_exists(o_audio.last_play,_key) && global.ui_time-o_audio.last_play[$ _key]<0.045) return;
    o_audio.last_play[$ _key]=global.ui_time;
    var _voice=audio_play_sound(_sound,0,false);
    if(_voice<0)return;   // every audio channel is busy
    audio_sound_gain(_voice,global.sfx_volume*_volume,0);
    // Small random pitch shifts keep repeated combat sounds from sounding mechanical.
    if(_pitch_var>0)audio_sound_pitch(_voice,1+random_range(-_pitch_var,_pitch_var));
}
function wp_audio_apply() {
    if(instance_exists(o_audio) && o_audio.music_voice!=-1) audio_sound_gain(o_audio.music_voice,global.music_volume,180);
}
// Adaptive score, called every frame from o_app. The menu has its own theme; in a battle the drums (snd_battle) join the
// ambience while a wave is running and the third layer (snd_colossus) while the Colossus is on the road.
// The three battle layers start together and their lengths match (the last one is exactly half), so they stay in time.
function wp_music_update(_dt) {
    if(!instance_exists(o_audio)||o_audio.battle_voice==-1)return;
    var _menu=room==r_menu||room==r_boot||room==r_text?1:0,_battle=0,_boss=0;
    if(instance_exists(o_game)&&instance_exists(o_wave)&&o_wave.active&&o_game.result==0) {
        _battle=o_game.wave>=global.rules.total?1:.8;
        _boss=instance_exists(o_boss)?1:0;
        if(global.page=="pause"||global.page=="options"||global.page=="language"){_battle*=.4;_boss*=.3;}
    }
    with(o_audio) {
        menu_level=wp_approach(menu_level,_menu,_dt*.8);
        battle_level=wp_approach(battle_level,_battle,_dt*(_battle>battle_level?.9:.7));
        boss_level=wp_approach(boss_level,_boss,_dt*(_boss>boss_level?1.2:.6));
        audio_sound_gain(menu_voice,global.music_volume*menu_level,0);
        audio_sound_gain(music_voice,global.music_volume*(1-menu_level)*(1-.22*battle_level),0);
        audio_sound_gain(battle_voice,global.music_volume*.9*battle_level*(1-.15*boss_level),0);
        audio_sound_gain(boss_voice,global.music_volume*.85*boss_level,0);
    }
}
function wp_approach(_value,_target,_speed) {
    _value=lerp(_value,_target,min(1,_speed));
    return abs(_value-_target)<.002?_target:_value;
}
