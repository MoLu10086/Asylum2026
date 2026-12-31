// File: fn_loadoutSlotPrice.sqf
// Description: Cost of unlocking an extra loadout slot, doubling with each one bought. Returns -1 when every slot is already unlocked.
// Must stay in sync with the ladder in TON_fnc_handleLoadouts (mode 4).
// _extraSlotIndex is how many extra slots are already owned (0 = first purchase).

params [
	["_extraSlotIndex", -1, [0]]
];

private _maxExtraSlots = 5;
private _basePrice = 200000;

if (_extraSlotIndex < 0 || _extraSlotIndex >= _maxExtraSlots) exitWith {-1};

_basePrice * (2 ^ _extraSlotIndex)
