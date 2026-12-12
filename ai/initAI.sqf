if (!isServer) exitWith {};

call compileScript ["ai\flank.sqf"];

[] execVM "ai\alert.sqf";