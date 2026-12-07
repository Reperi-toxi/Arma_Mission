if (!hasInterface) exitWith {};

TAG_fnc_findHoveredOutpost = {
    params ["_ctrl", "_screenPos"];
    private _bestOutpost = "";
    private _bestDist = 0.025;

    {
        if (_x find "Outpost_" == 0 && {(markerType _x) != ""} && {markerAlpha _x > 0}) then {
            private _mkrPos = getMarkerPos _x;
            if !(_mkrPos isEqualTo [0, 0, 0]) then {
                private _mrkScreenPos = _ctrl ctrlMapWorldToScreen _mkrPos;
                private _dist = _mrkScreenPos distance2D _screenPos;
                if (_dist <= _bestDist) then {
                    _bestDist = _dist;
                    _bestOutpost = _x;
                };
            };
        };
    } forEach allMapMarkers;

    _bestOutpost
};

[] spawn {
    waitUntil {!isNull (findDisplay 12)};
    private _mapDisplay = findDisplay 12;
    private _mapCtrl = _mapDisplay displayCtrl 51;
    waitUntil {!isNull _mapCtrl};

    private _tooltip = _mapDisplay displayCtrl 9912;
    if (isNull _tooltip) then {
        _tooltip = _mapDisplay ctrlCreate ["RscStructuredText", 9912];
        _tooltip ctrlSetBackgroundColor [0.05, 0.05, 0.05, 0.88];
        _tooltip ctrlShow false;
    };

    _mapCtrl ctrlAddEventHandler ["MouseMoving", {
        params ["_ctrl", "_mouseX", "_mouseY"];
        private _tooltip = (ctrlParent _ctrl) displayCtrl 9912;
        if (isNull _tooltip) exitWith {};

        private _hovered = [_ctrl, [_mouseX, _mouseY]] call TAG_fnc_findHoveredOutpost;

        if (_hovered != "") then {
            private _isCaptured = (getMarkerColor _hovered) in ["ColorBLUFOR", "ColorWEST", "ColorBlue"];
            private _statusLine = if (_isCaptured) then {
                "<t size='0.85' color='#4da6ff'>Status: Captured</t><br/>"
            } else {
                "<t size='0.85' color='#ff6666'>Status: Hostile</t><br/>"
            };

            _tooltip ctrlSetStructuredText parseText (
                "<t size='1.05' color='#ffaa00'>OUTPOST</t><br/>" +
                _statusLine +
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

        private _clickScreenPos = _mapCtrl ctrlMapWorldToScreen _pos;
        private _clicked = [_mapCtrl, _clickScreenPos] call TAG_fnc_findHoveredOutpost;

        if (_clicked != "") then {
            private _isCaptured = (getMarkerColor _clicked) in ["ColorBLUFOR", "ColorWEST", "ColorBlue"];

            if (_isCaptured) then {
                hint parseText (
                    "<t size='1.2' color='#ffaa00' align='left'>OUTPOST INTEL</t><br/>" +
                    "<t size='0.9' color='#4da6ff' align='left'>Status: Secured</t><br/><br/>" +
                    "<t size='0.95' align='left'>Outpost under friendly control. Enemy garrison cleared and no active patrols reported.</t>"
                );
            } else {
                hint parseText (
                    "<t size='1.2' color='#ffaa00' align='left'>OUTPOST INTEL</t><br/>" +
                    "<t size='0.9' color='#ff6666' align='left'>Status: Guarded</t><br/><br/>" +
                    "<t size='0.95' align='left'>Forward enemy outpost. Used to control the area and set up roadblocks. Infantry patrols and perimeter defenses reported around the site.</t>"
                );
            };
        };
    }];
};