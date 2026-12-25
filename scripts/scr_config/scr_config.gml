#macro WP_W 1366
#macro WP_H 768
#macro WP_FIELD 1060
#macro WP_TXT .5
#macro WP_ART .5
#macro WP_STUDIO "Eclipse Wire"
#macro WP_SAVE_VERSION 4
#macro WP_GUIDE_PAGES 5
#macro WP_VERSION "1.4"

function wp_init() {
    if (variable_global_exists("wp_ready")) return;
    global.wp_ready = true;
    global.test_mode = false;
    global.test_suite = "core";
    for (var _i = 1; _i <= parameter_count(); ++_i) {
        // --wp-test=<suite> runs one independent part of the integration test (see o_test and tools/test.ps1).
        var _arg = parameter_string(_i);
        if (string_copy(_arg,1,9) == "--wp-test") {
            global.test_mode = true;
            if (string_copy(_arg,10,1) == "=") global.test_suite = string_delete(_arg,1,10);
        }
    }
    global.file_prefix = global.test_mode ? "wp_test_" + global.test_suite + "_" : "wp_";
    if (global.test_mode) wp_test_begin();
    // 1.3 presentation state: screen shake, overlay fade-in, result reveal and room transitions.
    global.shake = 0;
    global.overlay_t = 0;
    global.result_time = 0;
    global.fade_a = global.test_mode ? 0 : 1;
    global.fade_dir = global.test_mode ? 0 : -1;
    global.fade_room = noone;
    global.mx = -1000;
    global.my = -1000;
    // Developer tools (test room, unlock key) exist when the game is run from the IDE and in automated tests.
    global.dev = global.test_mode || GM_build_type == "run";
    global.lang = "en";
    global.language_chosen = false;
    global.music_volume = 0.45;
    global.sfx_volume = 0.65;
    global.fullscreen = false;
    global.effects = true;
    // 1.4: story mode, save slots and per-map themes.
    global.mode = 0;
    global.chapter = 0;
    // Difficulty (0 calm, 1 standard, 2 relentless): of the current run and the player's choice for the next one.
    global.difficulty = 1;
    global.diff_pref = 1;
    global.mode_pref = 0;
    global.hints = true;
    global.shake_on = true;
    // Records of survival per difficulty: stars and time of the eight waves, best wave of the endless mode.
    global.records = {stars:[0,0,0],times:[0,0,0],endless:[0,0,0]};
    global.rules = wp_rules_for(0,0);
    global.theme = undefined;
    global.story = {version:1,unlocked:1,stars:[0,0,0,0,0],times:[0,0,0,0,0],ending:0};
    global.story_sel = 0;
    global.cutscene = undefined;
    global.skip_brief = false;
    global.confirm_kind = "survival";
    global.slot_mode = "load";
    global.slot_target = 1;
    global.slot_info = [{state:"empty",mode:0,chapter:0,wave:0,total:8,hp:20,gold:0,elapsed:0,stamp:0,difficulty:1},{state:"empty",mode:0,chapter:0,wave:0,total:8,hp:20,gold:0,elapsed:0,stamp:0,difficulty:1},{state:"empty",mode:0,chapter:0,wave:0,total:8,hp:20,gold:0,elapsed:0,stamp:0,difficulty:1},{state:"empty",mode:0,chapter:0,wave:0,total:8,hp:20,gold:0,elapsed:0,stamp:0,difficulty:1}];
    global.save_flash = 0;
    global.page = "main";
    global.return_page = "main";
    global.text_page = 0;
    global.text_return = r_menu;
    global.pending_load = undefined;
    global.resume_text = false;
    global.notice = "";
    global.notice_time = 0;
    global.ui_time = 0;
    global.focus_button = noone;
    global.input_lock = 0;
    global.col = {bg:make_color_rgb(10,18,25),panel:make_color_rgb(17,29,37),line:make_color_rgb(57,77,83),text:make_color_rgb(230,229,215),muted:make_color_rgb(146,166,170),gold:make_color_rgb(213,175,101),teal:make_color_rgb(92,207,204),red:make_color_rgb(225,102,103),purple:make_color_rgb(167,125,231),storm:make_color_rgb(255,226,110),heal:make_color_rgb(110,235,120),fire:make_color_rgb(255,120,40)};
    global.towers = [
        {cost:90,damage:20,range:175,rate:0.55,rate_up:.12,sprite:spr_archer,object:o_tower_archer,sound:snd_arrow,specs:[{damage:2.1,range:45,rate:1.35},{damage:.8,range:10,rate:1}]},
        {cost:135,damage:34,range:165,rate:1.05,rate_up:.08,sprite:spr_rune,object:o_tower_rune,sound:snd_rune,specs:[{damage:1.15,range:10,rate:1},{damage:1.25,range:20,rate:1}]},
        {cost:110,damage:11,range:155,rate:0.72,rate_up:.10,sprite:spr_frost,object:o_tower_frost,sound:snd_frost,specs:[{damage:1.6,range:15,rate:1},{damage:1.4,range:0,rate:1}]},
        {cost:160,damage:24,range:150,rate:1,rate_up:.10,sprite:spr_storm,object:o_tower_storm,sound:snd_storm,specs:[{damage:1.2,range:15,rate:1},{damage:2.2,range:25,rate:1}]}
    ];
    // armor weakens arrows and shards, ward weakens magic (a hit always keeps a quarter of its damage). size: shadow width.
    global.enemies = [
        {object:o_skeleton,sprite:spr_skeleton,hp:70,hp_wave:13,speed:56,reward:10,breach:1,armor:0,ward:0,size:15},
        {object:o_brute,sprite:spr_brute,hp:180,hp_wave:32,speed:38,reward:19,breach:2,armor:0,ward:0,size:19},
        {object:o_runner,sprite:spr_runner,hp:88,hp_wave:17,speed:84,reward:15,breach:1,armor:0,ward:0,size:13},
        {object:o_boss,sprite:spr_boss,hp:950,hp_wave:80,speed:30,reward:100,breach:6,armor:0,ward:0,size:32},
        {object:o_shieldbearer,sprite:spr_shieldbearer,hp:130,hp_wave:24,speed:46,reward:15,breach:1,armor:12,ward:4,size:17},
        {object:o_chanter,sprite:spr_chanter,hp:120,hp_wave:20,speed:44,reward:22,breach:1,armor:0,ward:0,size:15},
        {object:o_wraith,sprite:spr_wraith,hp:95,hp_wave:18,speed:66,reward:16,breach:1,armor:0,ward:0,size:12}
    ];
    global.default_route = [[70,385],[145,385],[145,210],[350,210],[350,525],[560,525],[560,300],[775,300],[775,475],[965,475]];
    global.default_pads = [[84,266],[248,320],[250,116],[454,159],[460,406],[469,635],[660,413],[670,203],[870,203],[885,365],[891,611],[711,619]];
    wp_settings_load();
    wp_story_load();
    global.theme = wp_map_theme(0);
    game_set_speed(60,gamespeed_fps);
    window_set_caption("Wall Protocol | " + WP_STUDIO);
    window_set_fullscreen(global.fullscreen);
    gpu_set_texfilter(true);
    draw_set_circle_precision(32);
}

