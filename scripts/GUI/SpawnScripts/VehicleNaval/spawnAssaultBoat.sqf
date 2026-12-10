private _cost = 200;
private _className = "B_G_Boat_Transport_01_F"; 

if (isNil "playerMoney") then {
	playerMoney = 0;
};

if (playerMoney < _cost) exitWith {
	hint format ["Not enough money! You need $%1 (Current: $%2).", _cost, playerMoney];
};

// Verify the target prop exists
if (isNil "NavalSpawnPoint" || { isNull NavalSpawnPoint }) exitWith {
	hint "Naval spawn point prop not found!";
};

private _desiredPos = getPosASL NavalSpawnPoint;

// Find open water near the prop that fits the boat without clipping
private _safePos = _desiredPos findEmptyPosition [0, 25, _className];

if (_safePos isEqualTo []) exitWith {
	hint "No clear water around the naval spawn point for the boat!";
};

// Deduct funds only after passing balance, prop, and spawn-space checks
playerMoney = playerMoney - _cost;

private _boat = createVehicle [_className, _safePos, [], 0, "CAN_COLLIDE"];
_boat setDir (getDir NavalSpawnPoint);
_boat setPosASL [getPosASL _boat select 0, getPosASL _boat select 1, 0];

hint format ["Assault Boat spawned (-$%1)! Remaining: $%2", _cost, playerMoney];