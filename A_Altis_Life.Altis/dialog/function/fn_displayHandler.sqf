// File: fn_displayHandler.sqf
// Author: Tonic
// Description: Master display handler

private _handled = false;

params [
  "_control",
  "_code",
  "_shift",
  "_ctrlKey",
  "_alt"
];

// Esc Key Handler
if (_code == 1) then {_handled = true;};

_handled;
