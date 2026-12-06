if (!hasInterface) exitWith {};

[] spawn {
    // Wait until the main map display (IDD 12) is initialized
    waitUntil {!isNull (findDisplay 12)};
    private _mapDisplay = findDisplay 12;
    private _mapCtrl = _mapDisplay displayCtrl 51;

    // 1. Create a floating tooltip box on the map
    private _tooltip = _mapDisplay ctrlCreate ["RscStructuredText", 9910];
    _tooltip ctrlSetBackgroundColor [0.05, 0.05, 0.05, 0.88];
    _tooltip ctrlShow false;

    // 2. Show info on HOVER (using screen-space distance)
    _mapCtrl ctrlAddEventHandler ["MouseMoving", {
        params ["_ctrl", "_mouseX", "_mouseY"];
        private _tooltip = (ctrlParent _ctrl) displayCtrl 9910;

        // Convert marker's 3D world position into 2D screen coordinates [x, y]
        private _mrkScreenPos = _ctrl ctrlMapWorldToScreen (getMarkerPos "marker_airbase");

        // 0.025 is roughly the size of a standard marker icon on screen at ANY zoom level
        if ((_mrkScreenPos distance2D [_mouseX, _mouseY]) <= 0.025) then {
            _tooltip ctrlSetStructuredText parseText (
                "<t size='1.05' color='#ffaa00'>AIRBASE</t><br/>" +
                "<t size='0.85' color='#cccccc'>Status: Hostile</t><br/>" +
                "<t size='0.85'>Click marker for full intel.</t>"
            );

            private _posX = (_mouseX + 0.02) min (safeZoneX + safeZoneW - 0.35);
            _tooltip ctrlSetPosition [_posX, _mouseY, 0.34, 0.13];
            _tooltip ctrlCommit 0;
            _tooltip ctrlShow true;
        } else {
            _tooltip ctrlShow false;
        };
    }];

    // 3. Show detailed info on CLICK (using screen-space distance)
    addMissionEventHandler ["MapSingleClick", {
        params ["_units", "_pos", "_alt", "_shift"];
        private _mapCtrl = (findDisplay 12) displayCtrl 51;

        private _mrkScreenPos = _mapCtrl ctrlMapWorldToScreen (getMarkerPos "marker_airbase");
        private _clickScreenPos = _mapCtrl ctrlMapWorldToScreen _pos;

        if ((_mrkScreenPos distance2D _clickScreenPos) <= 0.025) then {
            hint parseText (
                "<t size='1.2' color='#ffaa00' align='left'>AIRBASE INTEL</t><br/>" +
                "<t size='0.9' color='#aaaaaa' align='left'>Status: Heavily Defended</t><br/><br/>" +
                "<t size='0.95' align='left'>Main enemy logistics hub. Expect armored patrols and air defense. Our intel network on the perimeter was wiped out—approach with caution.</t>"
            );
        };
    }];
};