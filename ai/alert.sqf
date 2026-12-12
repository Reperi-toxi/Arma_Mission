if (!isServer) exitWith {};


TAG_EnemySide = east;          // east (OPFOR), west (BLUFOR), or independent
TAG_AlertRadius = 200;         // Share player location to allies within 200m
TAG_SpotDistance = 0.95;       // 0.0 to 1.0 (spots targets from further away)
TAG_SpotTime = 0.90;           // 0.0 to 1.0 (faster target recognition/reaction)
TAG_TacticalSkill = 0.85;      // Commanding, courage, and tactical handling

TAG_fnc_enhanceAI = {
    params ["_unit"];
    if (_unit getVariable ["TAG_aiEnhanced", false]) exitWith {};
    _unit setVariable ["TAG_aiEnhanced", true];

    _unit setSkill ["spotDistance", TAG_SpotDistance];
    _unit setSkill ["spotTime", TAG_SpotTime];
    _unit setSkill ["commanding", TAG_TacticalSkill];
    _unit setSkill ["courage", TAG_TacticalSkill];
    _unit setSkill ["aimingSpeed", 0.75];
    _unit setSkill ["aimingAccuracy", 0.55];

    _unit enableAI "COVER";
    _unit enableAI "AUTOCOMBAT";
    _unit enableAI "SUPPRESSION";

    // Attach smoke/utility handlers if ai\utility.sqf is loaded
    if (!isNil "TAG_fnc_initUtility") then {
        [_unit] call TAG_fnc_initUtility;
    };
};

// Apply skill upgrades to existing enemies
{
    if (side _x == TAG_EnemySide && {!isPlayer _x}) then {
        [_x] call TAG_fnc_enhanceAI;
    };
} forEach allUnits;

// Apply skill upgrades to newly spawned enemies
addMissionEventHandler ["EntityCreated", {
    params ["_entity"];
    if (_entity isKindOf "CAManBase") then {
        [_entity] spawn {
            params ["_unit"];
            sleep 0.5;
            if (alive _unit && {side _unit == TAG_EnemySide} && {!isPlayer _unit}) then {
                [_unit] call TAG_fnc_enhanceAI;
            };
        };
    };
}];

// 200m radio alert + Flank Loop (Infantry on foot only)
[] spawn {
    while {true} do {
        sleep 2;

        private _players = allPlayers select {alive _x};

        {
            private _targetPlayer = _x;

            private _nearEnemies = (_targetPlayer nearEntities ["CAManBase", TAG_AlertRadius]) select {
                alive _x && {side _x == TAG_EnemySide} && {!isPlayer _x}
            };

            private _spotterIndex = _nearEnemies findIf {
                (_x knowsAbout _targetPlayer) >= 1.5
            };

            if (_spotterIndex != -1) then {
                private _spotter = _nearEnemies select _spotterIndex;
                private _spottedGroups = [];

                // Only alert infantry on foot (isNull objectParent _x excludes helicopter/vehicle crews)
                private _alliesIn200m = (_spotter nearEntities ["CAManBase", TAG_AlertRadius]) select {
                    alive _x && {side _x == TAG_EnemySide} && {!isPlayer _x} && {isNull objectParent _x}
                };

                {
                    private _grp = group _x;
                    if !(_grp in _spottedGroups) then {
                        _spottedGroups pushBack _grp;
                        _grp reveal [_targetPlayer, 3.5];

                        if (behaviour leader _grp in ["SAFE", "AWARE"]) then {
                            _grp setBehaviour "COMBAT";
                            _grp setSpeedMode "NORMAL";
                        };

                        // Call external flank script on nearby supporting infantry squads
                        if (_grp != group _spotter && {!isNil "TAG_fnc_flankTarget"}) then {
                            [_grp, _targetPlayer] call TAG_fnc_flankTarget;
                        };
                    };
                } forEach _alliesIn200m;
            };
        } forEach _players;
    };
};