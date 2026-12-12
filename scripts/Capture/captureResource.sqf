params ["_target", "_caller", "_actionId"];

private _newSide = side group _caller;
private _marker = _target getVariable ["TAG_resourceMarker", ""];
private _payoutAmount = 200;
private _payoutInterval = 300; // 5 minutes in seconds

// Ensure the resource base marker is visible and marked captured for all clients (including JIP)
if (_marker != "") then {
    if (markerAlpha _marker == 0) then {
        [_marker, 1] remoteExec ["setMarkerAlpha", 0, _marker];
    };
    [_marker, "ColorBLUFOR"] remoteExec ["setMarkerColor", 0, _marker];
};

// Update resource base ownership globally + JIP
_target setVariable ["TAG_resourceOwner", _newSide, true];

// Swap to NATO flag across all clients and JIP
[_target, "\A3\Data_F\Flags\flag_NATO_CO.paa"] remoteExec ["setFlagTexture", 0, _target];

// Lower and raise flag animation
[_target, 0] remoteExec ["setFlagAnimationPhase", 0, _target];
_target spawn {
    sleep 1.5;
    [_this, 1] remoteExec ["setFlagAnimationPhase", 0, _this];
};

// Award $500 locally to the capturing player
if (_caller == player) then {
    playerMoney = (missionNamespace getVariable ["playerMoney", 0]) + 500;
    systemChat format ["+$500 (Resource base captured! Balance: $%1)", playerMoney];
};

// Notify all players
private _msg = format ["%1 captured a resource base for NATO! (+$200 every 5 min)", name _caller];
_msg remoteExec ["hint", 0];

[] spawn {
    sleep 5;
    "" remoteExec ["hintSilent", 0];
};

// Increment capture generation so old income loops stop if the base is retaken later
private _cycleId = (_target getVariable ["TAG_incomeCycleId", 0]) + 1;
_target setVariable ["TAG_incomeCycleId", _cycleId, true];

// Run passive income loop on server so payouts don't duplicate per client
if (isServer) then {
    [_target, _newSide, _cycleId, _payoutAmount, _payoutInterval] spawn {
        params ["_base", "_ownerSide", "_cycleId", "_amount", "_interval"];

        while {
            alive _base &&
            {(_base getVariable ["TAG_resourceOwner", sideUnknown]) isEqualTo _ownerSide} &&
            {(_base getVariable ["TAG_incomeCycleId", 0]) isEqualTo _cycleId}
        } do {
            sleep _interval;

            if !(
                alive _base &&
                {(_base getVariable ["TAG_resourceOwner", sideUnknown]) isEqualTo _ownerSide} &&
                {(_base getVariable ["TAG_incomeCycleId", 0]) isEqualTo _cycleId}
            ) exitWith {};

            // Pay all connected players on the owning side
            {
                if (side group _x isEqualTo _ownerSide) then {
                    [_amount] remoteExec ["TAG_fnc_addResourceIncome", _x];
                };
            } forEach allPlayers;
        };
    };
};