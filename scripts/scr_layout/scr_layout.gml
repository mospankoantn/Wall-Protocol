// Generated fallback defaults. Room-authored positions always win.
function wp_ensure_buttons() {
    var _layout=[],_battle=room==r_game||room==r_experiments;
    switch(room) {
        case r_boot: wp_layout_language(_layout);break;
        case r_menu: wp_layout_menu(_layout);wp_layout_options(_layout);wp_layout_language(_layout);wp_layout_setup(_layout);wp_layout_slots(_layout);wp_layout_chapters(_layout);break;
        case r_text:
            array_push(_layout,{x:100,y:642,action:"back",page:"text",button_w:300,nav_order:0});
            array_push(_layout,{x:930,y:642,action:"text_next",page:"text",button_w:300,nav_order:1});break;
        case r_test: _layout=wp_sandbox_buttons();break;
    }
    if(_battle) {
        var _pause=["resume","save","load","options","guide","menu"];
        for(var _p=0;_p<6;++_p)array_push(_layout,{x:503,y:290+_p*60,action:_pause[_p],page:"pause",button_w:360,nav_order:_p});
        wp_layout_slots(_layout);wp_layout_story_game(_layout);
    }
    if(_battle||room==r_test) {
        wp_layout_battle(_layout);wp_layout_options(_layout);wp_layout_language(_layout);
        array_push(_layout,{x:503,y:460,action:"retry",page:"result",button_w:360,nav_order:0});
        array_push(_layout,{x:503,y:522,action:"menu",page:"result",button_w:360,nav_order:1});
    }
    for(var _i=0;_i<array_length(_layout);++_i) {
        var _b=_layout[_i],_found=false;
        with(o_button) if(action==_b.action&&page==_b.page)_found=true;
        if(!_found)wp_spawn(o_button,_b.x,_b.y,_b);
    }
}
function wp_layout_menu(_layout) {
    var _main=["story","continue","new","loadgame","options","guide","quit"];
    for(var _i=0;_i<7;++_i)array_push(_layout,{x:80,y:330+_i*52,action:_main[_i],page:"main",button_w:360,nav_order:_i});
    array_push(_layout,{x:1030,y:582,action:"credits",page:"main",button_w:280,nav_order:7});
    array_push(_layout,{x:1030,y:638,action:"sandbox",page:"main",button_w:280,nav_order:8});
    array_push(_layout,{x:503,y:408,action:"confirm_new",page:"confirm_new",button_w:360,nav_order:0});
    array_push(_layout,{x:503,y:470,action:"cancel",page:"confirm_new",button_w:360,nav_order:1});
}
function wp_layout_options(_layout) {
    var _list=["music","sfx","fullscreen","language","effects"];
    for(var _i=0;_i<5;++_i)array_push(_layout,{x:503,y:292+_i*50,action:_list[_i],page:"options",button_w:360,button_h:44,nav_order:_i});
    array_push(_layout,{x:503,y:542,action:"shake",page:"options",button_w:176,button_h:44,nav_order:5});
    array_push(_layout,{x:687,y:542,action:"hints",page:"options",button_w:176,button_h:44,nav_order:6});
    array_push(_layout,{x:503,y:622,action:"back",page:"options",button_w:360,nav_order:7});
}
function wp_layout_language(_layout) {
    array_push(_layout,{x:503,y:355,action:"english",page:"language",button_w:360,nav_order:0});
    array_push(_layout,{x:503,y:417,action:"ukrainian",page:"language",button_w:360,nav_order:1});
}
// Right-hand panel of a battle. The middle part shows either four tower cards or the selected tower (see wp_button_visible).
function wp_layout_battle(_layout) {
    array_push(_layout,{x:1084,y:118,action:"wave",page:"game",button_w:258,nav_order:0});
    array_push(_layout,{x:1084,y:172,action:"speed",page:"game",button_w:124,button_h:44,nav_order:1});
    array_push(_layout,{x:1218,y:172,action:"pause",page:"game",button_w:124,button_h:44,nav_order:2});
    for(var _k=0;_k<4;++_k)array_push(_layout,{x:1084+(_k mod 2)*134,y:334+(_k div 2)*68,action:"build"+string(_k),page:"game",button_w:124,button_h:62,nav_order:3+_k});
    array_push(_layout,{x:1084,y:334,action:"spec1",page:"game",button_w:258,button_h:62,nav_order:3});
    array_push(_layout,{x:1084,y:402,action:"spec2",page:"game",button_w:258,button_h:62,nav_order:4});
    array_push(_layout,{x:1084,y:418,action:"upgrade",page:"game",button_w:258,button_h:46,nav_order:5});
    array_push(_layout,{x:1084,y:470,action:"target",page:"game",button_w:258,button_h:44,nav_order:7});
    array_push(_layout,{x:1084,y:520,action:"sell",page:"game",button_w:258,button_h:44,nav_order:8});
    array_push(_layout,{x:1084,y:606,action:"ability0",page:"game",button_w:124,button_h:92,nav_order:9});
    array_push(_layout,{x:1218,y:606,action:"ability1",page:"game",button_w:124,button_h:92,nav_order:10});
}
// Survival setup: mode and difficulty (main menu only).
function wp_layout_setup(_layout) {
    array_push(_layout,{x:483,y:300,action:"mode0",page:"setup",button_w:196,nav_order:0});
    array_push(_layout,{x:687,y:300,action:"mode2",page:"setup",button_w:196,nav_order:1});
    for(var _d=0;_d<3;++_d)array_push(_layout,{x:483+_d*136,y:424,action:"diff"+string(_d),page:"setup",button_w:128,nav_order:2+_d});
    array_push(_layout,{x:503,y:564,action:"setup_start",page:"setup",button_w:360,nav_order:5});
    array_push(_layout,{x:503,y:622,action:"back",page:"setup",button_w:360,nav_order:6});
}
// Save slot screen: four slot cards with delete buttons, plus the overwrite / delete confirmations.
function wp_layout_slots(_layout) {
    for(var _i=0;_i<4;++_i) {
        array_push(_layout,{x:330,y:204+_i*92,action:"slot"+string(_i),page:"slots",button_w:574,button_h:76,nav_order:_i});
        array_push(_layout,{x:914,y:204+_i*92,action:"delslot"+string(_i),page:"slots",button_w:122,button_h:76,nav_order:4+_i});
    }
    array_push(_layout,{x:503,y:612,action:"back",page:"slots",button_w:360,nav_order:8});
    array_push(_layout,{x:503,y:408,action:"confirm_overwrite",page:"confirm_overwrite",button_w:360,nav_order:0});
    array_push(_layout,{x:503,y:470,action:"cancel_slot",page:"confirm_overwrite",button_w:360,nav_order:1});
    array_push(_layout,{x:503,y:408,action:"confirm_delete",page:"confirm_delete",button_w:360,nav_order:0});
    array_push(_layout,{x:503,y:470,action:"cancel_slot",page:"confirm_delete",button_w:360,nav_order:1});
}
// Chapter select (main menu only).
function wp_layout_chapters(_layout) {
    for(var _c=0;_c<WP_CHAPTERS;++_c)array_push(_layout,{x:206,y:196+_c*64,action:"chapter"+string(_c),page:"chapters",button_w:430,button_h:56,nav_order:_c});
    array_push(_layout,{x:668,y:612,action:"story_play",page:"chapters",button_w:492,nav_order:5});
    array_push(_layout,{x:206,y:548,action:"difficulty",page:"chapters",button_w:430,nav_order:6});
    array_push(_layout,{x:206,y:612,action:"back",page:"chapters",button_w:430,nav_order:7});
}
// Story result button and the final choice (battle room only).
function wp_layout_story_game(_layout) {
    array_push(_layout,{x:503,y:584,action:"story_next",page:"result",button_w:360,nav_order:2});
    array_push(_layout,{x:503,y:330,action:"choice_keep",page:"choice",button_w:360,nav_order:0});
    array_push(_layout,{x:503,y:470,action:"choice_free",page:"choice",button_w:360,nav_order:1});
}
