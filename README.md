private _refDir = getDir rb_ree; 
private _saved = (allMissionObjects "All" select { 
    !(_x isKindOf "Logic") && 
    { !(_x isKindOf "Land_HelipadEmpty_F") } && 
    { _x distance2D rb_ree < 30 } 
}) apply { 
    private _relPos = rb_ree worldToModel (getPosATL _x); 
    private _relDir = ((getDir _x - _refDir + 540) % 360) - 180; 
    [ 
        typeOf _x, 
        _relPos, 
        _relDir, 
        _x isKindOf "Man", 
        if (_x isKindOf "Man") then { [side group _x] call BIS_fnc_sideID } else { -1 } 
    ] 
}; 
copyToClipboard str _saved; 
hint format ["Exported %1 items", count _saved];


(for saving realtive positions of roadblock elements towards inv helipad)
