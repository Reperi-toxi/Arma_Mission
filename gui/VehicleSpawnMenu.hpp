class VehicleSpawnMenu
{
	idd = 5001;
	movingEnable = false;
	onLoad = "[_this select 0] call compile preprocessFileLineNumbers 'scripts\GUI\SpawnScripts\VehicleGround\initVehicleGroundMenu.sqf';";

	class controls {};
};