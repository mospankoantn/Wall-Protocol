if(page!=global.page)exit;
if(!wp_button_visible(action))exit;
var _enabled=wp_button_enabled(action),_hot=_enabled&&(hovered||global.focus_button==id);
var _by=y+((_hot&&hovered&&mouse_check_button(mb_left))?1:0);
var _inner=_enabled?merge_color(make_color_rgb(27,40,47),make_color_rgb(62,66,56),hover_t):make_color_rgb(16,27,33);
var _outer=_enabled?merge_color(make_color_rgb(14,24,30),make_color_rgb(34,38,33),hover_t):make_color_rgb(12,20,26);
draw_set_alpha(.97);draw_roundrect_color(x,_by,x+button_w,_by+button_h,_inner,_outer,false);
draw_set_color(_hot?global.col.gold:global.col.line);draw_roundrect(x,_by,x+button_w,_by+button_h,true);
draw_set_alpha(.12+.14*hover_t);draw_set_color(c_white);draw_line(x+8,_by+2,x+button_w-8,_by+2);draw_set_alpha(1);
if(hover_t>.02){draw_set_alpha(hover_t);draw_set_color(global.col.gold);draw_rectangle(x,_by+10,x+2+3*hover_t,_by+button_h-10,false);draw_set_alpha(1);}
draw_set_font(fnt_ui);draw_set_valign(fa_top);
if(string_copy(action,1,5)=="build") {
    // Tower card: picture, hotkey and short name, aether cost (red when it cannot be afforded).
    var _k=real(string_char_at(action,6)),_cfg=global.towers[_k],_afford=instance_exists(o_game)&&o_game.gold>=_cfg.cost,_my=_by+button_h/2;
    if(_enabled)wp_glow(x+25,_my,24,wp_tower_color(_k),.18+.2*hover_t);
    wp_spr(_cfg.sprite,0,x+25,_my+2,.52,.52,0,_enabled?c_white:make_color_rgb(120,135,140),_enabled?1:.6);
    draw_set_font(fnt_ui);
    wp_text_fit(x+50,_my-24,string(_k+1)+" "+wp_tower_short(_k),button_w-56,fnt_ui,_enabled?(_hot?global.col.gold:global.col.text):make_color_rgb(110,128,134));
    wp_spr(spr_aether,0,x+58,_my+12,.24,.24,0,c_white,_afford?1:.5);
    draw_set_color(_afford?global.col.gold:global.col.red);wp_draw_text(x+72,_my+1,string(_cfg.cost));
} else if(string_copy(action,1,4)=="spec") {
    // One of the two paths of a level 3 tower.
    var _s=real(string_char_at(action,5)),_t=wp_selected_tower(),_kind=_t.tower_kind,_my=_by+button_h/2;
    wp_glow(x+30,_my,28,wp_tower_color(_kind),.2+.2*hover_t);
    wp_spr(global.towers[_kind].sprite,2+_s,x+30,_my+2,.54,.54,0,_enabled?c_white:make_color_rgb(120,135,140),_enabled?1:.6);
    draw_set_font(fnt_ui);
    wp_text_fit(x+62,_my-24,string(_s)+"  "+wp_spec_name(_kind,_s),button_w-72,fnt_ui,_enabled?(_hot?global.col.gold:global.col.text):make_color_rgb(110,128,134));
    wp_spr(spr_aether,0,x+70,_my+12,.24,.24,0,c_white,_enabled?1:.5);
    draw_set_color(_enabled?global.col.gold:global.col.red);wp_draw_text(x+84,_my+1,string(wp_spec_cost(_kind)));
} else if(string_copy(action,1,7)=="ability") {
    // Ability of the warden: icon, name, and a dark sector that shrinks while it recharges.
    var _a=real(string_char_at(action,8)),_left=wp_ability_left(_a),_cx=x+button_w/2,_cy=_by+38;
    wp_ability_icon(_a,_cx,_cy,_left<=0);
    draw_set_alpha(1);
    if(_left>0){wp_pie(_cx,_cy,27,_left/wp_ability_total(_a),c_black,.62);wp_text(_cx,_cy-11,string(ceil(_left)),fnt_ui,global.col.text,fa_center);}
    wp_text(x+9,_by+5,_a==0?"Q":"E",fnt_ui,_left<=0?global.col.gold:global.col.muted);
    draw_set_font(fnt_ui);
    wp_text_fit(_cx,_by+button_h-25,wp_ability_name(_a),button_w-10,fnt_ui,_left<=0?(_hot?global.col.gold:global.col.text):make_color_rgb(110,128,134),fa_center);
} else if(string_copy(action,1,7)=="chapter") {
    // Chapter list entry: roman numeral, title, and stars or a lock.
    var _c=real(string_char_at(action,8)),_open=_c<global.story.unlocked,_cur=global.story_sel==_c;
    var _ty2=_by+(button_h-wp_text_height("A"))/2;
    draw_set_halign(fa_left);
    draw_set_color(_open?(_hot||_cur?global.col.gold:global.col.text):make_color_rgb(94,113,119));
    wp_draw_text(x+18,_ty2,wp_roman(_c));
    wp_draw_text(x+70,_ty2,_open?wp_chapter_title(_c):wp_tr("???","???"));
    if(_open)wp_stars(x+button_w-72,_by+button_h/2,global.story.stars[_c],7);
    else wp_text(x+button_w-18,_ty2,wp_tr("locked","закрито"),fnt_ui,make_color_rgb(94,113,119),fa_right);
    if(_cur){draw_set_color(global.col.gold);draw_roundrect(x+1,_by+1,x+button_w-1,_by+button_h-1,true);}
} else if(string_copy(action,1,4)=="slot") {
    // Save slot card: title, state of the run and date; red text for a damaged file.
    var _n=real(string_char_at(action,5)),_info=global.slot_info[_n];
    var _col=_enabled?(_hot?global.col.gold:global.col.text):make_color_rgb(110,128,134);
    draw_set_halign(fa_left);
    draw_set_color(_info.state=="damaged"?global.col.red:_col);wp_draw_text(x+16,_by+8,wp_slot_title(_n));
    draw_set_color(_info.state=="damaged"?global.col.red:global.col.muted);wp_draw_text(x+16,_by+30,wp_slot_detail(_n));
    draw_set_color(_info.state=="recovered"?global.col.teal:global.col.muted);wp_draw_text(x+16,_by+51,wp_slot_date(_n));
} else {
    draw_set_halign(fa_center);
    draw_set_color(_enabled?(_hot?(string_copy(action,1,7)=="delslot"?global.col.red:global.col.gold):global.col.text):make_color_rgb(94,113,119));
    var _label=wp_button_label(action),_scale=min(1,(button_w-24)/max(1,wp_text_width(_label)));
    wp_draw_text(x+button_w/2,_by+(button_h-wp_text_height(_label)*_scale)/2,_label,_scale);
}
draw_set_halign(fa_left);
if(wp_button_selected(action)){draw_set_color(global.col.gold);draw_roundrect(x,_by,x+button_w,_by+button_h,true);draw_roundrect(x+1,_by+1,x+button_w-1,_by+button_h-1,true);}
if(action=="music"||action=="sfx") {
    var _v=action=="music"?global.music_volume:global.sfx_volume;
    draw_set_color(global.col.line);draw_rectangle(x+16,_by+button_h-7,x+button_w-16,_by+button_h-5,false);
    draw_set_color(global.col.teal);draw_rectangle(x+16,_by+button_h-7,x+16+(button_w-32)*_v,_by+button_h-5,false);
}
