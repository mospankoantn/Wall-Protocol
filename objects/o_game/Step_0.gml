if(!ready)exit;
if(base_hp<=0&&result==0)wp_end_run(2);
if(wp_active()){elapsed+=sim_dt;fire_cd=max(0,fire_cd-sim_dt);stop_cd=max(0,stop_cd-sim_dt);stop_t=max(0,stop_t-sim_dt);}
