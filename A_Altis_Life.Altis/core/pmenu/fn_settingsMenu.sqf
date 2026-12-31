#include "..\..\macro.h"
// File: fn_settingsMenu.sqf
// Author: WitZ
// Description: Create settings menu.
disableSerialization;

createDialog "ClientSettings";
waitUntil{!isNull (findDisplay 2900)};
private _asy_display = findDisplay 2900;

[_asy_display] spawn life_fnc_p_updateMenu;

private _settingsGroup = _asy_display displayCtrl 2901;
private _fixUniform = _asy_display displayCtrl 2902;
private _favApp = _asy_display displayCtrl 2903;

private _subscriber = call life_subscribed;

// Control group controls
/*
private _allGroupControls = [];

{

	// Check if control is in control group
	if ((ctrlParentControlsGroup _x) isEqualTo _settingsGroup) then {

		// Init
		(ctrlPosition _x) params ["_placeX", "_placeY", "_width", "_height"];
		private _controlIDC = ctrlIDC _x;
		private _control = _x;

		// Add to list
		_allGroupControls pushBack _x;

		private _previousControl = _allGroupControls param [(_allGroupControls findIf {_x isEqualTo _control}) - 1, controlNull];
		private _previousControlPosition = if !(isNull _previousControl) then {ctrlPosition _previousControl} else {ctrlPosition _control};

		private _spacing = switch (true) do {
			case (isNull _previousControl): {0};
			case ("Start" in ctrlClassName _x): {0.055};
			case ("Start" in ctrlClassName _previousControl): {0.03125};
			case ("Header" in ctrlClassName _x): {0.055};
			case ("Start" in ctrlClassName _x): {0.055};
			case ("Label" in ctrlClassName _x): {0.055};
			case ("_Slider" in ctrlClassName _x): {0};
			case ("_Filter" in ctrlClassName _x): {0};
			case ("MarkerClass" in ctrlClassName _x): {0.055};
			case ("End" in ctrlClassName _x): {0.0575};
			case ("MiscClass" in ctrlClassName _x): {0.055};
			default {0};
		};

		// Update control
		switch (ctrlType _x) do {

				// Text
				case 0: {

					// Dynamic width
					_x ctrlSetPosition [_placeX, (_previousControlPosition select 1) + _spacing, (ctrlPosition _settingsGroup) select 2, _height];

					// Header style red (default: black)
					if ((((ctrlClassName _x) find "Header") >= 0) && (true)) then {_x ctrlSetBackgroundColor [1,0,0,0.25]};
				};

				// Slider
				case 43: {

					// Specific
					private _position = switch (true) do {

						// View distance
						case (_controlIDC <= 1006): {[_placeX, (_previousControlPosition select 1) + _spacing, ((ctrlPosition _settingsGroup) select 2) - (_placeX + (((ctrlPosition _settingsGroup) select 2) * 0.263)), _height]};

						// Earplugs
						case (_controlIDC isEqualTo 1008): {[_placeX, (_previousControlPosition select 1) + _spacing, ((ctrlPosition _settingsGroup) select 2) - (_placeX + (((ctrlPosition _settingsGroup) select 2) * 0.202)), _height]};

						// Markers
						case (_controlIDC >= 2000): {[_placeX, (_previousControlPosition select 1) + _spacing, ((ctrlPosition _settingsGroup) select 2) - _placeX, _height]};

						// Keep same
						default {[_placeX, (_previousControlPosition select 1) + _spacing, _width, _height]};
					};

					// Update position
					_x ctrlSetPosition _position;
				};

				// Check
				case 7: {

					// Dynamic width
					_x ctrlSetPosition [_placeX, (_previousControlPosition select 1) + _spacing, ((ctrlPosition _settingsGroup) select 2) - _placeX, _height];
				};

				// Combo box
				case 4: {

					// Dynamic width
					_x ctrlSetPosition [_placeX, (_previousControlPosition select 1) + _spacing, ((ctrlPosition _settingsGroup) select 2) - _placeX, _height];
				};

				default {};
		};

		// Complete
		_x ctrlCommit 0;
	};
} forEach (allControls _asy_display);
*/

