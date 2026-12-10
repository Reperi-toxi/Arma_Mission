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
		};
	};
};
