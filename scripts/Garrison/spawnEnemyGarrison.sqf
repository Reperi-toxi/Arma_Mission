/*
    File: scripts\spawnEnemyGarrison.sqf
    Description: Spawns a randomized enemy garrison and patrol at a base location.
    Usage (Server-side or Object/Trigger Init):
        if (isServer) then {
            ["BaseMarker_1", [6, 14], 80, east] execVM "scripts\spawnEnemyGarrison.sqf";
        };
*/

if (!isServer) exitWith {};

params [
    ["_center", "", ["", objNull, []]],   // Marker name, Object, or [x,y,z]
    ["_countRange", [5, 12], [[]]],       // [minEnemies, maxEnemies]
    ["_radius", 75, [0]],                 // Spawn & patrol radius in meters
    ["_side", east, [east]]               // Enemy side (east, resistance, etc.)
];

// 1. Resolve center position from Marker, Object, or Position array
private _centerPos = switch (typeName _center) do {
    case "STRING": { getMarkerPos _center };
    case "OBJECT": { getPosATL _center };
    case "ARRAY":  { _center };
    default        { [0,0,0] };
};

if (_centerPos isEqualTo [0,0,0]) exitWith {
    diag_log format ["[spawnEnemyGarrison] Invalid center passed: %1", _center];
};

// 2. Define enemy unit pool (swap classnames if using CUP / RHS / custom factions)
private _unitPool = switch (_side) do {
    case east: {
        [
            "CUP_O_RU_Soldier_VDV_EMR",
            "CUP_O_RU_Soldier_LAT_VDV_EMR",
            "CUP_O_RU_Medic_VDV_EMR",
            "CUP_O_RU_Soldier_AA_VDV_EMR",
            "CUP_O_RU_Soldier_MG_VDV_EMR",
            "CUP_O_RU_Soldier_Marksman_EMR"
        ]
    };
    case resistance: {
        [
            "I_Soldier_F",
            "I_Soldier_AR_F",
            "I_Soldier_GL_F",
            "I_Soldier_LAT_F",
            "I_Soldier_M_F",
            "I_medic_F"
        ]
    };
    default {
        ["O_Soldier_F", "O_Soldier_AR_F", "O_Soldier_GL_F"]
    };
};

// 3. Roll random enemy count between min and max
_countRange params ["_minCount", "_maxCount"];
private _totalEnemies = _minCount + floor (random ((_maxCount - _minCount) + 1));

// 4. Collect empty static weapons and enterable building positions inside radius
private _emptyStatics = (nearestObjects [_centerPos, ["StaticWeapon"], _radius]) select {
    alive _x && {isNull (gunner _x)} && {(_x emptyPositions "gunner") > 0}
};

private _buildings = nearestObjects [_centerPos, ["House", "Building"], _radius];
private _buildingPositions = [];
{
    _buildingPositions append (_x buildingPos -1);
} forEach _buildings;
_buildingPositions = _buildingPositions call BIS_fnc_arrayShuffle;

// 5. Target ~40% garrison/static slots; allow up to static count + building spots
private _garrisonTarget = round (_totalEnemies * 0.4);
private _maxGarrisonSlots = (count _emptyStatics) + (count _buildingPositions);
if (_garrisonTarget > _maxGarrisonSlots) then {
    _garrisonTarget = _maxGarrisonSlots;
};

private _garrisonGroup = createGroup [_side, true];
private _patrolGroup = createGroup [_side, true];

// Spawn garrison units: static weapons first, then building positions
for "_i" from 1 to _garrisonTarget do {
    private _class = selectRandom _unitPool;

    if (count _emptyStatics > 0) then {
        private _staticVeh = _emptyStatics deleteAt 0;
        private _unit = _garrisonGroup createUnit [_class, getPosATL _staticVeh, [], 0, "NONE"];
        _unit setVariable ["TAG_assignedGunner", true];
        _unit moveInGunner _staticVeh;
    } else {
        if (count _buildingPositions > 0) then {
            private _bPos = _buildingPositions deleteAt 0;
            private _unit = _garrisonGroup createUnit [_class, _bPos, [], 0, "NONE"];
            _unit setPosATL _bPos;
            _unit setDir (random 360);
            doStop _unit;
            _unit setUnitPos (selectRandom ["UP", "MIDDLE"]);
        };
    };
};

// Spawn remaining units (~60% plus any overflow) as outdoor patrol
private _patrolCount = _totalEnemies - (count units _garrisonGroup);

for "_i" from 1 to _patrolCount do {
    private _class = selectRandom _unitPool;
    private _spawnPos = [_centerPos, 5, _radius, 2, 0, 0.5, 0] call BIS_fnc_findSafePos;
    private _unit = _patrolGroup createUnit [_class, _spawnPos, [], 0, "NONE"];
    _unit setDir (random 360);
};

// 6. Give the outdoor group a randomized patrol loop around the base
if (count units _patrolGroup > 0) then {
    _patrolGroup setBehaviour "SAFE";
    _patrolGroup setSpeedMode "LIMITED";
    [_patrolGroup, _centerPos, _radius * 0.8] call BIS_fnc_taskPatrol;
};

[_garrisonGroup, _patrolGroup]