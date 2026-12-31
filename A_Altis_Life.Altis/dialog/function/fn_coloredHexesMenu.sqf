//	File: fn_coloredHexesMenu.sqf
//	Author: Mr. Slick

params [ ["_mode", -1, [0]] ];
if (_mode isEqualTo -1) exitWith {};
if !(call life_subscribed) exitWith {["You must be an active subscriber to use this feature!"] spawn life_fnc_handleMessage};

disableSerialization;

switch (_mode) do {

	// On menu open
	case 0: {
		waitUntil {!isNull (findDisplay 2900)};

		private _display = findDisplay 2900;
		private _dropDownMemberCombo = (_display displayCtrl 2901) controlsGroupCtrl 1100;
		private _dropDownColor = (_display displayCtrl 2901) controlsGroupCtrl 1101;
		private _hexConfig = ["getCfg"] call life_fnc_hexIconCfg;

		// _memberText ctrlSetStructuredText parseText (format ["<t size='0.875' align='center' color='#ff0000'>Your Own Hex Icon: %1</t>"]);
		// _colorText ctrlSetStructuredText parseText (format ["<t size='0.875' align='center' color='#ff0000'>Hexes Color: %1</t>"]);
		{
			_x params ["_xIDX", "_xName", "_xPath", "_xUnlocked"];
			if (_xUnlocked) then {
				private _index = _dropDownMemberCombo lbAdd format ["%1", _xName];
				_dropDownMemberCombo lbSetData [_index, str _x];
				_dropDownMemberCombo lbSetPicture [_index, _xPath];
				_dropDownMemberCombo lbSetPictureColor [_index, [1, 1, 1, 1]];

				if (_xIDX isEqualTo ((profileNameSpace getVariable ["ga_coloredHexesData", []] param [0, []]) param [0, -1]) ) then {
					_dropDownMemberCombo lbSetCurSel _index;
				};
			};
		} forEach _hexConfig;


		{
			_x params ["_colorName", "_colorRGB"];

			private _index = _dropDownColor lbAdd format ["%1", _colorName];
			_dropDownColor lbSetData [_index, str _x];
			_dropDownColor lbSetColor [_index, _colorRGB];

			if (_colorRGB isEqualTo (profileNameSpace getVariable ["ga_coloredHexesData", []] param [1, []]) ) then {
				_dropDownColor lbSetCurSel _index;
			};

		} forEach [
			["Active Elements", [profileNamespace getVariable ["IGUI_TEXT_RGB_R", 1], profileNamespace getVariable ["IGUI_TEXT_RGB_G", 1], profileNamespace getVariable ["IGUI_TEXT_RGB_B", 1], profileNamespace getVariable ["IGUI_TEXT_RGB_A", 0.5]]],
			["Red", [1, 0, 0, 1]],
			["Orange", [1, 0.647, 0, 1]],
			["Yellow", [1, 1, 0, 1]],
			["Chartreuse Green", [0.498, 1, 0, 1]],
			["Green", [0, 0.501, 0, 1]],
			["Spring Green", [0, 1, 0.498, 1]],
			["Cyan", [0, 1, 1, 1]],
			["Azure", [0, 0.498, 1, 1]],
			["Blue", [0, 0, 1, 1]],
			["Violet", [0.93, 0.509, 0.93, 1]],
			["Magenta", [1, 0, 1, 1]],
			["Rose", [1, 0.894, 0.882, 1]],
			["Black", [0, 0, 0, 1]],
			["White", [1, 1, 1, 1]]
		];
	};

	// On button chosen for ONLY color
	case 1: {
		waitUntil {!isNull (findDisplay 2900)};

		private _display = findDisplay 2900;
		private _dropDownColor = (_display displayCtrl 2901) controlsGroupCtrl 1101;
		private _hexConfig = ["getCfg"] call life_fnc_hexIconCfg;

		private _chosenHexColor = parseSimpleArray (_dropDownColor lbData (lbCurSel _dropDownColor));

		if (_chosenHexColor isEqualTo []) exitWith {};

		_chosenHexColor params ["_colorName", "_colorRGB"];

		profileNamespace setVariable ["ga_coloredHexesData", [((profileNamespace getVariable ["ga_coloredHexesData", [[-1, ""], [0, 0, 0, 1]]]) param [0, [-1, ""]]), _colorRGB]];
	};

	// On button chosen for ONLY hex image
	case 2: {

		waitUntil {!isNull (findDisplay 2900)};

		private _display = findDisplay 2900;
		private _dropDownMemberCombo = (_display displayCtrl 2901) controlsGroupCtrl 1100;
		private _hexConfig = ["getCfg"] call life_fnc_hexIconCfg;

		private _chosenMemberPic = parseSimpleArray (_dropDownMemberCombo lbData (lbCurSel _dropDownMemberCombo));

		if (_chosenMemberPic isEqualTo []) exitWith {};

		_chosenMemberPic params ["_memberIDX", "_memberHexName", "_memberPath", "_memberUnlocked"];

		if !(_memberUnlocked) exitWith {};

		// If we checked in past 10 seconds, exit out
		if !((time - 10) > life_lastHexChange) exitWith {["You can only set your hex icon every 10 seconds!"] spawn life_fnc_handleMessage};

		private _dialogQuestion = [
			format ["Do you want to set your public group hex icon as %1? This only shows on civilian and can only be changed every 10 seconds.", _memberHexName],
			"Group Hex Icon",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;
		if !(_dialogQuestion) exitWith {};

		life_lastHexChange = time;

		profileNamespace setVariable ["ga_coloredHexesData", [[_memberIDX, _memberPath], ((profileNamespace getVariable ["ga_coloredHexesData", [[-1, ""], [0, 0, 0, 1]]]) param [1, [0, 0, 0, 1]])]];

		if (playerSide isEqualTo civilian) then {
			player setVariable ["ga_coloredHexesData", _memberPath, true];
		};

		[format ["Group hex icon saved!"], "basic"] spawn life_fnc_handleMessage;
	};
};
