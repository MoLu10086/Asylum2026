// Author: Jesse "tkcjesse"
// File: fn_compassDisplay.sqf
// Description: Shows compass heading at top of screen

life_compassHudToggle = true;

disableSerialization;

// --- CLEANUP OLD COMPASS ---
if (!isNil "compassTextEH") then {
    removeMissionEventHandler ["EachFrame", compassTextEH];
    compassTextEH = nil;
};

if (!isNil "life_tickCtrls") then {
    {
        private _ctrl = _x#0;
        if (!isNull _ctrl) then {
            ctrlDelete _ctrl;
        };
    } forEach life_tickCtrls;
    life_tickCtrls = nil;
};

// --- SETUP NEW COMPASS ---
_asy_display = findDisplay 46;
if (isNull _asy_display) exitWith {};

life_tickCtrls = [];

_visibleWidth = 0.21 * safeZoneW;
_centerX = safeZoneX + safeZoneW / 2;
_baseY = safeZoneY + 0.01;
_spacing = _visibleWidth / 6;

// Create fixed ^ indicator
_indicatorCtrl = _asy_display ctrlCreate ["RscText", -1];
_indicatorCtrl ctrlSetText "^";
_indicatorCtrl ctrlSetFont "PuristaSemibold";
_indicatorCtrl ctrlSetFontHeight 0.06;
_indicatorCtrl ctrlSetTextColor [1, 0.4, 0.2, 1];  // Orange
_indicatorCtrl ctrlSetShadow 0;
_indicatorCtrl ctrlSetPosition [_centerX - 0.02, _baseY + 0.035, 0.04, 0.04];
_indicatorCtrl ctrlCommit 0;

// Store indicator in cleanup array
life_tickCtrls pushBack [_indicatorCtrl, -1];  // -1 to mark it's not a compass label

_playerDir = getDir player;

// Create degree markers at 30 degree intervals
for "_i" from 0 to 330 step 30 do {
    private _text = switch (_i) do {
        case 0: {"N"};
        case 90: {"E"};
        case 180: {"S"};
        case 270: {"W"};
        default { str _i };
    };

    private _ctrl = _asy_display ctrlCreate ["RscText", -1];
    _ctrl ctrlSetText _text;
    _ctrl ctrlSetFont "PuristaSemibold";
    _ctrl ctrlSetShadow 0;

    if (_text in ["N", "E", "S", "W"]) then {
        _ctrl ctrlSetFontHeight 0.045;
        _ctrl ctrlSetTextColor [1, 0.4, 0.2, 1];  // orange-red
    } else {
        _ctrl ctrlSetFontHeight 0.030;
        _ctrl ctrlSetTextColor [0.5, 0, 0.5, 1];  // purple
    };

    // Initial position to avoid stacking
    private _rel = (_i - _playerDir + 540) % 360 - 180;
    if (abs _rel <= 90) then {
        private _xOffset = (_rel / 30) * _spacing;
        private _xPos = _centerX + _xOffset - 0.015;
        _ctrl ctrlSetPosition [_xPos, _baseY, 0.04, 0.04];
        _ctrl ctrlShow true;
    } else {
        _ctrl ctrlSetPosition [0, _baseY, 0.04, 0.04];
        _ctrl ctrlShow false;
    };
    _ctrl ctrlCommit 0;

    life_tickCtrls pushBack [_ctrl, _i];
};

compassTextEH = addMissionEventHandler ["EachFrame", {
    disableSerialization;

    if (!isNil "life_compassHudToggle" && { !life_compassHudToggle }) exitWith {
        removeMissionEventHandler ["EachFrame", compassTextEH];
        compassTextEH = nil;

        {
            private _ctrl = _x#0;
            if (!isNull _ctrl) then {
                ctrlDelete _ctrl;
            };
        } forEach life_tickCtrls;

        life_tickCtrls = nil;
    };

    private _dir = getDir player;

    _visibleWidth = 0.21 * safeZoneW;
    _centerX = safeZoneX + safeZoneW / 2;
    _spacing = _visibleWidth / 6;

    {
        private _ctrl = _x#0;
        private _angle = _x#1;

        if (_angle == -1) then { continue };

        private _rel = (_angle - _dir + 540) % 360 - 180;

        if (abs _rel <= 90) then {
            private _xOffset = (_rel / 30) * _spacing;
            private _xPos = _centerX + _xOffset - 0.015;
            _ctrl ctrlSetPosition [_xPos, safeZoneY + 0.01, 0.04, 0.04];
            _ctrl ctrlShow true;
            _ctrl ctrlCommit 0;
        } else {
            _ctrl ctrlShow false;
        };
    } forEach life_tickCtrls;
}];