if (!hasInterface) exitWith {};
waitUntil { time > 0 };

// Positions from editor markers
private _startPos  = (getMarkerPos "intro_cam_start")  vectorAdd [0, 0, 12];
private _endPos    = (getMarkerPos "intro_cam_end")    vectorAdd [0, 0, 10];
private _targetPos = (getMarkerPos "intro_cam_target") vectorAdd [0, 0, 1.5];

// Start from black
cutText ["", "BLACK FADED", 999];
showCinemaBorder true;

// --- Music ---
0 fadeMusic 0;
playMusic "IntroTheme";
3 fadeMusic 0.8;

// --- Visual effects ---
private _grain = ppEffectCreate ["FilmGrain", 2000];
_grain ppEffectEnable true;
_grain ppEffectAdjust [0.3, 1.25, 2.01, 0.75, 1, 1];
_grain ppEffectCommit 0;

private _color = ppEffectCreate ["ColorCorrections", 1500];
_color ppEffectEnable true;
_color ppEffectAdjust [1, 1, 0, [0.1, 0.05, 0, 0], [1, 0.9, 0.75, 0.9], [0.3, 0.3, 0.3, 0], [0, 0, 0, 0, 0, 0, 4]];
_color ppEffectCommit 0;

private _blur = ppEffectCreate ["DynamicBlur", 450];
_blur ppEffectEnable true;
_blur ppEffectAdjust [3];
_blur ppEffectCommit 0;

// --- Camera ---
private _cam = "camera" camCreate _startPos;
_cam cameraEffect ["internal", "BACK"];
_cam camSetTarget _targetPos;
_cam camSetPos _startPos;
_cam camCommit 0;

// Fade in and clear the blur
sleep 0.5;
cutText ["", "BLACK IN", 3];
_blur ppEffectAdjust [0];
_blur ppEffectCommit 2.5;


[] spawn {
    sleep 3;
    [
        [
            ["ISLAND OF STRATIS", "<t align='center' size='1.6' font='PuristaBold'>%1</t><br/>"],
            ["18 March 2026", "<t align='center' size='1.0' font='PuristaLight'>%1</t><br/>"],
            ["The day government collapsed.", "<t align='center' size='1.0' font='PuristaLight'>%1</t>"]
        ]
    ] spawn BIS_fnc_typeText;
};

// --- Camera movement ---
_cam camSetPos _endPos;
_cam camCommit 35;
waitUntil { camCommitted _cam };

sleep 1;

// --- Outro of the intro ---
cutText ["", "BLACK OUT", 2];
2 fadeMusic 0;
sleep 2.5;

// Clean up
playMusic "";
0 fadeMusic 1;

_grain ppEffectEnable false;
ppEffectDestroy _grain;
_color ppEffectEnable false;
ppEffectDestroy _color;
_blur ppEffectEnable false;
ppEffectDestroy _blur;

showCinemaBorder false;
_cam cameraEffect ["terminate", "BACK"];
camDestroy _cam;

// Remove this line if the intro should transition into gameplay instead of ending the mission
endMission "END1";