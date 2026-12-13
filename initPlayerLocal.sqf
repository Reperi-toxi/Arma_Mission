if (!hasInterface) exitWith {};

waitUntil { !isNull player && { time > 0 } };

// money, US support and rebel trust
[] execVM "scripts\main\initEconomyAndReputation.sqf";


// Capturing *************************************************************************
[] execVM "scripts\Capture\initCaptureFlags.sqf";


// display info on map **************************************************
[] execVM "scripts\Map\initMarkers.sqf";


// close hint with PgDn button *************************************************
[] execVM "scripts\GUI\closeHint.sqf";

[] execVM "scripts\thirst.sqf"