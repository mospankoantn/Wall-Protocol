/// Screenshot tours of o_test: suites screens_* (menus and pages) and battles_* (every map), each in both languages. Every entry prepares one screen; the picture is
/// taken a few frames later, so a runtime error in any Draw event fails the suite.

// Builds a varied, repeatable defence on the current map.
function wp_test_defence(_count,_level) {
    o_game.gold=100000;
    var _n=0;
    with(o_build_pad) {
        if(_n>=_count||instance_exists(tower)){_n++;continue;}
        if(wp_build(id,_n mod array_length(global.towers)))repeat(_level-1)wp_upgrade(tower);
        _n++;
    }
    with(o_effect)instance_destroy();
}
function wp_test_screens() {
    return [
        {name:"menu",go:function(){wp_room_goto(r_menu);},wait:20},
        {name:"setup",go:function(){global.records.endless[1]=17;global.mode_pref=2;wp_action("new");}},
        {name:"options",go:function(){wp_page("options");}},
        {name:"chapters",go:function(){global.story.unlocked=3;global.story.stars=[3,2,0,0,0];global.story.times=[180,240,0,0,0];wp_story_open();}},
        {name:"slots",go:function(){global.return_page="main";wp_slots_open("load");}},
        {name:"guide0",go:function(){global.text_page=0;global.text_return=r_menu;wp_room_goto(r_text);}},
        {name:"guide1",go:function(){global.text_page=1;}},
        {name:"guide2",go:function(){global.text_page=2;}},
        {name:"guide3",go:function(){global.text_page=3;}},
        {name:"guide4",go:function(){global.text_page=4;}},
        {name:"brief",go:function(){wp_story_start(0,false);},wait:400}
    ];
}
function wp_test_battles() {
    return [
        {name:"battle0",go:function(){wp_story_start(0,true);},wait:4},
        {name:"battle0",go:function(){wp_test_defence(7,2);o_game.wave=3;wp_start_wave();},wait:900},
        {name:"battle1",go:function(){wp_story_start(1,true);},wait:4},
        {name:"battle1",go:function(){wp_test_defence(5,1);o_game.wave=4;wp_start_wave();},wait:700},
        {name:"battle2",go:function(){wp_story_start(2,true);},wait:4},
        {name:"battle2",go:function(){wp_test_defence(5,1);o_game.wave=5;wp_start_wave();},wait:700},
        {name:"battle3",go:function(){wp_story_start(3,true);},wait:4},
        {name:"battle3",go:function(){wp_test_defence(5,3);o_game.wave=7;wp_start_wave();},wait:900},
        {name:"battle4",go:function(){wp_story_start(4,true);},wait:4},
        {name:"battle4",go:function(){wp_test_defence(8,3);o_game.wave=4;wp_start_wave();},wait:900},
        {name:"states",go:function(){
            // All enemy states, burning ground, lightning, stopped time and a selected level 3 tower at once.
            with(o_enemy)instance_destroy();o_game.wave=5;o_wave.active=true;o_wave.queue=wp_wave_list(5);o_wave.spawn_index=99;
            for(var _k=0;_k<7;++_k){var _e=wp_test_enemy(_k,120+_k*120);_e.hp=_e.max_hp*.9;if(_k==0)_e.freeze_t=9;if(_k==1)_e.curse_t=9;if(_k==2){_e.slow_t=9;_e.slow_factor=.5;}if(_k==3)_e.enraged=true;if(_k==6)_e.phase_t=3.4;}
            o_game.stop_t=3;o_game.fire_cd=20;wp_hazard(500,140,70,5,1);
            var _t=instance_find(o_tower,0);_t.level=3;_t.spec=0;o_game.selected_pad=wp_pad_by_key(_t.pad_key);
            global.mx=1200;global.my=360;
        },wait:20},
        {name:"tips",go:function(){o_game.selected_pad=noone;global.mx=1165;global.my=275;o_game.stop_t=0;o_game.aiming=true;},wait:10},
        {name:"banner",go:function(){o_wave.active=false;with(o_enemy)instance_destroy();wp_start_wave();},wait:40},
        {name:"pause",go:function(){wp_page("pause");}},
        {name:"result",go:function(){wp_page("game");wp_end_run(1);},wait:400},
        {name:"hd",go:function(){window_set_size(1920,1080);wp_story_start(0,true);},wait:30},
        {name:"hd",go:function(){wp_test_defence(7,3);o_game.selected_pad=wp_pad_by_key("pad_01");o_game.wave=4;wp_start_wave();},wait:800}
    ];
}

