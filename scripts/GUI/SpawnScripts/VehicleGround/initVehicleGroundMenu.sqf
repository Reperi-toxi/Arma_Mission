params ["_display"];

private _vehicles = ["C_Offroad_01_F", "B_MRAP_01_F"]; // order = card order

{
	private _cls  = _x;
	private _info = [_cls] call fnc_getVehicleInfo;

	private _pic = getText (configFile >> "CfgVehicles" >> _cls >> "editorPreview");

	(_display displayCtrl (2100 + _forEachIndex)) ctrlSetText _pic;
	(_display displayCtrl (2200 + _forEachIndex)) ctrlSetText format ["%1 - $%2", _info select 0, _info select 1];
	(_display displayCtrl (2300 + _forEachIndex)) buttonSetAction format [
		"closeDialog 0; ['%1'] execVM 'scripts\GUI\SpawnScripts\VehicleGround\spawnVehicleGround.sqf';",
		_cls
	];
} forEach _vehicles;