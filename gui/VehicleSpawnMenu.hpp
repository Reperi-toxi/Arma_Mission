class VehicleGroundSpawnMenu
{
	idd = 5001;
	movingEnable = false;
	onLoad = "[_this select 0] call compile preprocessFileLineNumbers 'scripts\GUI\SpawnScripts\VehicleGround\initVehicleGroundMenu.sqf';";

	class controls {};
};
class VehicleNavalSpawnMenu
{
	idd = 5002;
	movingEnable = false;
	onLoad = "[_this select 0] call compile preprocessFileLineNumbers 'scripts\GUI\SpawnScripts\VehicleNaval\initVehicleNavalMenu.sqf';";

	class controls {};
};