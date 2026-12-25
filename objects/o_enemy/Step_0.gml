if(!wp_active())exit;
var _dt=wp_dt(),_old_x=x;walk_time+=_dt*move_speed*slow_factor*.24;spawn_t+=_dt;hit_flash=max(0,hit_flash-_dt);
slow_t=max(0,slow_t-_dt);if(slow_t==0)slow_factor=1;
var _move=move_speed*slow_factor*_dt,_route=o_game.route;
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
