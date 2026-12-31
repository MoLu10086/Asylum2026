// File: fn_licenses.sqf

disableSerialization;

// Create display
createDialog "Life_license_menu";
waitUntil {!isNull (findDisplay 31800)};
private _display = findDisplay 31800;

// Status bar
[_display] spawn life_fnc_p_updateMenu;

// Controls
private _list = _display displayCtrl 31801;
private _details = _display displayCtrl 31802;

// Convert player side to text
private _unitSide = switch (playerSide) do {case west: {"cop"}; case civilian: {"civ"}; case independent: {"med"}};

{

	// Init
	_x params ["_license", "_side"];

	// Check for licenses side
	if (_side isEqualTo _unitSide) then {

		// Init
		private _displayName = ["varToStr", _license] call life_fnc_licenseCfg;
		private _isUnlocked = missionNamespace getVariable [_license, false];

		// Populate list
		if ((_isUnlocked) && !(_displayName isEqualTo "")) then {_list lbAdd format ["%1", _displayName]};
	};
} forEach life_licenses;

// Update title text
_details ctrlSetStructuredText parseText "<t size='0.90' align='center'>Current Licenses</t>";
