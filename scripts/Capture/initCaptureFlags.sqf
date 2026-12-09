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
      1: _marker - Map marker name (e.g. "Tower_1", "Outpost_1", "Resource_1")
      2: _label  - Sector type text ("Tower", "Outpost", or "Resource")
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

// Attach to all Towers, Outposts, and Resources (using variable names as strings)
private _sectors = [

    // Outposts
    ["Flag_outpost_1", "Outpost_1", "Outpost"],
    ["Flag_outpost_2", "Outpost_2", "Outpost"],
    ["Flag_outpost_3", "Outpost_3", "Outpost"],
    ["Flag_outpost_4", "Outpost_4", "Outpost"],
    ["Flag_outpost_5", "Outpost_5", "Outpost"],
    ["Flag_outpost_6", "Outpost_6", "Outpost"],
    ["Flag_outpost_7", "Outpost_7", "Outpost"],
    ["Flag_outpost_8", "Outpost_8", "Outpost"],

    // Resources 
    ["Flag_resource_1", "Resource_1", "Resource"],
    ["Flag_resource_2", "Resource_2", "Resource"],
    ["Flag_resource_3", "Resource_3", "Resource"],
    ["Flag_resource_4", "Resource_4", "Resource"],
    ["Flag_resource_5", "Resource_5", "Resource"]
];

{
    _x params ["_flagVar", "_marker", "_label"];
    private _flag = missionNamespace getVariable [_flagVar, objNull];
    if (!isNull _flag) then {
        [_flag, _marker, _label] call TAG_fnc_setupFlag;
    } else {
        diag_log format ["[TAG_fnc_setupFlag] Flag object missing for %1 (%2)", _flagVar, _marker];
    };
} forEach _sectors;


// Proximity reveal for outpost resource base and AT mines ***********************************************************************************

[_sectors] execVM "scripts\Capture\Reveal\proximityReveal.sqf";

// 200$ passive income from each captured resource base ************************************

TAG_fnc_addResourceIncome = {
    params ["_amount"];
    if (!hasInterface) exitWith {};

    playerMoney = (missionNamespace getVariable ["playerMoney", 0]) + _amount;
    systemChat format ["+$%1 (Resource base income! Balance: $%2)", _amount, playerMoney];
}; 