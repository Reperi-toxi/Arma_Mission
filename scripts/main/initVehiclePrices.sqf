/*

Every time we add or remove a vehicle avaliable for purchase this file must be edited.  Also add vehicle class name to initVehicleGroundMenu.sqf
First we defined HashMap of vehicles with their corresponding names and prices.
Then we define helper function which displays actual info about vehicles for players.
No need to edit VehicleSpawnMenu.hpp, menu change is dynamically handled by initVehicleGroundMenu.sqf

*/


// Classname => [displayName, price]
mission_vehicleCatalog = createHashMapFromArray [
    // GROUND ***************
	["C_Offroad_01_F",            ["Offroad", 250]],
	["B_MRAP_01_F",               ["Hunter", 700]],
	["M1240A1_OGPK_M2_NATO",      ["M2 Hunter", 800]],
	["B_Quadbike_01_F",           ["Quad bike", 50]],

    // NAVAL ****************
    ["B_T_Boat_Transport_01_F",  ["Assault Boat (unarmed)", 250]],
    ["B_Boat_Armed_01_minigun_F", ["Speedboat (minigun)", 600]],
    ["CUP_B_LCU1600_HIL", ["LCU1600", 850]]
];

// Helper: returns [displayName, price] from mission_vehicleCatalog
fnc_getVehicleInfo = {
	params ["_className"];
	mission_vehicleCatalog getOrDefault [_className, [_className, 0]]
};