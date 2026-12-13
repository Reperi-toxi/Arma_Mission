// ---------- CONFIG ----------
HG_thirstMinutes = 1;    // minutes from 100 to 0 while idle (1 is for testing; try 30)
HG_tick          = 1;    // seconds between main loop updates
HG_startValue    = 90;   // starting thirst on spawn / respawn
HG_warn          = 25;   // below this: first penalties + warning
HG_critical      = 10;   // below this: heavier penalties + icon pulse
HG_damage        = 0.02; // damage added per tick when thirst is 0
HG_sourceRestore = 40;   // thirst restored per drink from a water source
HG_sourceDelay   = 2;    // minimum seconds between drinks from a source

if (!hasInterface) exitWith {};
waitUntil { !isNull player && { player == player } };

// carried items: classname => [display name, thirst restored]
// VERIFY these classnames in Eden / Config Viewer
HG_items = createHashMapFromArray [
    ["Land_BottlePlastic_V1_F",    ["Water bottle", 35]],
    ["Land_Canteen_F",             ["Canteen",      45]],
    ["Land_WaterBottle_01_full_F", ["Water bottle", 35]]
];

// world objects you can drink directly from
HG_sources  = ["Land_WaterBarrel_F", "Land_WaterTank_F", "Land_BottlePlastic_V2_F"];
HG_itemKeys = keys HG_items;

// ---------- HUD HELPERS ----------
HG_fnc_ensureHud = {
    if (isNull (uiNamespace getVariable ["HUD_Display", displayNull])) then {
        "HG_HUDLayer" cutRsc ["HUD", "PLAIN", 0, false];
    };
};

HG_fnc_updateHud = {
    private _disp = uiNamespace getVariable ["HUD_Display", displayNull];
    if (isNull _disp) exitWith {};

    private _bg   = _disp displayCtrl 1021;
    private _fill = _disp displayCtrl 1022;
    private _icon = _disp displayCtrl 1023;
    if (isNull _bg || { isNull _fill }) exitWith {};

    private _val = player getVariable ["HG_thirst", 100];
    (ctrlPosition _bg) params ["_x0", "_y0", "_w", "_h"];

    private _color = [0.3, 0.6, 0.9, 0.9];
    if (_val < HG_warn) then { _color = [0.95, 0.6, 0.15, 0.9]; };
    if (_val < HG_critical) then { _color = [0.85, 0.15, 0.15, 0.9]; };

    _fill ctrlSetPosition [_x0, _y0, _w * ((_val max 0) / 100), _h];
    _fill ctrlSetBackgroundColor _color;
    _fill ctrlCommit 0;

    if (!isNull _icon && { _val >= HG_critical }) then {
        _icon ctrlSetTextColor [_color select 0, _color select 1, _color select 2, 1];
    };
};

// ---------- THIRST & INVENTORY HELPERS ----------
HG_fnc_addThirst = {
    params ["_delta"];
    private _cur = player getVariable ["HG_thirst", 0];
    player setVariable ["HG_thirst", ((_cur + _delta) min 100) max 0];
    call HG_fnc_updateHud;
};

HG_fnc_drinkItem = {
    params ["_class"];
    private _inv   = player getVariable ["HG_inv", createHashMap];
    private _count = _inv getOrDefault [_class, 0];
    if (_count <= 0) exitWith {};

    (HG_items get _class) params ["_label", "_restore"];

    _inv set [_class, _count - 1];
    player setVariable ["HG_inv", _inv];

    [_restore] call HG_fnc_addThirst;
    hintSilent format ["%1 used. %2 left.", _label, _count - 1];
};

// returns nearby objects whose exact class is a carried water item
HG_fnc_nearItems = {
    params ["_unit"];
    (nearestObjects [_unit, HG_itemKeys, 2]) select { (typeOf _x) in HG_itemKeys }
};

