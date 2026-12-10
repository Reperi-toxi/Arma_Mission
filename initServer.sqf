if (!isServer) exitWith {};

// statics look-around **************************************

TAG_fnc_isStaticAI = {
    params ["_unit"];
    private _veh = vehicle _unit;

    // Artillery pieces are never scanned (scanning would pull the gun off its fire mission)
    private _isArty = (_veh != _unit) && {
        (_veh getVariable ["TAG_noScan", false])
        || {getNumber (configOf _veh >> "artilleryScanner") > 0}
    };

    if (_isArty) then {
        false
    } else {
        ((_veh != _unit) && {_veh isKindOf "StaticWeapon"})
        || {(_veh == _unit) && {!(_unit checkAIFeature "MOVE")}}
    }
};

TAG_fnc_startStaticScan = {
    params ["_unit"];
    if (isNull _unit || {!alive _unit} || {isPlayer _unit}) exitWith {};
    if (_unit getVariable ["TAG_staticScanActive", false]) exitWith {};

    _unit setVariable ["TAG_staticScanActive", true];

    [_unit] spawn {
        params ["_unit"];

        private _baseDir = getDir (vehicle _unit);
        private _arcHalf = 65; // Scans +/- 65 degrees (130-degree total arc)

        while {!isNull _unit && {alive _unit} && {!isPlayer _unit}} do {
            private _veh = vehicle _unit;

            // Stop scanning if the unit is no longer static
            if !([_unit] call TAG_fnc_isStaticAI) exitWith {};

            // Only sweep when not actively engaging or in COMBAT
            if (isNull (getAttackTarget _unit) && {behaviour _unit != "COMBAT"}) then {
                // Re-anchor base direction if the static weapon was rotated externally
                if ((_veh != _unit) && {abs ((getDir _veh) - _baseDir) > 100}) then {
                    _baseDir = getDir _veh;
                };

                private _yawOffset = (random (_arcHalf * 2)) - _arcHalf;
                private _scanDir   = (_baseDir + _yawOffset + 360) mod 360;
                private _dist      = 80 + random 120; // Look 80m - 200m out
                private _heightOff = -2 + random 8;   // Slight vertical variation

                private _watchPos = (getPosATL _unit) getPos [_dist, _scanDir];
                _watchPos set [2, ((getPosATL _unit) select 2) + 1.5 + _heightOff];

                _unit doWatch _watchPos;
            } else {
                _unit doWatch objNull;
            };

            sleep (2 + random 3);
        };

        if (!isNull _unit) then {
            _unit doWatch objNull;
            _unit setVariable ["TAG_staticScanActive", false];
        };
    };
};

// Apply look-around to existing static gunners and stationary units
{
    if ([_x] call TAG_fnc_isStaticAI) then {
        [_x] call TAG_fnc_startStaticScan;
    };
} forEach allUnits;

// SPAWN & BOARDING EVENT HANDLERS


// GetInMan is a unit event handler, so it is added per unit (once).
TAG_fnc_addGetInEH = {
    params ["_unit"];
    if (isNull _unit || {isPlayer _unit}) exitWith {};
    if (_unit getVariable ["TAG_getInEH", false]) exitWith {};
    _unit setVariable ["TAG_getInEH", true];

    _unit addEventHandler ["GetInMan", {
        params ["_unit", "_role", "_veh"];
        if (_veh isKindOf "StaticWeapon") then {
            [_unit] call TAG_fnc_startStaticScan;
        };
    }];
};

{ [_x] call TAG_fnc_addGetInEH; } forEach allUnits;

addMissionEventHandler ["EntityCreated", {
    params ["_entity"];
    if (isNull _entity) exitWith {};

    [_entity] spawn {
        params ["_entity"];
        sleep 0.2;
        if (isNull _entity) exitWith {};

        if (_entity isKindOf "CAManBase") then {
            [_entity] call TAG_fnc_addGetInEH;

            if ([_entity] call TAG_fnc_isStaticAI) then {
                [_entity] call TAG_fnc_startStaticScan;
            };
        };
    };
}];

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
if (!isNil "art1" && { !isNull art1 }) then {
    [art1, "", 4, 90, 1.5, 50, 1500] execVM "scripts\artyController.sqf";
};