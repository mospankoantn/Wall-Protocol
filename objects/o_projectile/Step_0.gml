if(!wp_active())exit;
// A shot whose target has already fallen lands where the target was; a rune still explodes there.
var _alive=instance_exists(target);
if(_alive){aim_x=target.x;aim_y=target.y-14;}
array_push(trail,[x,y]);if(array_length(trail)>8)array_delete(trail,0,1);
var _step=flight_speed*wp_dt(),_tx=aim_x,_ty=aim_y;
image_angle=point_direction(x,y,_tx,_ty)-45;
if(point_distance(x,y,_tx,_ty)<=_step+6) {
    var _damage=global.towers[shot_kind].damage*shot_power;
    wp_fx(_tx,_ty,3,[global.col.gold,global.col.purple,global.col.teal][shot_kind],[20,40,26][shot_kind]);
    if(shot_kind==1||(shot_kind==2&&shot_spec==2)) {
        // Blast: rune shells everywhere they land, blizzard shards as a small splash of cold.
        var _victims=[];var _radius=wp_tower_radius(shot_kind,tower_level,shot_spec);
        with(o_enemy)if(point_distance(x,y,other.aim_x,other.aim_y+14)<=_radius)array_push(_victims,id);
        for(var _i=0;_i<array_length(_victims);++_i) {
            if(shot_kind==2)wp_slow(_victims[_i],wp_tower_slow(tower_level),2.4);
            else if(shot_spec==2&&!wp_phased(_victims[_i]))_victims[_i].curse_t=4;
            wp_damage(_victims[_i],_damage,shot_kind==1);
        }
        if(shot_kind==1&&shot_spec==1)wp_hazard(aim_x,aim_y+14,58,3,_damage*.3);
        wp_fx(_tx,_ty,1,wp_tower_color(shot_kind),_radius);
    } else if(_alive) {
        if(shot_kind==2){
            wp_slow(target,wp_tower_slow(tower_level),1.7+(min(tower_level,3)-1)*.35);wp_fx(_tx,_ty,0,global.col.teal,20);
            if(special){wp_freeze(target,1.3);wp_fx(_tx,_ty,3,global.col.teal,46);wp_sound(snd_freeze,.8);}
        }
        var _siege=shot_kind==0&&shot_spec==1,_hit=target;
        if(_siege) {
            // The bolt flies on: everyone up to 170 px behind the target takes 70%.
            var _dir=image_angle+45,_line=[];
            with(o_enemy)if(id!=_hit) {
                var _along=lengthdir_x(1,_dir)*(x-_hit.x)+lengthdir_y(1,_dir)*(y-_hit.y),_off=abs(lengthdir_x(1,_dir)*(y-_hit.y)-lengthdir_y(1,_dir)*(x-_hit.x));
                if(_along>0&&_along<=170&&_off<=26)array_push(_line,id);
            }
            for(var _i=0;_i<array_length(_line);++_i)wp_damage(_line[_i],_damage*.7,false,true);
            wp_lightning([[x,y],[_tx+lengthdir_x(170,_dir),_ty+lengthdir_y(170,_dir)]],global.col.gold,0);
        }
        wp_damage(_hit,_damage,false,_siege);
    }
    instance_destroy();
} else {
    var _dir=point_direction(x,y,_tx,_ty);x+=lengthdir_x(_step,_dir);y+=lengthdir_y(_step,_dir);
}
