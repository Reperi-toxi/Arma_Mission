// thirst.sqf - client-side thirst system
// Start from initPlayerLocal.sqf:  [] execVM "thirst.sqf";

if (!hasInterface) exitWith {};
waitUntil { !isNull player };

// parameters ***********
thirst_hudClass     = "HUD";                     // your class name in RscTitles
thirst_bottleClass  = "Land_BottlePlastic_V2_F";
thirst_minutesToDry = 20;    // minutes from 100 to 0 at normal activity
thirst_sprintFactor = 2;     // drain multiplier while running fast
thirst_restore      = 35;    // thirst restored per bottle
thirst_reach        = 4;     // how far away (metres) you can drink from
thirst_aimRadius    = 0.2;   // how close to screen centre you must aim (bigger = easier)
thirst_lowLevel     = 20;    // below this: blurred vision, no sprint
thirst_damage       = 0.05;  // damage per second at 0 thirst

thirst_value = 100;          // 100 = fully hydrated

// HUD 
// Stage: 0 = fine, 1 = thirsty, 2 = dehydrated, 3 = taking damage
thirst_fnc_stage = {
    if (thirst_value <= 0) exitWith {3};
    if (thirst_value < thirst_lowLevel) exitWith {2};
    if (thirst_value < 50) exitWith {1};
    0
};

thirst_pulse = false;   // flips every second to make warnings blink

thirst_fnc_updateHud = {
    private _display = uiNamespace getVariable ["HUD_Display", displayNull];
    if (isNull _display) then {
        ("thirst_layer" call BIS_fnc_rscLayer) cutRsc [thirst_hudClass, "PLAIN"];
        _display = uiNamespace getVariable ["HUD_Display", displayNull];
    };
    if (isNull _display) exitWith {};

    private _stage = call thirst_fnc_stage;
    private _color = [
        [0.30, 0.60, 0.90, 1],   // blue
        [0.95, 0.70, 0.20, 1],   // amber
        [0.95, 0.40, 0.10, 1],   // orange
        [0.90, 0.10, 0.10, 1]    // red
    ] select _stage;

    (ctrlPosition (_display displayCtrl 1021)) params ["_x", "_y", "_w", "_h"];

    private _fill = _display displayCtrl 1022;
    _fill ctrlSetBackgroundColor _color;
    _fill ctrlSetPosition [_x, _y, _w * (thirst_value / 100), _h];
    _fill ctrlCommit 1;

    // Icon takes the same colour and blinks when dehydrated
    private _icon = _display displayCtrl 1023;
    _icon ctrlSetTextColor _color;
    _icon ctrlSetFade ([0, 0.8] select (_stage >= 2 && thirst_pulse));
    _icon ctrlCommit 0.8;

    // Status line under the bar, created once per HUD display
    private _label = _display getVariable ["thirst_label", controlNull];
    if (isNull _label) then {
        _label = _display ctrlCreate ["RscText", -1];
        _label ctrlSetPosition [_x, _y + _h, _w * 1.6, _h * 1.8];
        _label ctrlSetFontHeight (_h * 1.4);
        _label ctrlCommit 0;
        _display setVariable ["thirst_label", _label];
    };
    private _name = ["Hydrated", "Thirsty", "Dehydrated", "DYING OF THIRST"] select _stage;
    _label ctrlSetText format ["%1  %2%3", _name, ceil thirst_value, "%"];
    _label ctrlSetTextColor _color;
};

// ---------------- screen effects ----------------
thirst_ppColor = ppEffectCreate ["ColorCorrections", 1550];
thirst_ppBlur  = ppEffectCreate ["DynamicBlur", 450];
{ _x ppEffectEnable true } forEach [thirst_ppColor, thirst_ppBlur];
enableCamShake true;

// _tint = [r,g,b,strength], _saturation: 1 = normal colours, 0 = grey
thirst_fnc_setScreen = {
    params ["_tint", "_saturation", "_blur", "_time"];
    thirst_ppColor ppEffectAdjust [1, 1, 0, _tint, [1, 1, 1, _saturation], [0.299, 0.587, 0.114, 0]];
    thirst_ppColor ppEffectCommit _time;
    thirst_ppBlur ppEffectAdjust [_blur];
    thirst_ppBlur ppEffectCommit _time;
};

