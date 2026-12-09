if (!isServer) exitWith {};

private _chance = 1.0; 
// locationx_y wher x is the index of roadblock and y is index of possible roadblock position
private _anchorNames = ["location1_1", "location1_2", "location1_3", "location1_4"]; 
private _anchors = _anchorNames apply { missionNamespace getVariable [_x, objNull] };

// [className, relPosATL, relDir, isMan, sideId]
private _items = [
    ["CUP_O_KORD_high_RU",[-1.60364,14.6351,-0.0077157],-3.29742,false,-1],
    ["Land_BagFence_Round_F",[-1.46375,16.2458,0],179.713,false,-1],
    ["CUP_O_RU_Soldier",[-4.64722,8.91772,0.00143909],-3.29742,true,0],
    ["CUP_O_UAZ_AMB_RU",[3.66016,-14.3907,0.019804],146.006,false,-1],
    ["Wire",[-0.0666504,-8.92297,0],-3.93054,false,-1],
    ["CUP_O_RU_Soldier_Saiga_VDV_EMR",[0.792358,-12.0316,0.00143909],179.191,true,0],
    ["CUP_O_RU_Soldier_VDV_EMR",[6.53503,-13.788,0.00143909],15.8884,true,0],
    ["Fort_RazorWire",[0.116455,-4.10913,1.52588e-05],91.2474,false,-1],
    ["Wire",[0.14209,8.70154,0],-179.988,false,-1],
    ["Fort_RazorWire",[0.298828,3.94324,0],91.117,false,-1]
];

private _allSpawned = [];

{
    private _logic = _x;

    if (!isNull _logic && { random 1 <= _chance }) then {
        private _dir = getDir _logic;
        private _grp = grpNull;
        private _units = [];
        private _statics = [];

        {
            _x params ["_cls", "_relPos", "_relDir", "_isMan", "_sideId"];

            // Project 2D offset relative to _logic, then snap to exact local ground surface
            private _wPos = _logic modelToWorld [_relPos select 0, _relPos select 1, 0];
            private _groundPos = [_wPos select 0, _wPos select 1, 0];
            private _yaw = _dir + (if (_relDir isEqualType 0) then { _relDir } else { 0 });

            if (_isMan) then {
                if (isNull _grp) then {
                    private _side = switch (_sideId) do {
                        case 0: { east };
                        case 1: { west };
                        case 2: { independent };
                        default { east };
                    };
                    _grp = createGroup [_side, true];
                };

                private _unit = _grp createUnit [_cls, _groundPos, [], 0, "NONE"];
                _unit setPosATL _groundPos;
                _unit setDir _yaw;
                _allSpawned pushBack _unit;
                _units pushBack _unit;
            } else {
                private _o = createVehicle [_cls, _groundPos, [], 0, "CAN_COLLIDE"];
                _o setPosATL _groundPos;
                _o setDir _yaw;
                _o setVectorUp (surfaceNormal _groundPos);

                _allSpawned pushBack _o;

                if (_o isKindOf "StaticWeapon") then {
                    _statics pushBack _o;
                };
            };
        } forEach _items;

        // Seat an available soldier from this roadblock onto any static weapon
        {
            private _gun = _x;
            if (_gun emptyPositions "gunner" > 0) then {
                {
                    if (vehicle _x isEqualTo _x) exitWith {
                        _x assignAsGunner _gun;
                        _x moveInGunner _gun;
                    };
                } forEach _units;
            };
        } forEach _statics;

        // Keep unmounted soldiers stationed at their spawned positions
        if (!isNull _grp) then {
            private _wp = _grp addWaypoint [_logic modelToWorld [0, 0, 0], 0];
            _wp setWaypointType "HOLD";
            _grp setBehaviour "AWARE";
            _grp setCombatMode "RED";
        };

        {
            if (vehicle _x isEqualTo _x) then {
                _x disableAI "PATH";
            };
        } forEach _units;
    };
} forEach _anchors;

missionNamespace setVariable ["Roadblock1_Entities", _allSpawned, true];