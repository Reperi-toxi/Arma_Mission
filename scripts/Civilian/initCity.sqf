// ===== SETTINGS =====
private _townNames      = ["Agia Marina", "Girna"]; // [] = ALL towns on the map
private _civRange       = [10, 16];      // min/max civilians per town
private _vehRange       = [2, 3];        // min/max empty parked vehicles per town
private _minRadius      = 120;           // minimum spawn radius if a town is tiny
private _maxRadius      = 400;           // cap for big towns
private _spawnDist      = 800;           // a player closer than this to the town center triggers the spawn
private _despawnDist    = 1100;          // everyone farther than this = despawn (keep > _spawnDist)
private _checkInterval  = 5;             // seconds between proximity checks
private _minVehDist     = 30;            // min distance (m) between parked vehicles
private _mainRoadsOnly  = true;          // prefer real roads over tracks and trails (falls back if too few)
private _useDynSim      = true;          // freeze civilians when no player is very close
private _showAreaMarker = true;          // circle showing the civilian zone
private _markAllTowns   = false;         // true = also mark every other town on the map
private _debug          = true;          // print info to chat and the .rpt log
private _civClasses     = ["C_man_1", "C_man_polo_1_F", "C_man_polo_2_F", "C_man_polo_3_F",
                           "C_man_polo_4_F", "C_man_polo_5_F", "C_man_polo_6_F",
                           "C_man_1_1_F", "C_man_1_2_F", "C_man_1_3_F"];
private _vehClasses     = ["C_Offroad_01_F", "C_Hatchback_01_F", "C_Hatchback_01_sport_F",
                           "C_SUV_01_F", "C_Van_01_transport_F", "C_Van_01_box_F"];
// =====================

if (!isServer) exitWith {};

