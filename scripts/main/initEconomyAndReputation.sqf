// Money, US support, and Rebel trust + kill rewards **************************************

waitUntil { !isNull (findDisplay 46) };

(findDisplay 46) displayAddEventHandler ["KeyDown", {
	params ["_display", "_key"];

	// Key 21 is DIK_Y ("Y")
	if (_key == 21 && !dialog) then {
		createDialog "MainMenu";
		true
	} else {
		false
	};
}];

// preload prices for vehicles and info
call compile preprocessFileLineNumbers "scripts\main\initVehiclePrices.sqf";   


if (isNil "playerMoney") then {
	playerMoney = 50000;
};

if (isNil "usSupportLevel") then {
	usSupportLevel = 1; // 0: None, 1: Minimal, 2: Moderate, 3: Decent, 4: High, 5: Substantial, 6: Full
};

if (isNil "usSupportLabels") then {
	usSupportLabels = [
		"None",
		"Minimal",
		"Moderate",
		"Decent",
		"High",
		"Substantial",
		"Full"
	];
};

if (isNil "rebelTrustLevel") then {
	rebelTrustLevel = 1; // 0: None, 1: Minimal, 2: Trusted, 3: Ally
};

if (isNil "rebelTrustLabels") then {
	rebelTrustLabels = [
		"None",
		"Minimal",
		"Trusted",
		"Ally"
	];
};

// Display the persistent HUD on layer 1
1 cutRsc ["HUD", "PLAIN"];









// Keep the on-screen counters synced whenever money, US support, or Rebel trust changes
[] spawn {
	disableSerialization;
	private _lastMoney = -1;
	private _lastSupportLevel = -1;
	private _lastRebelTrust = -1;

	while {true} do {
		private _display = uiNamespace getVariable ["HUD_Display", displayNull];

		if (!isNull _display) then {
			if (playerMoney != _lastMoney) then {
				private _moneyCtrl = _display displayCtrl 1001;
				_moneyCtrl ctrlSetText format ["Money: $%1", playerMoney];
				_lastMoney = playerMoney;
			};

			if (usSupportLevel != _lastSupportLevel) then {
				private _supportCtrl = _display displayCtrl 1002;
				private _idx = (usSupportLevel max 0) min ((count usSupportLabels) - 1);
				private _label = usSupportLabels select _idx;
				_supportCtrl ctrlSetText format ["US Support: %1", _label];
				_lastSupportLevel = _idx;
			};

			if (rebelTrustLevel != _lastRebelTrust) then {
				private _rebelCtrl = _display displayCtrl 1003;
				private _rIdx = (rebelTrustLevel max 0) min ((count rebelTrustLabels) - 1);
				private _rLabel = rebelTrustLabels select _rIdx;
				_rebelCtrl ctrlSetText format ["Rebel Trust: %1", _rLabel];
				_lastRebelTrust = _rIdx;
			};
		};

		sleep 0.2;
	};
};



























// Helper functions to adjust levels safely and notify the player
fnc_changeUSSupport = {
	params ["_delta"];
	private _maxIdx = (count usSupportLabels) - 1;
	private _newLevel = ((usSupportLevel + _delta) max 0) min _maxIdx;
	if (_newLevel != usSupportLevel) then {
		usSupportLevel = _newLevel;
		systemChat format ["US Support is now: %1", usSupportLabels select usSupportLevel];
	};
};

fnc_changeRebelTrust = {
	params ["_delta"];
	private _maxIdx = (count rebelTrustLabels) - 1;
	private _newLevel = ((rebelTrustLevel + _delta) max 0) min _maxIdx;
	if (_newLevel != rebelTrustLevel) then {
		rebelTrustLevel = _newLevel;
		systemChat format ["Rebel Trust is now: %1", rebelTrustLabels select rebelTrustLevel];
	};
};










// Reward $50 for enemy soldiers, deduct $200 for civilians (minimum $0)
addMissionEventHandler ["EntityKilled", {
	params ["_killed", "_killer", "_instigator"];
	
	if (isNull _instigator) then { _instigator = UAVControl vehicle _killer select 0 };
	if (isNull _instigator) then { _instigator = _killer };

	if (_killed isKindOf "CAManBase" && { _instigator == player }) then {
		private _killedSide = side group _killed;

		if ([_killedSide, side group player] call BIS_fnc_sideIsEnemy) exitWith {
			playerMoney = playerMoney + 50;
			systemChat "+$50 (Enemy soldier eliminated)";
		};

		if (_killedSide == civilian) exitWith {
			playerMoney = (playerMoney - 200) max 0;
			systemChat format ["-$200 penalty! Civilian killed (Balance: $%1)", playerMoney];
		};
	};
}];