function wp_tr(_en, _uk) { return global.lang == "uk" ? _uk : _en; }
function wp_tower_name(_kind) {
    return [wp_tr("Warden ballista","Вартова баліста"),wp_tr("Runic spire","Рунний шпиль"),wp_tr("Frost ward","Крижаний оберіг"),wp_tr("Storm obelisk","Грозовий обеліск")][_kind];
}
function wp_tower_short(_kind) { return [wp_tr("Ballista","Баліста"),wp_tr("Rune","Руна"),wp_tr("Frost","Лід"),wp_tr("Storm","Гроза")][_kind]; }
function wp_tower_desc(_kind) {
    return [wp_tr("Fast, precise single-target shots.","Швидкі точні постріли в одну ціль."),wp_tr("Explosions damage nearby enemies.","Вибух завдає шкоди групі ворогів."),wp_tr("Slows enemies, buying you time.","Сповільнює ворогів, виграючи час."),wp_tr("Lightning jumps between three enemies.","Блискавка б'є трьох ворогів поспіль.")][_kind];
}
// Targeting priority of a tower: 0 first on the road, 1 last, 2 highest HP, 3 nearest to the tower.
function wp_target_name(_mode) {
    return [wp_tr("First","Перший"),wp_tr("Last","Останній"),wp_tr("Strongest","Найсильніший"),wp_tr("Closest","Найближчий")][clamp(_mode,0,3)];
}
// Victory rating from the remaining core integrity (out of 20).
function wp_rating(_hp) { return _hp>=15?3:(_hp>=8?2:1); }
function wp_notice(_text) { global.notice = _text; global.notice_time = 3; }
function wp_page(_page) {
    global.page = _page;
    global.focus_button = noone;
    global.input_lock = 2;
}
function wp_active() {
    return instance_exists(o_game) && o_game.ready && o_game.result == 0 && global.page == "game";
}
function wp_dt() { return wp_active() ? o_game.sim_dt : 0; }
function wp_spawn(_obj,_x,_y,_vars=undefined) {
    var _layer = layer_get_id("Instances");
    if (_layer == -1) _layer = layer_create(0,"Instances");
    if (is_undefined(_vars)) return instance_create_layer(_x,_y,_layer,_obj);
    return instance_create_layer(_x,_y,_layer,_obj,_vars);
}

