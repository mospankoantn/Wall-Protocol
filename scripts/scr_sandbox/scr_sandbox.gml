/// Manual test range. All controls and starting entities are authored in r_test.
function wp_sandbox_setup() {
    var _lab=wp_ensure(o_sandbox);
    global.pending_load=undefined;global.resume_text=false;
    o_game.gold=_lab.starting_aether;o_game.wave=_lab.test_wave;
    // If all example towers were removed, restore a small editable starter set.
    if(instance_number(o_tower)==0) {
        for(var _i=0;_i<min(3,instance_number(o_build_pad));++_i) {
            var _pad=instance_find(o_build_pad,_i);
            var _tower=wp_spawn(global.towers[_i].object,_pad.x,_pad.y,{level:_i+1});
            _tower.pad_key=_pad.pad_key;_pad.tower=_tower;
        }
    }
    if(instance_number(o_enemy)==0)for(var _k=0;_k<4;++_k)wp_sandbox_spawn(_k);
    // Project editor-placed enemies onto the nearest route segment so their
    // progress and tower targeting agree with their authored starting positions.
    var _route=o_game.route;
    with(o_enemy) {
        var _best=1000000000,_length=0;
        for(var _n=0;_n<array_length(_route)-1;++_n) {
            var _a=_route[_n],_b=_route[_n+1],_dx=_b[0]-_a[0],_dy=_b[1]-_a[1];
            var _sq=_dx*_dx+_dy*_dy;
            var _t=_sq>0?clamp(((x-_a[0])*_dx+(y-_a[1])*_dy)/_sq,0,1):0;
            var _px=_a[0]+_t*_dx,_py=_a[1]+_t*_dy,_dist=point_distance(x,y,_px,_py);
            if(_dist<_best){_best=_dist;path_i=_n;progress=_length+sqrt(_sq)*_t;}
            _length+=sqrt(_sq);
        }
        var _a=_route[path_i],_b=_route[path_i+1],_len=point_distance(_a[0],_a[1],_b[0],_b[1]);
        var _dx=_b[0]-_a[0],_dy=_b[1]-_a[1];
        var _t=_len>0?clamp(((x-_a[0])*_dx+(y-_a[1])*_dy)/(_len*_len),0,1):0;
        x=_a[0]+_t*_dx;y=_a[1]+_t*_dy;depth=-y;
    }
    wp_page("pause");
}
function wp_sandbox_spawn(_kind) {
    if(room!=r_test||!instance_exists(o_game))return noone;
    var _r=o_game.route;
    return wp_spawn(global.enemies[clamp(_kind,0,array_length(global.enemies)-1)].object,_r[0][0],_r[0][1]);
}
function wp_sandbox_clear() {
    with(o_enemy)instance_destroy();with(o_projectile)instance_destroy();with(o_effect)instance_destroy();
    o_wave.active=false;o_wave.queue=[];o_wave.spawn_index=0;o_wave.spawn_timer=0;
}
function wp_sandbox_label(_action) {
    switch(_action) {
        case "lab_spawn0":return wp_tr("+ Risen","+ Мрець");
        case "lab_spawn1":return wp_tr("+ Brute","+ Громила");
        case "lab_spawn2":return wp_tr("+ Runner","+ Бігун");
        case "lab_spawn3":return wp_tr("+ Colossus","+ Колос");
        case "lab_spawn4":case "lab_spawn5":case "lab_spawn6":return "+ "+wp_enemy_name(real(string_char_at(_action,10)));
        case "lab_swarm":return wp_tr("+ 12 enemies","+ 12 ворогів");
        case "lab_clear":return wp_tr("Clear enemies","Прибрати ворогів");
        case "lab_gold":return wp_tr("+ 1000 aether","+ 1000 ефіру");
        case "lab_heal":return wp_tr("Repair core","Відновити ядро");
        case "lab_god":return wp_tr("God mode: ","Безсмертя: ")+(o_sandbox.invulnerable?wp_tr("ON","ТАК"):wp_tr("OFF","НІ"));
        case "lab_cycle":return wp_tr("Test wave: ","Тест хвилі: ")+string(o_sandbox.test_wave)+" / 8";
        case "lab_victory":return wp_tr("Test victory","Тест перемоги");
        case "lab_defeat":return wp_tr("Test defeat","Тест поразки");
        case "lab_reset":return wp_tr("Reset test room","Скинути кімнату");
        case "lab_menu":return wp_tr("Main menu","Головне меню");
    }
    return _action;
}
function wp_sandbox_action(_action) {
    if(room!=r_test||!instance_exists(o_sandbox))return;
    if(_action=="lab_reset"){global.pending_load=undefined;wp_room_goto(room);return;}
    if(_action=="lab_menu"){global.pending_load=undefined;wp_room_goto(r_menu);return;}
    if(!wp_active())return;
    if(string_copy(_action,1,9)=="lab_spawn"){wp_sandbox_spawn(real(string_char_at(_action,10)));return;}
    switch(_action) {
        case "lab_swarm":for(var _i=0;_i<12;++_i)wp_sandbox_spawn(_i mod 3);break;
        case "lab_clear":wp_sandbox_clear();break;
        case "lab_gold":o_game.gold=min(1000000,o_game.gold+1000);break;
        case "lab_heal":o_game.base_hp=20;wp_fx(o_core.x,o_core.y,1,global.col.teal,70);break;
        case "lab_god":o_sandbox.invulnerable=!o_sandbox.invulnerable;break;
        case "lab_cycle":if(!o_wave.active){o_sandbox.test_wave=o_sandbox.test_wave mod 8+1;o_game.wave=o_sandbox.test_wave;}break;
        case "lab_victory":wp_end_run(1);break;
        case "lab_defeat":o_game.base_hp=0;wp_end_run(2);break;
    }
}

// Fallback only: existing room-authored buttons always win. The battle panel and the options come from scr_layout.
function wp_sandbox_buttons() {
    var _list=[],_rows=[["lab_spawn0","lab_spawn1","lab_spawn2","lab_spawn3","lab_swarm"],["lab_spawn4","lab_spawn5","lab_spawn6"],["lab_clear","lab_gold","lab_heal","lab_god","lab_cycle"],["lab_victory","lab_defeat","lab_reset","lab_menu"]];
    var _pause=["resume","options","lab_reset","menu"];
    for(var _p=0;_p<4;++_p)array_push(_list,{x:503,y:320+_p*70,action:_pause[_p],page:"pause",button_w:360,nav_order:_p});
    for(var _r=0;_r<4;++_r)for(var _c=0;_c<array_length(_rows[_r]);++_c)array_push(_list,{x:24+_c*204,y:532+_r*38,action:_rows[_r][_c],page:"game",button_w:192,button_h:34,nav_order:11+_r*5+_c});
    return _list;
}
