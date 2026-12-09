if (!isServer) exitWith {};

private _chance = 1.0; 
private _anchorNames = ["location2_1", "location2_2", "location2_3"]; 
private _anchors = _anchorNames apply { missionNamespace getVariable [_x, objNull] };

// [className, relPosATL, relDir, isMan, sideId]
private _items = [
    ["Land_CncBarrier_stripes_F",[-2.20679,-7.89392,-0.0521321],-0.890808,false,-1],
    ["Land_CncBarrier_stripes_F",[1.50562,6.52585,0.00275135],-0.889526,false,-1],
    ["CUP_O_GAZ_Vodnik_AGS_RU",[-0.272217,-0.0732117,-0.0495868],-39.8953,false,-1],
    ["CUP_O_RU_Soldier_MG_VDV_EMR",[1.26929,5.03622,0.00377846],2.66901,true,0],
    ["CUP_O_RU_Soldier_MG_VDV_EMR",[2.83228,0.429199,0.0126467],168.785,true,0],
    ["CUP_O_RU_Soldier_MG_VDV_EMR",[-2.24878,-6.4346,-0.0474672],175.326,true,0]
];

private _allSpawned = [];

{
    private _logic = _x;

    if (!isNull _logic && { random 1 <= _chance }) then {
        private _dir = getDir _logic;
        private _grp = grpNull;
        private _units = [];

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
            };
        } forEach _items;

        // Keep foot soldiers stationed at their spawned positions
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

missionNamespace setVariable ["Roadblock2_Entities", _allSpawned, true];