// Create the settings menu
// IDX 0: Type setting class
// IDX 1: Classname, defined in common.hpp
// IDX 2: IDD
// IDX 3: Text
// IDX 4: Tooltip
// IDX 5: EVH code
private _cops = 0;
{
	// Must match life_fnc_policeRequired, SRT included, or the count misreports what gates crimes.
	if ((side _x isEqualTo west) && !(_x getVariable ["ga_isSheriff", false]) && !(_x getvariable ["ga_SRTActive",false])) then {
			private _toAdd = switch (_x getVariable ["ga_copLevel", 0]) do {
			case 1: {0.5};
			default {1};
		};

		_cops = _cops + _toAdd;
	};
} forEach allPlayers;

private _settingsArray = [
	["HEADER", "Life_RscTextCentered", -1, "Information", ""],
	["TEXT", "Life_RscText", -1, format["Cop count: %1", _cops], ""],
	["HEADER", "Life_RscTextCentered", -1, "View Distances", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["SLIDER_DISTANCE", "Life_PhoneSliderSettings", 1002, "Foot", "View distance while on foot"],
	["SLIDER_DISTANCE", "Life_PhoneSliderSettings", 1004, "Car", "View distance while in a land vehicle"],
	["SLIDER_DISTANCE", "Life_PhoneSliderSettings", 1041, "Air", "View distance while in a air vehicle"],
	["SPACEREND", "Life_RscText", -1, "", ""],

	["HEADER", "Life_RscTextCentered", -1, "Earplug Volume", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["SLIDER_VOLUME", "Life_PhoneSliderSettings", 1008, "", "Earplug volume"],
	["SPACEREND", "Life_RscText", -1, "", ""],


	["HEADER", "Life_RscTextCentered", -1, "Night Brightness", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["SLIDER_VOLUME", "Life_PhoneSliderSettings", 1043, "", "Night brightness"],
	["SPACEREND", "Life_RscText", -1, "", ""],

	["HEADER", "Life_RscTextCentered", -1, "Toggle Settings", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1009, "Phone Ringer:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1010, "Sidechat:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1011, "Player Tags:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1012, "Environment Sounds:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1016, "DisableScroll Options:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1018, "Colored Group Hexes:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1019, "Show Player Titles:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1017, "Additional Earplug Level:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1020, "Ignore Incoming Calls:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1021, "Ignore Gang Invites:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1022, "Enable Ambient Life:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1023, "Enable Custom Hexes:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1025, "Enable Dom HUD:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1027, "Enable Dom HUD Flag Icons:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1029, "Enable Dom Flag Icons:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1031, "Enable Asylum Plus Icon:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1033, "Enable kill notifications:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1034, "Enable Group Hud:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1035, "Enable Interactive Lockpicking:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1036, "Enable Compass HUD:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1037, "Auto Vehicle Chat Channel:", ""],
	["CHECKBOX", "Life_PhoneCheckboxSettings", 1038, "Spawn With NVGs:", ""],
	["SPACEREND", "Life_RscText", -1, "", ""],

	["HEADER", "Life_RscTextCentered", -1, "Miscellaneous", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["COMBO", "Life_PhoneRscCombo", 1100, "Hex Icon", "Change your group hex icon"],
	["COMBO", "Life_PhoneRscCombo", 1101, "Colored Hexes", "Change your group hexes color"],
	["COMBO", "Life_PhoneRscCombo", 1102, "Spray Image", "Change your spray can image"],
	["COMBO", "Life_PhoneRscCombo", 1103, "Title Color", "Change your titles color"],
	["SPACEREND", "Life_RscText", -1, "", ""],

	["HEADER", "Life_RscTextCentered", -1, "Marker Transparency", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2001, "Town Shops", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorGreen','ColorWhite'],'Marker_Town'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2002, "Cop Markers", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorWEST'],'Marker_Cop'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2003, "Race Starts", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorBrown'],'Marker_Race'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2004, "Illegal Jobs", "Slide to change opacity of specified marker", "[8, _this select 1, ['ColorRed'], 'Marker_Illegal'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2005, "Rebel/Cartel", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorEAST'],'Marker_Reb'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2006, "Car Shops", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorBlue'],'Marker_DMV'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2007, "Gas Stations", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorGUER'],'Marker_Gas'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2008, "Legal Jobs", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorYellow','ColorCIV'],'Marker_Legal'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2009, "DP Missions", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorKhaki'],'Marker_DPs'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2010, "Turf Markers", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorUNKNOWN'],'Marker_Turfs'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2011, "Garages", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorOrange'],'Marker_Garage'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2012, "Houses", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorBlue'],'Marker_PlayerHouse'] call life_fnc_s_onSliderChange;"],
	["SLIDER_MARKER", "Life_PhoneSliderSettings", 2013, "Misc", "Slide to change opacity of specified marker", "[8,_this select 1,['ColorBlack'],'Marker_Misc'] call life_fnc_s_onSliderChange;"],
	["SPACEREND", "Life_RscText", -1, "", ""],

	["HEADER", "Life_RscTextCentered", -1, "Casino", ""],
	["SPACER", "Life_RscText", -1, "", ""],
	["BUTTON", "Life_RscButtonMenu", 1200, "Casino Ban", "Permanently block yourself from the casino app -- an admin must undo it"],
	["SPACEREND", "Life_RscText", -1, "", ""]
];

