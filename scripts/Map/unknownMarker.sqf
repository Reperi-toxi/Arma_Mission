if (!hasInterface) exitWith {};

[] spawn {
    waitUntil {!isNull (findDisplay 12)};
    private _mapDisplay = findDisplay 12;
    private _mapCtrl = _mapDisplay displayCtrl 51;
    waitUntil {!isNull _mapCtrl};

    // Unique IDC 9914 for Unknown Marker
    private _tooltip = _mapDisplay displayCtrl 9914;
    if (isNull _tooltip) then {
        _tooltip = _mapDisplay ctrlCreate ["RscStructuredText", 9914];
        _tooltip ctrlSetBackgroundColor [0.05, 0.05, 0.05, 0.88];
        _tooltip ctrlShow false;
    };

    _mapCtrl ctrlAddEventHandler ["MouseMoving", {
        params ["_ctrl", "_mouseX", "_mouseY"];
        private _tooltip = (ctrlParent _ctrl) displayCtrl 9914;
        if (isNull _tooltip) exitWith {};

        if ((markerType "marker_unknown") != "" && {markerAlpha "marker_unknown" > 0}) then {
            private _mkrPos = getMarkerPos "marker_unknown";
            private _mrkScreenPos = _ctrl ctrlMapWorldToScreen _mkrPos;

            if (!(_mkrPos isEqualTo [0, 0, 0]) && {(_mrkScreenPos distance2D [_mouseX, _mouseY]) <= 0.025}) then {
                _tooltip ctrlSetStructuredText parseText (
                    "<t size='1.05' color='#ffaa00'>????</t><br/>" +
                    "<t size='0.85' color='#cccccc'>Status: Unknown</t><br/>" +
                    "<t size='0.85'>Click marker for full intel.</t>"
                );

                private _posX = (_mouseX + 0.02) min (safeZoneX + safeZoneW - 0.35);
                _tooltip ctrlSetPosition [_posX, _mouseY, 0.34, 0.13];
                _tooltip ctrlCommit 0;
                _tooltip ctrlShow true;
            } else {
                _tooltip ctrlShow false;
            };
        } else {
            _tooltip ctrlShow false;
        };
    }];

    addMissionEventHandler ["MapSingleClick", {
        params ["_units", "_pos", "_alt", "_shift"];
        private _mapCtrl = (findDisplay 12) displayCtrl 51;
        if (isNull _mapCtrl) exitWith {};

        if ((markerType "marker_unknown") != "" && {markerAlpha "marker_unknown" > 0}) then {
            private _mkrPos = getMarkerPos "marker_unknown";
            private _mrkScreenPos = _mapCtrl ctrlMapWorldToScreen _mkrPos;
            private _clickScreenPos = _mapCtrl ctrlMapWorldToScreen _pos;

            if (!(_mkrPos isEqualTo [0, 0, 0]) && {(_mrkScreenPos distance2D _clickScreenPos) <= 0.025}) then {
                hint parseText (
                    "<t size='1.2' color='#ffaa00' align='left'>????</t><br/>" +
                    "<t size='0.9' color='#cccccc' align='left'>Status: Unknown</t><br/><br/>" +
                    "<t size='0.95' align='left'>No verified intelligence available on this location. Approach with extreme caution.</t>"
                );
            };
        };
    }];
};