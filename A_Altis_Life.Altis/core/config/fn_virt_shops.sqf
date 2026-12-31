// File: fn_virt_shops.sqf
// Author: Tonic

/*
    The shop table lives in core\config\CfgVirtualShops.hpp - one named class per shop. Edit shops THERE.

    Returns the same three-element array it always did:
        IDX 0  STRING  Shop title.                                     title
        IDX 1  ARRAY   Item short names the shop SELLS TO the player.   buy[]
        IDX 2  ARRAY   Item short names the shop BUYS FROM the player.  sell[]

    Deliberately NOT cached: the turf trim at the bottom mutates the sell list in place, which against
    a cached array would delete those items permanently for the rest of the session.
*/

params [
	["_shop","",[""]]
];

if (_shop isEqualTo "") exitWith {};

private _entry = missionConfigFile >> "CfgVirtualShops" >> _shop;

// An unknown shop returns an empty array, so the callers' own param defaults do their job.
if !(isClass _entry) exitWith {
	diag_log format ["[VIRTSHOP] no shop named '%1' in CfgVirtualShops", _shop];
	[]
};

private _items = [getText (_entry >> "title"), getArray (_entry >> "buy"), getArray (_entry >> "sell")];

// The pawn shop fences anything another shop already buys, so its sell list is derived from
// theirs rather than maintained by hand. Priced at 75% of the real buyer -- see fn_getDiscount.
if (toLower _shop isEqualTo "pawn") then {
	private _fenced = [];

	{
		private _shopClass = _x;

		if !(toLower (configName _shopClass) isEqualTo "pawn") then {
			{_fenced pushBackUnique _x} forEach (getArray (_shopClass >> "sell"));
		};
	} forEach ("true" configClasses (missionConfigFile >> "CfgVirtualShops"));

	_items set [2, _fenced];
};

// On a dedicated server player is objNull, which answers 1e10 to distance2D, so the trim never fires there.
if ({player distance2D getMarkerPos format ["turf_label_%1",_x] < 200} count [1,2,3] > 0) then {(_items select 2) deleteRange [((_items select 2) find "timber"),3]};
_items;