private _settingsGroupWidth = (ctrlPosition _settingsGroup) select 2;
private _spacing = 0;
private _allGroupControls = [];

{
	_x params ["_type", "_class", "_idc","_text", "_toolTipText", "_evhCode"];

	private _xPos = 0;
	private _width = _settingsGroupWidth;
	private _height = 0.0500;
	private _colorBackground = [0, 0, 0, 0.50];

	private _addSpacing = 0;

	switch (_type) do {
		case "HEADER": {
			_addSpacing = 0.005;
			_colorBackground = [1,0,0,0.25];
		};

		case "SPACER": {
			_height = 0.0250;
			_addSpacing = 0.005;
		};

		case "TEXT": {
			_height = 0.04;
			_addSpacing = 0.005;
		};

		case "SPACEREND": {
			_height = 0.0250;
			_addSpacing = 0.02;
		};

		case "SLIDER_DISTANCE": {
			private _ctrlLeftText = _asy_display ctrlCreate ["Life_RscText", -1, _settingsGroup];
			_ctrlLeftText ctrlSetPosition [0, _spacing, _width, _height];
			_ctrlLeftText ctrlSetText _text;
			_ctrlLeftText ctrlSetFontHeight 0.032;
			_ctrlLeftText ctrlSetBackgroundColor _colorBackground;
			_ctrlLeftText ctrlCommit 0;

			private _ctrlRightText = _asy_display ctrlCreate ["Life_RscTextRight", _idc - 1, _settingsGroup];
			_ctrlRightText ctrlSetPosition [0, _spacing, _width, _height];
			_ctrlRightText ctrlSetText "12,000m";
			_ctrlRightText ctrlSetFontHeight 0.032;
			_ctrlRightText ctrlCommit 0;

			_xPos = 0.050;
			_width = _settingsGroupWidth - ((_xPos + _settingsGroupWidth * 0.210));
			_addSpacing = 0.005;
		};

		case "SLIDER_VOLUME": {
			private _ctrlRightText = _asy_display ctrlCreate ["Life_RscTextRight", _idc - 1, _settingsGroup];
			_ctrlRightText ctrlSetPosition [0, _spacing, _width, _height];
			_ctrlRightText ctrlSetText "[100%]";
			_ctrlRightText ctrlSetFontHeight 0.032;
			_ctrlRightText ctrlSetBackgroundColor _colorBackground;
			_ctrlRightText ctrlCommit 0;

			_width = _settingsGroupWidth - ((_xPos + _settingsGroupWidth * 0.180));
			_addSpacing = 0.005;
		};

		case "CHECKBOX": {
			private _ctrlLeftText = _asy_display ctrlCreate ["Life_RscText", -1, _settingsGroup];
			_ctrlLeftText ctrlSetPosition [0, _spacing, _width, _height];
			_ctrlLeftText ctrlSetText _text;
			_ctrlLeftText ctrlSetFontHeight 0.032;
			_ctrlLeftText ctrlSetBackgroundColor _colorBackground;
			_ctrlLeftText ctrlCommit 0;

			_xPos = _settingsGroupWidth - 0.075;
			_width =  _settingsGroupWidth - _xPos;
			_addSpacing = 0.005;
		};

		case "COMBO": {
			private _ctrlLeftText = _asy_display ctrlCreate ["Life_RscText", -1, _settingsGroup];
			_ctrlLeftText ctrlSetPosition [0, _spacing, _width, _height];
			_ctrlLeftText ctrlSetText _text;
			_ctrlLeftText ctrlSetFontHeight 0.032;
			_ctrlLeftText ctrlSetBackgroundColor _colorBackground;
			_ctrlLeftText ctrlCommit 0;

			_xPos = 0.15;
			_width = _settingsGroupWidth - (_xPos + 0.010);
			_addSpacing = 0.005;
		};

		case "SLIDER_MARKER": {
			private _ctrlLeftText = _asy_display ctrlCreate ["Life_RscText", -1, _settingsGroup];
			_ctrlLeftText ctrlSetPosition [0, _spacing, _width, _height];
			_ctrlLeftText ctrlSetText _text;
			_ctrlLeftText ctrlSetFontHeight 0.032;
			_ctrlLeftText ctrlSetBackgroundColor _colorBackground;
			_ctrlLeftText ctrlCommit 0;

			_xPos = 0.1275;
			_width = _settingsGroupWidth - (_xPos + 0.010);
			_addSpacing = 0.005;
		};
	};

	private _ctrl = _asy_display ctrlCreate [_class, _idc, _settingsGroup];

	_ctrl ctrlSetPosition [_xPos, _spacing, _width, _height];

	if (_type in ["HEADER", "SPACER", "SPACEREND", "TEXT"]) then {
		_ctrl ctrlSetBackgroundColor _colorBackground;
	};

	if (_type in ["HEADER"]) then {
		_ctrl ctrlSetText _text;
	};

	if (_type in ["TEXT"]) then {
		_ctrl ctrlSetText _text;
		_ctrl ctrlSetFontHeight 0.032;
	};

	if (_type in ["HEADER", "SPACER", "SPACEREND"]) then {
		_ctrl ctrlSetFontHeight 0.032;
	};

	if (_type in ["SLIDER_DISTANCE","SLIDER_VOLUME","SLIDER_MARKER","COMBO"]) then {
		_ctrl ctrlSetTooltip _toolTipText;
	};

	if (_type isEqualTo "SLIDER_MARKER") then {
		_ctrl ctrlAddEventHandler ["SliderPosChanged", _evhCode];
	};

	_ctrl ctrlCommit 0;

	_spacing = _spacing + _height + _addSpacing;
	_allGroupControls pushBack _ctrl;
} forEach _settingsArray;

