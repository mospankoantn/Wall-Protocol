wp_init();image_speed=0;cooldown=0;recoil=0;target=noone;pad_key="";target_mode=0;
tower_kind=clamp(tower_kind,0,array_length(global.towers)-1);level=clamp(level,1,4);
// Specialisation (level 4), number of shots for its periodic effects, silence after the call of the Colossus.
if(!variable_instance_exists(id,"spec"))spec=0;
if(level==4&&spec==0)spec=1;
shots=0;stun_t=0;
invested=global.towers[tower_kind].cost;
for(var _l=1;_l<min(level,3);++_l)invested+=round(global.towers[tower_kind].cost*(.65+.35*_l));
if(level==4)invested+=wp_spec_cost(tower_kind);
sprite_index=global.towers[tower_kind].sprite;depth=-y;
