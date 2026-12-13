class RscTitles
{
	class HUD
	{
		idd = -1;
		duration = 1e+11; 
		fadeIn = 0;
		fadeOut = 0;
		onLoad = "uiNamespace setVariable ['HUD_Display', _this select 0];";

		class controls
		{
			class MoneyText: RscText
			{
				idc = 1001;
				style = 2; // Centered text inside control
				shadow = 1; 
				text = "Money: $0";
				x = 0.22 * safezoneW + safezoneX;
				y = 0.02 * safezoneH + safezoneY;
				w = 0.16 * safezoneW;
				h = 0.04 * safezoneH;
				sizeEx = 0.045;
				colorText[] = {0.82, 0.78, 0.65, 0.95}; 
			};

			class SupportText: RscText
			{
				idc = 1002;
				style = 2; // Centered text inside control
				shadow = 1; 
				text = "US Support: Minimal";
				x = 0.39 * safezoneW + safezoneX;
				y = 0.02 * safezoneH + safezoneY;
				w = 0.22 * safezoneW;
				h = 0.04 * safezoneH;
				sizeEx = 0.045;
				colorText[] = {0.65, 0.76, 0.58, 0.95}; 
			};

			class RebelTrustText: RscText
			{
				idc = 1003;
				style = 2; // Centered text inside control
				shadow = 1; 
				text = "Rebel Trust: Minimal";
				x = 0.62 * safezoneW + safezoneX;
				y = 0.02 * safezoneH + safezoneY;
				w = 0.16 * safezoneW;
				h = 0.04 * safezoneH;
				sizeEx = 0.045;
				colorText[] = {0.82, 0.68, 0.45, 0.95}; // Warm amber/tan tone
			};
			class WaterIcon: RscText
			{
				idc = 1023;
				style = 48;
				text = "icons\water.paa";
				x = 0.510 * safezoneW + safezoneX;
				y = 0.066 * safezoneH + safezoneY;
				w = 0.022 * safezoneW;
				h = 0.036 * safezoneH;
				colorText[] = {0.3, 0.6, 0.9, 1};
			};
			class WaterBG: RscText
			{
				idc = 1021;
				x = 0.535 * safezoneW + safezoneX;
				y = 0.076 * safezoneH + safezoneY;
				w = 0.075 * safezoneW;
				h = 0.016 * safezoneH;
				colorBackground[] = {0, 0, 0, 0.5};
			};
			class WaterFill: RscText
			{
				idc = 1022;
				x = 0.535 * safezoneW + safezoneX;
				y = 0.076 * safezoneH + safezoneY;
				w = 0.075 * safezoneW;
				h = 0.016 * safezoneH;
				colorBackground[] = {0.3, 0.6, 0.9, 0.9};
			};




		};
	};
};
