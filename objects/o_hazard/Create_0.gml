/// A burning patch of the road, or a meteor that is still falling (delay>0). Created with wp_hazard().
if(!variable_instance_exists(id,"radius"))radius=60;
if(!variable_instance_exists(id,"life"))life=3;
if(!variable_instance_exists(id,"dps"))dps=10;
if(!variable_instance_exists(id,"impact"))impact=0;
if(!variable_instance_exists(id,"delay"))delay=0;
tick=0;depth=60;
