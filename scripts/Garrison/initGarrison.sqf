
// handle dynamic spawn and despawn in garrisons ********************************************

if (!isServer) exitWith {};

[] spawn {
    // Format: [markerPrefix, spawnDist, despawnDist, [minEnemies, maxEnemies], patrolRadius, side]
    private _siteRules = [
        ["Outpost_",  1100, 1200,  [24, 28],  100,  east],   // EDIT HERE !!!!!!!!!
        ["Resource_", 1000, 1100, [15, 18], 90, east],
        ["Tower_",    900,  1000,  [6, 10],   80,  east]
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

                            [_mkr, _countRange, _radius, _side] execVM "scripts\Garrison\spawnEnemyGarrison.sqf";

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