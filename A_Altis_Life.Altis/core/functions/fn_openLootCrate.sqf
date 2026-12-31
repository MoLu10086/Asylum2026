// File: fn_openLootCrate.sqf
// Author: Paratus & WitZ
// Description: Request server opens a loot crate

params [
	["_type",0,[0]]
];

closeDialog 0;

life_lootReturn = -1;
[[player, _type],"TON_fnc_doOpenLootCrate", 2] spawn life_fnc_MP;
while {dialog} do { closeDialog 0; };
waitUntil { life_lootReturn > 0 };

if (life_lootReturn isEqualTo 911) exitWith {["You tried to open a crate without having a key for it!", "basic"] spawn life_fnc_handleMessage;};
if (life_lootReturn isEqualTo 912) exitWith {["Please wait for your current crate to finish opening before opening another.", "basic"] spawn life_fnc_handleMessage;};

// Bust one, bust two, bust three, bust four
private _bustItems = [[1, 10, 41, 66, 75, 85, 95, 112, 141, 152], [2, 11, 42, 67, 76, 86, 96, 113, 142, 153], [3, 12, 43, 68, 77, 87, 97, 114, 143, 154], [4, 44, 69, 78, 88, 98, 115, 144, 155]];

private _tier = [_type] call life_fnc_lootCrateItems;
private _items = (_tier select 0) + (_tier select 0) + (_tier select 0) + (_tier select 1) + (_tier select 1) + (_tier select 2);


/*

private _itemCount = (floor random 9) + 5;
private _itemQueue = [];

for "_i" from 1 to _itemCount do { _itemQueue pushBack (selectRandom _items); };

private _rewardItem = [-1,""];
{
	if (_x select 0 == life_lootReturn) exitWith { _rewardItem = _x }
} forEach ((_tier select 0) + (_tier select 1) + (_tier select 2));

_itemQueue set [(count _itemQueue) - 2, _rewardItem];
*/

// Build item queue before the winning item so we can roll.
private _itemQueue = [];
for "_i" from 1 to (40 + round (random 10)) do {
	_itemQueue pushBack (selectRandom _items);
};

private _rewardItem = [-1,""];
{
	if (_x select 0 == life_lootReturn) exitWith { _rewardItem = _x }
} forEach ((_tier select 0) + (_tier select 1) + (_tier select 2));

_itemQueue pushBack _rewardItem;

private _rewardItemIndex = (count _itemQueue) + 1;

// Build item queue after the winning item.
for "_i" from 1 to 10 do {
	_itemQueue pushBack (selectRandom _items);
};




disableUserInput true;
//["lootticker_menu"] call life_fnc_createDialog;
createDialog "lootticker_menu";

disableSerialization;
waitUntil {!isNull (findDisplay 12200)};

private _display = findDisplay 12200;
private _lootItem1 = _display displayCtrl 12201;
private _lootItem2 = _display displayCtrl 12202;
private _lootItem3 = _display displayCtrl 12203;
private _lootItem4 = _display displayCtrl 12204;
private _lootItem5 = _display displayCtrl 12205;
private _lootItem6 = _display displayCtrl 12206;
private _lootItem7 = _display displayCtrl 12207;

private _lootItemText1 = _display displayCtrl 12208;
private _lootItemText2 = _display displayCtrl 12209;
private _lootItemText3 = _display displayCtrl 12210;
private _lootItemText4 = _display displayCtrl 12211;
private _lootItemText5 = _display displayCtrl 12212;
private _lootItemText6 = _display displayCtrl 12213;
private _lootItemText7 = _display displayCtrl 12214;

private _lootLine = _display displayCtrl 12215;

_lootLine ctrlSetText "images\lootline.paa";

private _lootItemArray = [];
private _lootItemPosArray = [];
{
	_lootItemArray pushBack _x;
	_lootItemPosArray pushBack (ctrlPosition _x);
} forEach [_lootItem1, _lootItem2, _lootItem3, _lootItem4, _lootItem5, _lootItem6, _lootItem7];

private _lootItemTextArray = [];
private _lootItemTextPosArray = [];
{
	_lootItemTextArray pushBack _x;
	_lootItemTextPosArray pushBack (ctrlPosition _x);
} forEach [_lootItemText1, _lootItemText2, _lootItemText3, _lootItemText4, _lootItemText5, _lootItemText6, _lootItemText7];

