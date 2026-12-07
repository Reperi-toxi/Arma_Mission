params ["_target", "_caller", "_actionId"];

private _newSide = side group _caller;
private _marker = _target getVariable ["TAG_towerMarker", ""];

// Ensure the outpost marker is visible and marked captured for all clients (including JIP)
if (_marker != "") then {
    if (markerAlpha _marker == 0) then {
        [_marker, 1] remoteExec ["setMarkerAlpha", 0, _marker];
    };
    [_marker, "ColorBLUFOR"] remoteExec ["setMarkerColor", 0, _marker];
};

// Update outpost ownership globally + JIP so owning side no longer sees the capture action
_target setVariable ["TAG_towerOwner", _newSide, true];

// Swap to NATO flag across all clients and JIP
[_target, "\A3\Data_F\Flags\flag_NATO_CO.paa"] remoteExec ["setFlagTexture", 0, _target];

// Lower and raise flag animation
[_target, 0] remoteExec ["setFlagAnimationPhase", 0, _target];
_target spawn {
    sleep 1.5;
    [_this, 1] remoteExec ["setFlagAnimationPhase", 0, _this];
};

// Award $1000 locally to the capturing player
if (_caller == player) then {
    playerMoney = (missionNamespace getVariable ["playerMoney", 0]) + 1000;
    systemChat format ["+$1000 (Outpost captured! Balance: $%1)", playerMoney];
};

// Notify all players
private _msg = format ["%1 captured the outpost for NATO!", name _caller];
_msg remoteExec ["hint", 0];

[] spawn {
    sleep 5;
    "" remoteExec ["hintSilent", 0];
};