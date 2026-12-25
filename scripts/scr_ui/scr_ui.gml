// Font atlases are twice as large as the text on screen (tools/build_fonts.py): always draw through these helpers.
function wp_draw_text(_x,_y,_text,_scale=1) { draw_text_transformed(_x,_y,_text,WP_TXT*_scale,WP_TXT*_scale,0); }
function wp_text_width(_text,_font=fnt_ui) { draw_set_font(_font);return string_width(_text)*WP_TXT; }
function wp_text_height(_text,_font=fnt_ui) { draw_set_font(_font);return string_height(_text)*WP_TXT; }
function wp_text(_x,_y,_text,_font=fnt_ui,_color=undefined,_align=fa_left) {
    draw_set_font(_font);draw_set_color(is_undefined(_color)?global.col.text:_color);
    draw_set_halign(_align);draw_set_valign(fa_top);draw_set_alpha(1);
    wp_draw_text(_x,_y,_text);
    draw_set_halign(fa_left);
}
// Text squeezed to _width when a translation is longer than its place.
function wp_text_fit(_x,_y,_text,_width,_font=fnt_ui,_color=undefined,_align=fa_left) {
    var _s=min(1,_width/max(1,wp_text_width(_text,_font)));
    draw_set_color(is_undefined(_color)?global.col.text:_color);
    draw_set_halign(_align);draw_set_valign(fa_top);
    wp_draw_text(_x,_y+(1-_s)*wp_text_height("A",_font)*.5,_text,_s);
    draw_set_halign(fa_left);
}
// Same as wp_text, but with transparency and a soft shadow (wp_text always resets alpha to 1).
function wp_text_a(_x,_y,_text,_font=fnt_ui,_color=undefined,_align=fa_left,_alpha=1) {
    draw_set_font(_font);draw_set_halign(_align);draw_set_valign(fa_top);
    draw_set_color(c_black);draw_set_alpha(_alpha*.7);wp_draw_text(_x+1,_y+2,_text);
    draw_set_color(is_undefined(_color)?global.col.text:_color);draw_set_alpha(_alpha);wp_draw_text(_x,_y,_text);
    draw_set_alpha(1);draw_set_halign(fa_left);
}
// Sprites cut from the atlas (tools/build_unit_art.py) are twice as large as on screen; scale 1 here means normal size.
function wp_spr(_sprite,_frame,_x,_y,_xs=1,_ys=1,_rot=0,_color=c_white,_alpha=1) {
    draw_sprite_ext(_sprite,_frame,_x,_y,_xs*WP_ART,_ys*WP_ART,_rot,_color,_alpha);
}
function wp_clock(_seconds) {
    var _s=floor(max(0,_seconds));
    return string(floor(_s/60))+":"+(_s mod 60<10?"0":"")+string(_s mod 60);
}
// Five-point star made of triangles (no font glyph needed). _filled=false draws only the outline.
function wp_star(_x,_y,_radius,_filled,_color) {
    var _pts=[];
    for(var _i=0;_i<10;++_i) {
        var _r=(_i mod 2==0)?_radius:_radius*.45,_a=90+_i*36;
        array_push(_pts,[_x+lengthdir_x(_r,_a),_y+lengthdir_y(_r,_a)]);
    }
    draw_set_color(_color);
    for(var _j=0;_j<10;++_j) {
        var _p=_pts[_j],_q=_pts[(_j+1)mod 10];
        if(_filled)draw_triangle(_x,_y,_p[0],_p[1],_q[0],_q[1],false);
        else draw_line(_p[0],_p[1],_q[0],_q[1]);
    }
}
function wp_stars(_x,_y,_count,_radius) {
    for(var _s=0;_s<3;++_s)wp_star(_x+_s*_radius*2.4,_y,_radius,_s<_count,_s<_count?global.col.gold:global.col.line);
}
function wp_wrap(_x,_y,_text,_width,_color=undefined) {
    draw_set_font(fnt_ui);draw_set_color(is_undefined(_color)?global.col.muted:_color);
    draw_set_halign(fa_left);draw_set_valign(fa_top);draw_set_alpha(1);
    draw_text_ext_transformed(_x,_y,_text,27/WP_TXT,_width/WP_TXT,WP_TXT,WP_TXT,0);
}
function wp_panel(_x,_y,_w,_h,_alpha=1) {
    // Vertical gradient, hairline border, inner highlight and gold corner brackets on larger panels.
    var _top=merge_color(global.col.panel,c_white,.035),_bottom=merge_color(global.col.panel,c_black,.28);
    draw_set_alpha(_alpha);draw_rectangle_color(_x,_y,_x+_w,_y+_h,_top,_top,_bottom,_bottom,false);
    draw_set_color(global.col.line);draw_rectangle(_x,_y,_x+_w,_y+_h,true);
    draw_set_alpha(_alpha*.28);draw_set_color(c_white);draw_line(_x+1,_y+1,_x+_w-1,_y+1);
    if(_w>200&&_h>60) {
        var _l=min(14,_h/4);
        draw_set_alpha(_alpha*.8);draw_set_color(global.col.gold);
        draw_line(_x,_y,_x+_l,_y);draw_line(_x,_y,_x,_y+_l);draw_line(_x+_w,_y,_x+_w-_l,_y);draw_line(_x+_w,_y,_x+_w,_y+_l);
        draw_line(_x,_y+_h,_x+_l,_y+_h);draw_line(_x,_y+_h,_x,_y+_h-_l);draw_line(_x+_w,_y+_h,_x+_w-_l,_y+_h);draw_line(_x+_w,_y+_h,_x+_w,_y+_h-_l);
    }
    draw_set_alpha(1);
}
// ---- light and ground effects built on the 1.3 sprites (spr_glow, spr_flare, spr_ring, spr_runering) ----
function wp_glow(_x,_y,_radius,_color,_alpha) {
    if(_alpha<=0||_radius<=0)return;
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_glow,0,_x,_y,_radius/64,_radius/64,0,_color,min(1,_alpha));
    gpu_set_blendmode(bm_normal);
}
function wp_flare(_x,_y,_size,_angle,_color,_alpha) {
    if(_alpha<=0||_size<=0)return;
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_flare,0,_x,_y,_size/48,_size/48,_angle,_color,min(1,_alpha));
    gpu_set_blendmode(bm_normal);
}
function wp_ring_fx(_x,_y,_radius,_color,_alpha) {
    if(_alpha<=0||_radius<=0)return;
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_ring,0,_x,_y,_radius/47,_radius/47*.72,0,_color,min(1,_alpha));
    gpu_set_blendmode(bm_normal);
}
// Rune circle lying on the ground: rotated first, then squashed to match the three-quarter view.
function wp_rune_ground(_x,_y,_radius,_angle,_color,_alpha) {
    if(_alpha<=0)return;
    var _old=matrix_get(matrix_world);
    var _m=matrix_multiply(matrix_multiply(matrix_build(0,0,0,0,0,_angle,1,1,1),matrix_build(0,0,0,0,0,0,1,.56,1)),matrix_build(_x,_y,0,0,0,0,1,1,1));
    matrix_set(matrix_world,matrix_multiply(_m,_old));
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(spr_runering,0,0,0,_radius/76,_radius/76,0,_color,min(1,_alpha));
    gpu_set_blendmode(bm_normal);
    matrix_set(matrix_world,_old);
}
function wp_rule(_x,_y,_w) { draw_set_color(global.col.line);draw_line(_x,_y,_x+_w,_y); }
function wp_overlay() {
    if(global.page=="game" || global.page=="main" || global.page=="text" || global.page=="splash" || global.page=="story") return;
    draw_set_alpha(.80*global.overlay_t);draw_set_color(global.col.bg);draw_rectangle(0,0,WP_W,WP_H,false);draw_set_alpha(1);
    // Wide screens with their own layout.
    if(global.page=="chapters"){wp_chapters_draw();return;}
    if(global.page=="slots"){wp_slots_draw();return;}
    wp_panel(447,112,472,574,.98*global.overlay_t);
    draw_sprite_ext(spr_emblem,0,683,160,.28,.28,0,c_white,1);
    var _title="";var _sub="";
    switch(global.page) {
        case "language": _title="Language / Мова";_sub="Choose your language / Оберіть мову";break;
        case "options":_title=wp_tr("Options","Налаштування");_sub=wp_tr("Make yourself at home.","Налаштуйте гру під себе.");break;
        case "setup":
            var _rec=global.records,_dp=global.diff_pref;
            _title=wp_tr("Survival","Виживання");_sub=wp_tr("How long will you stand?","Скільки ви вистоїте?");
            wp_wrap(483,356,global.mode_pref==2?wp_tr("The waves never end and keep growing. A Colossus leads every eighth.","Хвилі не закінчуються й дедалі сильнішають. Кожну восьму веде Колос."):wp_tr("Eight waves. The last one is led by the Bone Colossus.","Вісім хвиль. Останню веде Кістяний колос."),400);
            wp_wrap(483,480,[wp_tr("Weaker enemies, more aether.","Слабші вороги, більше ефіру."),wp_tr("The way the watch was meant to be.","Варта такою, якою її задумано."),wp_tr("Tougher enemies, less aether.","Живучіші вороги, менше ефіру.")][_dp],400);
            if(global.mode_pref==2)wp_text(683,520,_rec.endless[_dp]>0?wp_tr("Best: wave ","Рекорд: хвиля ")+string(_rec.endless[_dp]):wp_tr("No record yet","Рекорду ще немає"),fnt_ui,global.col.gold,fa_center);
            else if(_rec.stars[_dp]>0){wp_stars(600,531,_rec.stars[_dp],9);wp_text(676,520,wp_tr("Best ","Рекорд ")+wp_clock(_rec.times[_dp]),fnt_ui,global.col.gold);}
            else wp_text(683,520,wp_tr("No record yet","Рекорду ще немає"),fnt_ui,global.col.gold,fa_center);
            break;
        case "pause":_title=room==r_test?wp_tr("Test range paused","Полігон на паузі"):wp_tr("Watch suspended","Варту призупинено");_sub=room==r_test?wp_tr("Resume to try the test controls.","Продовжіть, щоб почати тестування."):wp_tr("The wall can wait a moment.","Стіна зачекає на ваше повернення.");break;
        case "confirm_new":_title=global.confirm_kind=="story"?wp_tr("Begin the chapter?","Почати розділ?"):wp_tr("A new watch?","Нова варта?");_sub=wp_tr("This replaces your autosave. Manual slots are kept.","Це замінить автозбереження. Ручні слоти лишаться.");break;
        case "confirm_overwrite":_title=wp_tr("Overwrite ","Перезаписати ")+wp_slot_name(global.slot_target)+"?";_sub=wp_tr("The expedition saved there will be replaced.","Збережений там похід буде замінено.");break;
        case "confirm_delete":_title=wp_tr("Delete ","Видалити ")+wp_slot_name(global.slot_target)+"?";_sub=wp_tr("This cannot be undone.","Це неможливо скасувати.");break;
        case "choice":
            _title=wp_tr("The Wire awaits","Дріт чекає");_sub=wp_tr("Your word ends the story.","Твоє слово завершить історію.");
            wp_wrap(483,386,wp_tr("The ward holds. The valley lives. The bound souls keep the watch.","Оберіг стоїть. Долина живе. Прив'язані душі й далі несуть варту."),400);
            wp_wrap(483,526,wp_tr("The Wall ends. The souls go free. The valley stands on its own.","Стіна завершиться. Душі стануть вільні. Долина вистоїть сама."),400);
            break;
        case "result":
            _title=o_game.result==1?wp_tr("The wall holds","Стіна вистояла"):wp_tr("The ward has fallen","Оберіг зруйновано");
            _sub=wp_tr("Waves held: ","Відбиті хвилі: ")+string(o_game.wave)+" / "+string(global.rules.total);
            if(global.mode==1)_sub=wp_roman(global.chapter)+"  "+wp_chapter_title(global.chapter)+"   -   "+string(o_game.wave)+" / "+string(global.rules.total);
            if(global.rules.endless)_sub=wp_tr("Waves held: ","Витримано хвиль: ")+string(max(0,o_game.wave-(o_wave.active?1:0)))+"   -   "+wp_difficulty_name(global.difficulty);
            else if(global.mode==0&&room!=r_test)_sub+="   -   "+wp_difficulty_name(global.difficulty);
            wp_text(683,300,wp_tr("Enemies defeated: ","Знищено ворогів: ")+string(o_game.kills),fnt_ui,global.col.gold,fa_center);
            wp_text(683,328,wp_tr("Core integrity: ","Міцність ядра: ")+string(o_game.base_hp)+" / 20",fnt_ui,global.col.teal,fa_center);
            wp_text(683,356,wp_tr("Time: ","Час: ")+wp_clock(o_game.elapsed),fnt_ui,global.col.muted,fa_center);
            if(o_game.result==1) {
                wp_stars(683-12*2.4,404,min(wp_rating(o_game.base_hp),floor(global.result_time/.45)),12);
            }
            if(o_game.new_record&&global.result_time>1.6)wp_text(683,424,wp_tr("NEW RECORD","НОВИЙ РЕКОРД"),fnt_ui,global.col.gold,fa_center);
            break;
    }
    wp_text(683,213,_title,fnt_heading,global.col.text,fa_center);
    wp_text(683,global.page=="pause"||global.page=="options"?259:265,_sub,fnt_ui,global.col.muted,fa_center);
}
function wp_button_label(_action) {
    if(string_copy(_action,1,4)=="lab_")return wp_sandbox_label(_action);
    switch(_action) {
        case "sandbox":return wp_tr("Test room [F2]","Тестова кімната [F2]");
        case "continue":return wp_tr("Continue","Продовжити");
        case "story":return wp_tr("Story mode","Сюжетний режим");
        case "loadgame":return wp_tr("Load game","Завантажити гру");
        case "new":return wp_tr("Survival","Виживання");
        case "mode0":return wp_tr("Eight waves","Вісім хвиль");
        case "mode2":return wp_tr("Endless watch","Нескінченна варта");
        case "diff0":case "diff1":case "diff2":return wp_difficulty_name(real(string_char_at(_action,5)));
        case "difficulty":return wp_tr("Difficulty: ","Складність: ")+wp_difficulty_name(global.diff_pref);
        case "setup_start":return wp_tr("Take the watch","Стати на варту");
        case "shake":return wp_tr("Shake: ","Тремтіння: ")+(global.shake_on?wp_tr("on","так"):wp_tr("off","ні"));
        case "hints":return wp_tr("Hints: ","Підказки: ")+(global.hints?wp_tr("on","так"):wp_tr("off","ні"));
        case "confirm_new":return global.confirm_kind=="story"?wp_tr("Begin the chapter","Почати розділ"):wp_tr("Begin a new watch","Почати нову варту");
        case "story_play":return global.story_sel<global.story.unlocked?(global.story.stars[global.story_sel]>0?wp_tr("Replay chapter","Пройти знову"):wp_tr("Play chapter","Грати розділ")):wp_tr("Locked","Заблоковано");
        case "story_next":return wp_tr("Continue the story","Продовжити історію");
        case "choice_keep":return wp_tr("Relight the Wall","Запалити Стіну знову");
        case "choice_free":return wp_tr("Release the dead","Відпустити мертвих");
        case "confirm_overwrite":return wp_tr("Overwrite","Перезаписати");
        case "confirm_delete":return wp_tr("Delete","Видалити");
        case "cancel_slot":return wp_tr("Cancel","Скасувати");
        case "delslot0":case "delslot1":case "delslot2":case "delslot3":return wp_tr("Delete","Видалити");
        case "retry":return wp_tr("Try again","Спробувати знову");
        case "options":return wp_tr("Options","Налаштування");
        case "guide":return wp_tr("Field guide","Польовий довідник");
        case "credits":return wp_tr("About & credits","Про гру та авторів");
        case "quit":return wp_tr("Exit game","Вийти з гри");
        case "back":return wp_tr("Back","Назад");
        case "cancel":return wp_tr("Keep current autosave","Залишити автозбереження");
        case "english":return "English";
        case "ukrainian":return "Українська";
        case "language":return wp_tr("Language: English","Мова: українська");
        case "music":return wp_tr("Music","Музика")+"     "+string(round(global.music_volume*100))+"%";
        case "sfx":return wp_tr("Sound effects","Звукові ефекти")+"     "+string(round(global.sfx_volume*100))+"%";
        case "fullscreen":return wp_tr("Fullscreen","Повний екран")+": "+(global.fullscreen?wp_tr("on","так"):wp_tr("off","ні"));
        case "effects":return wp_tr("Ambient effects","Ефекти оточення")+": "+(global.effects?wp_tr("on","так"):wp_tr("off","ні"));
        case "resume":return wp_tr("Resume","Продовжити");
        case "save":return wp_tr("Save game","Зберегти гру");
        case "load":return wp_tr("Load game","Завантажити гру");
        case "menu":return room==r_test||(instance_exists(o_game)&&o_game.result!=0)?wp_tr("Main menu","Головне меню"):wp_tr("Save & main menu","Зберегти й до меню");
        case "text_next":return wp_tr("Next page","Наступна сторінка");
        case "wave":return instance_exists(o_wave)&&o_wave.active?(wp_can_start_wave()?wp_tr("Call early [Space]  +","Виклик раніше [Пробіл]  +")+string(wp_early_bonus()):wp_tr("Wave in progress","Хвиля триває")):wp_tr("Start wave  [Space]","Почати хвилю [Пробіл]");
        case "speed":return wp_tr("Speed ","Темп ")+string(o_game.time_scale)+"x [F]";
        case "pause":return wp_tr("Pause","Пауза")+" [Esc]";
        case "build0":case "build1":case "build2":case "build3":
            var _k=real(string_char_at(_action,6));return string(_k+1)+"  "+wp_tower_name(_k)+"   "+string(global.towers[_k].cost);
        case "upgrade":
            var _t=wp_selected_tower();
            return instance_exists(_t)&&_t.level>=3?wp_tr("Maximum level","Найвищий рівень"):wp_tr("Upgrade [U]","Покращити [U]")+(instance_exists(_t)?"   "+string(wp_upgrade_cost(_t)):"");
        case "sell":
            var _t=wp_selected_tower();return wp_tr("Sell [X]","Продати [X]")+(instance_exists(_t)?"  +"+string(round(_t.invested*.7)):"");
        case "target":
            var _t=wp_selected_tower();return instance_exists(_t)?wp_tr("Target: ","Ціль: ")+wp_target_name(_t.target_mode)+"  [T]":"";
    }
    return _action;
}
function wp_button_enabled(_action) {
    if(room==r_test&&(_action=="save"||_action=="load"||_action=="guide"))return false;
    if(_action=="lab_cycle")return !o_wave.active;
    if(!wp_button_visible(_action))return false;
    switch(_action) {
        case "continue":case "load":case "loadgame":return wp_any_save();
        case "story_play":return global.story_sel<global.story.unlocked;
        case "story_next":return instance_exists(o_game)&&global.mode==1&&o_game.result==1;
        case "slot0":case "slot1":case "slot2":case "slot3":
            var _slot=real(string_char_at(_action,5)),_state=global.slot_info[_slot].state;
            // Load: any readable slot. Save: manual slots only (the autosave belongs to the game).
            return global.slot_mode=="load"?(_state=="ok"||_state=="recovered"):_slot>0;
        case "delslot0":case "delslot1":case "delslot2":case "delslot3":return global.slot_info[real(string_char_at(_action,8))].state!="empty";
        case "wave":return wp_can_start_wave();
        case "ability0":case "ability1":return wp_ability_ready(real(string_char_at(_action,8)));
        case "spec1":case "spec2":var _t=wp_selected_tower();return instance_exists(_t)&&_t.level==3&&o_game.gold>=wp_spec_cost(_t.tower_kind);
        case "build0":case "build1":case "build2":case "build3":
            var _k=real(string_char_at(_action,6));
            return instance_exists(o_game.selected_pad)&&!instance_exists(wp_selected_tower())&&o_game.gold>=global.towers[_k].cost;
        case "upgrade":var _t=wp_selected_tower();return instance_exists(_t)&&_t.level<3&&o_game.gold>=wp_upgrade_cost(_t);
        case "sell":case "target":return instance_exists(wp_selected_tower());
    }
    return true;
}
function wp_action(_action) {
    wp_sound(snd_click,.65);
    if(string_copy(_action,1,4)=="lab_"){wp_sandbox_action(_action);return;}
    if(string_copy(_action,1,7)=="chapter"){global.story_sel=clamp(real(string_char_at(_action,8)),0,WP_CHAPTERS-1);return;}
    if(string_copy(_action,1,4)=="slot"){wp_slot_click(real(string_char_at(_action,5)));return;}
    if(string_copy(_action,1,7)=="delslot"){global.slot_target=real(string_char_at(_action,8));wp_page("confirm_delete");return;}
    switch(_action) {
        case "story":wp_story_open();break;
        case "story_play":
            global.confirm_kind="story";
            if(file_exists(global.file_prefix+"save.json"))wp_page("confirm_new");else wp_story_start(global.story_sel);
            break;
        case "story_next":wp_story_epilogue();break;
        case "choice_keep":wp_story_choose(1);break;
        case "choice_free":wp_story_choose(2);break;
        case "confirm_overwrite":wp_save_slot(global.slot_target);wp_slots_refresh();wp_page("slots");break;
        case "confirm_delete":wp_delete_slot(global.slot_target);wp_page("slots");break;
        case "cancel_slot":wp_page("slots");break;
        case "sandbox":global.pending_load=undefined;global.resume_text=false;wp_room_goto(r_test);break;
        case "continue":wp_load();break;
        case "load":case "loadgame":wp_slots_open("load");break;
        case "new":
            global.return_page="main";wp_page("setup");break;
        case "mode0":case "mode2":global.mode_pref=real(string_char_at(_action,5));wp_settings_save();break;
        case "diff0":case "diff1":case "diff2":global.diff_pref=real(string_char_at(_action,5));wp_settings_save();break;
        case "difficulty":global.diff_pref=(global.diff_pref+1)mod 3;wp_settings_save();break;
        case "shake":global.shake_on=!global.shake_on;wp_settings_save();break;
        case "hints":global.hints=!global.hints;wp_settings_save();break;
        case "setup_start":
            global.confirm_kind="survival";
            if(file_exists(global.file_prefix+"save.json")) wp_page("confirm_new");else wp_new_game(global.mode_pref,global.diff_pref);break;
        case "confirm_new":if(global.confirm_kind=="story")wp_story_start(global.story_sel);else wp_new_game(global.mode_pref,global.diff_pref);break;
        case "retry":if(global.mode==1)wp_story_start(global.chapter,true,global.difficulty);else wp_new_game(global.mode,global.difficulty);break;
        case "cancel":wp_page(global.confirm_kind=="story"?"chapters":"main");break;
        case "quit":game_end();break;
        case "options":global.return_page=global.page;wp_page("options");break;
        case "language":wp_page("language");break;
        case "english":case "ukrainian":
            global.lang=_action=="english"?"en":"uk";global.language_chosen=true;global.notice_time=0;wp_settings_save();
            if(room==r_boot)wp_room_goto(r_menu);else wp_page("options");break;
        case "music":global.music_volume=round(global.music_volume*10)/10+.1;if(global.music_volume>1.01)global.music_volume=0;wp_audio_apply();wp_settings_save();break;
        case "sfx":global.sfx_volume=round(global.sfx_volume*10)/10+.1;if(global.sfx_volume>1.01)global.sfx_volume=0;wp_settings_save();break;
        case "fullscreen":global.fullscreen=!global.fullscreen;window_set_fullscreen(global.fullscreen);wp_settings_save();break;
        case "effects":global.effects=!global.effects;wp_settings_save();break;
        case "back":
            if(room==r_text){global.resume_text=global.text_return==r_game;wp_room_goto(global.text_return);}else wp_page(global.return_page);break;
        case "guide":case "credits":
            global.text_page=_action=="credits"?WP_GUIDE_PAGES-1:0;global.text_return=instance_exists(o_game)?r_game:r_menu;
            if(instance_exists(o_game)) { if(!wp_save()) break; global.pending_load=wp_read_save(); }
            wp_room_goto(r_text);break;
        case "text_next":global.text_page=(global.text_page+1)mod WP_GUIDE_PAGES;break;
        case "pause":wp_page("pause");break;
        case "resume":wp_page("game");break;
        case "save":wp_slots_open("save");break;
        case "menu":
            if(room!=r_test&&instance_exists(o_game)&&o_game.result==0)if(!wp_save())break;
            global.pending_load=undefined;wp_room_goto(r_menu);break;
        case "wave":wp_start_wave();break;
        case "speed":o_game.time_scale=o_game.time_scale mod 3+1;break;
        case "build0":case "build1":case "build2":case "build3":wp_build(o_game.selected_pad,real(string_char_at(_action,6)));break;
        case "upgrade":wp_upgrade(wp_selected_tower());break;
        case "spec1":case "spec2":wp_specialize(wp_selected_tower(),real(string_char_at(_action,5)));break;
        case "ability0":case "ability1":wp_ability_use(real(string_char_at(_action,8)));break;
        case "sell":wp_sell(wp_selected_tower());break;
        case "target":wp_cycle_target(wp_selected_tower());break;
    }
}

