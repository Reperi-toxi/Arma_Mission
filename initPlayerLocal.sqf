// Money and support menu; earning for killing enemies **************************************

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
if (isNil "usSupportLevel") then {
	usSupportLevel = 1; // start at minimal, but its possible to have no support
};

if (isNil "usSupportLabels") then {
	usSupportLabels = [
        "None",
		"Minimal",
		"Moderate",
        "Decent",
		"High",
        "Substantial",
		"Full"
	];
};

// Display the persistent HUD on layer 1
1 cutRsc ["MoneyHUD", "PLAIN"];

// Keep the on-screen counter synced whenever playerMoney and support changes
[] spawn {
	disableSerialization;
	private _lastMoney = -1;
	private _lastSupportLevel = -1;

	while {true} do {
		private _display = uiNamespace getVariable ["MoneyHUD_Display", displayNull];

		if (!isNull _display) then {
			if (playerMoney != _lastMoney) then {
				private _moneyCtrl = _display displayCtrl 1001;
				_moneyCtrl ctrlSetText format ["Money: $%1", playerMoney];
				_lastMoney = playerMoney;
			};

			if (usSupportLevel != _lastSupportLevel) then {
				private _supportCtrl = _display displayCtrl 1002;
				private _idx = (usSupportLevel max 0) min ((count usSupportLabels) - 1);
				private _label = usSupportLabels select _idx;
				_supportCtrl ctrlSetText format ["US Support: %1", _label];
				_lastSupportLevel = _idx;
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

// Capturing *************************************************************************
/*
To simplify each flag's init, we define global function which expects parameters:
"_flag" and "_marker" (optional)
Then we attach to the existing flags, but we must use the same naming convention:
Flag_tower_N for flags
tower N (for markers)
*/

if (!hasInterface) exitWith {};

// Wait until player and mission clock are ready
waitUntil { !isNull player && { time > 0 } };

// Map sector labels to their capture scripts
private _TAG_captureScripts = createHashMapFromArray [
    ["tower",    "scripts\Capture\captureTower.sqf"],
    ["outpost",  "scripts\Capture\captureOutpost.sqf"],
    ["resource", "scripts\Capture\captureResource.sqf"]
];

/*
    Generalizes capture hold-action setup for Towers, Outposts, and Resources.
    Params:
      0: _flag   - Flagpole object
      1: _marker - Map marker name (optional, e.g. "Tower_1", "Outpost_1", "Resource_1")
      2: _label  - Sector type text (optional: "Tower", "Outpost", or "Resource"; defaults to "Sector")
      3: _script - Capture script path (optional; resolved from _label if omitted)
*/
TAG_fnc_setupFlag = {
    params ["_flag", ["_marker", ""], ["_label", "Sector"], ["_script", ""]];
    if (isNull _flag) exitWith {};

    // Prevent attaching duplicate hold actions to the same flagpole
    if (_flag getVariable ["TAG_hasHoldAction", false]) exitWith {};
    _flag setVariable ["TAG_hasHoldAction", true];

    // Resolve capture script from sector label if not explicitly passed
    if (_script == "") then {
        _script = _TAG_captureScripts getOrDefault [toLower _label, "scripts\Capture\captureTerritory.sqf"];
    };

    // Store marker, sector label, and capture script on the flagpole
    _flag setVariable ["TAG_towerMarker", _marker];
    _flag setVariable ["TAG_sectorLabel", _label];
    _flag setVariable ["TAG_captureScript", _script];

    private _actionTitle = format ["<t color='#4A90E2'>Capture %1</t>", _label];
    private _startHint   = format ["Capturing %1... hold position.", toLower _label];

    [
        _flag,                                                           // 0: Target object
        _actionTitle,                                                    // 1: Action title
        "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa", // 2: Idle icon
        "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_connect_ca.paa", // 3: Progress icon
        "_this distance _target < 5 && {alive _this} && {(_target getVariable ['TAG_towerOwner', sideUnknown]) != side group _this}", // 4: Show condition
        "_this distance _target < 5 && {alive _this}",                   // 5: Cond progress
        {
            // 6: Code start
            params ["_target", "_caller", "_actionId", "_arguments"];
            _arguments params ["_startHint"];
            hintSilent _startHint;
        },
        {
            // 7: Code every tick
        },
        {
            // 8: Code completion
            params ["_target", "_caller", "_actionId"];
            private _marker = _target getVariable ["TAG_towerMarker", ""];
            private _script = _target getVariable ["TAG_captureScript", "scripts\Capture\captureTerritory.sqf"];

            _target setVariable ["TAG_towerOwner", side group _caller, true];

            if (_marker != "") then {
                _marker setMarkerColor "ColorBLUFOR";
            };

            if (_script != "") then {
                [_target, _caller, _actionId] execVM _script;
            } else {
                diag_log format ["[TAG_fnc_setupFlag] Missing capture script for %1", _target];
            };
        },
        {
            // 9: Code interrupted
            params ["_target", "_caller"];
            hintSilent "";
        },
        [_startHint],                                                    // 10: Arguments
        5,                                                               // 11: Duration (seconds)
        6,                                                               // 12: Priority
        false,                                                           // 13: Remove on completion
        false                                                            // 14: Show unconscious
    ] call BIS_fnc_holdActionAdd;
};

// Attach to all Towers, Outposts, and Resources
private _sectors = [
    // Towers
    [Flag_tower_1, "Tower_1", "Tower"],
    [Flag_tower_2, "Tower_2", "Tower"],
    [Flag_tower_3, "Tower_3", "Tower"],
    [Flag_tower_4, "Tower_4", "Tower"],

    // Outposts
    [Flag_outpost_1, "Outpost_1", "Outpost"]

    // Resources (add more as placed in Eden)
    //[Flag_resource_1, "Resource_1", "Resource"]
];

{
    _x params ["_flag", "_marker", "_label"];
    if (!isNil "_flag") then {
        [_flag, _marker, _label] call TAG_fnc_setupFlag;
    } else {
        diag_log format ["[TAG_fnc_setupFlag] Flag variable undefined for marker %1", _marker];
    };
} forEach _sectors;


// display info on main markers
[] execVM "scripts\Map\airbaseMarker.sqf";
[] execVM "scripts\Map\navalMarker.sqf";