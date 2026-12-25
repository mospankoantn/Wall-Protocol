ticks++;
// Campaign suites draw every tenth frame only; the simulation step is fixed, so results do not change.
// Picture tours do the same until shortly before the picture.
if(phase==70)draw_enable_drawevent(false);
else if(phase==13)draw_enable_drawevent(ticks mod 10==0);
else if(phase==50&&screen_i>=0&&!shot)draw_enable_drawevent(ticks mod 10==0||ticks>(variable_struct_exists(screens[screen_i],"wait")?screens[screen_i].wait:60)-5);else draw_enable_drawevent(true);
switch(phase) {
    case 0:
        // Independent suites start from the same fresh survival run.
        switch(global.test_suite) {
            case "core":break;
            case "campaign1":campaign=0;phase=13;ticks=0;exit;
            case "campaign2":campaign=1;phase=13;ticks=0;exit;
            case "sandbox":phase=18;ticks=0;exit;
            case "story":
                wp_build(wp_pad_by_key("pad_01"),0);wp_start_wave();phase=40;ticks=0;exit;
            case "screens_uk":case "screens_en":case "battles_uk":case "battles_en":
                global.lang=string_pos("_uk",global.test_suite)>0?"uk":"en";screens=string_pos("battles",global.test_suite)==1?wp_test_battles():wp_test_screens();screen_i=-1;phase=50;ticks=100000;exit;
            case "content":screens=wp_test_content();screen_i=0;phase=60;ticks=0;exit;
            case "saga_uk":case "saga_en":
                global.lang=global.test_suite=="saga_uk"?"uk":"en";global.story=wp_story_default();campaign=0;saga={lines:0,ending:1,tall:"",shot:""};
                wp_story_start(0,false);phase=90;ticks=0;exit;
            case "perf":wp_story_start(2,true);phase=80;ticks=0;exit;
            default:
                if(string_pos("play_",global.test_suite)==1){play=wp_play_start(global.test_suite);phase=70;ticks=0;exit;}
                check(false,"known test suite: "+global.test_suite);exit;
        }
        check(instance_number(o_build_pad)==12,"12 authored build pads");
        check(array_length(o_game.route)==10,"10 authored route nodes");
        check(instance_number(o_app)==1&&instance_number(o_audio)==1,"persistent services are unique");
        var _pad=wp_pad_by_key("pad_01");o_game.selected_pad=_pad;
        var _gold=o_game.gold;
        check(wp_build(_pad,0),"build tower");
        check(o_game.gold==_gold-90&&!wp_build(_pad,1),"build cost and occupied-pad guard");
        check(wp_upgrade(_pad.tower),"upgrade tower");
        check(_pad.tower.level==2&&_pad.tower.invested==180,"upgrade investment");
        check(wp_sell(_pad.tower)&&o_game.gold==226,"sell returns 70 percent of total investment");
        o_game.gold=280;
        check(wp_build(_pad,0),"rebuild tower");
        check(wp_start_wave(),"start wave");
        phase=1;ticks=0;break;
    case 1:
        if(ticks<120)break;
        wp_page("pause");
        var _e=instance_find(o_enemy,0);
        _e.slow_t=1.85;_e.slow_factor=.46;
        wp_spawn(o_projectile,300,280,{shot_kind:2,target:_e,shot_power:1.58,tower_level:2});
        saved=wp_snapshot();
        check(array_length(saved.enemies)>0,"active enemies exist");
        check(array_length(saved.projectiles)>0,"snapshot includes in-flight projectiles");
        check(wp_validate_save(saved),"active battle schema validation");
        check(wp_save(),"save active battle");
        check(wp_save(),"save creates previous-state backup");
        var _read=wp_read_save();
        check(!is_undefined(_read),"JSON save readback");
        check(wp_restore(_read),"restore active battle");
        check(json_stringify(wp_snapshot())==json_stringify(saved),"exact battle round trip, including timers");
        var _bad=json_parse(json_stringify(saved));_bad.enemies[0].hp="bad";
        check(!wp_validate_save(_bad),"malformed enemy rejected");
        _bad=json_parse(json_stringify(saved));_bad.version=999;
        check(!wp_validate_save(_bad),"future save version rejected");
        _bad=json_parse(json_stringify(saved));_bad.route[0][0]+=20;
        check(!wp_restore(_bad),"changed map rejected before restore");
        check(json_stringify(wp_snapshot())==json_stringify(saved),"failed restore leaves battle untouched");
        var _f=file_text_open_write(global.file_prefix+"save.json");file_text_write_string(_f,"{broken");file_text_close(_f);
        check(wp_validate_save(wp_read_save()),"corrupt primary recovers backup");
        paused_snapshot=json_stringify(wp_snapshot());phase=2;ticks=0;break;
    case 2:
        if(ticks<12)break;
        check(paused_snapshot==json_stringify(wp_snapshot()),"pause freezes all simulation state");
        global.lang="uk";global.music_volume=.3;global.sfx_volume=.4;global.effects=false;wp_settings_save();
        global.lang="en";wp_settings_load();
        check(global.lang=="uk"&&global.music_volume==.3&&!global.effects,"settings and Ukrainian language persist");
        global.effects=true;global.notice_time=0;capture_name="wp_test_pause_uk.png";
        phase=3;ticks=0;break;
    case 3:
        if(ticks<4)break;
        wp_action("options");capture_name="wp_test_options_uk.png";phase=4;ticks=0;break;
    case 4:
        if(ticks<4)break;
        wp_action("back");check(global.page=="pause","options return to pause");
        wp_action("guide");phase=5;ticks=0;break;
    case 5:
        if(ticks<4)break;
        check(room==r_text,"text room navigation");capture_name="wp_test_guide_uk.png";phase=6;ticks=0;break;
    case 6:
        if(ticks<4)break;
        wp_action("back");phase=7;ticks=0;break;
    case 7:
        if(ticks<4)break;
        check(room==r_game&&global.page=="pause","field guide returns to paused game");
        check(json_stringify(wp_snapshot())==json_stringify(saved),"field guide preserves battle");
        wp_action("menu");phase=8;ticks=0;break;
    case 8:
        if(ticks<4)break;
        check(room==r_menu,"main menu navigation");
        capture_name="wp_test_menu_uk.png";phase=9;ticks=0;break;
    case 9:
        if(ticks<4)break;
        global.lang="en";global.notice_time=0;capture_name="wp_test_menu_en.png";phase=10;ticks=0;break;
    case 10:
        if(ticks<4)break;
        wp_action("continue");phase=11;ticks=0;break;
    case 11:
        if(ticks<4)break;
        check(room==r_game&&global.page=="pause","continue loads into pause");
        check(json_stringify(wp_snapshot())==json_stringify(saved),"menu continue restores battle");
        wp_new_game();phase=12;ticks=0;break;
    case 12:
        if(ticks<4)break;
        check(instance_number(o_tower)==0&&instance_number(o_enemy)==0&&o_game.gold==280,"new game resets entities and economy");
        // Authored coordinates must survive fallback recovery.
        var _pad=wp_pad_by_key("pad_01");_pad.x+=9;
        with(o_button)if(action=="pause")instance_destroy();
        var _count=instance_number(o_button);wp_ensure_buttons();
        check(instance_number(o_button)==_count+1,"missing button is restored once");
        check(_pad.x==257,"fallback preserves edited pad coordinates");_pad.x-=9;
        wp_ensure_buttons();check(instance_number(o_button)==_count+1,"fallback is idempotent");
        phase=15;ticks=0;break;
    case 13:
        if(ticks>60000){check(false,"campaign timeout");break;}
        if(o_game.result==2){check(false,"campaign must be winnable without bonus gold");break;}
        if(o_game.result==1) {
            check(true,"eight waves won at "+string(campaign+1)+"x speed, HP "+string(o_game.base_hp)+", kills "+string(o_game.kills));
            draw_enable_drawevent(true);capture_name="wp_test_victory_"+string(campaign)+".png";
            phase=14;ticks=0;break;
        }
        if(is_undefined(play))play=wp_play_new(true,campaign+1);
        if(ticks mod 20==0)wp_play_step(play);
        if(last_wave!=o_game.wave){last_wave=o_game.wave;test_log("Campaign "+string(campaign+1)+", wave "+string(o_game.wave)+", gold "+string(o_game.gold)+", core "+string(o_game.base_hp));}
        if(o_game.wave==5&&ticks mod 100==0){draw_enable_drawevent(true);capture_name="wp_test_battle_en.png";}
        break;
    case 14:
        if(ticks<4)break;
        finish();break;
    case 15:
        if(ticks<4)break;
        // Exercise actual breach/death path at the end of the editable route.
        o_game.base_hp=1;o_game.wave=1;o_wave.active=true;o_wave.queue=[];
        var _r=o_game.route,_last=array_length(_r)-1;
        var _enemy=wp_spawn(o_skeleton,_r[_last][0],_r[_last][1]);_enemy.path_i=_last-1;
        phase=16;ticks=0;break;
    case 16:
        if(ticks<4)break;
        check(o_game.result==2&&global.page=="result","core breach causes defeat");
        capture_name="wp_test_defeat_en.png";phase=17;ticks=0;break;
    case 17:
        if(ticks<4)break;
        finish();break;
    case 18:
        if(ticks<4)break;
        wp_page("pause");wp_save(true);wp_save(true);
        campaign_state=json_stringify(wp_snapshot());   // the file also carries a timestamp (meta)
        wp_action("menu");phase=19;ticks=0;break;
    case 19:
        if(ticks<4)break;
        // Taken after leaving the battle, because that saves too and renews the timestamp.
        campaign_save=json_stringify(wp_read_json(global.file_prefix+"save.json"));
        campaign_backup=json_stringify(wp_read_json(global.file_prefix+"save.bak"));
        wp_action("sandbox");phase=20;ticks=0;break;
    case 20:
        if(ticks<4)break;
        check(room==r_test&&global.page=="pause","test room opens paused from main menu");
        check(instance_number(o_sandbox)==1&&instance_number(o_tower)==3&&instance_number(o_enemy)==4,"authored test controller, three towers and four enemies");
        check(o_game.gold==5000&&o_sandbox.invulnerable&&o_game.wave==4,"editable test starting values");
        check(instance_number(o_build_pad)==6&&array_length(o_game.route)==6,"dedicated authored test map");
        var _e=instance_find(o_runner,0);
        check(_e.path_i==2&&_e.progress==550,"authored enemy progress matches its route position");
        check(!wp_save(true)&&!wp_load(),"test room blocks expedition save and load");
        wp_action("resume");global.lang="en";global.notice_time=0;capture_name="wp_test_sandbox_en.png";
        phase=21;ticks=0;break;
    case 21:
        if(ticks<4)break;
        o_app.autosave_timer=0;
        global.lang="uk";capture_name="wp_test_sandbox_uk.png";phase=22;ticks=0;break;
    case 22:
        if(ticks<4)break;
        check(campaign_save==json_stringify(wp_read_json(global.file_prefix+"save.json"))&&campaign_backup==json_stringify(wp_read_json(global.file_prefix+"save.bak")),"periodic autosave leaves expedition files untouched in test room");
        wp_action("lab_clear");
        check(instance_number(o_enemy)==0&&instance_number(o_projectile)==0&&!o_wave.active,"test clear resets enemies, projectiles and wave queue");
        for(var _k=0;_k<4;++_k)wp_action("lab_spawn"+string(_k));
        wp_action("lab_swarm");
        check(instance_number(o_enemy)==16&&instance_number(o_boss)==1&&!o_wave.active,"manual spawn of every enemy and swarm");
        wp_action("lab_clear");var _g=o_game.gold;wp_action("lab_gold");
        check(o_game.gold==_g+1000,"test aether grant");
        o_game.base_hp=3;wp_action("lab_heal");check(o_game.base_hp==20,"test core repair");
        for(var _k=0;_k<4;++_k)wp_action("lab_cycle");
        check(o_sandbox.test_wave==8&&wp_button_enabled("wave"),"select final test wave");
        check(wp_start_wave()&&o_game.wave==8&&o_wave.queue[array_length(o_wave.queue)-1]==3,"test final wave includes boss");
        wp_action("lab_cycle");check(o_sandbox.test_wave==8,"wave selector locked during assault");
        wp_action("lab_clear");
        var _e=wp_sandbox_spawn(3),_r=o_game.route,_last=array_length(_r)-1;
        _e.x=_r[_last][0];_e.y=_r[_last][1];_e.path_i=_last-1;
        phase=23;ticks=0;break;
    case 23:
        if(ticks<4)break;
        check(o_game.base_hp==20&&o_game.result==0,"test invulnerability prevents breach damage without ending manual spawns");
        wp_action("lab_god");
        var _e=wp_sandbox_spawn(0),_r=o_game.route,_last=array_length(_r)-1;
        _e.x=_r[_last][0];_e.y=_r[_last][1];_e.path_i=_last-1;
        phase=24;ticks=0;break;
    case 24:
        if(ticks<4)break;
        check(o_game.base_hp==19,"test invulnerability can be disabled");
        wp_action("lab_victory");check(global.page=="result"&&o_game.result==1,"test victory screen");
        check(campaign_save==json_stringify(wp_read_json(global.file_prefix+"save.json"))&&campaign_backup==json_stringify(wp_read_json(global.file_prefix+"save.bak")),"test victory preserves primary and backup expedition saves");
        wp_action("retry");phase=25;ticks=0;break;
    case 25:
        if(ticks<4)break;
        check(room==r_test&&o_game.result==0&&o_game.gold==5000&&instance_number(o_enemy)==4&&global.page=="pause","retry restores test room and authored entities");
        wp_action("resume");wp_action("lab_defeat");check(o_game.result==2&&o_game.base_hp==0,"test defeat screen");
        check(campaign_save==json_stringify(wp_read_json(global.file_prefix+"save.json"))&&campaign_backup==json_stringify(wp_read_json(global.file_prefix+"save.bak")),"test defeat preserves primary and backup expedition saves");
        wp_action("retry");phase=26;ticks=0;break;
    case 26:
        if(ticks<4)break;
        var _moved=noone;
        with(o_button)if(action=="lab_gold"){x+=5;_moved=id;}
        with(o_button)if(action=="lab_heal")instance_destroy();
        var _count=instance_number(o_button);wp_ensure_buttons();wp_ensure_buttons();
        check(instance_number(o_button)==_count+1&&_moved.x==233,"test button fallback is idempotent and preserves editor positions");
        wp_action("lab_reset");phase=27;ticks=0;break;
    case 27:
        if(ticks<4)break;
        check(room==r_test&&global.page=="pause"&&instance_number(o_tower)==3,"test reset action restarts room");
        wp_action("menu");phase=28;ticks=0;break;
    case 28:
        if(ticks<4)break;
        check(room==r_menu,"test pause returns to main menu without saving");
        wp_action("continue");phase=29;ticks=0;break;
    case 29:
        if(ticks<4)break;
        check(room==r_game&&global.page=="pause"&&campaign_state==json_stringify(wp_snapshot()),"expedition resumes unchanged after test room");
        finish();break;
    case 50:
        // Tour of every screen: prepare, wait, take the picture (the file of a repeated name keeps the last picture).
        if(screen_i>=0&&ticks<(variable_struct_exists(screens[screen_i],"wait")?screens[screen_i].wait:60))break;
        if(screen_i>=0&&!shot){shot=true;global.notice_time=0;capture_name="wp_test_"+screens[screen_i].name+".png";break;}
        if(capture_name!="")break;
        if(screen_i>=0)check(true,"screen "+screens[screen_i].name);
        screen_i++;shot=false;ticks=0;
        if(screen_i>=array_length(screens)){finish();break;}
        screens[screen_i].go();break;
    case 60:
        if(ticks<screens[screen_i].wait)break;
        ticks=0;step_go=method(id,screens[screen_i].go);step_go(check);
        if(++screen_i>=array_length(screens))finish();
        break;
    case 70:
        // Balance run: the outcome is reported, tools/balance.ps1 compares it with the goals.
        if(ticks<4||ticks mod 20!=0)break;
        if(ticks>150000){check(false,"balance run timeout");break;}
        if(!wp_play_step(play))break;
        stats=wp_play_stats(play);check(true,"battle ended without errors: "+json_stringify(stats));finish();break;
    case 80:
        // Frame time of the heaviest battle, without the 60 fps limit.
        if(ticks==8)wp_perf_setup();
        if(ticks>8)wp_perf_step();
        if(ticks>120)array_push(frames,delta_time/1000);
        if(array_length(frames)<1500)break;
        array_sort(frames,true);var _sum=0;for(var _f=0;_f<1500;++_f)_sum+=frames[_f];
        stats={average_ms:_sum/1500,median_ms:frames[750],p99_ms:frames[1485],worst_ms:frames[1499],width:surface_get_width(application_surface),height:surface_get_height(application_surface)};
        check(frames[1485]<16.7,"heaviest battle at 3x keeps 60 fps: "+json_stringify(stats));
        capture_name="wp_test_perf.png";phase=14;ticks=0;break;
    case 90:
        // The whole story: every line of every scene, five chapters (battles are won at once), the choice and both endings.
        if(ticks<4||capture_name!="")break;
        ticks=0;
        if(room==r_menu&&global.page=="main") {
            check(global.story.ending==saga.ending&&wp_story_validate(wp_read_json(global.file_prefix+"story.json")),"ending "+string(saga.ending)+" is saved");
            if(saga.ending==2){check(saga.tall=="","all "+string(saga.lines)+" lines fit the panel"+saga.tall);finish();break;}
            saga.ending=2;wp_story_start(WP_CHAPTERS-1,true);break;
        }
        switch(global.page) {
            case "story":
                var _c=global.cutscene;
                if(_c.done)break;
                saga.lines++;_c.chars=_c.len;_c.t=5;
                draw_set_font(fnt_ui);
                if(_c.lines[_c.i].who!=4&&string_count("\n",_c.text)>2)saga.tall+=" / "+_c.kind+string(_c.chapter)+"."+string(_c.i);
                if(_c.i==array_length(_c.lines)-1&&saga.shot!=_c.kind+string(_c.chapter)+string(saga.ending)) {
                    saga.shot=_c.kind+string(_c.chapter)+string(saga.ending);global.notice_time=0;
                    capture_name="wp_test_"+_c.kind+string(_c.chapter+1)+(_c.kind=="end"?"_"+string(saga.ending):"")+".png";break;
                }
                wp_cutscene_advance();break;
            case "game":
                check(global.mode==1&&global.chapter==(saga.ending==2?WP_CHAPTERS-1:campaign),"chapter "+string(global.chapter+1)+" begins after its scene");
                wp_end_run(1);break;
            case "result":campaign++;wp_action("story_next");break;
            case "choice":
                if(saga.shot!="choice"+string(saga.ending)){saga.shot="choice"+string(saga.ending);global.notice_time=0;global.overlay_t=1;capture_name="wp_test_choice.png";break;}
                wp_action(saga.ending==1?"choice_keep":"choice_free");break;
        }
        break;
    case 40:
        if(ticks<120)break;
        wp_page("pause");saved=wp_snapshot();wp_save(true);
        // ---- 1.4: rules, maps, story progress, save format 3 and slots (logic first, then a story battle across rooms) ----
        var _surv=wp_rules_for(0,0);
        check(_surv.total==8&&array_length(wp_wave_list(8,_surv))==23&&wp_wave_list(8,_surv)[22]==3&&array_length(wp_wave_list(1,_surv))==8,"survival rules reproduce the 1.3 campaign");
        var _waves_ok=true,_bosses_ok=true;
        for(var _c=0;_c<WP_CHAPTERS;++_c) {
            var _r=wp_rules_for(1,_c);
            for(var _w=1;_w<=_r.total;++_w) {
                var _wl=wp_wave_list(_w,_r);
                if(array_length(_wl)<6)_waves_ok=false;
                for(var _q=0;_q<array_length(_wl);++_q)if(_wl[_q]<0||_wl[_q]>6)_waves_ok=false;
                if(array_contains(_r.boss,_w)!=(_wl[array_length(_wl)-1]==3))_bosses_ok=false;
            }
        }
        check(_waves_ok&&_bosses_ok,"every chapter wave list is valid and bosses appear only on boss waves");
        var _maps_ok=true;
        for(var _m=1;_m<wp_map_count();++_m) {
            var _md=wp_map_data(_m),_th=wp_map_theme(_m);
            if(is_undefined(_md)||array_length(_md.route)<8||array_length(_md.pads)<12||_th.weather<=0)_maps_ok=false;
        }
        check(_maps_ok&&wp_map_count()==WP_CHAPTERS,"four generated maps have routes, pads and themes");
        var _st=wp_story_default();
        check(wp_story_validate(_st),"default story progress is valid");
        var _bad_st=json_parse(json_stringify(_st));_bad_st.stars[2]=1;
        check(!wp_story_validate(_bad_st),"a locked chapter cannot be cleared");
        _bad_st=json_parse(json_stringify(_st));_bad_st.ending=3;
        check(!wp_story_validate(_bad_st),"unknown ending rejected");
        var _real_story=global.story;
        global.story=wp_story_default();
        wp_story_record(0,2,100);wp_story_record(0,1,50);
        check(global.story.unlocked==2&&global.story.stars[0]==2&&global.story.times[0]==100,"story record keeps the best stars and unlocks the next chapter");
        wp_story_record(0,2,80);
        check(global.story.times[0]==80&&wp_story_validate(wp_read_json(global.file_prefix+"story.json")),"faster clear improves the time and progress persists");
        global.story=wp_story_default();wp_story_save();
        global.story=_real_story;
        if(file_exists(global.file_prefix+"story.json"))file_delete(global.file_prefix+"story.json");
        if(file_exists(global.file_prefix+"story.bak"))file_delete(global.file_prefix+"story.bak");
        var _v2=json_parse(json_stringify(saved));variable_struct_remove(_v2,"mode");variable_struct_remove(_v2,"chapter");_v2.version=2;
        check(wp_validate_save(_v2)&&wp_save_mode(_v2)==0&&wp_save_chapter(_v2)==0,"version 2 saves (1.1-1.3) still load as survival");
        var _v3=json_parse(json_stringify(saved));variable_struct_remove(_v3,"mode");
        check(!wp_validate_save(_v3),"version 3 save without a mode is rejected");
        _v3=json_parse(json_stringify(saved));_v3.chapter=9;
        check(!wp_validate_save(_v3),"chapter out of range rejected");
        var _a0=wp_read_json(wp_slot_file(0)),_auto_before=is_undefined(_a0)?"":json_stringify(_a0);
        check(wp_save_slot(2,true),"manual save into slot 2");
        wp_slots_refresh();
        check(global.slot_info[2].state=="ok"&&global.slot_info[2].wave==wp_snapshot().wave&&global.slot_info[1].state=="empty","slot card reflects the saved battle");
        _a0=wp_read_json(wp_slot_file(0));
        check(_auto_before==(is_undefined(_a0)?"":json_stringify(_a0)),"manual save leaves the autosave untouched");
        wp_save_slot(2,true);
        var _fh=file_text_open_write(wp_slot_file(2));file_text_write_string(_fh,"{broken");file_text_close(_fh);
        wp_slots_refresh();
        check(global.slot_info[2].state=="recovered"&&!is_undefined(wp_slot_read(2)),"damaged slot is recovered from its own backup");
        _fh=file_text_open_write(wp_slot_file(3));file_text_write_string(_fh,"{broken");file_text_close(_fh);
        wp_slots_refresh();
        check(global.slot_info[3].state=="damaged"&&is_undefined(wp_slot_read(3))&&wp_latest_slot()>=0,"unreadable slot is reported as damaged and skipped by Continue");
        wp_delete_slot(2);wp_delete_slot(3);
        check(!wp_slot_exists(2)&&!wp_slot_exists(3),"manual slots can be deleted");
        wp_story_start(3,true);phase=30;ticks=0;break;
    case 30:
        if(ticks<4)break;
        check(room==r_game&&global.mode==1&&global.chapter==3&&global.page=="game","story chapter 4 starts without the briefing when skipped");
        check(array_length(o_game.route)==12&&instance_number(o_build_pad)==13&&o_game.gold==340,"generated map replaces the route, pads and starting aether");
        check(instance_number(o_core)==1&&instance_number(o_portal)==1&&o_core.x==o_game.route[11][0]&&o_portal.x==o_game.route[0][0],"core and portal sit at the ends of the generated road");
        check(global.rules.total==8&&global.theme.weather==2,"chapter rules and theme are active");
        o_game.selected_pad=wp_pad_by_key("pad_00");
        check(wp_build(o_game.selected_pad,0)&&wp_start_wave(),"build and start a wave on the generated map");
        check(array_length(o_wave.queue)==array_length(wp_wave_list(1))&&o_wave.active,"wave queue follows the chapter rules");
        check(wp_save_slot(1,true),"story battle saves to slot 1");
        story_snapshot=json_stringify(wp_snapshot());
        check(wp_snapshot().mode==1&&wp_snapshot().chapter==3,"save records the story chapter");
        wp_new_game();phase=31;ticks=0;break;
    case 31:
        if(ticks<4)break;
        check(global.mode==0&&array_length(o_game.route)==10&&instance_number(o_build_pad)==12,"new survival run restores the forest map and rules");
        check(wp_load_slot(1),"load the story slot from survival");
        phase=32;ticks=0;break;
    case 32:
        if(ticks<4)break;
        check(room==r_game&&global.mode==1&&global.chapter==3&&global.page=="pause","loading a story save switches map, rules and chapter");
        check(json_stringify(wp_snapshot())==story_snapshot,"story battle restores exactly on its generated map");
        wp_delete_slot(1);
        wp_end_run(1);
        check(global.page=="result"&&global.story.unlocked==WP_CHAPTERS&&global.story.stars[3]>=1&&wp_button_enabled("story_next"),"story victory records stars, unlocks the next chapter and offers the epilogue");
        global.story=wp_story_default();
        if(file_exists(global.file_prefix+"story.json"))file_delete(global.file_prefix+"story.json");
        if(file_exists(global.file_prefix+"story.bak"))file_delete(global.file_prefix+"story.bak");
        finish();break;
}
