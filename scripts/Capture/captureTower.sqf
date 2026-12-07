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

// Reveal nearby hidden "Outpost_*" and "Resource_*" markers within 1200m
private _scanRadius = 1200;
private _revealedOutposts = 0;
private _revealedResources = 0;

{
    private _isOutpost = (_x find "Outpost_") == 0;
    private _isResource = (_x find "Resource_") == 0;

    if ((_isOutpost || _isResource) && {markerAlpha _x == 0}) then {
        if ((getMarkerPos _x) distance2D _target <= _scanRadius) then {
            // Use remoteExec with JIP so all clients (and late joiners) see the revealed marker
            [_x, 1] remoteExec ["setMarkerAlpha", 0, _x];

            if (_isOutpost) then {
                _revealedOutposts = _revealedOutposts + 1;
            } else {
                _revealedResources = _revealedResources + 1;
            };
        };
    };
} forEach allMapMarkers;

// Award $100 locally to the capturing player
if (_caller == player) then {
    playerMoney = (missionNamespace getVariable ["playerMoney", 0]) + 100;
    systemChat format ["+$100 (Flag captured! Balance: $%1)", playerMoney];
};

// Build dynamic recon summary for the hint
private _revealedParts = [];
if (_revealedOutposts > 0) then {
    _revealedParts pushBack format ["%1 outpost(s)", _revealedOutposts];
};
if (_revealedResources > 0) then {
    _revealedParts pushBack format ["%1 resource base(s)", _revealedResources];
};

private _intelText = if (count _revealedParts > 0) then {
    format ["\nRecon revealed %1 nearby.", _revealedParts joinString " and "]
} else {
    ""
};

// Notify all players
private _msg = format ["%1 captured the flag for NATO!%2", name _caller, _intelText];
_msg remoteExec ["hint", 0];

[] spawn {
    sleep 5;
    "" remoteExec ["hintSilent", 0];
};