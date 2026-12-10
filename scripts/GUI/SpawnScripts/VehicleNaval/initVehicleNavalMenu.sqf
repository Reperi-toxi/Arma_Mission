params ["_display"];

// ===== The only thing you edit when adding a naval vehicle =====
private _vehicles = ["B_T_Boat_Transport_01_F","B_Boat_Armed_01_minigun_F", "CUP_B_LCU1600_HIL"];
private _cols = 3;      // cards per row
private _maxViewH = 0.6; // max height of the scrolling area (fraction of screen); more cards scroll
// ===============================================================

// Layout, as fractions of the safe zone
private _cardW = 0.17;
private _picH  = 0.20;
private _lblH  = 0.04;
private _btnH  = 0.05;
private _gap   = 0.015;
private _pad   = 0.02;
private _scrollW = 0.015; // room for the scrollbar
private _cardH = _picH + _lblH + _btnH + 0.01;
private _cancelH = 0.05;

private _count = count _vehicles;
private _usedCols = _cols min _count;
private _rows = ceil (_count / _cols);

private _gridW    = _usedCols * _cardW + (_usedCols - 1) * _gap;
private _contentH = _rows * _cardH + (_rows - 1) * _gap;
private _viewH    = _contentH min _maxViewH;

private _panelW = _gridW + _scrollW + 2 * _pad;
private _panelH = _viewH + 2 * _pad + _gap + _cancelH;
private _x0 = 0.5 - _panelW / 2;
private _y0 = 0.5 - _panelH / 2;

// Helper: fractions -> real screen position (for controls directly on the display)
private _place = {
	params ["_ctrl", "_x", "_y", "_w", "_h"];
	_ctrl ctrlSetPosition [
		safeZoneX + _x * safeZoneW,
		safeZoneY + _y * safeZoneH,
		_w * safeZoneW,
		_h * safeZoneH
	];
	_ctrl ctrlCommit 0;
};

// Helper: same, but for controls inside the group (positions are relative to the group)
private _placeIn = {
	params ["_ctrl", "_x", "_y", "_w", "_h"];
	_ctrl ctrlSetPosition [
		_x * safeZoneW,
		_y * safeZoneH,
		_w * safeZoneW,
		_h * safeZoneH
	];
	_ctrl ctrlCommit 0;
};

// Background panel
private _bg = _display ctrlCreate ["RscText", -1];
_bg ctrlSetBackgroundColor [0.05, 0.05, 0.05, 0.85];
[_bg, _x0, _y0, _panelW, _panelH] call _place;

// Scrollable area holding all the cards
private _group = _display ctrlCreate ["RscControlsGroup", -1];
[_group, _x0 + _pad, _y0 + _pad, _gridW + _scrollW, _viewH] call _place;

// One card per vehicle, created inside the group
{
	private _cls  = _x;
	private _info = [_cls] call fnc_getVehicleInfo;
	private _col  = _forEachIndex mod _cols;
	private _row  = floor (_forEachIndex / _cols);

	private _cx = _col * (_cardW + _gap);
	private _cy = _row * (_cardH + _gap);

	private _pic = _display ctrlCreate ["RscPicture", -1, _group];
	_pic ctrlSetText getText (configFile >> "CfgVehicles" >> _cls >> "editorPreview");
	[_pic, _cx, _cy, _cardW, _picH] call _placeIn;

	private _lbl = _display ctrlCreate ["RscStructuredText", -1, _group];
	_lbl ctrlSetStructuredText parseText format [
		"<t align='center'>%1 - $%2</t>", _info select 0, _info select 1
	];
	[_lbl, _cx, _cy + _picH, _cardW, _lblH] call _placeIn;

	private _btn = _display ctrlCreate ["RscButton", -1, _group];
	_btn ctrlSetText "Purchase";
	_btn buttonSetAction format [
		"closeDialog 0; ['%1'] execVM 'scripts\GUI\SpawnScripts\VehicleNaval\spawnVehicleNaval.sqf';",
		_cls
	];
	[_btn, _cx, _cy + _picH + _lblH, _cardW, _btnH] call _placeIn;
} forEach _vehicles;

// Cancel button, centered at the bottom of the panel (outside the scrolling area)
private _cancel = _display ctrlCreate ["RscButton", -1];
_cancel ctrlSetText "Cancel";
_cancel buttonSetAction "closeDialog 0;";
[_cancel, 0.5 - 0.1, _y0 + _panelH - _pad - _cancelH, 0.2, _cancelH] call _place;