_fixUniform ctrlSetText "Fix Uniform";
_fixUniform ctrlAddEventHandler ["ButtonClick", "[player, _this select 0] spawn life_fnc_fixUniform"];

private _casinoBanBtn = _settingsGroup controlsGroupCtrl 1200;
_casinoBanBtn ctrlSetTooltip "Permanently block yourself from the casino app -- an admin must undo it";
_casinoBanBtn ctrlSetText (if (player getVariable ["ga_casinoBanned", false]) then { "Casino Ban (active)" } else { "Casino Ban" });
_casinoBanBtn ctrlEnable !(player getVariable ["ga_casinoBanned", false]);
_casinoBanBtn ctrlAddEventHandler ["ButtonClick", { [] spawn life_fnc_casinoBanConfirm; }];

//_favApp ctrlSetText "Select Favorite Apps";
//_favApp ctrlAddEventHandler ["ButtonClick", "(_this select 0) spawn life_fnc_favoriteApps; closeDialog 0;"];

if (time < life_uniformCooldown) then {

	_fixUniform ctrlEnable false;

	[_fixUniform] spawn{
		if !(params [["_button", controlNull]]) exitWith {};

		while {!isNull _button} do {

			private _timeRemaining = toArray ([ceil (life_uniformCooldown - time), "MM:SS"] call BIS_fnc_secondsToString);
			if ((_timeRemaining select 0) in [48]) then {_timeRemaining deleteAt 0};
			private _timeRemaining = toString _timeRemaining;

			_button ctrlSetText format["Fix Uniform [%1]", _timeRemaining];

			uiSleep 1;
		};

		_button ctrlSetText "Fix Uniform";
		_button ctrlEnable true;
	};
};

