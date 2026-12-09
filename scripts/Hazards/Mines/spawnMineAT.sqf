if (!isServer) exitWith {};

private _searchRadius = 350;     // How far from each Outpost_X marker to look for roads
private _minesPerOutpost = 1;    // How many AT mines to place near each outpost
private _minRoadSpacing = 100;    // Minimum meters between placed mines so they don't stack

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
private _mineIdx = 1;
private _mineMarkers = [];

{
    private _pos = getMarkerPos _x;
    private _roads = _pos nearRoads _searchRadius;

    // Keep only valid road segments
    _roads = _roads select { !isNull _x && { isOnRoad (getPosATL _x) } };

    if !(_roads isEqualTo []) then {
        private _count = 0;
        private _attempts = 0;

        while { _count < _minesPerOutpost && { _attempts < 30 } } do {
            _attempts = _attempts + 1;
            private _road = selectRandom _roads;
            private _minePos = getPosATL _road;

            // Optional slight lateral offset along/across the road segment
            private _info = getRoadInfo _road;
            if !(_info isEqualTo []) then {
                private _roadWidth = _info select 1;
                private _dir = _road getDir (_info select 6);
                private _sideOffset = (random (_roadWidth * 0.6)) - (_roadWidth * 0.3);
                _minePos = _minePos getPos [_sideOffset, _dir + 90];
                _minePos set [2, 0];
            };

            // Avoid placing mines right on top of one another
            private _tooClose = (_placedPositions findIf { (_x distance2D _minePos) < _minRoadSpacing }) != -1;
            if (!_tooClose) then {
                private _mine = createMine ["ATMine", _minePos, [], 0];
                _mine setDir (random 360);

                // Create marker hidden at alpha 0 until revealed by proximity
                private _markerName = format ["MineAT_%1", _mineIdx];
                private _marker = createMarker [_markerName, _minePos];
                _marker setMarkerType "mil_dot";
                _marker setMarkerColor "ColorRed";
                _marker setMarkerText _markerName;
                _marker setMarkerAlpha 0;

                _mineMarkers pushBack _markerName;
                _mineIdx = _mineIdx + 1;
                _placedPositions pushBack _minePos;
                _count = _count + 1;
            };
        };
    };
} forEach _outpostMarkers;

missionNamespace setVariable ["TAG_mineMarkers", _mineMarkers, true];