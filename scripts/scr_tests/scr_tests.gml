/// Screenshot tour used by the screens_uk / screens_en suites (o_test). Every entry prepares one screen; the picture is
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
        {name:"options",go:function(){wp_page("options");}},
        {name:"chapters",go:function(){global.story.unlocked=3;global.story.stars=[3,2,0,0,0];global.story.times=[180,240,0,0,0];wp_story_open();}},
        {name:"slots",go:function(){global.return_page="main";wp_slots_open("load");}},
        {name:"guide0",go:function(){global.text_page=0;global.text_return=r_menu;wp_room_goto(r_text);}},
        {name:"guide1",go:function(){global.text_page=1;}},
        {name:"guide2",go:function(){global.text_page=2;}},
        {name:"brief",go:function(){wp_story_start(0,false);},wait:30},
        {name:"battle0",go:function(){wp_page("game");wp_test_defence(7,2);o_game.wave=3;wp_start_wave();},wait:900},
        {name:"battle1",go:function(){wp_story_start(1,true);},wait:4},
        {name:"battle1",go:function(){wp_test_defence(5,1);o_game.wave=4;wp_start_wave();},wait:700},
        {name:"battle2",go:function(){wp_story_start(2,true);},wait:4},
        {name:"battle2",go:function(){wp_test_defence(5,1);o_game.wave=5;wp_start_wave();},wait:700},
        {name:"battle3",go:function(){wp_story_start(3,true);},wait:4},
        {name:"battle3",go:function(){wp_test_defence(5,3);o_game.wave=7;wp_start_wave();},wait:900},
        {name:"battle4",go:function(){wp_story_start(4,true);},wait:4},
        {name:"battle4",go:function(){wp_test_defence(8,3);o_game.wave=4;wp_start_wave();},wait:900},
        {name:"banner",go:function(){o_wave.active=false;with(o_enemy)instance_destroy();wp_start_wave();},wait:40},
        {name:"pause",go:function(){wp_page("pause");}},
        {name:"result",go:function(){wp_page("game");wp_end_run(1);},wait:400},
        {name:"hd",go:function(){window_set_size(1920,1080);wp_story_start(0,true);},wait:30},
        {name:"hd",go:function(){wp_test_defence(7,3);o_game.selected_pad=wp_pad_by_key("pad_01");o_game.wave=4;wp_start_wave();},wait:800}
    ];
}
