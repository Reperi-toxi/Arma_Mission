/*

Every time we add or remove a vehicle avaliable for purchase this file must be edited.  Also add vehicle class name to initVehicleGroundMenu.sqf
First we defined HashMap of vehicles with their corresponding names and prices.
Then we define helper function which displays actual info about vehicles for players.
No need to edit VehicleSpawnMenu.hpp, menu change is dynamically handled by initVehicleGroundMenu.sqf

*/


// Classname => [displayName, price]
mission_vehicleCatalog = createHashMapFromArray [
	["C_Offroad_01_F",            ["Offroad", 250]],
	["B_MRAP_01_F",               ["Hunter", 700]],
	["B_Boat_Armed_01_minigun_F", ["Assault Boat", 250]],
	["M1240A1_OGPK_M2_NATO",      ["M2 Hunter", 800]],
	["B_Quadbike_01_F",           ["Quad bike", 50]]
];

// Helper: returns [displayName, price] from mission_vehicleCatalog
fnc_getVehicleInfo = {
	params ["_className"];
	mission_vehicleCatalog getOrDefault [_className, [_className, 0]]
};