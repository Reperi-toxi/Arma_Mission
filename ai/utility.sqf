if (!isServer) exitWith {};

TAG_fnc_initUtility = {
    params ["_unit"];
    if (_unit getVariable ["TAG_utilityInit", false]) exitWith {};
    _unit setVariable ["TAG_utilityInit", true];

    // Pop smoke between the AI and incoming fire at ANY range
    _unit addEventHandler ["FiredNear", {
        params ["_unit", "_firer", "_distance"];
        if (!alive _unit || {isNull _firer} || {side _firer == side _unit}) exitWith {};

        private _grp = group _unit;
        if (time - (_grp getVariable ["TAG_lastSmoke", -60]) < 45) exitWith {};

        // 35% chance on suppressed shots so they pop smoke realistically under fire
        if (random 1 > 0.35) exitWith {};

        _grp setVariable ["TAG_lastSmoke", time];

        // Toss smoke 10-15m in front of the unit toward the shooter's direction
        private _dir = _unit getDir _firer;
        private _smokePos = _unit getPos [12, _dir];
        _smokePos set [2, ((getPosATL _unit) select 2) + 1.2];

        private _smoke = "SmokeShell" createVehicle _smokePos;
        private _velDir = vectorNormalized (_smokePos vectorDiff (getPosATL _unit));
        _smoke setVelocity (_velDir vectorMultiply 7);
    }];
};

// Periodically throw frag grenades at known nearby players behind cover
[] spawn {
    while {true} do {
        sleep 5;
        {
            private _grp = _x;
            if (!isNull _grp && {side _grp == TAG_EnemySide} && {behaviour leader _grp == "COMBAT"}) then {
                if (time - (_grp getVariable ["TAG_lastFrag", -60]) < 35) then { continue };

                private _leader = leader _grp;
                private _target = _leader findNearestEnemy _leader;
                if (!isNull _target && {_target isKindOf "CAManBase"}) then {
                    private _dist = _leader distance _target;
                    private _knows = _leader knowsAbout _target;

                    if (_dist > 15 && {_dist < 38} && {_knows >= 3.0}) then {
                        private _idx = (units _grp) findIf {
                            alive _x && {"HandGrenade" in magazines _x} && {(_x distance _target) < 38}
                        };
                        if (_idx != -1) then {
                            _grp setVariable ["TAG_lastFrag", time];
                            private _thrower = (units _grp) select _idx;
                            _thrower removeMagazine "HandGrenade";
                            _thrower doWatch _target;

                            private _fragPos = _target getPos [1, (_thrower getDir _target)];
                            _fragPos set [2, ((getPosATL _target) select 2) + 1.0];
                            private _grenade = "G_40mm_HE" createVehicle _fragPos;
                            _grenade setVelocity [0, 0, -2];
                        };
                    };
                };
            };
        } forEach allGroups;
    };
};