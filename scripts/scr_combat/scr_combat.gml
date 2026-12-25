/// Battle rules shared by towers, shots, abilities and the interface (1.5). The numbers live in the catalogs of scr_config.

// ------------------------------------------------------------------------------------------ towers
// Levels 1-3 grow every number; level 4 is a specialisation (_spec 1 or 2) with its own multipliers.
function wp_tower_spec(_kind,_spec) { return _spec>0?global.towers[_kind].specs[_spec-1]:undefined; }
function wp_tower_power(_kind,_level,_spec=0) {
    var _s=wp_tower_spec(_kind,_spec);
    return (1+(min(_level,3)-1)*.58)*(is_undefined(_s)?1:_s.damage);
}
function wp_tower_damage(_kind,_level,_spec=0) { return global.towers[_kind].damage*wp_tower_power(_kind,_level,_spec); }
function wp_tower_range(_kind,_level,_spec=0) {
    var _s=wp_tower_spec(_kind,_spec);
    return global.towers[_kind].range+(min(_level,3)-1)*10+(is_undefined(_s)?0:_s.range);
}
// Seconds between two shots.
function wp_tower_rate(_kind,_level,_spec=0) {
    var _s=wp_tower_spec(_kind,_spec);
    return global.towers[_kind].rate/(1+(min(_level,3)-1)*global.towers[_kind].rate_up)*(is_undefined(_s)?1:_s.rate);
}
// Rune blast radius; the blizzard frost ward splashes too.
function wp_tower_radius(_kind,_level,_spec=0) {
    if(_kind==1)return 58+(min(_level,3)-1)*7;
    return _kind==2&&_spec==2?50:0;
}
function wp_tower_slow(_level) { return max(.42,.6-(min(_level,3)-1)*.07); }
function wp_tower_jumps(_spec=0) { return [2,5,0][_spec]; }
function wp_tower_color(_kind) { return [global.col.gold,global.col.purple,global.col.teal,global.col.storm][_kind]; }
function wp_spec_cost(_kind) { return round(global.towers[_kind].cost*1.9); }
function wp_spec_name(_kind,_spec) {
    return [[wp_tr("Siege bolt","Облоговий болт"),wp_tr("Volley","Залп")],[wp_tr("Burning ground","Палаюча земля"),wp_tr("Curse","Прокляття")],[wp_tr("Deep freeze","Глибокий мороз"),wp_tr("Blizzard","Завірюха")],[wp_tr("Storm web","Грозова мережа"),wp_tr("Thunderbolt","Громовий удар")]][_kind][_spec-1];
}
function wp_spec_desc(_kind,_spec) {
    return [[wp_tr("A slow, heavy bolt that ignores armour and pierces enemies in a line.","Повільний важкий болт ігнорує броню й пробиває ворогів на одній лінії."),wp_tr("Shoots at three enemies at once.","Стріляє одразу по трьох ворогах.")],
            [wp_tr("The blast leaves fire on the road for three seconds.","Вибух лишає на дорозі вогонь на три секунди."),wp_tr("Enemies hit take 30% more damage for four seconds.","Уражені вороги чотири секунди отримують на 30% більше шкоди.")],
            [wp_tr("Every fourth shot freezes its target solid.","Кожен четвертий постріл повністю заморожує ціль."),wp_tr("Slows everyone in range all the time; shots splash.","Постійно сповільнює всіх у радіусі; постріли зачіпають сусідів.")],
            [wp_tr("Lightning jumps to five more enemies.","Блискавка перестрибує ще на п'ятьох ворогів."),wp_tr("One huge strike that ignores armour; every third stuns.","Один потужний удар ігнорує броню; кожен третій приголомшує.")]][_kind][_spec-1];
}
function wp_specialize(_tower,_spec) {
    if(!wp_active()||!instance_exists(_tower)||_tower.level!=3||_spec<1||_spec>2)return false;
    var _cost=wp_spec_cost(_tower.tower_kind);
    if(o_game.gold<_cost){wp_notice(wp_tr("Not enough aether.","Недостатньо ефіру."));wp_sound(snd_error,.7);return false;}
    o_game.gold-=_cost;_tower.level=4;_tower.spec=_spec;_tower.invested+=_cost;_tower.cooldown=0;_tower.shots=0;
    var _c=wp_tower_color(_tower.tower_kind);
    wp_fx(_tower.x,_tower.y,1,_c,80);wp_fx(_tower.x,_tower.y-30,3,_c,80);wp_fx(_tower.x,_tower.y,0,global.col.gold,60);wp_sound(snd_path,.9);
    return true;
}
// Chain lightning: hits at once, then jumps to the nearest enemy that was not hit yet.
function wp_storm_strike(_tower,_target) {
    var _spec=_tower.spec,_damage=wp_tower_damage(3,_tower.level,_spec),_jumps=wp_tower_jumps(_spec),_fall=_spec==1?.85:.7,_reach=_spec==1?115:95;
    var _points=[[_tower.x,_tower.y-58]],_hit=[],_e=_target;
    while(instance_exists(_e)) {
        var _ex=_e.x,_ey=_e.y;
        array_push(_points,[_ex,_ey-16]);array_push(_hit,_e);
        if(_spec==2&&_tower.shots mod 3==0)wp_freeze(_e,.7,false);
        wp_damage(_e,_damage,true,_spec==2);
        if(array_length(_hit)>_jumps)break;
        _damage*=_fall;
        var _next=noone,_best=_reach;
        with(o_enemy) {
            var _d=point_distance(x,y,_ex,_ey);
            if(hp>0&&_d<=_best&&!wp_phased(id)&&!array_contains(_hit,id)){_best=_d;_next=id;}
        }
        _e=_next;
    }
    wp_lightning(_points,global.col.storm,_spec==2?2:1);
}
function wp_lightning(_points,_color,_width=1) {
    if(!global.effects)return;
    wp_spawn(o_effect,_points[0][0],_points[0][1],{fx_kind:5,tint:_color,radius:_width,fx_points:_points});
}

