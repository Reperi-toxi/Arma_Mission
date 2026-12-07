[] spawn {
    // 1. Main gameplay display
    waitUntil { !isNull (findDisplay 46) };
    (findDisplay 46) displayAddEventHandler ["KeyDown", {
        params ["_display", "_key", "_shift", "_ctrl", "_alt"];
        if (_key == 209) then { // 209 = DIK_NEXT (Page Down)
            hintSilent "";
            false // Return false so default PgDn actions (if any) aren't blocked; use true to consume the key
        };
    }];

    // 2. Map display
    waitUntil { !isNull (findDisplay 12) };
    (findDisplay 12) displayAddEventHandler ["KeyDown", {
        params ["_display", "_key", "_shift", "_ctrl", "_alt"];
        if (_key == 209) then {
            hintSilent "";
            false
        };
    }];
};