// ---------- PLAYER INIT & ACTIONS ----------
HG_fnc_setupPlayer = {
    params [["_unit", player]];
    if (isNull _unit) exitWith {};

    // remove only actions this script added to this unit
    { _unit removeAction _x; } forEach (_unit getVariable ["HG_actions", []]);
    private _actions = [];

    _unit setVariable ["HG_ready", true];
    _unit setVariable ["HG_thirst", HG_startValue];
    _unit setVariable ["HG_inv", createHashMap];
    _unit setVariable ["HG_warnTier", 0];
    _unit setVariable ["HG_lastSourceDrink", -999];
    _unit setCustomAimCoef 1;

    // 1. Pick up nearby water prop
    _actions pushBack (_unit addAction [
        "<t color='#7fb8e8'>Pick up water</t>",
        {
            params ["_target", "_caller"];
            private _near = [_caller] call HG_fnc_nearItems;
            if (_near isEqualTo []) exitWith {};

            private _item = _near select 0;
            private _cls  = typeOf _item;
            private _inv  = _caller getVariable ["HG_inv", createHashMap];
            _inv set [_cls, (_inv getOrDefault [_cls, 0]) + 1];
            _caller setVariable ["HG_inv", _inv];

            deleteVehicle _item;
            hintSilent format ["Picked up: %1", (HG_items get _cls) select 0];
        },
        nil,
        5,
        true,
        true,
        "",
        "alive _this && { vehicle _this == _this } && { count ([_this] call HG_fnc_nearItems) > 0 }"
    ]);

    // 2. Drink each carried water item type
    {
        private _cls = _x;
        private _cond = format [
            "alive _this && { (_this getVariable ['HG_thirst', 100]) < 95 } && { ((_this getVariable ['HG_inv', createHashMap]) getOrDefault ['%1', 0]) > 0 }",
            _cls
        ];

        _actions pushBack (_unit addAction [
            format ["Drink: %1", (HG_items get _cls) select 0],
            {
                params ["_target", "_caller", "_actionId", "_cls"];
                [_cls] call HG_fnc_drinkItem;
            },
            _cls,
            4,
            false,
            true,
            "",
            _cond
        ]);
    } forEach HG_itemKeys;

    // 3. Drink directly from a nearby water source
    _actions pushBack (_unit addAction [
        "<t color='#7fb8e8'>Drink water</t>",
        {
            params ["_target", "_caller"];
            private _last = _caller getVariable ["HG_lastSourceDrink", -999];
            if ((time - _last) < HG_sourceDelay) exitWith {};

            _caller setVariable ["HG_lastSourceDrink", time];
            [HG_sourceRestore] call HG_fnc_addThirst;
            hintSilent "You drink some water.";
        },
        nil,
        4,
        false,
        true,
        "",
        "alive _this && { vehicle _this == _this } && { (_this getVariable ['HG_thirst', 100]) < 95 } && { count (nearestObjects [_this, HG_sources, 3]) > 0 }"
    ]);

    // 4. Check carried water supplies
    _actions pushBack (_unit addAction [
        "Check supplies",
        {
            params ["_target", "_caller"];
            private _inv   = _caller getVariable ["HG_inv", createHashMap];
            private _lines = [];

            {
                private _qty = _inv getOrDefault [_x, 0];
                if (_qty > 0) then {
                    _lines pushBack format ["%1 x%2", (HG_items get _x) select 0, _qty];
                };
            } forEach HG_itemKeys;

            private _msg = "No water carried";
            if (count _lines > 0) then {
                _msg = _lines joinString (toString [10]);
            };
            hint _msg;
        },
        nil,
        1,
        false,
        true,
        "",
        "alive _this"
    ]);

    _unit setVariable ["HG_actions", _actions];
    call HG_fnc_updateHud;
};

player addEventHandler ["Respawn", {
    params ["_unit", "_corpse"];
    { _corpse removeAction _x; } forEach (_corpse getVariable ["HG_actions", []]);
    [_unit] call HG_fnc_setupPlayer;
}];

