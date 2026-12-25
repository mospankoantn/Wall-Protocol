matrix_set(matrix_world,matrix_build_identity());
if(!instance_exists(o_game)||!o_game.ready)exit;
if(global.page=="story"&&!is_undefined(global.cutscene)){wp_cutscene_draw();exit;}
var _g=o_game;
var _low=_g.base_hp<=6;
// Wave progress: enemies still to spawn plus those alive on the road.
var _total=array_length(o_wave.queue);
var _left=o_wave.active?instance_number(o_enemy)+max(0,_total-o_wave.spawn_index):0;
var _progress=(o_wave.active&&_total>0)?clamp(1-_left/_total,0,1):0;
wp_panel(0,0,1060,77,.97);
draw_sprite_ext(spr_emblem,0,42,38,.23,.23,0,c_white,1);
wp_text(79,14,"WALL PROTOCOL",fnt_ui,global.col.gold);
wp_text(79,41,global.mode==1&&room!=r_test?wp_roman(global.chapter)+"  "+wp_chapter_title(global.chapter):(global.rules.endless?wp_tr("Endless watch","Нескінченна варта"):wp_tr("Survival","Виживання"))+"  -  "+wp_difficulty_name(global.difficulty),fnt_ui,global.col.muted);
wp_text(433,15,wp_tr("CORE INTEGRITY","МІЦНІСТЬ ЯДРА"),fnt_ui,global.col.muted);
draw_set_color(global.col.bg);draw_rectangle(434,46,634,55,false);
var _bar=_low?merge_color(global.col.red,c_white,.18+.18*sin(global.ui_time*8)):global.col.teal,_bar_hi=merge_color(_bar,c_white,.4);
draw_rectangle_color(434,46,434+200*max(0,_g.base_hp/20),55,_bar_hi,_bar_hi,_bar,_bar,false);
draw_set_color(global.col.bg);draw_set_alpha(.55);
for(var _tick=1;_tick<20;++_tick)draw_line(434+_tick*10,46,434+_tick*10,55);
draw_set_alpha(1);draw_set_color(global.col.line);draw_rectangle(434,46,634,55,true);
wp_text(653,35,string(max(0,_g.base_hp))+" / 20",fnt_ui,_low?global.col.red:global.col.text);
wp_text(819,15,wp_tr("WAVE","ХВИЛЯ"),fnt_ui,global.col.muted);
wp_text(819,41,string(_g.wave)+(global.rules.endless?"":" / "+string(global.rules.total)),fnt_ui,global.col.gold);
draw_set_color(global.col.bg);draw_rectangle(886,46,970,55,false);
var _gold_hi=merge_color(global.col.gold,c_white,.4);
draw_rectangle_color(886,46,886+84*_progress,55,_gold_hi,_gold_hi,global.col.gold,global.col.gold,false);
draw_set_color(global.col.line);draw_rectangle(886,46,970,55,true);
wp_text(1028,41,wp_clock(_g.elapsed),fnt_ui,global.col.muted,fa_right);
wp_panel(1060,0,306,768,.99);
wp_text(1084,14,wp_tr("DEFENSE COMMAND","ОБОРОНА РУБЕЖУ"),fnt_ui,global.col.gold);
shown_gold=lerp(shown_gold,_g.gold,.18);if(abs(shown_gold-_g.gold)<.6)shown_gold=_g.gold;
wp_glow(1103,72,32,global.col.gold,.26+.1*sin(global.ui_time*2));
wp_spr(spr_aether,0,1103,72,.57,.57,0,c_white,1);
wp_text(1136,48,string(round(shown_gold)),fnt_heading,shown_gold<_g.gold?global.col.gold:(shown_gold>_g.gold?global.col.red:global.col.text));
wp_text(1342,62,wp_tr("aether","ефір"),fnt_ui,global.col.muted,fa_right);
wp_rule(1084,106,258);
wp_text(1084,230,o_wave.active?wp_tr("CURRENT ASSAULT","ПОТОЧНИЙ ШТУРМ"):wp_tr("NEXT ASSAULT","НАСТУПНИЙ ШТУРМ"),fnt_ui,global.col.gold);
if(o_wave.active)wp_text(1342,230,wp_tr(string(_left)+" left","ще "+string(_left)),fnt_ui,global.col.muted,fa_right);
// Composition of the wave: four icons in a row, details on hover.
var _shown=room==r_test?o_sandbox.test_wave:clamp(_g.wave+(o_wave.active?0:1),1,global.rules.total),_counts=wp_wave_counts(_shown),_slot=0,_tip=-1;
for(var _k=0;_k<array_length(_counts);++_k) {
    if(_counts[_k]<=0)continue;
    var _sx=1084+(_slot mod 4)*65,_sy=256+(_slot div 4)*36,_over=point_in_rectangle(global.mx,global.my,_sx,_sy,_sx+62,_sy+34);
    if(_over){_tip=_k;draw_set_color(global.col.line);draw_set_alpha(.5);draw_roundrect(_sx-2,_sy,_sx+61,_sy+34,false);draw_set_alpha(1);}
    wp_spr(global.enemies[_k].sprite,0,_sx+15,_sy+17,_k==3?.38:.5,_k==3?.38:.5,0,c_white,1);
    wp_text(_sx+34,_sy+6,string(_counts[_k]),fnt_ui,global.col.text);
    _slot++;
}
var _tower=wp_selected_tower(),_pad=_g.selected_pad;
wp_panel(0,696,1060,72,.94);
var _hint=wp_hint_text();
if(_hint!="") {
    // Advice of the first chapter takes the place of the usual line.
    wp_glow(38,720,20,global.col.teal,.5+.25*sin(global.ui_time*4));
    wp_text(60,708,_hint,fnt_ui,global.col.teal);
} else if(instance_exists(_tower)) {
    var _k=_tower.tower_kind,_l=_tower.level,_sp=_tower.spec;
    wp_text(28,708,wp_tower_name(_k)+"  /  "+(_sp>0?wp_spec_name(_k,_sp):wp_tr("Level ","Рівень ")+string(_l))+"     "+wp_tr("Damage ","Шкода ")+string(round(wp_tower_damage(_k,_l,_sp)))+"     "+wp_tr("Range ","Радіус ")+string(wp_tower_range(_k,_l,_sp)),fnt_ui,global.col.gold);
} else wp_text(28,708,instance_exists(_pad)?wp_tr("Empty foundation. Choose a tower.","Вільна основа. Оберіть вежу."):wp_tr("Select a stone foundation to raise a tower.","Оберіть кам'яну основу, щоб збудувати вежу."),fnt_ui,global.col.gold);
wp_text(28,738,wp_tr("1-4 Build    U Upgrade    X Sell    T Target    Q E Abilities    Space Wave    F Speed    Esc Pause","1-4 Будувати    U Покращити    X Продати    T Ціль    Q E Здібності    Пробіл Хвиля    F Темп    Esc Пауза"),fnt_ui,global.col.muted);
// Middle of the panel: what the next level brings, or the path already taken.
if(instance_exists(_tower)&&_tower.level<3) {
    var _k=_tower.tower_kind,_l=_tower.level;
    wp_text(1084,332,wp_tr("Level ","Рівень ")+string(_l)+"  »  "+string(_l+1),fnt_ui,global.col.gold);
    wp_text(1084,358,wp_tr("Damage ","Шкода ")+string(round(wp_tower_damage(_k,_l)))+"  »  "+string(round(wp_tower_damage(_k,_l+1))),fnt_ui,global.col.text);
    var _extra=_k==1?wp_tr("Blast ","Вибух ")+string(wp_tower_radius(1,_l))+"  »  "+string(wp_tower_radius(1,_l+1)):(_k==2?wp_tr("Slow ","Сповільнення ")+string(round((1-wp_tower_slow(_l))*100))+"%  »  "+string(round((1-wp_tower_slow(_l+1))*100))+"%":wp_tr("Shot every ","Постріл ")+string_format(wp_tower_rate(_k,_l),1,2)+"  »  "+string_format(wp_tower_rate(_k,_l+1),1,2)+wp_tr(" s"," с"));
    wp_text(1084,384,_extra,fnt_ui,global.col.teal);
} else if(instance_exists(_tower)&&_tower.level==4) {
    wp_text(1084,332,wp_spec_name(_tower.tower_kind,_tower.spec),fnt_ui,wp_tower_color(_tower.tower_kind));
    wp_wrap(1084,358,wp_spec_desc(_tower.tower_kind,_tower.spec),258);
}
wp_text(1084,576,wp_tr("ABILITIES","ЗДІБНОСТІ"),fnt_ui,global.col.gold);
if(global.save_flash<=0)wp_text(1084,720,room==r_test?wp_tr("Test: saves disabled","Тест: запис вимкнено"):wp_tr("Auto-save enabled","Автозбереження ввімкнено"),fnt_ui,global.col.muted);
// Details of whatever is under the pointer.
if(global.page=="game"&&room!=r_test) {
    if(_tip>=0)wp_tooltip(wp_enemy_name(_tip),wp_enemy_desc(_tip),wp_tr("Health ","Здоров'я ")+string(wp_enemy_hp(_tip,wp_wave_eff(_shown)))+"   "+wp_tr("Speed ","Швидкість ")+string(global.enemies[_tip].speed));
    with(o_button)if(hovered&&page=="game"&&wp_button_visible(action)) {
        if(string_copy(action,1,5)=="build"){var _k=real(string_char_at(action,6));wp_tooltip(wp_tower_name(_k),wp_tower_desc(_k),wp_tr("Damage ","Шкода ")+string(global.towers[_k].damage)+"   "+wp_tr("Range ","Радіус ")+string(global.towers[_k].range)+"   "+string(global.towers[_k].rate)+wp_tr(" s"," с"));}
        else if(string_copy(action,1,4)=="spec"){var _k=_tower.tower_kind,_s=real(string_char_at(action,5));wp_tooltip(wp_spec_name(_k,_s),wp_spec_desc(_k,_s),wp_tr("Damage ","Шкода ")+string(round(wp_tower_damage(_k,4,_s)))+"   "+wp_tr("Range ","Радіус ")+string(wp_tower_range(_k,4,_s)));}
        else if(string_copy(action,1,7)=="ability"){var _a=real(string_char_at(action,8));wp_tooltip(wp_ability_name(_a),wp_ability_desc(_a),wp_tr("Recharge ","Перезарядка ")+string(wp_ability_total(_a))+wp_tr(" s"," с"));}
        else if(action=="wave"&&o_wave.active&&wp_wave_early())wp_tooltip(wp_tr("Call the next wave","Викликати наступну хвилю"),wp_tr("The reward for this wave is paid at once, plus 5 for every living enemy.","Нагороду за цю хвилю дають одразу, і ще 5 за кожного живого ворога."));
    }
}
// Health of the Colossus in the bottom bar (the field stays clear); the notch marks its second phase.
if(instance_exists(o_boss)&&global.page=="game") {
    var _boss=instance_find(o_boss,0),_bcol=_boss.enraged?global.col.red:global.col.purple;
    wp_text(808,708,wp_enemy_name(3),fnt_ui,_bcol,fa_right);
    draw_set_color(global.col.bg);draw_rectangle(820,713,1040,725,false);
    draw_rectangle_color(820,713,820+220*max(0,_boss.hp/_boss.max_hp),725,merge_color(_bcol,c_white,.4),merge_color(_bcol,c_white,.4),_bcol,_bcol,false);
    draw_set_color(global.col.line);draw_rectangle(820,713,1040,725,true);
    draw_set_color(global.col.text);draw_line(930,710,930,728);
}
// Stopped time: cold light over the field and the seconds left.
if(_g.stop_t>0) {
    draw_set_color(global.col.teal);draw_set_alpha(.10*min(1,_g.stop_t*2));draw_rectangle(0,77,WP_FIELD,696,false);draw_set_alpha(1);
    wp_text_a(WP_FIELD/2,640,wp_tr("TIME STANDS STILL  ","ЧАС ЗАВМЕР  ")+string_format(_g.stop_t,1,1),fnt_ui,global.col.teal,fa_center,1);
}
// Aiming the fire rain.
if(_g.aiming&&global.page=="game"&&point_in_rectangle(global.mx,global.my,0,77,WP_FIELD,696)) {
    wp_ring_fx(global.mx,global.my,85,global.col.fire,.9);wp_glow(global.mx,global.my,85,global.col.fire,.22+.06*sin(global.ui_time*8));
    draw_set_color(global.col.fire);draw_set_alpha(.7);draw_circle(global.mx,global.my,85,true);draw_set_alpha(1);
}
// The core label lives here (not in o_core) so decorations can never cover it.
if(instance_exists(o_core)) {
    var _core_label=wp_tr("THE CORE","ЯДРО");
    draw_set_font(fnt_ui);
    var _cw=wp_text_width(_core_label)+20;
    draw_set_color(global.col.bg);draw_set_alpha(.72);
    draw_roundrect(o_core.x-_cw/2,o_core.y+48,o_core.x+_cw/2,o_core.y+75,false);
    draw_set_alpha(1);
    wp_text(o_core.x,o_core.y+51,_core_label,fnt_ui,global.col.teal,fa_center);
    // Red frame while the core is being hit.
    if(o_core.flash>0) {
        draw_set_color(global.col.red);draw_set_alpha(min(.4,o_core.flash*.7));
        draw_rectangle(0,77,WP_FIELD,113,false);draw_rectangle(0,660,WP_FIELD,696,false);
        draw_rectangle(0,113,36,660,false);draw_rectangle(WP_FIELD-36,113,WP_FIELD,660,false);
        draw_set_alpha(1);
    }
}
// Wave banner: fades in, holds, fades out (timer lives in o_wave and only runs while the game runs).
if(o_wave.banner_t>0&&global.page=="game") {
    var _bt=o_wave.banner_t,_ba=clamp(min((2.4-_bt)/.3,_bt/.6),0,1),_final=_g.wave>=global.rules.total&&array_length(global.rules.boss)>0;
    var _bc=_final?global.col.red:global.col.gold;
    draw_set_color(global.col.bg);draw_set_alpha(.55*_ba);draw_rectangle(0,282,WP_FIELD,372,false);
    draw_set_color(_bc);draw_set_alpha(.5*_ba);draw_line(0,282,WP_FIELD,282);draw_line(0,372,WP_FIELD,372);
    draw_set_alpha(1);
    wp_text_a(WP_FIELD/2,291,_final?wp_tr("FINAL WAVE","ОСТАННЯ ХВИЛЯ"):wp_tr("WAVE ","ХВИЛЯ ")+string(_g.wave),fnt_heading,_bc,fa_center,_ba);
    var _line=o_wave.caption!=""?o_wave.caption:(array_contains(o_wave.queue,3)?wp_tr("The Bone Colossus marches.","Кістяний колос наближається."):wp_tr("The dead are on the road.","Мерці на дорозі."));
    wp_text_a(WP_FIELD/2,336,_line,fnt_ui,o_wave.caption!=""?global.col.text:global.col.muted,fa_center,_ba);
}
wp_overlay();