// Hide item 1-3 because it starts at item 4.
{
	_x ctrlSetFade 1;
	_x ctrlCommit 0;
} forEach [_lootItem1, _lootItem2, _lootItem3, _lootItemText1, _lootItemText2, _lootItemText3];


private _getRarity = {
	// Mode: 0 = Return picture | 1 = Return color
	params ["_mode", "_itemNo", "_bustItems"];

	private _return = "";

	_return = switch (true) do {
		// Busts
		case (!(_bustItems findIf {_itemNo in _x} isEqualTo -1)): {[format ["images\lootbust%1.jpg", (_bustItems findIf {_itemNo in _x}) + 1], "Common"]};

		// Crates
		case (_itemNo in [19,20,21,22,23,24,25,31,32,33,34,35,123,124,125,126,132,133,134,135]): {["images\crate_common.jpg","Common"]};
		case (_itemNo in [5,6,7,13,14,15,26,27,28,36,37,38,45,46,47,70,71,72,79,80,81,89,90,91,99,100,101,116,117,118,119,127,128,129,136,137,138,145,146,147,148,156,157,158]): {["images\crate_rare.jpg","Rare"]};
		case (_itemNo in [8,9,16,17,18,29,30,39,40,48,49,73,74,82,83,84,92,93,94,102,103,120,121,122,130,131,139,140,149,150,151,159,160]): {["images\crate_limited.jpg","Limited"]};

		// Horns
		case (_itemNo in [50,51,52,58,59,60,104,105,106]): {["images\horn_common.jpg","Common"]};
		case (_itemNo in [53,54,55,61,62,63,107,108,109]): {["images\horn_rare.jpg","Rare"]};
		case (_itemNo in [56,57,64,65,110,111]): {["images\horn_limited.jpg","Limited"]};
	};

	if (_return isEqualTo "") exitWith {["images\crate_common.jpg","Common"]};

	_return = if (_mode isEqualTo 0) then {
		_return select 0
	} else {
		switch (_return select 1) do {
			case "Common": {"#1eff00"};
			case "Rare": {"#0070dd"};
			case "Limited": {"#a335ee"};
			default {"#1eff00"};
		};
	};

	_return;
};

// Setup some items already.
{
	private _lootItem = selectRandom _items;
	private _lootItemText = _lootItemTextArray select _forEachIndex;

	_x ctrlSetText format ["%1", [0, _lootItem select 0, _bustItems] call _getRarity];
	_lootItemText ctrlSetStructuredText parseText format ["<t align='center' color='%2' size='0.6'>%1</t>", _lootItem select 1, [1, _lootItem select 0, _bustItems] call _getRarity];

} forEach _lootItemArray;

private _ctrlPosCache = [1,2,3,4,5,6,7];
private _sleepDelay = 0.5;

