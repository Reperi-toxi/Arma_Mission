if (!isServer) exitWith {};

params [
    ["_ammo", ""],
    ["_rounds", 3],
    ["_cooldown", 60],
    ["_minKnows", 1.5],
    ["_spread", 40],
    ["_maxSpotDist", 1500],
    ["_baseSafeDist", 250] // Safe buffer (m) around OPFOR-colored Outpost_* / Resource_* markers
];

// Helper: returns true if _pos is safely clear of OPFOR-colored Outpost_* / Resource_* markers
private _fnc_isClearOfOPFORBases = {
    params ["_pos", "_safeDist"];

    private _nearOPFORBase = false;
    {
        private _m = _x;
        private _mLower = toLower _m;
        if ((_mLower find "outpost_" == 0) || { _mLower find "resource_" == 0 }) then {
            private _colLower = toLower (getMarkerColor _m);
            // Match standard Arma 3 OPFOR marker colors ("coloreast" / "coloropfor")
            if ((_colLower find "opfor" >= 0) || { _colLower find "east" >= 0 }) then {
                private _mPos = getMarkerPos _m;
                if ((_pos distance2D _mPos) < _safeDist) exitWith {
                    _nearOPFORBase = true;
                };
            };
        };
    } forEach allMapMarkers;

    !_nearOPFORBase
};

// Helper: checks if an object's variable name matches "arty_<digits>" (e.g. arty_1, arty_2, arty_10)
private _fnc_isNamedArty = {
    params ["_obj"];
    if (isNull _obj) exitWith { false };

    private _name = toLower (vehicleVarName _obj);
    if (_name find "arty_" != 0) exitWith { false };

    private _suffix = _name select [5, (count _name) - 5];
    if (_suffix isEqualTo "") exitWith { false };

    private _chars = toArray _suffix;
    // ASCII 48..57 = '0'..'9'
    (_chars findIf { _x < 48 || { _x > 57 } }) == -1
};

// Helper: returns true if _arty is the closest ready, in-range arty_<number> piece to _pos
private _fnc_isClosestReadyArty = {
    params ["_arty", "_pos", "_defaultAmmo", "_cooldown", "_fnc_isNamedArty"];

    private _myDist = _arty distance2D _pos;
    private _myNetId = netId _arty;
    private _hasCloser = false;

    {
        private _other = _x;
        if (_other isNotEqualTo _arty && { [_other] call _fnc_isNamedArty }) then {
            if (alive _other && { !isNull (gunner _other) }) then {
                private _otherLastFire = _other getVariable ["TAG_artyLastFire", -_cooldown];
                if ((time - _otherLastFire) >= _cooldown) then {
                    private _otherAmmo = _other getVariable ["TAG_artyAmmo", _defaultAmmo];
                    if (_otherAmmo isEqualTo "") then {
                        private _types = getArtilleryAmmo [_other];
                        if (_types isNotEqualTo []) then { _otherAmmo = _types select 0; };
                    };

                    if (_otherAmmo isNotEqualTo "" && { _pos inRangeOfArtillery [[_other], _otherAmmo] }) then {
                        private _otherDist = _other distance2D _pos;
                        if (_otherDist < _myDist || { _otherDist == _myDist && { (netId _other) < _myNetId } }) exitWith {
                            _hasCloser = true;
                        };
                    };
                };
            };
        };
    } forEach (allMissionObjects "All");

    !_hasCloser
};