// Hide toggles if dom is inactive
/*
if !(call life_fnc_isDominationActive) then {

	private _domHudToggleLabel = _allGroupControls select (_allGroupControls findIf {(ctrlIDC _x) isEqualTo 1024});
	private _domHudCheckBox = _allGroupControls select (_allGroupControls findIf {(ctrlIDC _x) isEqualTo 1025});
	private _domHudIconsToggleLabel = _allGroupControls select (_allGroupControls findIf {(ctrlIDC _x) isEqualTo 1026});
	private _domHudIconsCheckBox = _allGroupControls select (_allGroupControls findIf {(ctrlIDC _x) isEqualTo 1027});
	private _domFlagIconsToggleLabel = _allGroupControls select (_allGroupControls findIf {(ctrlIDC _x) isEqualTo 1028});
	private _domFlagIconsCheckBox = _allGroupControls select (_allGroupControls findIf {(ctrlIDC _x) isEqualTo 1029});

	{_x ctrlShow false} forEach [_domHudToggleLabel, _domHudCheckBox, _domHudIconsToggleLabel, _domHudIconsCheckBox, _domFlagIconsToggleLabel, _domFlagIconsCheckBox];

	{
		if ((ctrlIDC _x) in [1024, 1025, 1026, 1027, 1028, 1029]) then {
			_allGroupControls deleteAt _forEachIndex;
		};
	} forEach _allGroupControls;

	{
		(ctrlPosition _x) params ["_placeX", "_placeY", "_width", "_height"];
		_x ctrlSetPosition [_placeX, _placeY - 0.055, _width, _height];
		_x ctrlCommit 0;
	} forEach _allGroupControls;
};
*/

// See core\configuration.sqf for the AsylumClientSettings index list
private _clientSettings = profileNamespace getVariable ["AsylumClientSettings", life_clientDefaultSettings];

{

	_x params ["_controlIDC", "_viewDistance", "_updateMode"];

	(_asy_display displayCtrl (_controlIDC + 1)) sliderSetSpeed [100, 100, 100];

	slidersetRange [_controlIDC + 1, 100, 12000];
	sliderSetPosition [_controlIDC + 1, _viewDistance];
	ctrlSetText [_controlIDC, format["%1m", [_viewDistance] call life_fnc_numberText]];

	(_asy_display displayCtrl (_controlIDC + 1)) ctrlAddEventHandler ["SliderPosChanged", format["[%1, _this select 1] call life_fnc_s_onSliderChange", _forEachIndex]];
} forEach [[1001, tawvd_foot], [1003, tawvd_car], [1040, tawvd_air]];