// Buttons that exist on a page but only apply in some situations are not drawn (and cannot be clicked) otherwise.
function wp_button_visible(_action) {
    switch(_action) {
        case "sandbox":return global.dev;
        // The middle of the battle panel: tower cards, or the selected tower.
        case "build0":case "build1":case "build2":case "build3":return !instance_exists(wp_selected_tower());
        case "target":case "sell":return instance_exists(wp_selected_tower());
        case "upgrade":var _t=wp_selected_tower();return instance_exists(_t)&&_t.level<3;
        case "spec1":case "spec2":var _t=wp_selected_tower();return instance_exists(_t)&&_t.level==3;
        case "story_next":return instance_exists(o_game)&&global.mode==1&&o_game.result==1;
    }
    return true;
}

// Renders at the resolution of the window (1x to 3x of the 1366x768 layout) and reads the mouse in room coordinates.
function wp_view_update() {
    var _ww=window_get_width(),_wh=window_get_height();
    if(_ww>0&&_wh>0) {
        var _s=clamp(min(_ww/WP_W,_wh/WP_H),1,3),_sw=round(WP_W*_s),_sh=round(WP_H*_s);
        if(surface_exists(application_surface)&&(surface_get_width(application_surface)!=_sw||surface_get_height(application_surface)!=_sh))surface_resize(application_surface,_sw,_sh);
    }
    if(global.test_mode)return;   // tests move the pointer themselves
    var _p=application_get_position();
    if(_p[2]>_p[0]&&_p[3]>_p[1]) {
        global.mx=(window_mouse_get_x()-_p[0])/(_p[2]-_p[0])*WP_W;
        global.my=(window_mouse_get_y()-_p[1])/(_p[3]-_p[1])*WP_H;
    }
}

