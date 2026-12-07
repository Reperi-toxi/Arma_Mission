if (!hasInterface) exitWith {};

TAG_fnc_findHoveredResourceBase = {
    params ["_ctrl", "_screenPos"];
    private _bestBase = "";
    private _bestDist = 0.025;

    {
        if (_x find "Resource_" == 0 && {(markerType _x) != ""} && {markerAlpha _x > 0}) then {
            private _mkrPos = getMarkerPos _x;
            if !(_mkrPos isEqualTo [0, 0, 0]) then {
                private _mrkScreenPos = _ctrl ctrlMapWorldToScreen _mkrPos;
                private _dist = _mrkScreenPos distance2D _screenPos;
                if (_dist <= _bestDist) then {
                    _bestDist = _dist;
                    _bestBase = _x;
                };
            };
        };
    } forEach allMapMarkers;

    _bestBase
};

[] spawn {
    waitUntil {!isNull (findDisplay 12)};
    private _mapDisplay = findDisplay 12;
    private _mapCtrl = _mapDisplay displayCtrl 51;
    waitUntil {!isNull _mapCtrl};

    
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

        private _hovered = [_ctrl, [_mouseX, _mouseY]] call TAG_fnc_findHoveredResourceBase;

        if (_hovered != "") then {
            private _isCaptured = (getMarkerColor _hovered) in ["ColorBLUFOR", "ColorWEST", "ColorBlue"];
            private _statusLine = if (_isCaptured) then {
                "<t size='0.85' color='#4da6ff'>Status: Captured</t><br/>"
            } else {
                "<t size='0.85' color='#ff6666'>Status: Hostile</t><br/>"
            };

            _tooltip ctrlSetStructuredText parseText (
                "<t size='1.05' color='#ffaa00'>RESOURCE BASE</t><br/>" +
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
        private _clicked = [_mapCtrl, _clickScreenPos] call TAG_fnc_findHoveredResourceBase;

        if (_clicked != "") then {
            private _isCaptured = (getMarkerColor _clicked) in ["ColorBLUFOR", "ColorWEST", "ColorBlue"];

            if (_isCaptured) then {
                hint parseText (
                    "<t size='1.2' color='#ffaa00' align='left'>RESOURCE BASE INTEL</t><br/>" +
                    "<t size='0.9' color='#4da6ff' align='left'>Status: Operational (Friendly)</t><br/><br/>" +
                    "<t size='0.95' align='left'>Supply node secured for US. Generating $200 passive income every 5 minutes.</t>"
                );
            } else {
                hint parseText (
                    "<t size='1.2' color='#ffaa00' align='left'>RESOURCE BASE INTEL</t><br/>" +
                    "<t size='0.9' color='#ff6666' align='left'>Status: Guarded</t><br/><br/>" +
                    "<t size='0.95' align='left'>High-value supply site held by enemy forces. Light patrol and garrison expected </t>"
                );
            };
        };
    }];
};