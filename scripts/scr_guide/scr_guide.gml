/// Illustrated pages of the field guide: towers with their paths, and the bestiary. Numbers come from the catalogs.

function wp_guide_towers(_x,_y) {
    for(var _k=0;_k<array_length(global.towers);++_k) {
        var _t=global.towers[_k],_ty=_y+_k*108,_c=wp_tower_color(_k);
        draw_set_color(global.col.line);draw_set_alpha(.6);draw_line(_x,_ty-8,_x+1130,_ty-8);draw_set_alpha(1);
        wp_glow(_x+40,_ty+40,46,_c,.22);wp_spr(_t.sprite,2,_x+40,_ty+44,.78,.78);
        wp_text(_x+96,_ty,wp_tower_name(_k),fnt_ui,_c);
        wp_text(_x+96,_ty+26,wp_tr("Aether ","Ефір ")+string(_t.cost)+"   "+wp_tr("Damage ","Шкода ")+string(_t.damage)+"   "+wp_tr("Range ","Радіус ")+string(_t.range),fnt_ui,global.col.text);
        wp_wrap(_x+96,_ty+52,wp_tower_desc(_k),300);
        for(var _s=1;_s<=2;++_s) {
            var _sx=_x+400+(_s-1)*375;
            wp_spr(_t.sprite,2+_s,_sx+28,_ty+44,.62,.62);
            wp_text(_sx+66,_ty,string(_s)+"  "+wp_spec_name(_k,_s),fnt_ui,global.col.gold);
            wp_wrap(_sx+66,_ty+26,wp_spec_desc(_k,_s),296);
        }
    }
}
function wp_guide_enemies(_x,_y) {
    var _order=[0,2,1,4,5,6,3];
    for(var _i=0;_i<array_length(_order);++_i) {
        var _k=_order[_i],_e=global.enemies[_k],_ex=_x+(_i mod 2)*575,_ey=_y+(_i div 2)*108;
        draw_set_color(global.col.line);draw_set_alpha(.6);draw_line(_ex,_ey-8,_ex+545,_ey-8);draw_set_alpha(1);
        wp_glow(_ex+42,_ey+40,40,_k==3?global.col.purple:global.col.teal,.16);
        wp_spr(_e.sprite,floor(global.ui_time*7)mod sprite_get_number(_e.sprite),_ex+42,_ey+42,_k==3?.72:.95,_k==3?.72:.95);
        wp_text(_ex+100,_ey,wp_enemy_name(_k),fnt_ui,global.col.gold);
        wp_text(_ex+100,_ey+26,wp_tr("Health ","Здоров'я ")+string(_e.hp+_e.hp_wave)+"   "+wp_tr("Speed ","Швидкість ")+string(_e.speed)+"   "+wp_tr("Aether ","Ефір ")+string(_e.reward),fnt_ui,global.col.text);
        wp_wrap(_ex+100,_ey+52,wp_enemy_desc(_k),430);
    }
}
