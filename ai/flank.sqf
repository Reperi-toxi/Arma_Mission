if (!isServer) exitWith {};

// Defines the flanking function globally on the server
TAG_fnc_flankTarget = {
    params ["_grp", "_target"];
    if (isNull _grp || {isNull _target}) exitWith {};
    if (_grp getVariable ["TAG_isFlanking", false]) exitWith {};
    _grp setVariable ["TAG_isFlanking", true];

    // Pick left (-75 deg) or right (+75 deg) flank 60m away from the target
    private _dirToGrp = _target getDir (leader _grp);
    private _flankAngle = _dirToGrp + (selectRandom [-75, 75]);
    private _flankPos = _target getPos [60, _flankAngle];

    // Clear old waypoints and send them on a flank
    while {count waypoints _grp > 0} do { deleteWaypoint [_grp, 0]; };
    private _wp = _grp addWaypoint [_flankPos, 15];
    _wp setWaypointType "SAD"; // Search and Destroy
    _wp setWaypointSpeed "FULL";
    _wp setWaypointBehaviour "AWARE"; // AWARE moves much faster than COMBAT crawling

    // Allow re-flanking after 45 seconds
    [_grp] spawn {
        params ["_g"];
        sleep 45;
        if (!isNull _g) then { _g setVariable ["TAG_isFlanking", false]; };
    };
};