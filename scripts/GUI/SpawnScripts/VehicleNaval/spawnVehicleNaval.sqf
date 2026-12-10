/*
	Usage:
		["B_Boat_Armed_01_minigun_F"] call fnc_spawnNavalVehicle;
		// or with an optional custom label override:
		["B_Boat_Armed_01_minigun_F", "Custom Assault Boat"] call fnc_spawnNavalVehicle;
*/

fnc_spawnNavalVehicle = {
	params [
		["_className", "", [""]],
		["_customLabel", "", [""]]
	];

	if (_className isEqualTo "") exitWith {
		hint "Invalid vehicle classname!";
	};

	private _info = [_className] call fnc_getVehicleInfo;
	private _label = if (_customLabel isNotEqualTo "") then { _customLabel } else { _info select 0 };
	private _cost = _info select 1;

	if (_cost <= 0) exitWith {
		hint format ["Price not configured for %1.", _label];
	};

	if (isNil "playerMoney") then {
		playerMoney = 0;
	};

	if (playerMoney < _cost) exitWith {
		hint format ["Not enough money! You need $%1 (Current: $%2).", _cost, playerMoney];
	};

	if (isNil "NavalSpawnPoint" || { isNull NavalSpawnPoint }) exitWith {
		hint "Naval spawn point prop not found!";
	};

	private _desiredPos = getPosATL NavalSpawnPoint;
	private _safePos = _desiredPos findEmptyPosition [0, 30, _className];

	if (_safePos isEqualTo []) exitWith {
		hint format ["No clear water space around the naval spawn point for %1!", _label];
	};

	playerMoney = playerMoney - _cost;

	private _veh = createVehicle [_className, _safePos, [], 0, "CAN_COLLIDE"];
	_veh setDir (getDir NavalSpawnPoint);
	_veh setPosATL (getPosATL _veh);
	_veh setVariable ["mission_buyPrice", _cost, true];

	hint format ["%1 spawned (-$%2)! Remaining: $%3", _label, _cost, playerMoney];
};

_this call fnc_spawnNavalVehicle;