// Update earplug settings
slidersetRange [1008, 0.01, 1];
sliderSetPosition [1008, life_volume];
(_asy_display displayCtrl 1008) sliderSetSpeed [0.01, 0.01, 0.01];
ctrlSetText [1007, format["[%1%2]", round (life_volume * 100), "%"]];
(_asy_display displayCtrl 1008) ctrlAddEventHandler ["SliderPosChanged", "[7, _this select 1] call life_fnc_s_onSliderChange"];

// Update night brightness settings
slidersetRange [1043, 0.01, 1];
sliderSetPosition [1043, life_nightBrightness];
(_asy_display displayCtrl 1043) sliderSetSpeed [0.01, 0.01, 0.01];
ctrlSetText [1042, format["[%1%2]", round (life_nightBrightness * 100), "%"]];
(_asy_display displayCtrl 1043) ctrlAddEventHandler ["SliderPosChanged", "[9, _this select 1] call life_fnc_s_onSliderChange"];

// Toggle controls
private _ringerToggle = _settingsGroup controlsGroupCtrl 1009;
private _sidechatToggle = _settingsGroup controlsGroupCtrl 1010;
private _playerTagsToggle = _settingsGroup controlsGroupCtrl 1011;
private _envSoundsToggle = _settingsGroup controlsGroupCtrl 1012;
private _scrollOptsToggle = _settingsGroup controlsGroupCtrl 1016;
private _earplugsVolumeToggle = _settingsGroup controlsGroupCtrl 1017;
private _grpHexToggle = _settingsGroup controlsGroupCtrl 1018;
private _titlesToggle = _settingsGroup controlsGroupCtrl 1019;
private _ignoreCallToggle = _settingsGroup controlsGroupCtrl 1020;
private _ignoreGangInvToggle = _settingsGroup controlsGroupCtrl 1021;
private _enableAmbientLifeToggle = _settingsGroup controlsGroupCtrl 1022;
private _enableCustomHexesToggle = _settingsGroup controlsGroupCtrl 1023;
private _enableDomHudToggle = _settingsGroup controlsGroupCtrl 1025;
private _enableDomHudIconsToggle = _settingsGroup controlsGroupCtrl 1027;
private _enableFlagIconsToggle = _settingsGroup controlsGroupCtrl 1029;
private _enablePlusIconToggle = _settingsGroup controlsGroupCtrl 1031;
private _enableKillNotificationToggle = _settingsGroup controlsGroupCtrl 1033;
private _enableGroupHudToggle = _settingsGroup controlsGroupCtrl 1034;
private _enableInteractiveLockpickingToggle = _settingsGroup controlsGroupCtrl 1035;
private _enableCompassHud = _settingsGroup controlsGroupCtrl 1036;
private _vehicleChatSwitchToggle = _settingsGroup controlsGroupCtrl 1037;
private _civSpawnNvgBinoToggle = _settingsGroup controlsGroupCtrl 1038;

private _hexIconCombo = _settingsGroup controlsGroupCtrl 1100;
private _coloredHexesCombo = _settingsGroup controlsGroupCtrl 1101;
private _sprayImageCombo = _settingsGroup controlsGroupCtrl 1102;
private _titleColorCombo = _settingsGroup controlsGroupCtrl 1103;

{
	private _xControl = _x;
	if (_subscriber) then {
		switch (_xControl) do {
			case (_hexIconCombo): {
				[0] call life_fnc_coloredHexesMenu;
			};
			case (_coloredHexesCombo): {};
			case (_sprayImageCombo): {
				[0] call life_fnc_sprayPaintMenu;
			};
			case (_titleColorCombo): {
				[0] call life_fnc_titleColorMenu;
			};
		};
		_xControl ctrlSetEventHandler ["LBSelChanged", format ["[%1, _this select 0, _this select 1] call %2", _forEachIndex, life_fnc_s_onComboChange]];
	} else {
		_xControl ctrlEnable false;
	};
} forEach [_hexIconCombo, _coloredHexesCombo, _sprayImageCombo, _titleColorCombo];


