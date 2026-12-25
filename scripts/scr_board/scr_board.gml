/// Static battlefield: ground, paved road and its kerb, painted once into a surface and drawn as one picture.

function wp_segment_distance(_px,_py,_a,_b) {
    var _dx=_b[0]-_a[0],_dy=_b[1]-_a[1],_sq=_dx*_dx+_dy*_dy;
    var _t=_sq>0?clamp(((_px-_a[0])*_dx+(_py-_a[1])*_dy)/_sq,0,1):0;
    return point_distance(_px,_py,_a[0]+_t*_dx,_a[1]+_t*_dy);
}
function wp_route_stroke(_route,_width,_dx=0,_dy=0) {
    var _n=array_length(_route);
    for(var _i=0;_i<_n;++_i) {
        draw_circle(_route[_i][0]+_dx,_route[_i][1]+_dy,_width/2,false);
        if(_i+1<_n)draw_line_width(_route[_i][0]+_dx,_route[_i][1]+_dy,_route[_i+1][0]+_dx,_route[_i+1][1]+_dy,_width);
    }
}
// Small repeatable pseudo-random value (0..1): the same map always gets the same stones, and the game's own random stream is untouched.
function wp_hash(_a,_b) { return frac(abs(sin(_a*12.9898+_b*78.233)*43758.5453)); }

// Repaints o_board.field when the surface was lost or the resolution, the map or the route changed. Runs inside o_board Draw.
function wp_board_paint() {
    var _s=max(1,surface_get_width(application_surface)/WP_W),_ready=instance_exists(o_game)&&o_game.ready;
    var _route=_ready?o_game.route:[],_key=string(global.rules.map)+"/"+string(_s)+"/"+string(_route);
    if(surface_exists(field)&&field_key==_key)return;
    if(surface_exists(field))surface_free(field);
    field=surface_create(ceil(WP_FIELD*_s),ceil(WP_H*_s));field_scale=_s;field_key=_key;
    var _th=global.theme,_world=matrix_get(matrix_world),_n=array_length(_route);
    surface_set_target(field);
    draw_clear(make_color_rgb(27,43,43));
    matrix_set(matrix_world,matrix_build(0,0,0,0,0,0,_s,_s,1));
    draw_sprite_tiled_ext(_th.ground,0,0,0,1,1,_th.blend,1);
    if(_n>1) {
        // Soft shadow around the road, dark bed, kerb and mortar.
        for(var _w=0;_w<6;++_w){draw_set_alpha(.09);draw_set_color(c_black);wp_route_stroke(_route,112-_w*6,0,2);}
        draw_set_alpha(1);
        draw_set_color(_th.road[0]);wp_route_stroke(_route,80);
        draw_set_color(merge_color(_th.road[0],_th.road[1],.45));wp_route_stroke(_route,70);
        // Paving stones on a brick grid: large kerb stones at the edge, smaller worn ones in the middle.
        var _row=0;
        for(var _y=70;_y<704;_y+=11) {
            _row++;
            for(var _x=8+(_row mod 2)*7;_x<WP_FIELD;_x+=14) {
                var _h=wp_hash(_x,_y),_h2=wp_hash(_y,_x+3),_px=_x+(_h-.5)*3,_py=_y+(_h2-.5)*2.4,_d=1000000;
                for(var _i=0;_i<_n-1;++_i) {
                    var _a=_route[_i],_b=_route[_i+1];
                    // Cheap rejection before the exact distance.
                    if(_px<min(_a[0],_b[0])-40||_px>max(_a[0],_b[0])+40||_py<min(_a[1],_b[1])-40||_py>max(_a[1],_b[1])+40)continue;
                    _d=min(_d,wp_segment_distance(_px,_py,_a,_b));
                }
                if(_d>35)continue;
                var _edge=_d>27,_c=merge_color(_th.road[1],_th.stone[1],.25+.75*_h2);
                if(_edge)_c=merge_color(_c,c_white,.16);
                else _c=merge_color(_c,_th.road[2],.35*(1-_d/27));
                var _k=(_edge?1.02:.9)+.12*_h;
                draw_sprite_ext(spr_cobble,floor(_h*5.99),_px,_py,.34*_k,.30*_k,(_h2-.5)*16,merge_color(_c,c_white,.22),_edge?1:.92);
            }
        }
        // Worn, slightly lighter middle of the road and a shadow under the upper kerb.
        draw_set_color(_th.road[2]);draw_set_alpha(.10);wp_route_stroke(_route,34);wp_route_stroke(_route,20);draw_set_alpha(1);
    }
    draw_sprite_stretched_ext(spr_vignette,0,0,0,WP_FIELD,WP_H,c_black,.5);
    surface_reset_target();
    matrix_set(matrix_world,_world);
    draw_set_alpha(1);
}
