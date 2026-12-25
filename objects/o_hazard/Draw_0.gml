var _fire=make_color_rgb(255,120,40);
if(delay>0) {
    // The meteor comes in from the upper right; the ring shows where it will land.
    var _p=delay/.5;
    wp_ring_fx(x,y,radius,_fire,.9);wp_glow(x,y,radius*(1-_p*.5),_fire,.25);
    for(var _i=0;_i<6;++_i)wp_glow(x+(_p+_i*.05)*180,y-(_p+_i*.05)*420,26-_i*3,_i<2?c_white:_fire,.9-_i*.13);
    exit;
}
var _a=min(1,life/.6);
draw_set_color(c_black);draw_set_alpha(.28*_a);draw_ellipse(x-radius*.9,y-radius*.6,x+radius*.9,y+radius*.6,false);draw_set_alpha(1);
wp_glow(x,y,radius*1.1,_fire,.28*_a);
for(var _i=0;_i<12;++_i) {
    // Tongues of flame on a fixed scatter, flickering upwards.
    var _t=frac(global.ui_time*1.6+_i*.37),_d=radius*.8*sqrt(frac(_i*.618+.1)),_an=_i*137.5;
    wp_glow(x+lengthdir_x(_d,_an),y+lengthdir_y(_d,_an)*.62-_t*22,(11-_t*8)*(.8+_i mod 3*.2),_t<.35?global.col.gold:_fire,(1-_t)*.8*_a);
}