// Roll it to the winning item.
for "_i" from 0 to _rewardItemIndex do {
	{
		private _lootItemPos = _ctrlPosCache select _forEachIndex;
		private _lootItemText = _lootItemTextArray select _forEachIndex;
		private _newPos = 1;

		switch (_lootItemPos) do {
			case 1: {
				_x ctrlSetPosition (_lootItemPosArray select 6);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 6);
				_newPos = 7;

				// Some work around for the last item at the last tick.
				if (_i isEqualTo _rewardItemIndex) then {
					[_x, _lootItemText] spawn {
						params ["_item1", "_item2"];
						uiSleep 0.4;
						_item1 ctrlSetFade 0.6;
						_item2 ctrlSetFade 0.6;
						_item1 ctrlCommit 0.8;
						_item2 ctrlCommit 0.8;
					}
				}
			};

			case 2: {
				private _fadeValue = if (_i isEqualTo _rewardItemIndex) then {0.6} else {1};

				_x ctrlSetPosition (_lootItemPosArray select 0);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 0);
				_x ctrlSetFade _fadeValue;
				_lootItemText ctrlSetFade _fadeValue;
				_newPos = 1;
			};

			case 3: {
				_x ctrlSetPosition (_lootItemPosArray select 1);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 1);
				_newPos = 2;
			};

			// Winning item position at the end,in the center.
		    case 4: {
				_x ctrlSetPosition (_lootItemPosArray select 2);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 2);
				_newPos = 3;
			};

			case 5: {
				_x ctrlSetPosition (_lootItemPosArray select 3);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 3);
				_newPos = 4;
			};

			case 6: {
				_x ctrlSetPosition (_lootItemPosArray select 4);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 4);
				_newPos = 5;
			};

			case 7: {
				_x ctrlSetPosition (_lootItemPosArray select 5);
				_lootItemText ctrlSetPosition (_lootItemTextPosArray select 5);

				// Next reward in queue
				private _lootItem = _itemQueue select _i;

				_x ctrlSetText format ["%1", [0, _lootItem select 0, _bustItems] call _getRarity];
				_lootItemText ctrlSetStructuredText parseText format ["<t align='center' color='%2' size='0.6'>%1</t>", _lootItem select 1, [1, _lootItem select 0, _bustItems] call _getRarity];

				_x ctrlSetFade 0;
				_lootItemText ctrlSetFade 0;
				_newPos = 6;
			};
		};

		_ctrlPosCache set [_forEachIndex, _newPos];

		if (_i isEqualTo _rewardItemIndex && _lootItemPos isEqualTo 1) then {
			_x ctrlCommit 0;
			_lootItemText ctrlCommit 0;
		} else {
			_x ctrlCommit _sleepDelay;
			_lootItemText ctrlCommit _sleepDelay;
		};
	} forEach _lootItemArray;

	uiSleep _sleepDelay;

	playSound "loottick";

	// Speed it up at start.
	if (_i in [0,1]) then {_sleepDelay = _sleepDelay - 0.2;};

	// Slow it down at end.
	if ((_rewardItemIndex - _i) <= 12) then {_sleepDelay = _sleepDelay + 0.05;};
	if ((_rewardItemIndex - _i) <= 5) then {_sleepDelay = _sleepDelay + 0.05;};
	if ((_rewardItemIndex - _i) <= 1) then {_sleepDelay = _sleepDelay + 0.3;};
};

uiSleep 0.5;

_lootLine ctrlSetFade 1;
_lootLine ctrlCommit 0;

// Highlight the reward by fading the rest.
{
	private _lootItemPos = _ctrlPosCache select _forEachIndex;
	private _lootItemText = _lootItemTextArray select _forEachIndex;

    if (_lootItemPos != 4) then {
		_x ctrlSetFade 0.7;
		_lootItemText ctrlSetFade 0.7;
		_x ctrlCommit 0.4;
		_lootItemText ctrlCommit 0.4;
	};
} forEach [_lootItem1, _lootItem2, _lootItem3, _lootItem4, _lootItem5, _lootItem6, _lootItem7];


private _busted = !(_bustItems findIf {life_lootReturn in _x} isEqualTo -1);
private _rewardSound = switch (true) do {
	case (_rewardItem in (_tier select 1)): { "lootreward2" };
	case (_rewardItem in (_tier select 2)): { "lootreward3" };
	default { "lootreward1" };
};

playSound _rewardSound;
uiSleep 4;
closeDialog 0;
[false, format ["lootcrate%1",_type],1] call life_fnc_handleInv;
disableUserInput false;

if ((life_lootKeys select (_type - 1)) > 0 && (missionNamespace getVariable format ["life_inv_lootcrate%1", _type]) > 0) then { [_type] call life_fnc_inspectLootCrate; };

if (life_lootReturn in life_actualLootRewards) exitWith {
	if (_busted) then {
		["Sorry you busted. Since you've already hit this bust once before credit has been applied to your account.", "basic"] spawn life_fnc_handleMessage;
	} else {
		[format["You received: %1. Because you've won a reward you already had, credit has been applied to your account for future key purchases.", _rewardItem select 1], "basic"] spawn life_fnc_handleMessage;
	};
};

life_actualLootRewards pushBack life_lootReturn;
life_lootRewards pushBack life_lootReturn;

["lootcrateopened", 1] call life_fnc_statArrUpdate;

if (_busted) then {
	["Sorry you busted! Better luck next time!", "basic"] spawn life_fnc_handleMessage;
} else {
	[format ["Congrats, your account can now purchase %1 from stores!", _rewardItem select 1], "basic"] spawn life_fnc_handleMessage;
};
