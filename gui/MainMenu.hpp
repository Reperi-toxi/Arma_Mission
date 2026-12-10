class MainMenu
{
	idd = 5003;
	movingEnable = false;
	class controls 
	{
		class SaveGameButton: RscButton
		{
			idc = 1600;
			text = "Save Game"; //--- ToDo: Localize;
			x = 3 * GUI_GRID_W + GUI_GRID_X;
			y = 1.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 13.5 * GUI_GRID_W;
			h = 3 * GUI_GRID_H;
			action = "closeDialog 0; [] execVM 'scripts\GUI\MainMenuScripts\saveGame.sqf';";
		};
		class CancelButton: RscButton
		{
			idc = 1601;
			text = "Cancel"; //--- ToDo: Localize;
			x = 13.5 * GUI_GRID_W + GUI_GRID_X;
			y = 20.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 13.5 * GUI_GRID_W;
			h = 3 * GUI_GRID_H;
			action = "closeDialog 0;";
		};
		class SellVehicleButton: RscButton
		{
			idc = 1602;
			text = "Sell Vehicle"; //--- ToDo: Localize;
			x = 3 * GUI_GRID_W + GUI_GRID_X;
			y = 12.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 13.5 * GUI_GRID_W;
			h = 3 * GUI_GRID_H;
		};
		class TeleportBackButton: RscButton
		{
			idc = 1603;
			text = "Teleport back to HQ"; //--- ToDo: Localize;
			x = 23.5 * GUI_GRID_W + GUI_GRID_X;
			y = 1.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 13.5 * GUI_GRID_W;
			h = 3 * GUI_GRID_H;
			action = "closeDialog 0; [] execVM 'scripts\GUI\MainMenuScripts\teleportHQ.sqf';";
		};
		class DismissInfantryButton: RscButton
		{
			idc = 1604;
			text = "Dismiss Infantry"; //--- ToDo: Localize;
			x = 23.5 * GUI_GRID_W + GUI_GRID_X;
			y = 12.5 * GUI_GRID_H + GUI_GRID_Y;
			w = 13.5 * GUI_GRID_W;
			h = 3 * GUI_GRID_H;
		};
	};
};