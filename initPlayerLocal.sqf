// Money menu and earning for killing enemies **************************************

waitUntil { !isNull (findDisplay 46) };

(findDisplay 46) displayAddEventHandler ["KeyDown", {
	params ["_display", "_key"];

	// Key 21 is DIK_Y ("Y")
	if (_key == 21 && !dialog) then {
		createDialog "MainMenu";
		true
	} else {
		false
	};
}];

if (isNil "playerMoney") then {
	playerMoney = 500;
};

// Display the persistent HUD on layer 1
1 cutRsc ["MoneyHUD", "PLAIN"];

// Keep the on-screen counter synced whenever playerMoney changes
[] spawn {
	disableSerialization;
	private _lastMoney = -1;

	while {true} do {
		if (playerMoney != _lastMoney) then {
			private _display = uiNamespace getVariable ["MoneyHUD_Display", displayNull];
			if (!isNull _display) then {
				private _ctrl = _display displayCtrl 1001;
				_ctrl ctrlSetText format ["Money: $%1", playerMoney];
				_lastMoney = playerMoney;
			};
		};
		sleep 0.2;
	};
};

// Reward $50 for enemy soldiers, deduct $200 for civilians (minimum $0)
addMissionEventHandler ["EntityKilled", {
	params ["_killed", "_killer", "_instigator"];
	
	if (isNull _instigator) then { _instigator = UAVControl vehicle _killer select 0 };
	if (isNull _instigator) then { _instigator = _killer };

	if (_killed isKindOf "CAManBase" && { _instigator == player }) then {
		private _killedSide = side group _killed;

		if ([_killedSide, side group player] call BIS_fnc_sideIsEnemy) exitWith {
			playerMoney = playerMoney + 50;
			systemChat "+$50 (Enemy soldier eliminated)";
		};

		if (_killedSide == civilian) exitWith {
			playerMoney = (playerMoney - 200) max 0;
			systemChat format ["-$200 penalty! Civilian killed (Balance: $%1)", playerMoney];
		};
	};
}];

// Roadblocks *********************************************************************
/*
// calling script which saves the specific roadblock layout with 
respect to helipad and applies probability in the script itself
*/

execVM "scripts\Roadblock\spawnRoadblock1.sqf";
execVM "scripts\Roadblock\spawnRoadblock2.sqf";

// Towers *************************************************************************
/*
To simplify each flag's init, we define global function which expects parameteres: 
"_flag" and "_marker" (optional)
Then we attach to the existing flags, but we must use the same naming convention: 
Flag_tower_N for flags (for flags)
tower N (for markers)
*/


// 1. Define the helper function first
TAG_fnc_setupFlag = {
    params ["_flag", ["_marker", ""]];
    if (isNull _flag) exitWith {};

    // Store marker on the flagpole so completion code and capture script can read it
    _flag setVariable ["TAG_towerMarker", _marker];

    [
        _flag,                                              // Target object
        "<t color='#4A90E2'>Capture Tower</t>",     // Action title
        "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa", // Idle icon
        "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa", // Progress icon
        "_this distance _target < 5 && {alive _this} && {(_target getVariable ['TAG_towerOwner', sideUnknown]) != side group _this}", // Condition to show
        "_this distance _target < 5 && {alive _this}",      // Condition to keep holding
        {
            // Optional: runs when hold starts
            params ["_target", "_caller"];
            hintSilent "Capturing tower... hold position.";
        },
        {}, // Runs every tick while holding (optional)
        {
            // Runs when held for the full 5 seconds
            params ["_target", "_caller", "_actionId"];
            private _marker = _target getVariable ["TAG_towerMarker", ""];

            [_target, _caller, _actionId] execVM "scripts\captureTerritory.sqf";
            if (_marker != "") then {
                _marker setMarkerColor "ColorBLUFOR";
            };
        },
        {
            // Runs if player lets go early or moves away
            params ["_target", "_caller"];
            hintSilent "";
        },
        nil,                                                // Arguments
        5,                                                  // Duration in seconds (5s)
        6,                                                  // Priority
        false,                                              // Remove on completion? (false so recaptures work)
        false                                               // Show unconscious
    ] call BIS_fnc_holdActionAdd;
};
// 2. Attach it to all your flagpoles
{
    _x params ["_flag", "_marker"];
    [_flag, _marker] call TAG_fnc_setupFlag;
} forEach [
    [flag_tower_1, "Tower_1"],
    [flag_tower_2, "Tower_2"],
    [flag_tower_3, "Tower_3"],
	[flag_tower_4, "Tower_4"]
];