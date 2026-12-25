if(!wp_active())exit;
var _dt=wp_dt(),_old_x=x;spawn_t+=_dt;hit_flash=max(0,hit_flash-_dt);
// Time stop holds everyone; the Colossus still crawls at half speed.
if(o_game.stop_t>0)_dt*=enemy_kind==3?.5:0;
slow_t=max(0,slow_t-_dt);if(slow_t==0)slow_factor=1;
aura_t=max(0,aura_t-_dt);curse_t=max(0,curse_t-_dt);
var _speed=freeze_t>0?0:move_speed*min(slow_factor,aura_t>0?.66:1)*(enraged?1.2:1);
freeze_t=max(0,freeze_t-_dt);
walk_time+=_dt*_speed*.24;
if(_speed>0) {
    if(enemy_kind==6)phase_t+=_dt;
    if(enemy_kind==5) {
        // The chanter mends everyone around it (the Colossus only a little).
        heal_t-=_dt;
        if(heal_t<=0) {
            heal_t=2.2;var _healed=false;
            with(o_enemy)if(id!=other.id&&hp>0&&hp<max_hp&&point_distance(x,y,other.x,other.y)<=110){hp=min(max_hp,hp+max_hp*(enemy_kind==3?.015:.06));wp_fx(x,y-18,3,global.col.heal,22);_healed=true;}
            if(_healed){wp_fx(x,y,1,global.col.heal,110);wp_sound(snd_heal,.45,.05);}
        }
    }
}
var _move=_speed*_dt,_route=o_game.route;
while(_move>0&&path_i<array_length(_route)-1) {
    var _tx=_route[path_i+1][0],_ty=_route[path_i+1][1],_distance=point_distance(x,y,_tx,_ty);
    if(_distance<=_move) {x=_tx;y=_ty;progress+=_distance;_move-=_distance;path_i++;}
    else {var _dir=point_direction(x,y,_tx,_ty);x+=lengthdir_x(_move,_dir);y+=lengthdir_y(_move,_dir);progress+=_move;_move=0;}
}
if(abs(x-_old_x)>.05)face=sign(x-_old_x);
depth=-y;
if(path_i>=array_length(_route)-1) {
    if(room!=r_test||!o_sandbox.invulnerable){o_game.base_hp-=breach_damage;wp_popup(x,y-30,"-"+string(breach_damage),global.col.red);}
    wp_fx(x,y,1,global.col.red,70);wp_sound(snd_breach,.65);wp_shake(enemy_kind==3?.7:(enemy_kind==1?.45:.3));
    if(instance_exists(o_core))o_core.flash=.6;
    if(o_game.base_hp<=0)wp_end_run(2);
    instance_destroy();
}
