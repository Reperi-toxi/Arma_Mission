if (!isServer) exitWith {};

// --- CONFIGURATION ---
private _heliClass = "CUP_O_Mi24_P_Dynamic_RU";
private _side = east;
private _spawnDistMin = 1500;   // Minimum spawn distance from player (meters)
private _spawnDistMax = 2500;   // Maximum spawn distance from player (meters)
private _patrolRadius = 2500;   // Wide patrol radius around patrol center
private _despawnDist = 4000;    // Delete heli if all players are further than this
private _respawnCooldown = 180; // Seconds before a new patrol can spawn after despawn/destruction

// Pass config variables into the spawned thread's scope
[_heliClass, _side, _spawnDistMin, _spawnDistMax, _patrolRadius, _despawnDist, _respawnCooldown] spawn {
    params [
        "_heliClass",
        "_side",
        "_spawnDistMin",
        "_spawnDistMax",
        "_patrolRadius",
        "_despawnDist",
        "_respawnCooldown"
    ];

    private _activeHeli = objNull;
    private _activeGrp = grpNull;
    private _nextSpawnTime = 15; // Initial delay at mission start (seconds)

    while {true} do {
        sleep 10;

        private _players = allPlayers select {alive _x};

        if (count _players > 0) then {
            // Check if we currently have a live helicopter patrol
            if (!isNull _activeHeli && {alive _activeHeli} && {canMove _activeHeli}) then {
                // Find the closest player to the helicopter
                private _closestDist = 999999;
                {
                    private _d = _activeHeli distance _x;
                    if (_d < _closestDist) then { _closestDist = _d; };
                } forEach _players;

                // Despawn if every player is beyond _despawnDist
                if (_closestDist > _despawnDist) then {
                    { deleteVehicle _x; } forEach (crew _activeHeli);
                    deleteVehicle _activeHeli;
                    if (!isNull _activeGrp) then { deleteGroup _activeGrp; };

                    _activeHeli = objNull;
                    _activeGrp = grpNull;
                    _nextSpawnTime = time + 30; // Short cooldown since it simply despawned
                };
            } else {
                // Clean up any wrecked/abandoned remnant if it was shot down
                if (!isNull _activeHeli) then {
                    _activeHeli = objNull;
                    _activeGrp = grpNull;
                    _nextSpawnTime = time + _respawnCooldown;
                };

                // Spawn a new helicopter patrol once cooldown expires
                if (time >= _nextSpawnTime) then {
                    private _anchorPlayer = selectRandom _players;
                    private _spawnDist = _spawnDistMin + random (_spawnDistMax - _spawnDistMin);
                    private _spawnPos = _anchorPlayer getPos [_spawnDist, random 360];
                    _spawnPos set [2, 150]; // Spawn 150m in the air

                    // Spawn flying helicopter with full crew
                    private _spawnData = [_spawnPos, random 360, _heliClass, _side] call BIS_fnc_spawnVehicle;
                    _activeHeli = _spawnData select 0;
                    _activeGrp = _spawnData select 2;

                    // Set cruise height and aggressive patrol behavior
                    _activeHeli flyInHeight 150;
                    _activeGrp setBehaviour "AWARE";
                    _activeGrp setSpeedMode "NORMAL";

                    // Generate a wide 2500m randomized patrol loop centered near the player's region
                    private _patrolCenter = _anchorPlayer getPos [random 800, random 360];
                    [_activeGrp, _patrolCenter, _patrolRadius] call BIS_fnc_taskPatrol;
                };
            };
        };
    };
};