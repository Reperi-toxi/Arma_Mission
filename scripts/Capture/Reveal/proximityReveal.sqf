if (!hasInterface) exitWith {};

params [
    ["_sectors", [], [[]]],
    ["_sectorRevealRadius", 200, [0]],
    ["_sectorCheckInterval", 2, [0]],
    ["_mineRevealRadius", 50, [0]],
    ["_mineCheckInterval", 1, [0]],
    ["_tripMineRevealRadius", -1, [0]] // -1 = use _mineRevealRadius
];

if (_tripMineRevealRadius < 0) then {
    _tripMineRevealRadius = _mineRevealRadius;
};

waitUntil { !isNull player && { time > 0 } };

// Global so spawned scopes can use it (rename TAG_ to your own tag)
TAG_fnc_watchMarkerProximity = {
    params ["_targets", "_getPosFn", "_radius", "_interval"];
    if (_targets isEqualTo []) exitWith {};

    private _revealed = createHashMap;

    while { count _revealed < count _targets } do {
        if (alive player) then {
            {
                (_x call _getPosFn) params ["_pos", "_markerName"];

                if !(_revealed getOrDefault [_markerName, false]) then {
                    if (getMarkerColor _markerName isEqualTo "" || { markerAlpha _markerName > 0 }) then {
                        // Marker deleted, or already revealed by another script
                        _revealed set [_markerName, true];
                    } else {
                        // _pos is either a position array or a flag object
                        private _valid = (_pos isEqualType []) || { !isNull _pos };
                        if (_valid && { player distance2D _pos <= _radius }) then {
                            _markerName setMarkerAlphaLocal 1;
                            _revealed set [_markerName, true];
                        };
                    };
                };
            } forEach _targets;
        };
        sleep _interval;
    };
};

// Outposts and Resource bases
private _sectorPairs = _sectors select {
    private _label = toLower (_x select 2);
    _label isEqualTo "outpost" || { _label isEqualTo "resource" }
};

if (_sectorPairs isNotEqualTo []) then {
    [_sectorPairs, {
        params ["_flagVar", "_marker"];
        [missionNamespace getVariable [_flagVar, objNull], _marker]
    }, _sectorRevealRadius, _sectorCheckInterval] spawn TAG_fnc_watchMarkerProximity;
};

// AT mines (MineAT_*) and RHS tripwire mines (Mine_*) from TAG_mineMarkers
[_mineRevealRadius, _tripMineRevealRadius, _mineCheckInterval] spawn {
    params ["_atRadius", "_tripRadius", "_interval"];

    waitUntil { !isNil "TAG_mineMarkers" };

    private _tracked = createHashMap;

    while { true } do {
        private _markers = missionNamespace getVariable ["TAG_mineMarkers", []];

        {
            if !(_tracked getOrDefault [_x, false]) then {
                _tracked set [_x, true];

                // Use dedicated radius for Mine_* tripwire markers if configured, otherwise _atRadius
                private _isTripMine = (_x find "Mine_") == 0 && { (_x find "MineAT_") != 0 };
                private _useRadius = if (_isTripMine) then { _tripRadius } else { _atRadius };

                [[_x], {
                    params ["_marker"];
                    [getMarkerPos _marker, _marker]
                }, _useRadius, _interval] spawn TAG_fnc_watchMarkerProximity;
            };
        } forEach _markers;

        sleep 2;
    };
};