class infantrySpawnMenu 
{
	idd=5002;
	class controls 
	{
		class SpawnInfantryButton: RscButton
		{
			idc = 1600;
			text = "Spawn Infantry - $100"; //--- ToDo: Localize;
			x = 15.5 * GUI_GRID_W + GUI_GRID_X;
			y = 5.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 10 * GUI_GRID_W;
			h = 2 * GUI_GRID_H;
            action = "closeDialog 0; [] execVM 'scripts\GUI\SpawnScripts\SquadInfantry\spawnAssaultSquad.sqf';";
		};
		class CancelButton: RscButton
		{
			idc = 1602;
			text = "Cancel"; //--- ToDo: Localize;
			x = 15.5 * GUI_GRID_W + GUI_GRID_X;
			y = 13 * GUI_GRID_H + GUI_GRID_Y;
			w = 10 * GUI_GRID_W;
			h = 2 * GUI_GRID_H;
			action = "closeDialog 0;";
		};
	};
};