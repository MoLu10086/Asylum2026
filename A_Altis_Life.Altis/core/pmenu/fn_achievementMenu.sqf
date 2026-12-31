// File: fn_achievementMenu.sqf

disableSerialization;

// Create display
createDialog "life_achievement_menu";
waitUntil {!isNull (findDisplay 3100)};
private _display = findDisplay 3100;

// Status bar
[_display] spawn life_fnc_p_updateMenu;

// Controls
private _list = _display displayCtrl 3101;
private _infoText = _display displayCtrl 3102;
private _titleText = _display displayCtrl 3103;
private _titleButton = _display displayCtrl 3104;

// Event handler
_list ctrlAddEventHandler["LBSelChanged", "_this spawn life_fnc_achievementSel"];
_titleButton ctrlAddEventHandler["ButtonClick", "[lbData [3101, lbCurSel 3101], 'ga_prefix'] call life_fnc_setTitle; (_this select 0) ctrlEnable false"];

// Reset controls
{lbClear _x} forEach [_list];
_titleButton ctrlEnable false;
private _titleSelect = -1;

// Remove title
private _index = _list lbAdd "Remove title";
_list lbSetValue [_index, -1];
_list lbSetData [_index, ""];

{

	// Init
	_x params ["_id", "_sides", "_name", "_condition", "_desc", "_rewards", "_title", "_isHidden"];

	// Check side
	if (playerSide in _sides) then {

		// Check if hidden
		if !(_isHidden) then {

			// Populate list
			private _index = _list lbAdd format ["%1", _name];
			_list lbSetValue [_index, _id];
			_list lbSetData [_index, _title];

			// Check if current index is you applied tag
			If (_title isEqualTo (player getVariable ["ga_prefix", "Nope"])) then {_list lbSetCurSel _index};

			// Check if tag is unlocked
			if !(_id in life_achievements) then {
				_list lbSetColor [_index, [1,0,0,0.8]];
				_list lbSetSelectColor [_index, [1,0,0,0.8]];
			};
		};
	};
} forEach life_achievementInfo;

// Auto select
if ((lbCurSel _list) isEqualTo -1) then {_list lbSetCurSel 0};

private _preTitle = player getVariable ["ga_prefix", ""];
waitUntil {isNull (findDisplay 3100)};

if !(player getVariable ["ga_prefix", ""] isEqualTo _preTitle) then {
	[15] call life_fnc_ClupdatePartial;
};
