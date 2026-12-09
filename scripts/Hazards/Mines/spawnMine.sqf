if (!isServer) exitWith {};

private _searchRadius = 900;       // Road search radius around each Outpost_X marker
private _atPerOutpost = 3;         // ATMines per outpost
private _tripPerOutpost = 5;       // Tripwire mines per outpost
private _minRoadSpacing = 70;      // Minimum meters between any two mines
private _maxAttempts = 60;         // Attempts per mine type, per outpost

private _atIdx = [1];
private _tripIdx = [1];

private _fnc_spawnATMine = {
    params ["_pos", "_roadDir", "_idxRef"];
    private _idx = _idxRef select 0;

    private _trackOffset = selectRandom [-1.1, 1.1];
    private _minePos = _pos getPos [_trackOffset, _roadDir + 90];

    private _mine = createMine ["ATMine", _minePos, [], 0];
    _mine setDir (random 360);

    private _markerName = format ["MineAT_%1", _idx];
    private _marker = createMarker [_markerName, _minePos];
    _marker setMarkerType "mil_dot";
    _marker setMarkerColor "ColorRed";
    _marker setMarkerText _markerName;
    _marker setMarkerAlpha 0;

    _idxRef set [0, _idx + 1];
    [_mine, _markerName]
};

private _fnc_spawnTripMine = {
    params ["_pos", "_roadDir", "_idxRef"];
    private _idx = _idxRef select 0;

    private _sideOffset = selectRandom [-1.5, 1.5];
    private _minePos = _pos getPos [_sideOffset, _roadDir + 90];

    private _mine = createMine ["rhs_mine_m2a3b_trip", _minePos, [], 0];
    _mine setDir (_roadDir + 90);

    private _markerName = format ["Mine_%1", _idx];
    private _marker = createMarker [_markerName, _minePos];
    _marker setMarkerType "mil_dot";
    _marker setMarkerColor "ColorOrange";
    _marker setMarkerText _markerName;
    _marker setMarkerAlpha 0;

    _idxRef set [0, _idx + 1];
    [_mine, _markerName]
};

// Collect Outpost_1, Outpost_2, ...
private _outpostMarkers = [];
private _i = 1;
while { getMarkerColor format ["Outpost_%1", _i] isNotEqualTo "" } do {
    _outpostMarkers pushBack format ["Outpost_%1", _i];
    _i = _i + 1;
};

private _placedPositions = [];
private _mineMarkers = [];

{
    private _pos = getMarkerPos _x;
    private _roads = (_pos nearRoads _searchRadius) select {
        !isNull _x && { isOnRoad (getPosATL _x) }
    };

    if (_roads isNotEqualTo []) then {
        {
            _x params ["_wanted", "_spawnFn", "_idxRef"];

            private _count = 0;
            private _attempts = 0;

            while { _count < _wanted && { _attempts < _maxAttempts } } do {
                _attempts = _attempts + 1;
                private _road = selectRandom _roads;
                private _roadPos = getPosATL _road;

                if ((_placedPositions findIf { (_x distance2D _roadPos) < _minRoadSpacing }) == -1) then {
                    private _info = getRoadInfo _road;
                    private _roadDir = if (_info isNotEqualTo []) then {
                        _road getDir (_info select 6)
                    } else { random 360 };

                    ([_roadPos, _roadDir, _idxRef] call _spawnFn) params ["_mine", "_markerName"];

                    _mineMarkers pushBack _markerName;
                    _placedPositions pushBack _roadPos;
                    _count = _count + 1;
                };
            };
        } forEach [
            [_atPerOutpost,   _fnc_spawnATMine,   _atIdx],
            [_tripPerOutpost, _fnc_spawnTripMine, _tripIdx]
        ];
    };
} forEach _outpostMarkers;

missionNamespace setVariable ["TAG_mineMarkers", _mineMarkers, true];