// File: fn_recipeDiscount.sqf
// Author: friedrice
// Description: Returns the crafting recipe for a class with every active discount already applied, so the factory UI and the craft action always match what the player is charged.
//
// Discounts stack multiplicatively and each one rounds up as it is applied, so the order below is
// deliberate - do not reorder. A single combined multiplier would round up once and come out cheaper.

params [
	["_className", "", [""]]
];

private _recipe = [_className] call life_fnc_recipeDetail;
if (_recipe isEqualTo []) exitWith {[]};

// Panagia turf - 25% off every material and the cash cost
if ("panagia" in ([] call life_fnc_getOwnedTurfs)) then {
	{
		_x set [1, ceil ((_x select 1) * 0.75)];
	} forEach _recipe;
};

// Lifetime quest 491 (Black Market - Armor) / 492 (Black Market - 7.62)
// 10% off every material and the cash cost. The two are mutually exclusive by class.
private _isArmor = _className in ["B_MRAP_01_F", "O_MRAP_02_F"];
private _isFirearm = (([_className] call BIS_fnc_itemType) param [1, "Gun"]) in ["AssaultRifle", "Handgun", "Launcher", "MachineGun", "Shotgun", "SubmachineGun", "SniperRifle", "Rifle"];

if (((491 in life_completedLifetimeQuests) && _isArmor) || ((492 in life_completedLifetimeQuests) && _isFirearm)) then {
	{
		_x set [1, ceil ((_x select 1) * 0.90)];
	} forEach _recipe;
};

// Lifetime quest 490 (Black Market - Air) - 10% off the cash cost only
if ((490 in life_completedLifetimeQuests) && (_className isKindOf "Air")) then {
	private _cashIndex = _recipe findIf {(_x select 0) isEqualTo "life_cash"};
	if (_cashIndex > -1) then {
		private _cashEntry = _recipe select _cashIndex;
		_cashEntry set [1, ceil ((_cashEntry select 1) * 0.90)];
	};
};

_recipe
