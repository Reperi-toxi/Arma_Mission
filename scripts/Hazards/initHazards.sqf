// Roadblocks and mines (tripwire + AT) *********************************************************************
/*
// calling script which saves the specific roadblock layout with 
respect to helipad and applies probability in the script itself
*/

execVM "scripts\Hazards\Roadblocks\spawnRoadblock1.sqf";

execVM "scripts\Hazards\Roadblocks\spawnRoadblock2.sqf";

execVM "scripts\Hazards\Mines\spawnMine.sqf";

execVM "scripts\Hazards\Patrol\heliPatrol.sqf";

["", 4, 90, 1.5, 50, 1500] execVM "scripts\Hazards\artyController.sqf";