thirst_fnc_updateEffects = {
    private _stage = if (alive player) then { call thirst_fnc_stage } else { 0 };
    private _none = [0, 0, 0, 0];

    switch (_stage) do {
        case 0: { [_none, 1, 0, 2] call thirst_fnc_setScreen; };
        case 1: { [_none, 0.75, 0, 2] call thirst_fnc_setScreen; };
        case 2: {
            // slow "swimming vision" pulse
            [_none, 0.4, [0.15, 0.6] select thirst_pulse, 1] call thirst_fnc_setScreen;
        };
        case 3: {
            // red flash and shake with each damage tick
            [[0.6, 0, 0, 0.35], 0.3, 0.9, 0.15] call thirst_fnc_setScreen;
            addCamShake [2, 0.5, 15];
            sleep 0.2;
            [[0.4, 0, 0, 0.08], 0.3, 0.3, 0.7] call thirst_fnc_setScreen;
        };
    };
};

// ---------------- drinking ----------------
// The unused bottle within reach that is closest to the centre of your screen, or objNull.
thirst_fnc_findBottle = {
    private _best = objNull;
    private _bestOffset = thirst_aimRadius;
    {
        if ((typeOf _x == thirst_bottleClass
                || {toLower ((getModelInfo _x) select 0) == "bottleplastic_v2_f.p3d"})
            && {!(_x getVariable ["thirst_used", false])}) then {
            private _screen = worldToScreen (_x modelToWorldVisual [0, 0, 0]);
            if (_screen isNotEqualTo []) then {
                private _offset = _screen distance2D [0.5, 0.5];
                if (_offset < _bestOffset) then {
                    _best = _x;
                    _bestOffset = _offset;
                };
            };
        };
    } forEach (nearestObjects [player, [], thirst_reach]);
    _best
};

thirst_fnc_drink = {
    private _bottle = call thirst_fnc_findBottle;
    if (isNull _bottle) exitWith {};
    if (thirst_value >= 99) exitWith { hint "You are not thirsty."; };

    // Claim the bottle so nobody else can drink it at the same time
    _bottle setVariable ["thirst_used", true, true];
    player playActionNow "PutDown";
    sleep 1.5;

    if (!alive player) exitWith {
        _bottle setVariable ["thirst_used", false, true];
    };

    deleteVehicle _bottle;
    thirst_value = (thirst_value + thirst_restore) min 100;
    call thirst_fnc_updateHud;
    call thirst_fnc_updateEffects;
    hint "You drank some water.";
};

thirst_fnc_addAction = {
    player addAction [
        "<t color='#4D99E6'>Drink water</t>",
        { call thirst_fnc_drink; },
        nil,
        6,
        true,
        true,
        "",
        "alive _target
            && {isNull objectParent _target}
            && {!isNull (call thirst_fnc_findBottle)}"
    ];
};

call thirst_fnc_addAction;
systemChat "Thirst system started.";

player addEventHandler ["Respawn", {
    thirst_value = 100;
    player allowSprint true;
    call thirst_fnc_addAction;   // actions are lost on death
}];

// ---------------- main loop ----------------
// Give your other HUD scripts a moment to open the HUD first, to avoid a duplicate
private _timeout = diag_tickTime + 5;
waitUntil {
    !isNull (uiNamespace getVariable ["HUD_Display", displayNull]) || {diag_tickTime > _timeout}
};

private _lastStage = 0;

while { true } do {
    sleep 1;
    thirst_pulse = !thirst_pulse;

    if (alive player) then {
        private _drain = 100 / (thirst_minutesToDry * 60);
        if (isNull objectParent player && {abs (speed player) > 14}) then {
            _drain = _drain * thirst_sprintFactor;
        };
        thirst_value = (thirst_value - _drain) max 0;

        if (thirst_value <= 0) then {
            player setDamage ((damage player) + thirst_damage);
        };
        call thirst_fnc_updateHud;
    };

    call thirst_fnc_updateEffects;

    // Messages and sprint lock only when the stage changes
    private _stage = if (alive player) then { call thirst_fnc_stage } else { 0 };
    if (_stage != _lastStage) then {
        player allowSprint (_stage < 2);
        if (_stage > _lastStage) then {
            hint (["", "You are getting thirsty.", "You are dehydrated. Find water!",
                "You are dying of thirst!"] select _stage);
        };
        _lastStage = _stage;
    };
};