// ---------------------------------------------------------------- suite "content": everything added in 1.5
// Puts an enemy on the road at a distance from the portal along the first segments.
function wp_test_enemy(_kind,_distance) {
    var _r=o_game.route,_e=wp_spawn(global.enemies[_kind].object,_r[0][0],_r[0][1]);
    _e.spawn_t=1;
    while(_e.path_i<array_length(_r)-2) {
        var _len=point_distance(_r[_e.path_i][0],_r[_e.path_i][1],_r[_e.path_i+1][0],_r[_e.path_i+1][1]);
        if(_distance<_len)break;
        _distance-=_len;_e.progress+=_len;_e.path_i++;
    }
    var _dir=point_direction(_r[_e.path_i][0],_r[_e.path_i][1],_r[_e.path_i+1][0],_r[_e.path_i+1][1]);
    _e.x=_r[_e.path_i][0]+lengthdir_x(_distance,_dir);_e.y=_r[_e.path_i][1]+lengthdir_y(_distance,_dir);_e.progress+=_distance;
    return _e;
}
function wp_test_clear() { with(o_enemy)instance_destroy();with(o_projectile)instance_destroy();with(o_hazard)instance_destroy();with(o_effect)instance_destroy();with(o_tower)instance_destroy();with(o_build_pad)tower=noone; }
// Steps of the suite: the battle runs for {wait} ticks, then {go} makes its checks (it runs inside o_test, which keeps its variables).
function wp_test_content() {
    return [
        {wait:1,go:function(_check) {
            for(var _m=0;_m<3;++_m)for(var _d=0;_d<3;++_d)for(var _c=0;_c<(_m==1?WP_CHAPTERS:1);++_c) {
                var _r=wp_rules_for(_m,_c,_d),_ok=_r.gold>0&&_r.hpmult>0;
                for(var _w=1;_w<=min(_r.total,60);++_w) {
                    var _l=wp_wave_list(_w,_r);
                    if(array_length(_l)<6||array_length(_l)>50)_ok=false;
                    for(var _i=0;_i<array_length(_l);++_i)if(_l[_i]<0||_l[_i]>=array_length(global.enemies))_ok=false;
                }
                _check(_ok,"rules and waves of mode "+string(_m)+", chapter "+string(_c+1)+", difficulty "+string(_d));
            }
            _check(wp_rules_for(0,0,0).hpmult<1&&wp_rules_for(0,0,2).hpmult>1&&wp_rules_for(0,0,0).gold>wp_rules_for(0,0,2).gold,"difficulty changes enemy health and starting aether");
            wp_rules_set(2,0,1);
            _check(wp_enemy_hp(0,20)>wp_enemy_hp(0,8)*2&&global.rules.endless,"endless enemies keep growing");
            wp_rules_set(0,0);
            o_game.gold=100000;
            for(var _k=0;_k<4;++_k)for(var _s=1;_s<=2;++_s) {
                var _p=wp_pad_by_key("pad_0"+string(_k*2+_s-1));
                _check(wp_build(_p,_k),"build tower kind "+string(_k));
                var _t=_p.tower;
                if(_s==1)_check(!wp_specialize(_t,1),"a new tower cannot take a path yet");
                wp_upgrade(_t);wp_upgrade(_t);
                _check(!wp_upgrade(_t)&&!wp_specialize(_t,3),"level 3 needs a valid path");
                var _g=o_game.gold,_i=_t.invested;
                _check(wp_specialize(_t,_s)&&_t.level==4&&_t.spec==_s&&_g-o_game.gold==wp_spec_cost(_k)&&_t.invested==_i+wp_spec_cost(_k),"path "+string(_s)+" of tower "+string(_k));
                _check(!wp_specialize(_t,3-_s)&&wp_spec_name(_k,_s)!=""&&wp_spec_desc(_k,_s)!="","a chosen path is final");
            }
            _check(wp_sell(wp_pad_by_key("pad_00").tower),"sell a specialised tower");
            wp_test_clear();
        }},
        {wait:1,go:function(_check) {
            var _e=wp_test_enemy(4,200),_h=_e.hp;
            wp_damage(_e,20);_check(_e.hp==_h-8,"armour absorbs 12 of an arrow");
            _h=_e.hp;wp_damage(_e,34,true);_check(_e.hp==_h-30,"magic loses only 4");
            _h=_e.hp;wp_damage(_e,4);_check(_e.hp==_h-1,"a quarter of the damage always gets through");
            _h=_e.hp;wp_damage(_e,30,false,true);_check(_e.hp==_h-30,"a siege bolt ignores armour");
            _e=wp_test_enemy(0,240);_h=_e.hp;_e.curse_t=4;wp_damage(_e,10);_check(_e.hp==_h-13,"curse adds 30 percent");
            _e=wp_test_enemy(6,300);_h=_e.hp;_e.phase_t=3.5;wp_damage(_e,50,true,true);
            _check(_e.hp==_h&&wp_phased(_e),"a phased wraith takes nothing");
            _e.phase_t=0;wp_slow(_e,.5,2);wp_freeze(_e,2);
            _check(_e.slow_t==0&&_e.freeze_t==0,"cold does nothing to a wraith");
            wp_test_clear();
            // Chain lightning: three of four in reach.
            o_game.gold=100000;var _p=wp_pad_by_key("pad_00");wp_build(_p,3);
            for(var _i=0;_i<4;++_i)wp_test_enemy(1,60+_i*40);
            var _first=instance_find(o_enemy,0);wp_storm_strike(_p.tower,_first);
            var _hurt=0;with(o_enemy)if(hp<max_hp)_hurt++;
            _check(_hurt==3,"lightning hits three enemies");
            with(o_enemy)hp=max_hp;_p.tower.level=4;_p.tower.spec=1;wp_storm_strike(_p.tower,_first);
            _hurt=0;with(o_enemy)if(hp<max_hp)_hurt++;
            _check(_hurt==4,"storm web reaches everyone nearby");
            wp_test_clear();
            // Chanter heals, frozen and stunned enemies stand.
            wounded=wp_test_enemy(1,200);wounded.hp=50;wp_test_enemy(5,220);
            frozen=wp_test_enemy(0,500);frozen.freeze_t=1;frozen_at=frozen.progress;
        }},
        {wait:30,go:function(_check) {
            _check(frozen.progress==frozen_at,"a frozen enemy does not move");
        }},
        {wait:120,go:function(_check) {
            _check(wounded.hp>50,"the chanter heals the wounded");
            _check(frozen.progress>frozen_at,"the freeze wears off");
            wp_test_clear();
            // Colossus: second phase.
            o_game.gold=100000;var _p=wp_pad_by_key("pad_00");wp_build(_p,0);
            var _b=wp_test_enemy(3,80);wp_damage(_b,_b.max_hp*.55);
            _check(_b.enraged&&instance_number(o_skeleton)==4&&_p.tower.stun_t==3,"the Colossus calls four risen and stuns the tower at half health");
            wp_damage(_b,1);_check(instance_number(o_skeleton)==4,"it happens once");
            wp_test_clear();
            // Fire rain.
            target=wp_test_enemy(1,400);target_hp=target.hp;target.freeze_t=5;
            _check(!wp_cast_fire(1200,300),"fire cannot be cast on the panel");
            _check(wp_ability_use(0)&&o_game.aiming&&wp_cast_fire(target.x,target.y)&&!o_game.aiming&&o_game.fire_cd==50,"cast fire rain");
            _check(!wp_ability_use(0)&&!wp_cast_fire(300,300),"fire rain has a cooldown");
        }},
        {wait:10,go:function(_check) {
            _check(target.hp==target_hp,"fire takes half a second to fall");
        }},
        {wait:60,go:function(_check) {
            _check(!instance_exists(target)||target.hp<target_hp-100,"fire rain hits and burns");
            wp_test_clear();
            target=wp_test_enemy(2,100);target_hp=target.progress;
            _check(wp_ability_use(1)&&o_game.stop_t==3.5&&!wp_ability_ready(1),"stop time");
        }},
        {wait:100,go:function(_check) {
            _check(target.progress==target_hp,"time stop holds enemies");
        }},
        {wait:1,go:function(_check) {
            // Everything at once through the save file.
            wp_test_clear();o_game.stop_t=0;o_game.gold=100000;o_game.wave=8;o_wave.active=true;o_wave.queue=wp_wave_list(8);o_wave.spawn_index=5;o_wave.spawn_timer=.4;o_game.time_scale=3;
            for(var _k=0;_k<4;++_k)for(var _s=1;_s<=2;++_s){var _p=wp_pad_by_key("pad_0"+string(_k*2+_s-1));wp_build(_p,_k);wp_upgrade(_p.tower);wp_upgrade(_p.tower);wp_specialize(_p.tower,_s);}
            for(var _k=0;_k<7;++_k)wp_test_enemy(_k,100+_k*230);
            o_game.fire_cd=0;wp_cast_fire(350,400);
        }},
        {wait:110,go:function(_check) {
            wp_page("pause");
            var _s=wp_snapshot(),_text=json_stringify(_s);
            _check(_s.version==4&&array_length(_s.towers)==8&&array_length(_s.enemies)>4&&array_length(_s.hazards)>0,"snapshot of a battle with everything new");
            _check(wp_validate_save(_s),"format 4 validates");
            _check(wp_save_slot(1,true)&&wp_restore(wp_slot_read(1).data),"format 4 saves and restores");
            var _again=json_stringify(wp_snapshot());
            if(_again!=_text){test_log(_text);test_log(_again);}
            _check(_again==_text,"format 4 restores exactly");
            var _cases=[["difficulty",5],["fire_cd",-1],["hazards","x"],["time_scale",4]];
            for(var _i=0;_i<array_length(_cases);++_i){var _b=json_parse(_text);_b[$ _cases[_i][0]]=_cases[_i][1];_check(!wp_validate_save(_b),"bad "+_cases[_i][0]+" rejected");}
            var _b=json_parse(_text);_b.towers[0].spec=0;_check(!wp_validate_save(_b),"level 4 without a path rejected");
            _b=json_parse(_text);variable_struct_remove(_b.enemies[0],"phase_t");_check(!wp_validate_save(_b),"missing enemy state rejected");
            wp_delete_slot(1);
            // Real files written by 1.4 and by the 1.1-1.3 format.
            var _old=["save_v2_survival","save_v3_survival","save_v3_story"];
            for(var _i=0;_i<3;++_i) {
                var _f=wp_read_json(global.file_prefix+_old[_i]+".json");
                _check(wp_validate_save(_f)&&wp_save_difficulty(_f)==1,"old save "+_old[_i]+" is valid");
            }
            wp_page("game");wp_test_clear();
            // Early call.
            o_game.wave=2;o_wave.active=true;o_wave.queue=wp_wave_list(2);o_wave.spawn_index=3;
            _check(!wp_can_start_wave(),"no early call while enemies are still coming out");
            o_wave.spawn_index=array_length(o_wave.queue);wp_test_enemy(0,50);wp_test_enemy(0,90);
            var _g=o_game.gold;
            _check(wp_start_wave()&&o_game.wave==3&&o_game.gold==_g+65+10+10&&instance_number(o_enemy)==2,"early call pays the clear bonus and a little more");
            file_copy(global.file_prefix+"save_v3_survival.json",wp_slot_file(2));
            _check(wp_load_slot(2),"load a real 1.4 survival save");
        }},
        {wait:4,go:function(_check) {
            _check(room==r_game&&global.page=="pause"&&global.mode==0&&global.difficulty==1&&instance_number(o_tower)>0,"the 1.4 survival continues");
            wp_delete_slot(2);
            file_copy(global.file_prefix+"save_v3_story.json",wp_slot_file(3));
            _check(wp_load_slot(3),"load a real 1.4 story save");
        }},
        {wait:4,go:function(_check) {
            _check(room==r_game&&global.page=="pause"&&global.mode==1&&wp_snapshot().version==4,"the 1.4 story battle continues");
            wp_delete_slot(3);wp_new_game(2,2);
        }},
        {wait:4,go:function(_check) {
            _check(global.rules.endless&&global.difficulty==2&&o_game.gold==266,"endless survival starts on the chosen difficulty");
            o_game.wave=11;_check(wp_start_wave()&&wp_save_slot(1,true),"endless battle saves");
            _check(wp_load_slot(1),"endless save loads");
        }},
        {wait:4,go:function(_check) {
            _check(global.mode==2&&global.difficulty==2&&o_game.wave==12,"mode and difficulty come back from the save");
            wp_delete_slot(1);wp_page("game");o_game.base_hp=0;wp_end_run(2);
            global.records.endless[2]=0;wp_settings_load();
            _check(global.records.endless[2]==11&&global.records.endless[1]==0,"endless record is kept per difficulty");
            wp_story_start(0,true);
        }},
        {wait:4,go:function(_check) {
            _check(wp_hint_text()!="","the first chapter gives advice");
            global.hints=false;_check(wp_hint_text()=="","advice can be switched off");global.hints=true;
        }}
    ];
}