// ---------- INITIAL HUD & PLAYER SETUP ----------
call HG_fnc_ensureHud;
[player] call HG_fnc_setupPlayer;

// ---------- MAIN THIRST & PENALTY LOOP ----------
[] spawn {
    private _prevTime = time;

    while { true } do {
        sleep HG_tick;

        private _dt = (time - _prevTime) min 5;
        _prevTime = time;

        if (alive player) then {
            if (isNil { player getVariable "HG_ready" }) then {
                [player] call HG_fnc_setupPlayer;
            };

            // movement multiplier
            private _spd = abs (speed player);
            private _moveMod = 1;
            if (vehicle player != player) then {
                _moveMod = 0.7;
            } else {
                if (_spd > 1)  then { _moveMod = 1.3; };
                if (_spd > 6)  then { _moveMod = 1.8; };
                if (_spd > 14) then { _moveMod = 2.5; };
            };

            // gear load multiplier
            private _loadMod = 1 + (((load player) min 1.5) * 0.4);

            // drain
            private _drain  = (100 / (HG_thirstMinutes * 60)) * _dt * _moveMod * _loadMod;
            private _thirst = ((player getVariable ["HG_thirst", 100]) - _drain) max 0;
            player setVariable ["HG_thirst", _thirst];

            // penalties
            private _aimCoef = 1;
            private _minFatigue = 0;
            if (_thirst < HG_warn) then {
                _aimCoef = 1.3;
                _minFatigue = 0.25;
            };
            if (_thirst < HG_critical) then {
                _aimCoef = 1.6;
                _minFatigue = 0.5;
            };

            player setCustomAimCoef _aimCoef;
            if ((getFatigue player) < _minFatigue) then {
                player setFatigue _minFatigue;
            };

            if (_thirst <= 0) then {
                player setDamage (((damage player) + HG_damage) min 1);
            };

            // warnings
            private _tier = 0;
            if (_thirst < HG_warn)     then { _tier = 1; };
            if (_thirst < HG_critical) then { _tier = 2; };
            if (_thirst <= 0)          then { _tier = 3; };

            if (_tier > (player getVariable ["HG_warnTier", 0])) then {
                private _alerts = ["", "You are getting thirsty.", "You are very thirsty!", "You are dying of thirst!"];
                titleText [_alerts select _tier, "PLAIN DOWN", 0.3];
            };
            player setVariable ["HG_warnTier", _tier];

            call HG_fnc_ensureHud;
            call HG_fnc_updateHud;
        };
    };
};

// ---------- CRITICAL ICON PULSE ----------
[] spawn {
    while { true } do {
        sleep 0.1;
        private _disp = uiNamespace getVariable ["HUD_Display", displayNull];
        if (!isNull _disp && { (player getVariable ["HG_thirst", 100]) < HG_critical }) then {
            private _icon = _disp displayCtrl 1023;
            if (!isNull _icon) then {
                private _alpha = 0.25 + 0.75 * (0.5 + 0.5 * sin (time * 400));
                _icon ctrlSetTextColor [0.9, 0.15, 0.15, _alpha];
            };
        };
    };
};

// ---------- DESATURATION POST-PROCESS ----------
HG_ppSat = ppEffectCreate ["ColorCorrections", 1502];
HG_ppSat ppEffectEnable true;

[] spawn {
    while { true } do {
        private _t = player getVariable ["HG_thirst", 100];
        private _desat = 0;
        if (_t < HG_warn) then {
            _desat = 0.65 * (1 - (_t / HG_warn));
        };
        // 4th value of the colorize array: 1 = full colour, 0 = black and white
        HG_ppSat ppEffectAdjust [1, 1, 0, [0, 0, 0, 0], [1, 1, 1, 1 - _desat], [0.299, 0.587, 0.114, 0]];
        HG_ppSat ppEffectCommit 2;
        sleep 2;
    };
};
