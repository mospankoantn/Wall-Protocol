if(!wp_active())exit;
var _dt=wp_dt();
if(delay>0) {
    delay-=_dt;
    if(delay<=0) {
        delay=0;wp_area_damage(x,y,radius,impact);
        wp_fx(x,y,1,global.col.red,radius*1.25);wp_fx(x,y-10,3,global.col.gold,radius);wp_fx(x,y,0,global.col.gold,radius*.8);
        wp_shake(.35);wp_sound(snd_breach,.6);
    }
    exit;
}
tick-=_dt;life-=_dt;
if(tick<=0){tick+=.25;wp_area_damage(x,y,radius,dps*.25);}
if(life<=0)instance_destroy();
