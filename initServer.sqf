if (!isServer) exitWith {};


// statics look-around

TAG_fnc_isStaticAI = {
    params ["_unit"];
    private _veh = vehicle _unit;
    ((_veh != _unit) && {_veh isKindOf "StaticWeapon"})
    || {(_veh == _unit) && {!(_unit checkAIFeature "MOVE")}}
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

            sleep (2 + random 3); // 2x more frequent (2s - 5s)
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

// Roadblocks and mines *********************************************************************
/*
// calling script which saves the specific roadblock layout with 
respect to helipad and applies probability in the script itself
*/

execVM "scripts\Hazards\Roadblocks\spawnRoadblock1.sqf";
execVM "scripts\Hazards\Roadblocks\spawnRoadblock2.sqf";
execVM "scripts\Hazards\Mines\spawnMineAT.sqf";
execVM "scripts\Hazards\Mines\spawnMine.sqf";



// enemy garrison dynamic spawn and despawn *******************************
// here we can edit the distance of spawn and despawn as well as the number of garrisoned enemies

if (!isServer) exitWith {};

[] spawn {
    // Format: [markerPrefix, spawnDist, despawnDist, [minEnemies, maxEnemies], patrolRadius, side]
    private _siteRules = [
        ["Outpost_",  1100, 1200,  [20, 24],  80,  east],   // EDIT HERE !!!!!!!!!
        ["Resource_", 1000, 1100, [12, 16], 70, east],
        ["Tower_",    900,  1000,  [5, 8],   50,  east]
    ];

    private _allowRespawn = true; // true = can re-spawn if players return; false = permanent despawn
    private _activeSites = createHashMap; // markerName -> [unitsArray, despawnDist, mkrPos]
    private _permanentlyCleared = [];     // markers that should never respawn if _allowRespawn is false

    while {true} do {
        sleep 5;

        // 1. Check for sites to SPAWN (never spawn/respawn if captured / blue)
        {
            private _mkr = _x;
            private _isCaptured = (getMarkerColor _mkr) == "ColorBLUFOR";

            if (!(_mkr in _activeSites) && {!(_mkr in _permanentlyCleared)} && {!_isCaptured}) then {
                {
                    _x params ["_prefix", "_spawnDist", "_despawnDist", "_countRange", "_radius", "_side"];

                    if (_mkr find _prefix == 0) exitWith {
                        private _mkrPos = getMarkerPos _mkr;

                        if ({_x distance2D _mkrPos <= _spawnDist} count allPlayers > 0) then {
                            // Snapshot existing AI units before spawning so we only track newly spawned ones
                            private _beforeUnits = allUnits select {side _x == _side};

                            [_mkr, _countRange, _radius, _side] execVM "scripts\spawnEnemyGarrison.sqf";

                            // Wait briefly for spawnEnemyGarrison.sqf to finish creating units
                            [_mkr, _mkrPos, _despawnDist, _side, _beforeUnits, _activeSites] spawn {
                                params ["_mkr", "_mkrPos", "_despawnDist", "_side", "_beforeUnits", "_activeSites"];
                                sleep 1;

                                private _newUnits = (allUnits select {side _x == _side}) - _beforeUnits;
                                _activeSites set [_mkr, [_newUnits, _despawnDist, _mkrPos]];
                            };
                        };
                    };
                } forEach _siteRules;
            };
        } forEach allMapMarkers;

        // 2. Check active sites to DESPAWN only when all players leave past _despawnDist
        private _toRemove = [];

        {
            private _mkr = _x;
            _y params ["_trackedUnits", "_despawnDist", "_mkrPos"];

            // Filter to alive units still around the site
            private _aliveUnits = _trackedUnits select {alive _x && {!isNull _x}};

            // If all garrison units were killed, remove from active sites
            if (count _aliveUnits == 0) then {
                _toRemove pushBack _mkr;
                if (!_allowRespawn) then {
                    _permanentlyCleared pushBackUnique _mkr;
                };
            } else {
                // Despawn only when NO player is within _despawnDist (surviving enemies stay if captured)
                if ({_x distance2D _mkrPos <= _despawnDist} count allPlayers == 0) then {
                    private _groupsToDelete = [];
                    {
                        private _grp = group _x;
                        if (!isNull _grp) then {
                            _groupsToDelete pushBackUnique _grp;
                        };
                        deleteVehicle _x;
                    } forEach _aliveUnits;

                    {
                        if (!isNull _x && {count units _x == 0}) then {
                            deleteGroup _x;
                        };
                    } forEach _groupsToDelete;

                    _toRemove pushBack _mkr;
                };
            };
        } forEach _activeSites;

        {
            _activeSites deleteAt _x;
        } forEach _toRemove;
    };
};