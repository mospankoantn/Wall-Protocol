if(!wp_active())exit;
var _dt=wp_dt();cooldown=max(-.5,cooldown-_dt);recoil=max(0,recoil-_dt*4);depth=-y;
stun_t=max(0,stun_t-_dt);
var _range=wp_tower_range(tower_kind,level,spec),_wanted=tower_kind==0&&spec==2?3:1,_targets=[];
for(var _i=0;_i<instance_number(o_enemy);++_i) {
    var _e=instance_find(o_enemy,_i),_dist=point_distance(x,y,_e.x,_e.y);
    if(_e.hp<=0||_dist>_range)continue;
    // The blizzard holds everyone in range, except wraiths.
    if(tower_kind==2&&spec==2&&stun_t<=0&&_e.enemy_kind!=6)_e.aura_t=.25;
    if(wp_phased(_e))continue;
    // target_mode: 0 first on the road, 1 last, 2 strongest (most HP), 3 closest to this tower.
    var _score=[_e.progress,-_e.progress,_e.hp,-_dist][target_mode],_at=0;
    // Best targets first; only as many as this tower can shoot at.
    while(_at<array_length(_targets)&&_targets[_at][1]>=_score)_at++;
    if(_at<_wanted){array_insert(_targets,_at,[_e,_score]);if(array_length(_targets)>_wanted)array_pop(_targets);}
}
target=array_length(_targets)>0?_targets[0][0]:noone;
if(cooldown<=0&&stun_t<=0&&instance_exists(target)) {
    shots=(shots+1)mod 12;
    if(tower_kind==3)wp_storm_strike(id,target);
    else for(var _s=0;_s<array_length(_targets);++_s)
        wp_spawn(o_projectile,x,y-27,{shot_kind:tower_kind,target:_targets[_s][0],shot_power:wp_tower_power(tower_kind,level,spec),tower_level:level,shot_spec:spec,special:tower_kind==2&&spec==1&&shots mod 4==0});
    cooldown=wp_tower_rate(tower_kind,level,spec);recoil=1;
    wp_sound(global.towers[tower_kind].sound,.45,.07);
}
