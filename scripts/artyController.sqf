if (!isServer) exitWith {};

params [
    "_arty",
    ["_ammo", ""],
    ["_rounds", 3],
    ["_cooldown", 60],
    ["_minKnows", 1.5],
    ["_spread", 40],
    ["_maxSpotDist", 1500]
];

if (isNil "_arty" || { isNull _arty }) exitWith {};

// Keep the static look-around script away from this gun
_arty setVariable ["TAG_noScan", true];

// Wait for the crew to exist (up to 10 s)
private _t = 0;
while { isNull gunner _arty && _t < 10 } do { sleep 1; _t = _t + 1; };

// Pick ammo if none specified
if (_ammo isEqualTo "") then {
    private _types = getArtilleryAmmo [_arty];
    if (_types isNotEqualTo []) then { _ammo = _types select 0; };
};
if (_ammo isEqualTo "") exitWith {};

// Prevent the gunner from engaging on his own
{ _x disableAI "AUTOTARGET"; _x disableAI "TARGET"; } forEach crew _arty;

private _side = side group (gunner _arty);
private _lastFire = -_cooldown;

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

            private _eta = _arty getArtilleryETA [_basePos, _ammo];
            if (_eta > 0) then {
                private _vel = velocity _target;
                _basePos = _basePos vectorAdd [(_vel#0) * _eta * 0.7, (_vel#1) * _eta * 0.7, 0];
            };

            if (_basePos inRangeOfArtillery [[_arty], _ammo]) then {
                _lastFire = time;

                // The only message: shown once when the fire mission starts
                ["Enemy artillery is firing!"] remoteExec ["hint", 0];

                [_arty, _basePos, _ammo, _rounds, _spread] spawn {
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