// Helper: starts an independent controller loop for a single artillery piece
private _fnc_startSingleArty = {
    params ["_arty", "_ammo", "_rounds", "_cooldown", "_minKnows", "_spread", "_maxSpotDist", "_baseSafeDist", "_fnc_isClearOfOPFORBases", "_fnc_isNamedArty", "_fnc_isClosestReadyArty"];
    if (isNull _arty) exitWith {};
    if (_arty getVariable ["TAG_artyControlled", false]) exitWith {};
    _arty setVariable ["TAG_artyControlled", true];

    // Keep the static look-around script away from this gun
    _arty setVariable ["TAG_noScan", true];

    [_arty, _ammo, _rounds, _cooldown, _minKnows, _spread, _maxSpotDist, _baseSafeDist, _fnc_isClearOfOPFORBases, _fnc_isNamedArty, _fnc_isClosestReadyArty] spawn {
        params ["_arty", "_ammo", "_rounds", "_cooldown", "_minKnows", "_spread", "_maxSpotDist", "_baseSafeDist", "_fnc_isClearOfOPFORBases", "_fnc_isNamedArty", "_fnc_isClosestReadyArty"];

        // Wait for the crew to exist (up to 10 s)
        private _t = 0;
        while { !isNull _arty && { isNull gunner _arty } && { _t < 10 } } do {
            sleep 1;
            _t = _t + 1;
        };
        if (isNull _arty || { isNull gunner _arty }) exitWith {
            _arty setVariable ["TAG_artyControlled", false];
        };

        // Pick ammo if none specified
        private _gunAmmo = _ammo;
        if (_gunAmmo isEqualTo "") then {
            private _types = getArtilleryAmmo [_arty];
            if (_types isNotEqualTo []) then { _gunAmmo = _types select 0; };
        };
        if (_gunAmmo isEqualTo "") exitWith {
            _arty setVariable ["TAG_artyControlled", false];
        };
        _arty setVariable ["TAG_artyAmmo", _gunAmmo];

        // Prevent the gunner from engaging on his own
        { _x disableAI "AUTOTARGET"; _x disableAI "TARGET"; } forEach crew _arty;

        private _side = side group (gunner _arty);
        private _lastFire = -_cooldown;
        _arty setVariable ["TAG_artyLastFire", _lastFire];

        while { alive _arty && { ({ alive _x } count crew _arty) > 0 } } do {

            if (time - _lastFire >= _cooldown) then {

                private _spotters = allUnits select {
                    alive _x && { side group _x == _side } && { !(_x in crew _arty) }
                };
                private _enemies = allPlayers select {
                    alive _x && { (_side getFriend side group _x) < 0.6 }
                };

                private _best = [0, objNull, objNull];
                {
                    private _player = _x;
                    {
                        if (_x distance _player < _maxSpotDist) then {
                            private _k = _x knowsAbout _player;
                            if (_k > (_best#0)) then { _best = [_k, _x, _player]; };
                        };
                    } forEach _spotters;
                } forEach _enemies;

                if ((_best#0) >= _minKnows) then {
                    _best params ["", "_spotter", "_target"];

                    private _basePos = _spotter getHideFrom _target;
                    if (_basePos isEqualTo [0,0,0]) then { _basePos = getPosATL _target; };

                    private _eta = _arty getArtilleryETA [_basePos, _gunAmmo];
                    if (_eta > 0) then {
                        private _vel = velocity _target;
                        _basePos = _basePos vectorAdd [(_vel#0) * _eta * 0.7, (_vel#1) * _eta * 0.7, 0];
                    };

                    private _safeFromOPFORBases = [_basePos, _baseSafeDist] call _fnc_isClearOfOPFORBases;
                    private _inRange = _basePos inRangeOfArtillery [[_arty], _gunAmmo];
                    private _isClosest = [_arty, _basePos, _ammo, _cooldown, _fnc_isNamedArty] call _fnc_isClosestReadyArty;

                    if (_safeFromOPFORBases && { _inRange } && { _isClosest }) then {
                        _lastFire = time;
                        _arty setVariable ["TAG_artyLastFire", _lastFire];

                        // Shown once when this gun's fire mission starts
                        ["Enemy artillery is firing!"] remoteExec ["hint", 0];

                        [_arty, _basePos, _gunAmmo, _rounds, _spread] spawn {
                            params ["_arty", "_center", "_ammo", "_rounds", "_spread"];
                            for "_i" from 1 to _rounds do {
                                if (!alive _arty || { isNull gunner _arty }) exitWith {};
                                private _p = _center getPos [random _spread, random 360];
                                (gunner _arty) doArtilleryFire [_p, _ammo, 1];
                                sleep (4 + random 2);
                            };
                        };
                    };
                };
            };
            sleep 5;
        };

        if (!isNull _arty) then {
            _arty setVariable ["TAG_artyControlled", false];
        };
    };
};

// 1. Start controller for any existing arty_<number> objects at mission start
{
    if ([_x] call _fnc_isNamedArty) then {
        [_x, _ammo, _rounds, _cooldown, _minKnows, _spread, _maxSpotDist, _baseSafeDist, _fnc_isClearOfOPFORBases, _fnc_isNamedArty, _fnc_isClosestReadyArty] call _fnc_startSingleArty;
    };
} forEach (allMissionObjects "All");

// 2. Also pick up any arty_<number> spawned dynamically later
addMissionEventHandler ["EntityCreated", {
    params ["_entity"];
    if (isNull _entity) exitWith {};

    [_entity, _thisArgs] spawn {
        params ["_entity", "_args"];
        _args params ["_ammo", "_rounds", "_cooldown", "_minKnows", "_spread", "_maxSpotDist", "_baseSafeDist", "_fnc_isClearOfOPFORBases", "_fnc_isNamedArty", "_fnc_isClosestReadyArty"];

        // Brief pause in case setVehicleVarName is applied right after creation
        sleep 0.2;
        if (!isNull _entity && { [_entity] call _fnc_isNamedArty }) then {
            [_entity, _ammo, _rounds, _cooldown, _minKnows, _spread, _maxSpotDist, _baseSafeDist, _fnc_isClearOfOPFORBases, _fnc_isNamedArty, _fnc_isClosestReadyArty] call _fnc_startSingleArty;
        };
    };
}, [_ammo, _rounds, _cooldown, _minKnows, _spread, _maxSpotDist, _baseSafeDist, _fnc_isClearOfOPFORBases, _fnc_isNamedArty, _fnc_isClosestReadyArty]];