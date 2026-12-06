params ["_target", "_caller", "_actionId"];

private _newSide = side group _caller;

// Update tower ownership globally + JIP so owning side no longer sees the capture action
_target setVariable ["TAG_towerOwner", _newSide, true];

// Swap to NATO flag across all clients and JIP
[_target, "\A3\Data_F\Flags\flag_NATO_CO.paa"] remoteExec ["setFlagTexture", 0, _target];

// Lower and raise flag animation
[_target, 0] remoteExec ["setFlagAnimationPhase", 0, _target];
_target spawn {
    sleep 1.5;
    [_this, 1] remoteExec ["setFlagAnimationPhase", 0, _this];
};

// Reveal nearby hidden "Outpost_*" markers within 1200m
private _scanRadius = 1200;
private _revealedOutposts = 0;

{
    if (_x find "Outpost_" == 0 && {markerAlpha _x == 0}) then {
        if ((getMarkerPos _x) distance2D _target <= _scanRadius) then {
            _x setMarkerAlpha 1;
            _revealedOutposts = _revealedOutposts + 1;
        };
    };
} forEach allMapMarkers;

// Award $100 locally to the capturing player
if (_caller == player) then {
    playerMoney = (missionNamespace getVariable ["playerMoney", 0]) + 100;
    systemChat format ["+$100 (Flag captured! Balance: $%1)", playerMoney];
};

// Notify all players
private _intelText = if (_revealedOutposts > 0) then {
    format ["\nRecon revealed %1 outpost(s) nearby.", _revealedOutposts]
} else {
    ""
};

private _msg = format ["%1 captured the flag for NATO!%2", name _caller, _intelText];
_msg remoteExec ["hint", 0];

[] spawn {
    sleep 5;
    "" remoteExec ["hintSilent", 0];
};