[
    _townNames, _civRange, _vehRange, _minRadius, _maxRadius,
    _spawnDist, _despawnDist, _checkInterval, _minVehDist, _mainRoadsOnly, _useDynSim,
    _showAreaMarker, _markAllTowns, _debug, _civClasses, _vehClasses
] spawn {
    params [
        "_townNames", "_civRange", "_vehRange", "_minRadius", "_maxRadius",
        "_spawnDist", "_despawnDist", "_checkInterval", "_minVehDist", "_mainRoadsOnly", "_useDynSim",
        "_showAreaMarker", "_markAllTowns", "_debug", "_civClasses", "_vehClasses"
    ];

    // ---- Debug helper ----
    private _fnc_log = {
        params ["_text"];
        if (_debug) then {
            diag_log format ["[CivSpawn] %1", _text];
            systemChat format ["[CivSpawn] %1", _text];
        };
    };

    if (_useDynSim) then { enableDynamicSimulationSystem true };

    // ---- Find all towns on the map ----
    private _all = nearestLocations [
        [worldSize / 2, worldSize / 2, 0],
        ["NameCityCapital", "NameCity", "NameVillage"],
        worldSize
    ];

    // ---- Select the towns we want (case-insensitive) ----
    private _wanted = _townNames apply { toLower _x };
    private _towns = if (_townNames isEqualTo []) then {
        _all
    } else {
        _all select { (toLower (text _x)) in _wanted }
    };

    if (_towns isEqualTo []) exitWith {
        systemChat format ["None of %1 found. Available: %2", _townNames, _all apply { text _x }];
    };

    // ---- Warn about names that did not match ----
    private _foundNames = _towns apply { toLower (text _x) };
    private _missing = _townNames select { !((toLower _x) in _foundNames) };
    if !(_missing isEqualTo []) then { systemChat format ["Not found: %1", _missing] };

    // ---- Optional markers on all other towns ----
    if (_markAllTowns) then {
        {
            if !(_x in _towns) then {
                private _m = createMarker [format ["town_all_%1", _forEachIndex], locationPosition _x];
                _m setMarkerShape "ICON";
                _m setMarkerType "mil_dot";
                _m setMarkerColor "ColorGrey";
                _m setMarkerText (text _x);
                _m setMarkerSize [0.8, 0.8];
            };
        } forEach _all;
    };

    // ---- Spawn function: fills one town, returns [units, vehicles] ----
    private _fnc_spawnTown = {
        params ["_center", "_radius", "_roads", "_name"];
        private _units = [];
        private _vehicles = [];

        // ----- Civilians on foot -----
        private _civCount = (_civRange select 0) + floor random (((_civRange select 1) - (_civRange select 0)) + 1);
        for "_i" from 1 to _civCount do {
            private _spawn = [_center, 0, _radius, 2, 0, 0.3, 0] call BIS_fnc_findSafePos;
            private _grp = createGroup [civilian, true];
            private _unit = _grp createUnit [selectRandom _civClasses, _spawn, [], 0, "NONE"];
            _unit setDir (random 360);
            _grp setBehaviour "CARELESS";
            _grp setSpeedMode "LIMITED";

            for "_w" from 1 to 4 do {
                private _wp = _grp addWaypoint [[_center, 0, _radius, 2, 0, 0.3, 0] call BIS_fnc_findSafePos, 0];
                _wp setWaypointType "MOVE";
                _wp setWaypointTimeout [5, 15, 40];
            };
            (_grp addWaypoint [_spawn, 0]) setWaypointType "CYCLE";

            if (_useDynSim) then { _grp enableDynamicSimulation true };
            _units pushBack _unit;
            sleep 0.05; // spread the load, avoids a lag spike
        };

        // ----- Empty parked vehicles -----
        if (_roads isEqualTo []) then {
            [format ["%1: NO roads found, no vehicles spawned", _name]] call _fnc_log;
        } else {
            private _vehCount = (_vehRange select 0) + floor random (((_vehRange select 1) - (_vehRange select 0)) + 1);

            for "_v" from 1 to _vehCount do {
                // only roads with no land vehicle nearby (also covers cars placed earlier in this loop)
                private _candidates = _roads select {
                    count ((getPosATL _x) nearEntities ["LandVehicle", _minVehDist]) == 0
                };

                // no free spot left: skip the remaining vehicles instead of stacking them
                if (_candidates isEqualTo []) exitWith {
                    [format ["%1: no free road spot (min distance %2 m), spawned %3 of %4 vehicles", _name, _minVehDist, count _vehicles, _vehCount]] call _fnc_log;
                };

                private _road = selectRandom _candidates;
                private _rpos = getPosATL _road;

                // face along the road
                private _dir = random 360;
                private _connected = roadsConnectedTo _road;
                if (count _connected > 0) then { _dir = _rpos getDir (getPosATL (_connected select 0)) };

                private _veh = createVehicle [selectRandom _vehClasses, _rpos, [], 0, "NONE"];
                _veh setDir _dir;
                _veh setPosATL [_rpos select 0, _rpos select 1, 0.2];
                _veh setFuel (0.3 + random 0.5);
                _veh lock 1; // unlocked, players can take it
                if (_useDynSim) then { _veh enableDynamicSimulation true };
                _vehicles pushBack _veh;
                sleep 0.05;
            };
        };

        [format ["%1 spawned: %2 civilians, %3 parked vehicles", _name, count _units, count _vehicles]] call _fnc_log;
        [_units, _vehicles]
    };

    // ---- Despawn function: removes everything a town spawned ----
    private _fnc_despawnTown = {
        params ["_units", "_vehicles"];
        {
            // never delete a vehicle a player is sitting in (e.g. a stolen car)
            if ((crew _x) findIf { isPlayer _x } == -1) then {
                { deleteVehicle _x } forEach (crew _x);
                deleteVehicle _x;
            };
        } forEach _vehicles;
        {
            if (!isNull _x && {!isPlayer _x} && {isNull objectParent _x || {(crew objectParent _x) findIf { isPlayer _x } == -1}}) then {
                deleteVehicle _x;
            };
        } forEach _units;
    };

    // ---- Build the town list (static data + markers), nothing spawned yet ----
    private _state = []; // [center, radius, roads, name, active, units, vehicles]
    {
        private _loc    = _x;
        private _name   = text _loc;
        private _center = locationPosition _loc;
        private _radius = ((selectMax (size _loc)) max _minRadius) min _maxRadius;
        private _roadsAll = _center nearRoads _radius;
        private _roads = _roadsAll;

        // prefer real roads, but never end up with an empty list
        if (_mainRoadsOnly) then {
            private _filtered = _roadsAll select {
                !(((getRoadInfo _x) select 0) in ["TRACK", "TRAIL", "HIDE"])
            };
            if (count _filtered >= 5) then { _roads = _filtered };
        };

        [format ["%1: radius %2 m, %3 roads found, %4 usable", _name, round _radius, count _roadsAll, count _roads]] call _fnc_log;

        private _icon = createMarker [format ["civ_town_icon_%1", _forEachIndex], _center];
        _icon setMarkerShape "ICON";
        _icon setMarkerType "mil_dot";
        _icon setMarkerColor "ColorCivilian";
        _icon setMarkerText format ["%1 (civilians)", _name];

        if (_showAreaMarker) then {
            private _area = createMarker [format ["civ_town_area_%1", _forEachIndex], _center];
            _area setMarkerShape "ELLIPSE";
            _area setMarkerSize [_radius, _radius];
            _area setMarkerBrush "SolidBorder";
            _area setMarkerColor "ColorCivilian";
            _area setMarkerAlpha 0.4;
        };

        _state pushBack [_center, _radius, _roads, _name, false, [], []];
    } forEach _towns;

    [format ["Manager running for %1 town(s). Spawn at %2 m, despawn at %3 m.", count _state, _spawnDist, _despawnDist]] call _fnc_log;

    // ---- Manager loop ----
    while {true} do {
        private _players = allPlayers select { alive _x };

        {
            _x params ["_center", "_radius", "_roads", "_name", "_active", "_units", "_vehicles"];

            private _nearest = 1e10;
            { _nearest = _nearest min (_x distance2D _center) } forEach _players;

            if (!_active && {_nearest < _spawnDist}) then {
                private _result = [_center, _radius, _roads, _name] call _fnc_spawnTown;
                _x set [4, true];
                _x set [5, _result select 0];
                _x set [6, _result select 1];
            };

            if (_active && {_nearest > _despawnDist}) then {
                [_units, _vehicles] call _fnc_despawnTown;
                _x set [4, false];
                _x set [5, []];
                _x set [6, []];
                [format ["%1 despawned", _name]] call _fnc_log;
            };
        } forEach _state;

        sleep _checkInterval;
    };
};