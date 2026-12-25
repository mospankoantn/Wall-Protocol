function wp_read_json(_file) {
    if(!file_exists(_file)) return undefined;
    var _handle=-1;
    try {
        _handle=file_text_open_read(_file);
        var _text="";
        while(!file_text_eof(_handle)) { _text+=file_text_read_string(_handle);file_text_readln(_handle);if(string_length(_text)>2000000)throw "File too large"; }
        file_text_close(_handle);_handle=-1;
        return json_parse(_text,undefined,true);
    } catch(_error) { if(_handle!=-1)file_text_close(_handle);return undefined; }
}
function wp_write_json(_file,_data) {
    var _handle=-1;
    try {
        var _tmp=_file+".tmp";
        _handle=file_text_open_write(_tmp);
        file_text_write_string(_handle,json_stringify(_data));file_text_close(_handle);_handle=-1;
        if(is_undefined(wp_read_json(_tmp))) return false;
        if(file_exists(_file)) file_delete(_file);
        file_rename(_tmp,_file);
        return file_exists(_file);
    } catch(_error) {if(_handle!=-1)file_text_close(_handle);return false;}
}
function wp_number(_value,_lo,_hi) { return is_real(_value)&&!is_nan(_value)&&!is_infinity(_value)&&_value>=_lo&&_value<=_hi; }
function wp_integer(_value,_lo,_hi) {return wp_number(_value,_lo,_hi)&&floor(_value)==_value;}
function wp_fields(_value,_names) {
    if(!is_struct(_value))return false;
    for(var _i=0;_i<array_length(_names);++_i)if(!variable_struct_exists(_value,_names[_i]))return false;
    return true;
}
function wp_settings_load() {
    var _s=wp_read_json(global.file_prefix+"settings.json");
    if(!wp_fields(_s,["version","language","music","sfx","fullscreen","effects"]))return;
    if(_s.version!=1)return;
    if(_s.language=="en"||_s.language=="uk") {global.lang=_s.language;global.language_chosen=true;}
    if(wp_number(_s.music,0,1))global.music_volume=_s.music;
    if(wp_number(_s.sfx,0,1))global.sfx_volume=_s.sfx;
    if(is_bool(_s.fullscreen))global.fullscreen=_s.fullscreen;
    if(is_bool(_s.effects))global.effects=_s.effects;
    // Records were added in 1.2; older settings files simply do not contain them.
    var _r=global.records;
    if(variable_struct_exists(_s,"best_stars")&&wp_integer(_s.best_stars,0,3))_r.stars[1]=_s.best_stars;
    if(variable_struct_exists(_s,"best_time")&&wp_number(_s.best_time,0,10000000))_r.times[1]=_s.best_time;
    // 1.5: records per difficulty, endless waves, last chosen difficulty and mode, hints and screen shake.
    if(wp_fields(_s,["records"])&&wp_fields(_s.records,["stars","times","endless"])&&is_array(_s.records.stars)&&is_array(_s.records.times)&&is_array(_s.records.endless)&&array_length(_s.records.stars)==3&&array_length(_s.records.times)==3&&array_length(_s.records.endless)==3)
        for(var _d=0;_d<3;++_d) {
            if(wp_integer(_s.records.stars[_d],0,3))_r.stars[_d]=_s.records.stars[_d];
            if(wp_number(_s.records.times[_d],0,10000000))_r.times[_d]=_s.records.times[_d];
            if(wp_integer(_s.records.endless[_d],0,999))_r.endless[_d]=_s.records.endless[_d];
        }
    if(variable_struct_exists(_s,"difficulty")&&wp_integer(_s.difficulty,0,2))global.diff_pref=_s.difficulty;
    if(variable_struct_exists(_s,"mode")&&(_s.mode==0||_s.mode==2))global.mode_pref=_s.mode;
    if(variable_struct_exists(_s,"hints")&&is_bool(_s.hints))global.hints=_s.hints;
    if(variable_struct_exists(_s,"shake")&&is_bool(_s.shake))global.shake_on=_s.shake;
}
function wp_settings_save() {
    if(!wp_write_json(global.file_prefix+"settings.json",{version:1,language:global.lang,music:global.music_volume,sfx:global.sfx_volume,fullscreen:global.fullscreen,effects:global.effects,best_stars:global.records.stars[1],best_time:global.records.times[1],records:global.records,difficulty:global.diff_pref,mode:global.mode_pref,hints:global.hints,shake:global.shake_on}))wp_notice(wp_tr("Could not save options.","Не вдалося зберегти налаштування."));
}
function wp_snapshot() {
    var _g=o_game,_w=o_wave;
    var _data={version:WP_SAVE_VERSION,mode:global.mode,chapter:global.chapter,difficulty:global.difficulty,fire_cd:_g.fire_cd,stop_cd:_g.stop_cd,stop_t:_g.stop_t,hazards:[],gold:_g.gold,hp:_g.base_hp,wave:_g.wave,kills:_g.kills,elapsed:_g.elapsed,time_scale:_g.time_scale,next_uid:_g.next_uid,route:_g.route,active:_w.active,spawn_index:_w.spawn_index,spawn_timer:_w.spawn_timer,towers:[],enemies:[],projectiles:[]};
    with(o_tower) {
        array_push(_data.towers,{pad_key:pad_key,kind:tower_kind,level:level,invested:invested,cooldown:cooldown,x:x,y:y,mode:target_mode,spec:spec,shots:shots,stun_t:stun_t});
    }
    with(o_enemy) {
        if(hp>0)array_push(_data.enemies,{uid:uid,kind:enemy_kind,x:x,y:y,hp:hp,max_hp:max_hp,path_i:path_i,progress:progress,slow_t:slow_t,slow_factor:slow_factor,freeze_t:freeze_t,curse_t:curse_t,heal_t:heal_t,phase_t:phase_t,enraged:enraged});
    }
    with(o_projectile) {
        if(instance_exists(target)&&target.hp>0)array_push(_data.projectiles,{kind:shot_kind,x:x,y:y,target_uid:target.uid,shot_power:shot_power,tower_level:tower_level,spec:shot_spec,special:special});
    }
    with(o_hazard)array_push(_data.hazards,{x:x,y:y,radius:radius,life:life,dps:dps,impact:impact,delay:delay,tick:tick});
    // The order of with() is not defined: sort by stable keys, so the same battle always gives the same file.
    array_sort(_data.towers,function(_a,_b){return _a.pad_key==_b.pad_key?0:(_a.pad_key<_b.pad_key?-1:1);});
    array_sort(_data.enemies,function(_a,_b){return sign(_a.uid-_b.uid);});
    var _place=function(_a,_b){return _a.x!=_b.x?sign(_a.x-_b.x):sign(_a.y-_b.y);};
    array_sort(_data.projectiles,_place);array_sort(_data.hazards,_place);
    return _data;
}
// Save format 3 (1.4) adds mode, chapter and an optional meta block. Version 2 files (1.1-1.3) are always survival.
function wp_save_mode(_s) { return variable_struct_exists(_s,"mode")?_s.mode:0; }
function wp_save_chapter(_s) { return variable_struct_exists(_s,"chapter")?_s.chapter:0; }
// Format 4 (1.5) adds the difficulty, abilities, burning ground, tower paths and new enemy states; older files are standard runs.
function wp_save_difficulty(_s) { return variable_struct_exists(_s,"difficulty")?_s.difficulty:1; }
function wp_opt(_s,_name,_default) { return variable_struct_exists(_s,_name)?_s[$ _name]:_default; }
function wp_save_stamp(_s) { return (variable_struct_exists(_s,"meta")&&is_struct(_s.meta)&&variable_struct_exists(_s.meta,"stamp")&&is_real(_s.meta.stamp))?_s.meta.stamp:0; }
function wp_validate_save(_s) {
    if(!wp_fields(_s,["version","gold","hp","wave","kills","elapsed","time_scale","next_uid","route","active","spawn_index","spawn_timer","towers","enemies","projectiles"]))return false;
    if(!wp_integer(_s.version,2,WP_SAVE_VERSION))return false;
    if(_s.version>=3&&!wp_fields(_s,["mode","chapter"]))return false;
    var _v4=_s.version>=4;
    if(_v4&&(!wp_fields(_s,["difficulty","fire_cd","stop_cd","stop_t","hazards"])||!wp_number(_s.fire_cd,0,600)||!wp_number(_s.stop_cd,0,600)||!wp_number(_s.stop_t,0,60)||!is_array(_s.hazards)||array_length(_s.hazards)>256))return false;
    if(!wp_integer(wp_save_difficulty(_s),0,2))return false;
    if(variable_struct_exists(_s,"mode")&&(!wp_integer(_s.mode,0,2)||!variable_struct_exists(_s,"chapter")||!wp_integer(_s.chapter,0,WP_CHAPTERS-1)))return false;
    if(variable_struct_exists(_s,"meta")) {
        if(!is_struct(_s.meta))return false;
        if(variable_struct_exists(_s.meta,"stamp")&&!wp_number(_s.meta.stamp,0,10000000))return false;
        if(variable_struct_exists(_s.meta,"game")&&(!is_string(_s.meta.game)||string_length(_s.meta.game)>16))return false;
    }
    var _rules=wp_rules_for(wp_save_mode(_s),wp_save_chapter(_s),wp_save_difficulty(_s));
    if(!wp_integer(_s.gold,0,1000000)||!wp_integer(_s.hp,1,20)||!wp_integer(_s.wave,0,_rules.total)||!wp_integer(_s.kills,0,100000)||!wp_number(_s.elapsed,0,10000000)||!wp_integer(_s.time_scale,1,3)||!wp_integer(_s.next_uid,1,1000000)||!is_bool(_s.active)||!wp_integer(_s.spawn_index,0,100)||!wp_number(_s.spawn_timer,-1,20))return false;
    if(!is_array(_s.route)||array_length(_s.route)<2||array_length(_s.route)>256||!is_array(_s.towers)||array_length(_s.towers)>256||!is_array(_s.enemies)||array_length(_s.enemies)>256||!is_array(_s.projectiles)||array_length(_s.projectiles)>1024)return false;
    for(var _i=0;_i<array_length(_s.route);++_i) {
        var _r=_s.route[_i];if(!is_array(_r)||array_length(_r)!=2||!wp_number(_r[0],-1000,10000)||!wp_number(_r[1],-1000,10000))return false;
    }
    if(_s.active&&_s.wave==0)return false;
    if(_s.wave==_rules.total&&!_s.active)return false;
    if(_s.spawn_index>array_length(wp_wave_list(max(1,_s.wave),_rules)))return false;
    if(!_s.active&&array_length(_s.enemies)>0)return false;
    var _keys={};
    for(var _j=0;_j<array_length(_s.towers);++_j) {
        var _t=_s.towers[_j];
        if(!wp_fields(_t,["pad_key","kind","level","invested","cooldown","x","y"]))return false;
        if(!is_string(_t.pad_key)||string_length(_t.pad_key)>100||variable_struct_exists(_keys,_t.pad_key)||!wp_integer(_t.kind,0,3)||!wp_integer(_t.level,1,_v4?4:3)||!wp_integer(_t.invested,0,10000)||!wp_number(_t.cooldown,-1,10)||!wp_number(_t.x,-1000,10000)||!wp_number(_t.y,-1000,10000))return false;
        // Targeting mode was added in 1.2; saves without it are still valid and default to "first".
        if(variable_struct_exists(_t,"mode")&&!wp_integer(_t.mode,0,3))return false;
        if(_v4&&(!wp_fields(_t,["spec","shots","stun_t"])||!wp_integer(_t.spec,_t.level==4?1:0,_t.level==4?2:0)||!wp_integer(_t.shots,0,100)||!wp_number(_t.stun_t,0,60)))return false;
        _keys[$ _t.pad_key]=true;
    }
    var _uids={};
    for(var _k=0;_k<array_length(_s.enemies);++_k) {
        var _e=_s.enemies[_k];
        if(!wp_fields(_e,["uid","kind","x","y","hp","max_hp","path_i","progress","slow_t","slow_factor"]))return false;
        if(!wp_integer(_e.uid,1,_s.next_uid-1)||variable_struct_exists(_uids,string(_e.uid))||!wp_integer(_e.kind,0,array_length(global.enemies)-1)||!wp_number(_e.x,-1000,10000)||!wp_number(_e.y,-1000,10000)||!wp_number(_e.max_hp,1,1000000000)||!wp_number(_e.hp,.001,_e.max_hp)||!wp_integer(_e.path_i,0,array_length(_s.route)-2)||!wp_number(_e.progress,0,10000000)||!wp_number(_e.slow_t,0,10)||!wp_number(_e.slow_factor,.1,1))return false;
        if(_v4&&(!wp_fields(_e,["freeze_t","curse_t","heal_t","phase_t","enraged"])||!wp_number(_e.freeze_t,0,60)||!wp_number(_e.curse_t,0,60)||!wp_number(_e.heal_t,-10,60)||!wp_number(_e.phase_t,0,1000000)||!is_bool(_e.enraged)))return false;
        _uids[$ string(_e.uid)]=true;
    }
    for(var _p=0;_p<array_length(_s.projectiles);++_p) {
        var _b=_s.projectiles[_p];
        if(!wp_fields(_b,["kind","x","y","target_uid","shot_power","tower_level"]))return false;
        if(!wp_integer(_b.kind,0,2)||!wp_number(_b.x,-1000,10000)||!wp_number(_b.y,-1000,10000)||!wp_integer(_b.target_uid,1,1000000)||!variable_struct_exists(_uids,string(_b.target_uid))||!wp_number(_b.shot_power,1,10)||!wp_integer(_b.tower_level,1,4))return false;
        if(_v4&&(!wp_fields(_b,["spec","special"])||!wp_integer(_b.spec,0,2)||!is_bool(_b.special)))return false;
    }
    if(_v4)for(var _h=0;_h<array_length(_s.hazards);++_h) {
        var _z=_s.hazards[_h];
        if(!wp_fields(_z,["x","y","radius","life","dps","impact","delay","tick"])||!wp_number(_z.x,-1000,10000)||!wp_number(_z.y,-1000,10000)||!wp_number(_z.radius,1,1000)||!wp_number(_z.life,0,60)||!wp_number(_z.dps,0,100000)||!wp_number(_z.impact,0,100000)||!wp_number(_z.delay,0,60)||!wp_number(_z.tick,-10,60))return false;
    }
    return true;
}
// Reads the autosave (slot 0), falling back to its backup. Manual slots are read with wp_slot_read.
function wp_read_save() {
    var _r=wp_slot_read(0);
    if(is_undefined(_r))return undefined;
    if(_r.recovered)wp_notice(wp_tr("Recovered the backup save.","Відновлено резервне збереження."));
    return _r.data;
}
// The autosave: periodic, between waves, when leaving a battle. Manual saves go through wp_save_slot.
function wp_save(_quiet=false) { return wp_save_slot(0,_quiet); }
// "Continue": resumes the newest readable slot.
function wp_load() {
    if(room==r_test)return false;
    var _slot=wp_latest_slot();
    if(_slot<0) {wp_notice(wp_tr("Save is missing or damaged.","Збереження відсутнє або пошкоджене."));return false;}
    return wp_load_slot(_slot);
}
function wp_restore(_s) {
    if(!wp_validate_save(_s))return false;
    // A save belongs to one story chapter / survival; the room must have been set up for it.
    if(wp_save_mode(_s)!=global.mode||wp_save_chapter(_s)!=global.chapter||wp_save_difficulty(_s)!=global.difficulty)return false;
    // Reject stale map saves safely, before modifying any instance or economy.
    if(array_length(_s.route)!=array_length(o_game.route))return false;
    for(var _r=0;_r<array_length(_s.route);++_r)if(point_distance(_s.route[_r][0],_s.route[_r][1],o_game.route[_r][0],o_game.route[_r][1])>.01)return false;
    for(var _i=0;_i<array_length(_s.towers);++_i) {
        var _saved=_s.towers[_i],_pad=wp_pad_by_key(_saved.pad_key);
        if(!instance_exists(_pad)||point_distance(_pad.x,_pad.y,_saved.x,_saved.y)>.01)return false;
    }
    with(o_enemy)instance_destroy();with(o_tower)instance_destroy();with(o_projectile)instance_destroy();with(o_effect)instance_destroy();with(o_hazard)instance_destroy();
    with(o_build_pad)tower=noone;
    o_game.gold=_s.gold;o_game.base_hp=_s.hp;o_game.wave=_s.wave;o_game.kills=_s.kills;o_game.elapsed=_s.elapsed;o_game.time_scale=_s.time_scale;o_game.selected_pad=noone;
    o_game.fire_cd=wp_opt(_s,"fire_cd",0);o_game.stop_cd=wp_opt(_s,"stop_cd",0);o_game.stop_t=wp_opt(_s,"stop_t",0);o_game.aiming=false;
    var _hazards=wp_opt(_s,"hazards",[]);
    for(var _h=0;_h<array_length(_hazards);++_h){var _z=_hazards[_h],_fire=wp_hazard(_z.x,_z.y,_z.radius,_z.life,_z.dps,_z.impact,_z.delay);_fire.tick=_z.tick;}
    o_wave.active=_s.active;o_wave.spawn_index=_s.spawn_index;o_wave.spawn_timer=_s.spawn_timer;o_wave.queue=wp_wave_list(max(1,_s.wave));o_wave.caption="";
    for(var _j=0;_j<array_length(_s.towers);++_j) {
        var _t=_s.towers[_j],_p=wp_pad_by_key(_t.pad_key);
        var _new=wp_spawn(global.towers[_t.kind].object,_p.x,_p.y,{tower_kind:_t.kind,level:_t.level,spec:wp_opt(_t,"spec",0)});
        _new.pad_key=_t.pad_key;_new.invested=_t.invested;_new.cooldown=_t.cooldown;_new.target_mode=variable_struct_exists(_t,"mode")?_t.mode:0;_new.shots=wp_opt(_t,"shots",0);_new.stun_t=wp_opt(_t,"stun_t",0);_p.tower=_new;
    }
    var _lookup={};
    for(var _k=0;_k<array_length(_s.enemies);++_k) {
        var _e=_s.enemies[_k],_n=wp_spawn(global.enemies[_e.kind].object,_e.x,_e.y,{enemy_kind:_e.kind});
        _n.spawn_t=1;_n.uid=_e.uid;_n.hp=_e.hp;_n.max_hp=_e.max_hp;_n.path_i=_e.path_i;_n.progress=_e.progress;_n.slow_t=_e.slow_t;_n.slow_factor=_e.slow_factor;
        _n.freeze_t=wp_opt(_e,"freeze_t",0);_n.curse_t=wp_opt(_e,"curse_t",0);_n.heal_t=wp_opt(_e,"heal_t",2.2);_n.phase_t=wp_opt(_e,"phase_t",0);_n.enraged=wp_opt(_e,"enraged",false);
        _lookup[$ string(_e.uid)]=_n;
    }
    o_game.next_uid=_s.next_uid;
    for(var _b=0;_b<array_length(_s.projectiles);++_b) {
        var _shot=_s.projectiles[_b];
        wp_spawn(o_projectile,_shot.x,_shot.y,{shot_kind:_shot.kind,target:_lookup[$ string(_shot.target_uid)],shot_power:_shot.shot_power,tower_level:_shot.tower_level,shot_spec:wp_opt(_shot,"spec",0),special:wp_opt(_shot,"special",false)});
    }
    return true;
}
// New survival run (mode 0 eight waves, 2 endless). Story chapters start with wp_story_start.
function wp_new_game(_mode=0,_difficulty=1) {global.pending_load=undefined;global.resume_text=false;wp_rules_set(_mode,0,_difficulty);if(room==r_game||room==r_test)wp_room_goto(room);else wp_room_goto(r_game);}