// Toggle settings
{(_x select 0) ctrlSetChecked (_clientSettings select (_x select 1))} forEach [

	[_ringerToggle, 5],
	[_envSoundsToggle, 6],
	[_scrollOptsToggle, 7],
	[_grpHexToggle, 8],
	[_titlesToggle, 9],
	[_earplugsVolumeToggle, 10],
	[_ignoreCallToggle, 11],
	[_ignoreGangInvToggle, 12],
	[_enableAmbientLifeToggle, 13],
	[_enableCustomHexesToggle, 14],
	[_enableDomHudToggle, 15],
	[_enableDomHudIconsToggle, 16],
	[_enableFlagIconsToggle, 17],
	[_enablePlusIconToggle, 18],
	[_enableKillNotificationToggle, 19],
	[_enableGroupHudToggle, 21],
	[_enableInteractiveLockpickingToggle, 22],
	[_enableCompassHud, 23],
	[_vehicleChatSwitchToggle, 24],
	[_civSpawnNvgBinoToggle, 25]

];

// Toggle settings
{(_x select 0) ctrlSetChecked (_x select 1)} forEach [

	[_sidechatToggle, life_sidechat],
	[_playerTagsToggle, life_playerTags]
];

// Eventhandlers
{(_x select 0) ctrlAddEventHandler ["CheckBoxesSelChanged", _x select 1]} forEach [


	[_ringerToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_isRingEnabled = (_currentState isEqualTo 1);
	}],


	[_sidechatToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		// Spam check
		if ((time - life_last_sold) < 5) exitWith {

			_control ctrlSetChecked life_sidechat;
			["You have just changed this setting. Please try again in a moment!", "basic"] spawn life_fnc_handleMessage;
		};

		life_sidechat = ((_this select 2) isEqualTo 1);
		[life_sidechat] call life_fnc_manageSidechat;

		// Spam protection
		life_last_sold = time;
	}],


	[_playerTagsToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_playerTags = ((_this select 2) isEqualTo 1);

		// Toggle player tags
		if (life_playerTags) then {

			// Add tags
			LIFE_ID_PlayerTags = addMissionEventHandler ["EachFrame", {call life_fnc_playerTags}]; // Uncomment
		} else {

			// Remove tags
			removeMissionEventHandler ["EachFrame", LIFE_ID_PlayerTags]; // Uncomment
		};
	}],

	/////////////////////////////////////////////////////////////////////////////////

	[_envSoundsToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		// Update
		life_envSounds = (_currentState isEqualTo 1);
		enableEnvironment [life_ambientLifeEnabled, life_envSounds];
	}],

	/////////////////////////////////////////////////////////////////////////////////

	[_scrollOptsToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_scrollDisabled = false;
		/*
		// disable turning off interaction menu for now, show both scroll options and interaction. Will change later when more actions are added to the config.
		//if (ASY_Server isEqualTo 2) then {[] spawn life_fnc_dominationSetupActions} else {[] spawn life_fnc_setupActions};
		if !(life_scrollDisabled) then {
			life_scrollDisabled = true;
		} else {
			life_scrollDisabled = false;
		};
		*/
	}],

	/////////////////////////////////////////////////////////////////////////////////

	[_grpHexToggle, {
		params ["_control", "_selectedIndex", "_currentState"];
		life_hexMode = _currentState isEqualTo 1;
		if (life_hexMode) then {
			[] spawn life_fnc_coloredHexes;
		};
	}],

	/////////////////////////////////////////////////////////////////////////////////

	[_titlesToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		// Update
		life_showTitle = (_currentState isEqualTo 1);
		life_tag_cache = [];
	}],

	/////////////////////////////////////////////////////////////////////////////////

	[_earplugsVolumeToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_earplugsToggle = _currentState isEqualTo 1;
	}],

	/////////////////////////////////////////////////////////////////////////////////

	[_ignoreCallToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_incomingCallsIgnored = _currentState isEqualTo 1;
	}],

	[_ignoreGangInvToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_gangInvitesIgnored = _currentState isEqualTo 1;
	}],

	[_enableAmbientLifeToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_ambientLifeEnabled = (_currentState isEqualTo 1);
		enableEnvironment [life_ambientLifeEnabled, life_envSounds];
	}],

	[_enableCustomHexesToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_isCustomHexesEnabled = _currentState isEqualTo 1;
	}],

	[_enableDomHudToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableDomHUD = _currentState isEqualTo 1;

		// if (life_enableDomHUD) then {
		// 	[] call life_fnc_initDomHUD;
		// } else {
		// 	[] call life_fnc_closeDomHUD;
		// };

	}],

	[_enableDomHudIconsToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableDomHUDIcons = _currentState isEqualTo 1;
	}],

	[_enableFlagIconsToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableFlagIcons = _currentState isEqualTo 1;
	}],

	[_enablePlusIconToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableAsylumPlusIcon = _currentState isEqualTo 1;
		player setVariable ["ga_ShowAsylumPlusIcon", life_enableAsylumPlusIcon, true];
	}],

	[_enableKillNotificationToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableKillNotifications = _currentState isEqualTo 1;
		player setVariable ["ga_ShowAsylumPlusIcon", life_enableKillNotifications, true];
	}],
	[_enableGroupHudToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableGroupHud = _currentState isEqualTo 1;
		player setVariable ["ga_ShowGroupHud", life_enableGroupHud, true];
	}],

	[_enableInteractiveLockpickingToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_enableInteractiveLockpicking = _currentState isEqualTo 1;
	}],

	[_enableCompassHud, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_compassHudToggle = _currentState isEqualTo 1;
		if (life_compassHudToggle) then {
			[] spawn life_fnc_compassDisplay;
		};
	}],

	[_vehicleChatSwitchToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_vehicleChatSwitch = _currentState isEqualTo 1;
	}],

	[_civSpawnNvgBinoToggle, {
		params ["_control", "_selectedIndex", "_currentState"];

		life_civSpawnNvgBino = _currentState isEqualTo 1;
	}]

];

