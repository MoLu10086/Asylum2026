#include "..\..\macro.h"
// File: fn_p_openMenu.sqf

if (!isNull (findDisplay 90000)) exitWith {closeDialog 0};
if ((!alive player) || (dialog)) exitWith {}; // Prevent the player from opening this for exploits while dead
if ((player getVariable ["ga_restrained", false]) && (call(life_adminLevel) <= 1)) exitWith {["You cannot access your phone because your hands are restrained", "basic"] spawn life_fnc_handleMessage};

// Create display
disableSerialization;
["life_smartphone"] call life_fnc_createDialog;
waitUntil {!isNull (findDisplay 90000)};
private _display = findDisplay 90000;

// Setup needed vars
private _PhoneButtons = + life_phone_buttons;
private _buttonIndex = 0;
private _allHidden = [];
private _phoneAppsArray = [];

// Show background
private _globalBackground = _display displayCtrl 90001;
_allHidden pushBack _globalBackground;

// Setup global buttons
private _globalButtons = [
  // Global buttons
  ["Sync", "icons\phone_sync.paa", "[] call life_fnc_syncData", {true} ,"Update server with your current character data"],
  ["Money", "icons\phone_money.paa", "[] spawn life_fnc_money", {true} ,"Trade your cash on hand"],
  ["Message", "icons\phone_message.paa", "[] spawn life_fnc_cellphone", {true} ,"Send text messages to other players"],
  ["Inventory", "icons\phone_inventory.paa", "[true, true] spawn life_fnc_inventory", {true} ,"View your virtual inventory"]
];

//_globalButtonsReplace = [];

// check if fav app is replacing a global app, if yes add it to the back off the life_phone_buttons. else nothing,

// if user has saved favorite apps display those at the bottom
private _length = count life_phone_buttons_fav;

if (false) then {

  //vars
  _favApps = life_phone_buttons_fav;
  {
    // params
    _x params ["_text"];
    toUpper _text;
    private _count = 0;

    {
      _x params ["_compareText"];

      // if indexed item is equal to a fav button, delete thee extra
      if (_text == _compareText) then {

        _PhoneButtons deleteAt _count;
      };
      //update the count
      _count = _count + 1;
    } forEach _PhoneButtons; // go through the phone buttons to ensure no duplicates

    {
      _x params ["_text"];
      private _button = _x;
      toUpper _text;
      {

        // params
        _x params ["_compareText"];

        // loop through all apps, add favorited apps to an array
        if (_text == _compareText) then {
          toUpper _compareText ;
          _phoneAppsArray pushBackUnique _compareText;
        };

      } forEach life_phone_buttons_fav;

      // if a global button isnt in the favorite section, add it to the back of all the buttons
      if ((_phoneAppsArray find _text) == -1) then {
        _PhoneButtons pushBackUnique _x;
      };

    } forEach _globalButtons; // loop the "global" buttons

  } forEach life_phone_buttons_fav; // loop through fav buttons

	_globalButtons = + life_phone_buttons_fav; // set global buttons to correct set
};

{

  // Init
  _x params ["_text", "_image", "_function", "_condition","_tooltip"];

  // Find button
  if (call _condition) then {
    private _button = _display displayCtrl (90100 + _buttonIndex);
    _buttonIndex = _buttonIndex + 1;
    _allHidden pushBack _button;

    // Setup animation
    _button ctrlSetFade 1;
    _button ctrlCommit 0;

    // Figure buttons
    _button ctrlSetTooltip _tooltip;
    // _button ctrlAddEventHandler ["ButtonClick", "true"]; // Delete
    _button ctrlAddEventHandler ["ButtonClick", _function]; // Uncomment
    _button ctrlSetStructuredText parseText format["<t align='center' shadow='0'><img size='2' image='%2' /><br /><t size='0.65'>%1</t></t>", _text, _image];
  };
} forEach _globalButtons; // bottom row of buttons




// Setup dynamic buttons
private _buttonIndex = 0;

{

  // Init
  _x params ["_text", "_image", "_function", "_condition", "_tooltip"];

  // Check to add button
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
    // _button ctrlAddEventHandler ["ButtonClick", "closeDialog 0"]; // Delete
    _button ctrlSetStructuredText parseText format["<t align='center' shadow='0'><img size='2' image='%2' /><br /><t size='0.65'>%1</t></t>", _text, _image];
    _button ctrlAddEventHandler ["ButtonClick", _function]; // Uncomment
  };
} forEach _PhoneButtons;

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