// ------------------------------------------------------------------------------------------ enemies
function wp_enemy_name(_kind) {
    return [wp_tr("Risen","Мрець"),wp_tr("Brute","Громила"),wp_tr("Runner","Бігун"),wp_tr("Bone Colossus","Кістяний колос"),wp_tr("Shieldbearer","Щитоносець"),wp_tr("Chanter","Заклинач"),wp_tr("Wraith","Привид")][_kind];
}
function wp_enemy_desc(_kind) {
    switch(_kind) {
        case 0:return wp_tr("Slow and many.","Повільні, але їх багато.");
        case 1:return wp_tr("Very tough. Costs the core 2.","Дуже живучий. Забирає 2 міцності ядра.");
        case 2:return wp_tr("Fast. Slow it down.","Швидкий. Сповільнюйте його.");
        case 3:return wp_tr("At half health it calls the dead and stuns towers nearby.","На половині здоров'я кличе мерців і глушить вежі.");
        case 4:return wp_tr("Armour stops weak arrows. Use magic.","Броня спиняє слабкі стріли. Бийте магією.");
        case 5:return wp_tr("Heals everyone around. Kill it first.","Лікує всіх довкола. Знищуйте першим.");
    }
    return wp_tr("Cannot be slowed; at times nothing can hit it.","Не сповільнюється, а часом і невразливий.");
}
function wp_enemy_hp(_kind,_wave_eff) {
    var _d=global.enemies[_kind];
    // growth: towers and income add up from wave to wave, so the enemies have to as well.
    // Endless survival also grows by a steady percentage after the eighth wave.
    var _more=1+global.rules.growth*max(0,_wave_eff-global.rules.offset-1);
    return round((_d.hp+_wave_eff*_d.hp_wave)*global.rules.hpmult*_more*(global.rules.endless&&_wave_eff>8?power(1.045,_wave_eff-8):1));
}
// The wraith leaves this world for 1.3 of every 4.5 seconds.
function wp_phased(_enemy) { return _enemy.enemy_kind==6&&(_enemy.phase_t mod 4.5)>3.2; }
function wp_slow(_enemy,_factor,_time) {
    if(!instance_exists(_enemy)||_enemy.enemy_kind==6)return;
    _enemy.slow_factor=_factor;_enemy.slow_t=_time;
}
// Full stop. _ice: cold does nothing to a wraith; the Colossus shakes everything off sooner.
function wp_freeze(_enemy,_time,_ice=true) {
    if(!instance_exists(_enemy)||(_ice&&_enemy.enemy_kind==6))return;
    _enemy.freeze_t=max(_enemy.freeze_t,_enemy.enemy_kind==3?_time*.4:_time);
}
// Second phase of the Colossus: four risen climb out of the ground, towers nearby fall silent for three seconds.
function wp_boss_enrage(_boss) {
    _boss.enraged=true;
    for(var _i=0;_i<4;++_i) {
        var _n=wp_spawn(global.enemies[0].object,_boss.x,_boss.y);
        _n.path_i=_boss.path_i;_n.progress=_boss.progress;_n.freeze_t=.3+_i*.45;
    }
    with(o_tower)if(point_distance(x,y,_boss.x,_boss.y)<=190){stun_t=3;wp_fx(x,y-30,3,global.col.purple,50);}
    wp_fx(_boss.x,_boss.y,1,global.col.purple,190);wp_fx(_boss.x,_boss.y-30,3,global.col.red,90);
    wp_sound(snd_enrage,1);wp_shake(.6);
    wp_notice(wp_tr("The Colossus calls the dead! Towers nearby are stunned.","Колос кличе мерців! Найближчі вежі приголомшено."));
}

