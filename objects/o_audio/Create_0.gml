wp_init();
if(instance_number(o_audio)>1){instance_destroy();exit;}
persistent=true;last_play={};music_voice=audio_play_sound(snd_ambience,-10,true);
battle_level=0;boss_level=0;menu_level=1;
menu_voice=audio_play_sound(snd_menu,-10,true);boss_voice=audio_play_sound(snd_colossus,-10,true);audio_sound_gain(boss_voice,0,0);audio_sound_gain(menu_voice,0,0);
battle_voice=audio_play_sound(snd_battle,-10,true);audio_sound_gain(battle_voice,0,0);
wp_audio_apply();
