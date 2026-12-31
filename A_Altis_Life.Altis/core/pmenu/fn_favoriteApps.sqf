#include "..\..\macro.h"
// File: fn_favoriteApps.sqf
// Author: Infamous
// Description: opens a new dialog that allows the player to select their favorite apps.
// recreate the default phone menu, allow players to select 4 fav apps, close once finished, save in namespace for next time.


//if (!isNull (findDisplay 90000)) exitWith {closeDialog 0};

// Create display
disableSerialization;
closeDialog 0;
waitUntil {isNull (findDisplay 2900)};
waitUntil {isNull (findDisplay 90000)};
createDialog "life_smartphone";
waitUntil {!isNull (findDisplay 90000)};
private _display = findDisplay 90000;

// Setup global buttons
private _buttonIndex = 0;
private _allHidden = [];

// Show background
private _globalBackground = _display displayCtrl 90001;
_allHidden pushBack _globalBackground;

// clear previous save
life_phone_buttons_fav = [];
// profileNamespace setVariable ["ASYLUM_favApps", life_phone_buttons_fav];
// saveProfileNamespace;

["Select up to 4 Apps to favorite!", "basic"] spawn life_fnc_handleMessage;

private _globalButtons = [

  // Global buttons
  ["Sync", "icons\phone_sync.paa", "[] call life_fnc_syncData", {true} ,"Update server with your current character data"],
  ["Money", "icons\phone_money.paa", "[] spawn life_fnc_money", {true} ,"Trade your cash on hand"],
  ["Message", "icons\phone_message.paa", "[] spawn life_fnc_cellphone", {true} ,"Send text messages to other players"],
  ["Inventory", "icons\phone_inventory.paa", "[true, true] spawn life_fnc_inventory", {true} ,"View your virtual inventory"]
];

// create a copy of life_phone_buttons and add the global buttons to the end
private _allButtons = + life_phone_buttons;
_allButtons append _globalButtons;

{

	// Init
	_x params ["_text", "_image", "_function", "_condition","_tooltip"];

	// make sure user cannot select an app they dont have access to
	if (call _condition) then {
		// Find button
		private _button = _display displayCtrl (90200 + _buttonIndex);
		_buttonIndex = _buttonIndex + 1;
		_allHidden pushBack _button;

		// Setup animation
		_button ctrlSetFade 1;
		_button ctrlCommit 0;

		// Figure buttons
		_button ctrlSetTooltip _tooltip;

		// set data for use later, add Evh and image
		_button setVariable ["data",_text];
		_button ctrlAddEventHandler ["ButtonClick","_this call life_fnc_setFavApp;"]; // Uncomment
		_button ctrlSetStructuredText parseText format["<t align='center' shadow='0'><img size='2' image='%2' /><br /><t size='0.65'>%1</t></t>", _text, _image];
	};
} forEach _allButtons; // for all buttons

// Setup dynamic buttons
private _buttonIndex = 0;

// Status bar
[_display] spawn life_fnc_p_updateMenu;

{

  // Show buttons
  _x ctrlShow true;
  _x ctrlSetFade 0;
  _X ctrlCommit 0.10;
} forEach _allHidden;

// Calculate talents
[] call life_fnc_calTalents;