// Composition of a wave as a list of enemy kinds (see global.enemies). _rules defaults to the current run.
// The number of enemies is the same as in 1.3-1.4; since 1.5 some of the risen are replaced by the new kinds.
function wp_wave_list(_wave,_rules=undefined) {
    var _r=is_undefined(_rules)?global.rules:_rules;
    var _list=[];
    var _e=_wave+_r.offset;
    var _count=min(46,6+_e*2);
    var _flavor=_r.endless&&_wave>8?4:_r.flavor;
    for(var _i=0;_i<_count;++_i) {
        var _kind=0;
        if(_e>=2 && _i mod 4==2) _kind=2;
        if(_e>=4 && _i mod 5==4) _kind=1;
        // Flavours shift the mix: 0 survival, 1 marsh, 2 frost, 3 ruins, 4 throne, 5 the first chapter (old kinds only).
        switch(_flavor) {
            case 0: if(_e>=5 && _i mod 7==3) _kind=4;if(_e>=6 && _i mod 9==5) _kind=5;if(_e>=7 && _i mod 8==1) _kind=6; break;
            case 1: if(_e>=3 && _i mod 4==1) _kind=1;if(_e>=4 && _i mod 8==3) _kind=5; break;
            case 2: if(_e>=2 && _i mod 3==0) _kind=2;if(_e>=3 && _i mod 6==1) _kind=6; break;
            case 3: if(_i mod 4==1) _kind=(_e>=3?1:2);if(_e>=3 && _i mod 5==2) _kind=4;if(_e>=6 && _i mod 9==7) _kind=5; break;
            case 4: if(_i mod 3==2) _kind=(_i mod 2==0?1:2);if(_i mod 7==3) _kind=4;if(_e>=4 && _i mod 9==4) _kind=5;if(_e>=5 && _i mod 8==6) _kind=6; break;
        }
        array_push(_list,_kind);
    }
    if(_r.endless) {if(_wave mod 8==0)repeat(1+(_wave>=24)+(_wave>=40))array_push(_list,3);}
    else for(var _b=0;_b<array_length(_r.boss);++_b) if(_wave==_r.boss[_b]) array_push(_list,3);
    return _list;
}
function wp_wave_counts(_wave) {
    var _list=wp_wave_list(_wave),_counts=[0,0,0,0,0,0,0];
    for(var _i=0;_i<array_length(_list);++_i) _counts[_list[_i]]++;
    return _counts;
}

// Automated tests: suites run at the same time, so each one starts from its own clean files and reports a crash as a failure.
function wp_test_begin() {
    var _files=["save.json","save.bak","slot1.json","slot1.bak","slot2.json","slot2.bak","slot3.json","slot3.bak","settings.json","story.json","story.bak","results.json"];
    for (var _i=0;_i<array_length(_files);++_i) if (file_exists(global.file_prefix+_files[_i])) file_delete(global.file_prefix+_files[_i]);
    global.test_failed=false;
    exception_unhandled_handler(function(_e) {
        if (global.test_failed) return 1;   // a failed check has already written its report
        _e=is_struct(_e)?_e:{longMessage:string(_e)};
        show_debug_message("FATAL: "+string(_e.longMessage));
        var _h=file_text_open_write(global.file_prefix+"results.json");
        file_text_write_string(_h,json_stringify({passed:false,checks:0,log:"RUNTIME ERROR: "+string(_e.longMessage)}));
        file_text_close(_h);
        return 1;
    });
}