// ------------------------------------------------------------------------------------------ abilities of the warden
// 0 fire rain (aimed), 1 time stop. No aether cost, only a cooldown.
function wp_ability_total(_a) { return [50,75][_a]; }
function wp_ability_left(_a) { return _a==0?o_game.fire_cd:o_game.stop_cd; }
function wp_ability_ready(_a) { return wp_active()&&wp_ability_left(_a)<=0; }
function wp_ability_name(_a) { return [wp_tr("Fire rain","Вогняний дощ"),wp_tr("Time stop","Зупинка часу")][_a]; }
function wp_ability_desc(_a) { return [wp_tr("Click the field: fire falls there and keeps burning.","Клацніть поле: туди впаде вогонь і горітиме далі."),wp_tr("Every enemy stands still for 3.5 seconds.","Усі вороги завмирають на 3,5 секунди.")][_a]; }
function wp_ability_use(_a) {
    if(!wp_active())return false;
    if(!wp_ability_ready(_a)){wp_sound(snd_error,.5);return false;}
    if(_a==0){o_game.aiming=!o_game.aiming;wp_sound(snd_click,.6);return true;}
    o_game.stop_cd=wp_ability_total(1);o_game.stop_t=3.5;o_game.aiming=false;
    wp_fx(WP_FIELD/2,385,1,global.col.teal,520);wp_sound(snd_timestop,1);
    return true;
}
function wp_cast_fire(_x,_y) {
    if(!wp_ability_ready(0)||!point_in_rectangle(_x,_y,0,77,WP_FIELD,696))return false;
    o_game.aiming=false;o_game.fire_cd=wp_ability_total(0);
    var _eff=wp_wave_eff(max(1,o_game.wave));
    wp_hazard(_x,_y,85,3,(14+4*_eff),90+18*_eff,.5);
    wp_sound(snd_fire,.9);
    return true;
}
// Burning ground (o_hazard): _dps while it lasts; with a delay and an impact it is a falling meteor first.
function wp_hazard(_x,_y,_radius,_life,_dps,_impact=0,_delay=0) {
    return wp_spawn(o_hazard,_x,_y,{radius:_radius,life:_life,dps:_dps,impact:_impact,delay:_delay});
}
function wp_area_damage(_x,_y,_radius,_damage) {
    var _victims=[];
    with(o_enemy)if(point_distance(x,y,_x,_y)<=_radius)array_push(_victims,id);
    for(var _i=0;_i<array_length(_victims);++_i)wp_damage(_victims[_i],_damage,true,true);
    return array_length(_victims);
}

// ------------------------------------------------------------------------------------------ waves
// The next wave can be called early once the current one has completely left the portal.
function wp_wave_early() { return o_wave.active&&room!=r_test&&o_wave.spawn_index>=array_length(o_wave.queue)&&instance_number(o_enemy)<=60; }
function wp_can_start_wave() {
    return wp_active()&&instance_exists(o_wave)&&(room==r_test?!o_wave.active:o_game.wave<global.rules.total&&(!o_wave.active||wp_wave_early()));
}
function wp_clear_bonus() { return round((45+o_game.wave*10)*global.rules.reward); }
function wp_early_bonus() { return wp_clear_bonus()+10+5*instance_number(o_enemy); }

function wp_difficulty_name(_d) { return [wp_tr("Calm","Легка"),wp_tr("Standard","Звичайна"),wp_tr("Relentless","Важка")][_d]; }

// ------------------------------------------------------------------------------------------ hints
// Advice for the first chapter, derived from the state of the battle (nothing to save). Empty = nothing to say.
function wp_hint_text() {
    if(!global.hints||global.mode!=1||global.chapter!=0||!wp_active())return "";
    var _towers=instance_number(o_tower),_t=wp_selected_tower(),_g=o_game;
    if(_g.aiming)return wp_tr("Click the road where the enemies are. Right click cancels.","Клацніть на дорогу, де йдуть вороги. Права кнопка скасовує.");
    if(_towers==0)return instance_exists(_g.selected_pad)?wp_tr("Now pick a tower on the right or press 1-4.","Тепер оберіть вежу праворуч або натисніть 1-4."):wp_tr("Click a round stone foundation beside the road.","Клацніть круглу кам'яну основу біля дороги.");
    if(_g.wave==0)return _g.gold>=90&&_towers<3?wp_tr("There is aether left for another tower.","Ефіру вистачить ще на одну вежу."):wp_tr("Ready? Press Space to begin the first wave.","Готові? Натисніть Пробіл, щоб почати першу хвилю.");
    if(instance_exists(_t)&&_t.level==3)return wp_tr("This tower can take one of two paths: press 1 or 2.","Ця вежа може обрати один із двох шляхів: натисніть 1 або 2.");
    if(!o_wave.active)return _g.wave==1?wp_tr("Select a tower and press U to make it stronger.","Виберіть вежу й натисніть U, щоб посилити її."):(_g.wave==3?wp_tr("Press E in a hard moment: time will stop for the enemies.","У скрутну мить натисніть E: час для ворогів зупиниться."):"");
    if(_g.wave==2&&_g.fire_cd<=0)return wp_tr("Press Q and click the road to call down fire.","Натисніть Q і клацніть дорогу, щоб накликати вогонь.");
    if(_g.wave>=3&&wp_wave_early())return wp_tr("Feeling strong? Space calls the next wave early for extra aether.","Маєте запас сил? Пробіл кличе наступну хвилю раніше за додатковий ефір.");
    return "";
}
