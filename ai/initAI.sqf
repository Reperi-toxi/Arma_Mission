if (!isServer) exitWith {};

call compileScript ["ai\flank.sqf"];
call compileScript ["ai\utility.sqf"];

[] execVM "ai\alert.sqf";
[] execVM "ai\avoidProne.sqf";


// Statics scan (exclude arty)***********************************************
[] execVM "ai\staticScan.sqf";