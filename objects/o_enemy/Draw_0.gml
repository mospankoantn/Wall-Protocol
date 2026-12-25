var _in=clamp(spawn_t/.5,0,1),_sh=global.enemies[enemy_kind].size,_away=wp_phased(id),_stopped=o_game.stop_t>0;
draw_set_color(c_black);draw_set_alpha(.32*_in*(_away?.4:1));draw_ellipse(x-_sh,y-_sh*.47,x+_sh,y+_sh*.47,false);draw_set_alpha(1);
// States under the feet: curse rune, second phase of the Colossus, song of the chanter.
if(curse_t>0)wp_rune_ground(x,y,24+_sh*.3,-global.ui_time*70,global.col.purple,min(1,curse_t)*.8);
if(enemy_kind==3)wp_glow(x,y-4,enraged?68:52,enraged?global.col.red:global.col.purple,.18+.07*sin(global.ui_time*(enraged?9:4)));
if(enemy_kind==5){wp_rune_ground(x,y,30,global.ui_time*30,global.col.heal,.35);wp_glow(x,y-20,26,global.col.heal,.16+.1*sin(global.ui_time*5));}
var _cold=slow_t>0||aura_t>0,_tint=c_white;
if(_stopped)_tint=make_color_rgb(150,185,200);
if(_cold)_tint=make_color_rgb(150,226,255);
if(freeze_t>0)_tint=make_color_rgb(95,185,255);
if(hit_flash>0)_tint=merge_color(c_white,global.col.gold,.65);
var _bob=abs(sin(walk_time*pi/4))*2,_sx=face*(.82+.18*_in),_sy=.82+.18*_in;
if(hit_flash>0){_sx*=1.07;_sy*=.93;}
if(enemy_kind==6){_bob=4+3*sin(global.ui_time*3+uid);wp_glow(x,y-24,30,global.col.teal,_away?.35:.16);}
wp_spr(sprite_index,floor(walk_time)mod image_number,x,y-15-_bob,_sx,_sy,0,_tint,_in*(_away?.28:(enemy_kind==6?.85:1)));
if(_cold)wp_glow(x,y-22,26,global.col.teal,.2+.08*sin(global.ui_time*9));
if(freeze_t>0) {
    // A block of ice: cold light with three shards at the feet.
    wp_glow(x,y-20,32,global.col.teal,.45);
    draw_set_color(make_color_rgb(190,240,255));draw_set_alpha(.75);
    for(var _i=-1;_i<=1;++_i)draw_triangle(x+_i*11-5,y+5,x+_i*11+5,y+5,x+_i*14,y-13-(_i==0?9:0),false);
    draw_set_alpha(1);
}
if(hp<max_hp||enemy_kind==3) {
    var _width=enemy_kind==3?64:36,_top=y-(enemy_kind==3?58:49);
    draw_set_color(global.col.bg);draw_rectangle(x-_width/2-1,_top,x+_width/2+1,_top+7,false);
    var _bc=enemy_kind==3?global.col.purple:(curse_t>0?make_color_rgb(200,90,220):global.col.red);
    draw_rectangle_color(x-_width/2,_top+1,x-_width/2+_width*max(0,hp/max_hp),_top+6,merge_color(_bc,c_white,.4),merge_color(_bc,c_white,.4),_bc,_bc,false);
}
if(_cold){draw_set_color(global.col.teal);draw_set_alpha(.7);draw_ellipse(x-18,y-7,x+18,y+7,true);draw_set_alpha(1);}
