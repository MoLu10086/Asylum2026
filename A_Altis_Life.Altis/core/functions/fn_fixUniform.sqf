/// File: fn_fixUniform.sqf
/// Author: Pizza Man
/// Description: Fixes missing uniform and vest in multiplayer


// Init parameters
params[["_unit", player], ["_button", controlNull]];
if ((isNull _unit) || (!alive _unit)) exitWith {};

// Check if uniform fix was not scripted
if (isNil "life_uniformCooldown") then {life_uniformCooldown = 0};
if ((!isNull _button) && (life_uniformCooldown > time)) exitWith {};
if (!isNull _button) then {_button ctrlEnable false};

// Update cooldown
private _cooldown = 150;
life_uniformCooldown = time + _cooldown;

// Find all containter items
private _containerItems = {

  // Init
  params[["_unit", objNull], ["_containerItems", []], ["_container", objNull]];
  if ((isNull _unit) || (!alive _unit)) exitWith {};

  // Setup return
  private _magazinesAmmo = magazinesAmmoCargo _container;
  private _items = [];

  {

    // Init
    _x params["_item"];

    // Sort items and magazines
    if (_item in (magazines _unit)) then {

      // Find magazine
      private _index = _magazinesAmmo findIf {(_x select 0) isEqualTo _item};

      // Check if magazine was found
      if !(_index isEqualTo -1) then {

        // Add magazine
        _items pushBack (_magazinesAmmo select _index);
        _magazinesAmmo deleteAt _index;
      };

    } else {

      // Add simple item
      _items pushBack _item;
    };
  } forEach _containerItems;

  // Exit
  _items
};

// Get units current gear
private _vest = vest _unit;
private _uniform = uniform _unit;
private _vestItems = [_unit, vestItems _unit, vestContainer _unit] call _containerItems;
private _uniformItems = [_unit, uniformItems _unit, uniformContainer _unit] call _containerItems;

// Check again
if ((isNull _unit) || (!alive _unit)) exitWith {};

// Reset
removeUniform _unit;
removeVest _unit;

// Return vest (1st)
_unit addVest _vest;

{

  // Add back in same order as taken
  if (_x isEqualType []) then {

    // Add magazine with same ammo
    (vestContainer _unit) addMagazineAmmoCargo [_x select 0, 1, _x select 1];
  } else {

    // Add simple item
    _unit addItemToVest _x;
  };
} forEach _vestItems;

// Return uniform (2nd)
_unit forceAddUniform _uniform;

{

  // Add back in same order as taken
  if (_x isEqualType []) then {

    // Add magazine with same ammo
    (uniformContainer _unit) addMagazineAmmoCargo [_x select 0, 1, _x select 1];
  } else {

    // Add simple item
    _unit addItemToUniform _x;
  };
} forEach _uniformItems;

// Update textures
[] spawn{
  uiSleep 0.5;
  [uniform player, "setUniform", ""] call life_fnc_clothingTextures;
  [backpack player, "setBackpack", ""] call life_fnc_clothingTextures;
};
