// Classname => [price, displayName]
mission_vehicleCatalog = createHashMapFromArray [
	["C_Offroad_01_F", ["Offroad", 250]],
	["B_MRAP_01_F", ["Hunter", 500]],
	["B_Boat_Armed_01_minigun_F", ["Assault Boat", 500]]
];

// Helper: returns [displayName, price]
fnc_getVehicleInfo = {
	params ["_className"];
	switch (_className) do {
		case "C_Offroad_01_F": { ["Offroad", 250] };
		case "B_MRAP_01_F":    { ["Hunter", 500] };
		default                { [_className, 0] };
	};
};