/// Run state only. Entities, rendering and spawning belong to separate objects.
wp_init();
ready=false;gold=280;base_hp=20;wave=0;kills=0;elapsed=0;next_uid=1;
result=0;new_record=false;time_scale=1;selected_pad=noone;route=[];sim_dt=0;depth=0;
// Abilities of the warden: cooldowns, remaining time stop, waiting for a click on the field.
fire_cd=0;stop_cd=0;stop_t=0;aiming=false;
