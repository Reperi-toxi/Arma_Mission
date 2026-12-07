if (!hasInterface) exitWith {};

[] spawn {
    waitUntil {!isNull (findDisplay 12)};
    private _mapDisplay = findDisplay 12;
    private _mapCtrl = _mapDisplay displayCtrl 51;
    waitUntil {!isNull _mapCtrl};

    private _tooltip = _mapDisplay displayCtrl 9910;
    if (isNull _tooltip) then {
        _tooltip = _mapDisplay ctrlCreate ["RscStructuredText", 9910];
        _tooltip ctrlSetBackgroundColor [0.05, 0.05, 0.05, 0.88];
        _tooltip ctrlShow false;
    };

    _mapCtrl ctrlAddEventHandler ["MouseMoving", {
        params ["_ctrl", "_mouseX", "_mouseY"];
        private _tooltip = (ctrlParent _ctrl) displayCtrl 9910;
        if (isNull _tooltip) exitWith {};

        private _mrkScreenPos = _ctrl ctrlMapWorldToScreen (getMarkerPos "marker_airbase");

        if ((_mrkScreenPos distance2D [_mouseX, _mouseY]) <= 0.025) then {
            _tooltip ctrlSetStructuredText parseText (
                "<t size='1.05' color='#ffaa00'>AIRBASE</t><br/>" +
                "<t size='0.85' color='#ff6666'>Status: Hostile</t><br/>" +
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

    addMissionEventHandler ["MapSingleClick", {
        params ["_units", "_pos", "_alt", "_shift"];
        private _mapCtrl = (findDisplay 12) displayCtrl 51;
        if (isNull _mapCtrl) exitWith {};

        private _mrkScreenPos = _mapCtrl ctrlMapWorldToScreen (getMarkerPos "marker_airbase");
        private _clickScreenPos = _mapCtrl ctrlMapWorldToScreen _pos;

        if ((_mrkScreenPos distance2D _clickScreenPos) <= 0.025) then {
            hint parseText (
                "<t size='1.2' color='#ffaa00' align='left'>AIRBASE INTEL</t><br/>" +
                "<t size='0.9' color='#ff6666' align='left'>Status: Heavily Guarded</t><br/><br/>" +
                "<t size='0.95' align='left'>Main enemy logistics hub. Expect armored patrols and air defense. Our intel network on the perimeter was wiped out—approach with caution.</t>"
            );
        };
    }];
};