// AI

[] execVM "ai\initAI.sqf";


// Statics scan (exclude arty)***********************************************

[] execVM "AI\staticScan.sqf"

// Roadblocks and mines (tripwire + AT) *********************************************************************
/*
// calling script which saves the specific roadblock layout with 
respect to helipad and applies probability in the script itself
*/

execVM "scripts\Hazards\Roadblocks\spawnRoadblock1.sqf";
execVM "scripts\Hazards\Roadblocks\spawnRoadblock2.sqf";
execVM "scripts\Hazards\Mines\spawnMine.sqf";


// enemy garrison *******************************

[] execVM "scripts\Garrison\initGarrison.sqf";

// enemy artillery support *********************************************************
["", 4, 90, 1.5, 50, 1500] execVM "scripts\Hazards\artyController.sqf";