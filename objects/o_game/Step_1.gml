sim_dt=0;
if(!ready||result!=0)exit;
if(global.input_lock<=0&&global.page=="game") {
    if(keyboard_check_pressed(ord("P"))){wp_page("pause");exit;}
    if(keyboard_check_pressed(vk_space))wp_start_wave();
    if(keyboard_check_pressed(ord("F")))time_scale=time_scale mod 3+1;
    for(var _k=0;_k<4;++_k)if(keyboard_check_pressed(ord("1")+_k)||keyboard_check_pressed(vk_numpad1+_k)) {
        // On a tower of the third level 1 and 2 choose its path.
        if(instance_exists(wp_selected_tower()))wp_specialize(wp_selected_tower(),_k+1);else wp_build(selected_pad,_k);
    }
    if(keyboard_check_pressed(ord("Q")))wp_ability_use(0);
    if(keyboard_check_pressed(ord("E")))wp_ability_use(1);
    if(aiming&&mouse_check_button_pressed(mb_left)&&wp_cast_fire(global.mx,global.my))global.input_lock=2;   // the click must not select a pad
    if(keyboard_check_pressed(ord("U")))wp_upgrade(wp_selected_tower());
    if(keyboard_check_pressed(ord("X")))wp_sell(wp_selected_tower());
    if(keyboard_check_pressed(ord("T")))wp_cycle_target(wp_selected_tower());
    if(mouse_check_button_pressed(mb_right)){if(aiming)aiming=false;else selected_pad=noone;}
}
if(wp_active())sim_dt=(global.test_mode?1/60:min(delta_time/1000000,.05))*time_scale;
