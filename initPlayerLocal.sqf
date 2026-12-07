if (!hasInterface) exitWith {};

waitUntil { !isNull player && { time > 0 } };


// money, US support and rebel trust
[] execVM "scripts\GUI\initEconomyHUD.sqf";

// Capturing *************************************************************************
[] execVM "scripts\Capture\initCaptureFlags.sqf";


// display info on markers **************************************************
[] execVM "scripts\Map\airbaseMarker.sqf";
[] execVM "scripts\Map\navalMarker.sqf";
[] execVM "scripts\Map\outpostMarker.sqf";
[] execVM "scripts\Map\towerMarker.sqf";
[] execVM "scripts\Map\unknownMarker.sqf";
[] execVM "scripts\Map\resourceMarker.sqf";


// close hint with PgDn button *************************************************
[] execVM "scripts\GUI\closeHint.sqf";


// test code *****************************************************
if (isNil "csatKillsForRebelTrust") then {
	csatKillsForRebelTrust = 0;
};

addMissionEventHandler ["EntityKilled", {
	params ["_killed", "_killer", "_instigator"];

	if (isNull _instigator) then { _instigator = UAVControl vehicle _killer select 0 };
	if (isNull _instigator) then { _instigator = _killer };

	if (_killed isKindOf "CAManBase" && { _instigator == player } && { side group _killed == east }) then {
		csatKillsForRebelTrust = csatKillsForRebelTrust + 1;
		systemChat format ["CSAT kill count toward Rebel Trust: %1/10", csatKillsForRebelTrust];

		if (csatKillsForRebelTrust >= 10) then {
			csatKillsForRebelTrust = 0;
			[1] call fnc_changeRebelTrust;
		};
	};
}];