// File: fn_setFavApp.sqf
// Author: Infamous
// Description: does the dirty work for fn_favoriteApps, actually sets the favorite;

//params/vars
params ["_control"];
private _buttonData = _control getVariable "data";

// uppercase everything
_buttonData = toUpper _buttonData;

// vars
private _globalButtons = [

  // Global buttons
  ["Sync", "icons\phone_sync.paa", "[] call life_fnc_syncData", {true} ,"Update server with your current character data"],
  ["Money", "icons\phone_money.paa", "[] spawn life_fnc_money", {true} ,"Trade your cash on hand"],
  ["Message", "icons\phone_message.paa", "[] spawn life_fnc_cellphone", {true} ,"Send text messages to other players"],
  ["Inventory", "icons\phone_inventory.paa", "[true, true] spawn life_fnc_inventory", {true} ,"View your virtual inventory"]
];

private _favApps = + life_phone_buttons_fav;
private _phoneButtons = + life_phone_buttons;
private _apps = count _favApps;

private _allButtons = [];
_allButtons append _phoneButtons;
_allButtons append _globalButtons;
// dunno why >= makes life hard for me and doesnt work
// check to make sure you dont exceed max fav apps
if (_apps > 4 || _apps == 4) exitWith {
	["You cannot favorite more than 4 phone Applications at once!", "basic"] spawn life_fnc_handleMessage;
	closeDialog 0;
};

// get the data from selected app and store it.
{
	_x params ["_text", "_image", "_function", "_condition","_tooltip"];

	private _string = toUpper _text;

	if (_string == _buttonData) then {
		_favApps pushBackUnique _x;
		[format["You've set %1 as a favorite!",_text],"basic"] spawn life_fnc_handleMessage;
	};

} forEach _allButtons;

life_phone_buttons_fav = _favApps;

profileNamespace setVariable ["ASYLUM_favApps", _favApps];
saveProfileNamespace;
