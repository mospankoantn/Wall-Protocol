/// Scripted players for balance runs (1.5). They play the real game with the player's own actions; tools/balance.ps1 starts
/// many battles at the same time. Suite name: play_<mode>_<chapter>_<difficulty>_<good|new>[_<health %>[_<growth %>]],
/// only with --wp-test.
#macro WP_PLAY_ENDLESS 25

function wp_play_start(_suite) {
    var _p=string_split(_suite,"_");
    var _mode=real(_p[1]),_chapter=real(_p[2]),_difficulty=real(_p[3]);
    if(_mode==1)wp_story_start(_chapter,true,_difficulty);else wp_new_game(_mode,_difficulty);
    if(array_length(_p)>5)global.rules.hpmult*=real(_p[5])/100;   // what if: tougher or weaker enemies
    if(array_length(_p)>6)global.rules.growth*=real(_p[6])/100;
    return wp_play_new(_p[4]=="good",2);
}
function wp_play_new(_good,_speed) { return {good:_good,speed:_speed,pads:[],length:0,wave_hp:[],last:-1,used:[0,0]}; }
// Foundations sorted by the length of road a tower there can reach.
function wp_play_pads(_play) {
    var _r=o_game.route,_list=[],_total=0;
    with(o_build_pad) {
        var _cover=0;_total=0;
        for(var _i=0;_i<array_length(_r)-1;++_i) {
            var _len=point_distance(_r[_i][0],_r[_i][1],_r[_i+1][0],_r[_i+1][1]);_total+=_len;
            for(var _d=0;_d<_len;_d+=10)if(point_distance(x,y,lerp(_r[_i][0],_r[_i+1][0],_d/_len),lerp(_r[_i][1],_r[_i+1][1],_d/_len))<=165)_cover++;
        }
        array_push(_list,{pad:id,key:pad_key,cover:_cover});
    }
    _play.length=_total;
    // The new player does not know this and simply goes around the field.
    array_sort(_list,_play.good?function(_a,_b){return _b.cover==_a.cover?(_a.key<_b.key?-1:1):_b.cover-_a.cover;}:function(_a,_b){return _a.key<_b.key?-1:1;});
    for(var _i=0;_i<array_length(_list);++_i)array_push(_play.pads,_list[_i].pad);
}
// One purchase; false when there is nothing to buy or not enough aether yet.
function wp_play_buy(_play) {
    var _kinds=_play.good?[0,1,0,3,2,1,3,0,1,3,2,0,1,3]:[0,0,2,0,1,0,3,0,1,0,2,0,1,0];
    var _count=instance_number(o_tower),_pads=_play.pads,_n=array_length(_pads);
    var _want=min(_n,_play.good?3+o_game.wave:4+o_game.wave),_best=noone;
    for(var _i=0;_i<_n;++_i) {
        var _t=_pads[_i].tower;
        if(instance_exists(_t)&&_t.level<(_play.good?4:3)&&(_best==noone||_t.level<_best.level))_best=_t;
    }
    if(_count<_want||(_best==noone&&_count<_n)) {
        var _kind=_kinds[_count mod array_length(_kinds)];
        if(o_game.gold<global.towers[_kind].cost)return false;
        for(var _i=0;_i<_n;++_i)if(!instance_exists(_pads[_i].tower))return wp_build(_pads[_i],_kind);
        return false;
    }
    if(_best==noone)return false;
    if(_best.level==3)return o_game.gold>=wp_spec_cost(_best.tower_kind)&&wp_specialize(_best,1+(real(string_digits(_best.pad_key)) mod 2));
    return o_game.gold>=wp_upgrade_cost(_best)&&wp_upgrade(_best);
}
function wp_play_abilities(_play) {
    if(wp_ability_ready(0)) {
        var _x=0,_y=0,_most=0;
        with(o_enemy) {
            var _near=enemy_kind==3?6:0,_ex=x,_ey=y;
            with(o_enemy)if(point_distance(x,y,_ex,_ey)<=85)_near++;
            if(_near>_most){_most=_near;_x=x;_y=y;}
        }
        if(_most>=6&&wp_cast_fire(_x,_y))_play.used[0]++;
    }
    if(wp_ability_ready(1)) {
        var _danger=false,_line=_play.length*.8;
        with(o_enemy)if(progress>_line)_danger=true;
        if(_danger&&wp_ability_use(1))_play.used[1]++;
    }
}
// Every 20 ticks. True when the battle is over.
function wp_play_step(_play) {
    if(array_length(_play.pads)==0)wp_play_pads(_play);
    if(o_game.result!=0)return true;
    if(o_game.wave!=_play.last&&!o_wave.active){_play.last=o_game.wave;array_push(_play.wave_hp,o_game.base_hp);}
    if(global.rules.endless&&o_game.wave>=WP_PLAY_ENDLESS&&!o_wave.active)return true;
    if(_play.good||!o_wave.active)repeat(8)if(!wp_play_buy(_play))break;
    if(_play.good&&o_wave.active)wp_play_abilities(_play);
    if(!o_wave.active){o_game.time_scale=_play.speed;wp_start_wave();}
    return false;
}
function wp_play_stats(_play) {
    var _levels=0;with(o_tower)_levels+=level;
    return {won:o_game.result!=2,wave:o_game.wave,hp:o_game.base_hp,wave_hp:_play.wave_hp,gold:o_game.gold,towers:instance_number(o_tower),levels:_levels,time:round(o_game.elapsed),kills:o_game.kills,fire:_play.used[0],stop:_play.used[1]};
}
// The heaviest picture the game can show: every foundation holds a finished tower, sixty enemies of every kind, 3x speed, snow.
function wp_perf_setup() {
    o_game.wave=7;o_game.base_hp=20;o_game.gold=1000000;o_game.time_scale=3;
    var _n=0;
    with(o_build_pad)if(!instance_exists(tower)&&wp_build(id,_n mod 4)){repeat(2)wp_upgrade(tower);wp_specialize(tower,1+(_n div 4) mod 2);_n++;}
}
function wp_perf_step() {
    o_game.base_hp=20;
    while(instance_number(o_enemy)<60)wp_test_enemy([0,1,2,4,5,6,3][irandom(6)],random(900));
    if(o_game.fire_cd<=0)wp_cast_fire(400,350);
}