{

	// Init
	_x params ["_controlIDC", "_value"];

	// Settings
	slidersetRange [_controlIDC, 0, 1];
	sliderSetSpeed [_controlIDC, 0.01, 0.01];
	sliderSetPosition [_controlIDC, _value];
} forEach [

	// Marker settings
	[2001, Marker_Town],
	[2002, Marker_Cop],
	[2003, Marker_Race],
	[2004, Marker_Illegal],
	[2005, Marker_Reb],
	[2006, Marker_DMV],
	[2007, Marker_Gas],
	[2008, Marker_Legal],
	[2009, Marker_DPs],
	[2010, Marker_Turfs],
	[2011, Marker_Garage],
	[2012, Marker_PlayerHouse],
	[2013, Marker_Misc]
];

// Update settings
waitUntil {isNull _asy_display};
profileNamespace setVariable ["AsylumClientSettings", [life_wallpaper, tawvd_foot, tawvd_car, tawvd_air, life_volume, life_isRingEnabled, life_envSounds, life_scrollDisabled, life_hexMode, life_showTitle, life_earplugsToggle, life_incomingCallsIgnored, life_gangInvitesIgnored, life_ambientLifeEnabled, life_isCustomHexesEnabled, life_enableDomHUD, life_enableDomHUDIcons, life_enableFlagIcons, life_enableAsylumPlusIcon, life_enableKillNotifications, life_nightBrightness, life_enableGroupHud, life_enableInteractiveLockpicking, life_compassHudToggle, life_vehicleChatSwitch, life_civSpawnNvgBino]];