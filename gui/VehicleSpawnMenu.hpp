class VehicleSpawnMenu
{
    idd = 5001;
    movingEnable = false;

    class controls
    {
        class SpawnOffroadButton: RscButton
        {
            idc = 1600;
            text = "Spawn Offroad - $250";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.4 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.05 * safezoneH;
            action = "closeDialog 0; ['C_Offroad_01_F'] execVM 'scripts\GUI\SpawnScripts\VehicleGround\spawnVehicleGround.sqf';";
        };

        class SpawnHunterButton: RscButton
        {
            idc = 1602;
            text = "Spawn Hunter - $500";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.48 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.05 * safezoneH;
            action = "closeDialog 0; ['B_MRAP_01_F'] execVM 'scripts\GUI\SpawnScripts\VehicleGround\spawnVehicleGround.sqf';";
        };

        class CloseMenuButton: RscButton
        {
            idc = 1601;
            text = "Cancel";
            x = 0.4 * safezoneW + safezoneX;
            y = 0.56 * safezoneH + safezoneY;
            w = 0.2 * safezoneW;
            h = 0.05 * safezoneH;
            action = "closeDialog 0;";
        };
    };
};