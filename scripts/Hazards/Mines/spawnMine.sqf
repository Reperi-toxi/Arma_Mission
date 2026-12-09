if (!isServer) exitWith {};

private _searchRadius = 500;     // How far from each Outpost_X marker to look for roads
private _minesPerOutpost = 10;    // Total mines to place near each outpost
private _minRoadSpacing = 70;    // Minimum meters between placed mines so they don't stack

// Helper: spawn an ATMine in a wheel track and create hidden marker MineAT_1, MineAT_2, ...
private _fnc_spawnATMine = {
    params ["_pos", "_roadDir", "_idxRef"];
    private _idx = _idxRef select 0;

    // Offset to left or right tire track so vehicles don't straddle over a dead-center mine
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

// Helper: spawn an RHS tripwire mine and create hidden marker Mine_1, Mine_2, ...
private _fnc_spawnTripMine = {
    params ["_pos", "_roadDir", "_idxRef"];
    private _idx = _idxRef select 0;

    // Place near road edge/lane and orient tripwire across the road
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

// Collect markers named Outpost_1, Outpost_2, Outpost_3, ...
private _outpostMarkers = [];
private _i = 1;
while { true } do {
    private _marker = format ["Outpost_%1", _i];
    if (getMarkerColor _marker isEqualTo "") exitWith {};
    _outpostMarkers pushBack _marker;
    _i = _i + 1;
};

private _placedPositions = [];
private _mineMarkers = [];
private _atIdx = [1];
private _tripIdx = [1];

{
    private _pos = getMarkerPos _x;
    private _roads = (_pos nearRoads _searchRadius) select {
        !isNull _x && { isOnRoad (getPosATL _x) }
    };

    if !(_roads isEqualTo []) then {
        private _count = 0;
        private _attempts = 0;

        while { _count < _minesPerOutpost && { _attempts < 30 } } do {
            _attempts = _attempts + 1;
            private _road = selectRandom _roads;
            private _roadPos = getPosATL _road;

            // Avoid placing mines right on top of one another
            private _tooClose = (_placedPositions findIf { (_x distance2D _roadPos) < _minRoadSpacing }) != -1;
            if (!_tooClose) then {
                private _info = getRoadInfo _road;
                private _roadDir = if !(_info isEqualTo []) then { _road getDir (_info select 6) } else { random 360 };

                // Alternate or randomize between ATMine and RHS tripwire mine
                private _spawnData = if (random 1 < 0.5) then {
                    [_roadPos, _roadDir, _atIdx] call _fnc_spawnATMine
                } else {
                    [_roadPos, _roadDir, _tripIdx] call _fnc_spawnTripMine
                };

                _spawnData params ["_mine", "_markerName"];
                _mineMarkers pushBack _markerName;
                _placedPositions pushBack (getPosATL _mine);
                _count = _count + 1;
            };
        };
    };
} forEach _outpostMarkers;

missionNamespace setVariable ["TAG_mineMarkers", _mineMarkers, true];