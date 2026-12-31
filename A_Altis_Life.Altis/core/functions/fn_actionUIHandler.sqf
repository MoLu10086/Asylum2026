// File: fn_actionUIHandler.sqf
// Author: Henry
// Description: Master action handler for overwriting scroll wheel actions

// Init
private _actionDisplayText = _this select 4;
private _handled = false;

// Text tests
_handled = switch (_actionDisplayText) do {
	default {_handled};
};

// Condition tests
if (player getVariable ["ga_restrained",false] || player getVariable ["ga_downed",false] ) then { _handled = true; };

// Lockpick minigame
private _hud_lockpick = uiNamespace getVariable ["pizza_lockpick", displayNull];
if (!isNull _hud_lockpick) then {_handled = true};

// Must be last
if ((call life_adminLevel) >= 2) then { _handled = false; };

// Exit
_handled;