// Jagged light between two points (lightning); _width 0 draws a straight streak.
function wp_bolt(_a,_b,_color,_width,_alpha,_seed) {
    var _n=_width==0?1:max(3,round(point_distance(_a[0],_a[1],_b[0],_b[1])/18)),_dir=point_direction(_a[0],_a[1],_b[0],_b[1])+90,_px=_a[0],_py=_a[1];
    gpu_set_blendmode(bm_add);
    for(var _i=1;_i<=_n;++_i) {
        var _t=_i/_n,_o=_i==_n?0:(wp_hash(_seed,_i)-.5)*20,_x=lerp(_a[0],_b[0],_t)+lengthdir_x(_o,_dir),_y=lerp(_a[1],_b[1],_t)+lengthdir_y(_o,_dir);
        draw_set_color(_color);draw_set_alpha(.3*_alpha);draw_line_width(_px,_py,_x,_y,7+_width*4);
        draw_set_color(c_white);draw_set_alpha(.95*_alpha);draw_line_width(_px,_py,_x,_y,1.5+_width);
        _px=_x;_py=_y;
    }
    gpu_set_blendmode(bm_normal);draw_set_alpha(1);
    wp_glow(_b[0],_b[1],22+_width*8,_color,.7*_alpha);
}

// Buttons that show a current choice (mode, difficulty).
function wp_button_selected(_action) {
    switch(_action) {
        case "mode0":case "mode2":return global.mode_pref==real(string_char_at(_action,5));
        case "diff0":case "diff1":case "diff2":return global.diff_pref==real(string_char_at(_action,5));
        case "ability0":return instance_exists(o_game)&&o_game.aiming;
    }
    return false;
}
// Card beside the battle panel: title, wrapped text and an optional line of numbers.
function wp_tooltip(_title,_text,_line="") {
    draw_set_font(fnt_ui);
    var _th=string_height_ext(_text,27/WP_TXT,312/WP_TXT)*WP_TXT,_h=_th+(_line==""?56:84),_y=684-_h;
    wp_panel(706,_y,342,_h,.98);
    wp_text(722,_y+12,_title,fnt_ui,global.col.gold);
    wp_wrap(722,_y+40,_text,312,global.col.text);
    if(_line!="")wp_text(722,_y+44+_th,_line,fnt_ui,global.col.teal);
}
// Part of a disc, clockwise from the top; _part 0..1.
function wp_pie(_x,_y,_radius,_part,_color,_alpha) {
    if(_part<=0)return;
    var _n=max(2,ceil(_part*36));
    draw_primitive_begin(pr_trianglefan);
    draw_vertex_color(_x,_y,_color,_alpha);
    for(var _i=0;_i<=_n;++_i)draw_vertex_color(_x+lengthdir_x(_radius,90-360*_part*_i/_n),_y+lengthdir_y(_radius,90-360*_part*_i/_n),_color,_alpha);
    draw_primitive_end();
}
function wp_ability_icon(_a,_x,_y,_ready) {
    if(_a==0) {
        for(var _i=0;_i<3;++_i){var _ox=(_i-1)*13,_oy=(_i mod 2)*9-4;wp_glow(_x+_ox+6,_y+_oy-10,9,global.col.fire,_ready?.5:.15);wp_glow(_x+_ox,_y+_oy+4,11,global.col.fire,_ready?.95:.3);wp_glow(_x+_ox,_y+_oy+4,5,c_white,_ready?.9:.2);}
        return;
    }
    draw_set_color(_ready?global.col.teal:global.col.line);draw_set_alpha(1);
    draw_circle(_x,_y,17,true);draw_circle(_x,_y,16,true);
    draw_line_width(_x,_y,_x,_y-11,2.5);draw_line_width(_x,_y,_x+8,_y+4,2.5);
    if(_ready)wp_glow(_x,_y,30,global.col.teal,.25);
}
