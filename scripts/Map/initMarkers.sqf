if (!isServer) exitWith {};

[] execVM "scripts\Map\airbaseMarker.sqf";
[] execVM "scripts\Map\navalMarker.sqf";
[] execVM "scripts\Map\outpostMarker.sqf";
[] execVM "scripts\Map\towerMarker.sqf";
[] execVM "scripts\Map\unknownMarker.sqf";
[] execVM "scripts\Map\resourceMarker.sqf";