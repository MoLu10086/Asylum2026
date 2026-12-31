#include "..\..\..\macro.h"
if (scriptAvailable(8)) exitWith {["You spam this action...", "basic"] spawn life_fnc_handleMessage;};
// File: fn_eventEquipLoadout.sqf
// Description: Free copy of fn_equipLoadout.sqf used by the admin Event Rebel Crate.
// No cash/Blood Money is charged and no tax/cartel/governor cut is paid out.

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_type", "", [""]],
	["_controlData", [], [[]]]
];

// Event params
_controlData params [
	"_control",
	"_selectedIndex"
];

// Find display
private _asy_display = findDisplay 39400;
if (isNull _asy_display) exitWith {};

// Controls
private _sideListGroup = _asy_display displayCtrl 39405;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;
private _deleteButton = _sideListGroup controlsGroupCtrl 1005;
private _saveButton = _sideListGroup controlsGroupCtrl 1004;

{_x ctrlEnable false;} forEach [_deleteButton, _saveButton, _sideItemListButton];

private _selectedLoadout = _sideItemList lnbValue [lbCurSel _sideItemList, 0];

if (_selectedLoadout < 0) exitWith {};

(life_loadoutHolder select _selectedLoadout) params [
    ["_uniqueID", -10, [0]],
    ["_loadoutType", "", [""]],
    ["_loadoutName", "", [""]],
    ["_gearArray", [], [[]]],
    ["_virtualArray", [], [[]]],
    ["_skins", [-1, -1], [[]]]
];

if (_uniqueID isEqualTo -10 || _gearArray isEqualTo []) exitWith {};

// The loadout defines the whole kit, so the gear side is a straight setUnitLoadout further down and
// anything the loadout does not carry goes with it. Event loadouts are free, so the diff is only
// used to tell the player when there is nothing to hand over.
([_gearArray, "unit", _virtualArray, "exact"] call life_fnc_loadoutDiff) params ["", "_giveItems", "_virtualGive", "_virtualRemove"];

// Surplus counts as work to do. Holding more of something than the loadout calls for still needs
// trimming even when there is nothing left to hand over.
if (_giveItems isEqualTo [] && {_virtualGive isEqualTo []} && {_virtualRemove isEqualTo []}) exitWith {
	["You already have everything this loadout provides.", "basic"] spawn life_fnc_handleMessage;
};

// The Y inventory is only topped up as far as the weight limit allows. Work out up front whether
// anything has to be left behind, because once the plan runs the counts have already moved.
private _virtualShort = false;
{
	_x params ["_shortName", "_want"];
	private _has = missionNamespace getVariable [format ["life_inv_%1", _shortName], 0];
	private _idx = _virtualGive findIf {(_x select 0) isEqualTo _shortName};
	private _given = if (_idx isEqualTo -1) then {0} else {(_virtualGive select _idx) select 1};
	if ((_want - _has) > _given) exitWith {_virtualShort = true};
} forEach _virtualArray;

private _action = [
	format ["Are you sure you want to equip the %1 loadout for FREE? Your gear will be replaced by it - anything the loadout does not carry is removed, including magazines for it. Y inventory items the loadout does not carry are kept if there is room.", _loadoutName],
	"Equip Event Loadout",
	"Equip",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};

closeDialog 0;
["Your event loadout is equipping... Please stand still while we get you kitted out.", "basic"] spawn life_fnc_handleMessage;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

private _text = "Equipping loadout...";
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
private _success = false;
private _startPos = getPosATL player;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.15;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if ((getPosATL player) distance _startPos > 10) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (player getVariable ["ga_restrained",false]) exitWith {};
	if (life_isDowned) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if !(alive player) exitWith {};
	if (_cP >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {["The loadout equipping process has failed. Try again.", "basic"] spawn life_fnc_handleMessage;};

// The loadout is the whole kit, so anything it does not carry goes with the swap - old weapon,
// its magazines, the lot.
player setUnitLoadout _gearArray;

// Y inventory is the exception: extras keep their place, and are only binned when the loadout's own
// items would not otherwise fit.
{
    _x params ["_shortName", "_count"];
    [false, _shortName, _count] call life_fnc_handleInv;
} forEach _virtualRemove;

{
    _x params ["_shortName", "_count"];
    [true, _shortName, _count] call life_fnc_handleInv;
} forEach _virtualGive;

if (_virtualArray isNotEqualTo []) then {
    if (life_inv_debitcard isEqualTo 0) then { [true, "debitcard", 1] call life_fnc_handleInv; };
    [] call life_fnc_giveMedkits;
};

if (_virtualRemove isNotEqualTo []) then {
    private _dropped = (_virtualRemove apply {format ["%1x %2", _x select 1, ["getName", _x select 0] call life_fnc_virtItemCfg]}) joinString ", ";
    [format ["Removed from your Y inventory to match this loadout: %1", _dropped], "basic"] spawn life_fnc_handleMessage;
};

if (_virtualShort) then {
    ["Your Y inventory was too full to take everything this loadout carries.", "basic"] spawn life_fnc_handleMessage;
};

{ if (isNil "_x") then { _skins set [_forEachIndex, -1]; }; } forEach _skins;

[_skins] spawn{
    params ["_skins"];

    // Check if player still owns the skins.
    private _notOwnedItems = "";
    {
    	private _skinArray = ["witz", "getRowByID", _x] call life_fnc_clothingTextures;

    	if !(_skinArray isEqualTo []) then {
	    	_skinArray params ["_id", "_classname", "_faction", "_coplevel", "_mediclevel", "_adminlevel", "_donorLevel", "_lootcrateid", "_uids", "_skinName"];

	    	private _notOwned = call {
				if !(playerSide in _faction) exitWith {true};
				if ((call life_copLevel) < _copLevel) exitWith {true};
				if ((call life_medicLevel) < _mediclevel) exitWith {true};
				if ((call life_adminlevel) < _adminlevel) exitWith {true};
				if ((call life_donorLevel) < _donorLevel) exitWith {true};
				if (!(_lootcrateid in life_lootrewards) && _lootcrateid != -1) exitWith {true};
				if (_id < 500 && !((getPlayerUID player) in _uids) && !(_uids isEqualTo [])) exitWith {true};
				if (_id >= 500 && {"false" in _uids}) exitWith {true};
				if (true) exitWith {false};
			};

	    	if (_notOwned) then {
	    		_skins set [_forEachIndex, -1];
	    		_notOwnedItems = format["%1<br/>%2", _notOwnedItems, _skinName];
	    	};
	    };
    } forEach _skins;

    if (_notOwnedItems != "") then {
    	[format ["The following skin(s) did not get applied because you do not own them:<br/><t color='#FF0000'>%1</t>", _notOwnedItems], "basic"] spawn life_fnc_handleMessage;
    };

    uiSleep 0.5;
    [uniform player, "setIdx", _skins select 0] call life_fnc_clothingTextures;
    [backpack player, "setIdx", _skins select 1] call life_fnc_clothingTextures;
    life_uniformBackpack_skins = [_skins select 0, _skins select 1];
};

private _var = switch (playerSide) do {
	case civilian: {"ga_clothingSkinsCiv"};
	case west: {"ga_clothingSkinsCop"};
	case independent: {"ga_clothingSkinsMed"};
};

profileNamespace setVariable [_var, life_uniformBackpack_skins];

["You have equipped your selected event loadout for free.", "basic"] spawn life_fnc_handleMessage;

[["-EVENTLOADOUTEQUIP-", player, (profileName), format ["equipped a FREE event loadout at POS: %1 - %2 - %3", getPosATL player, _gearArray, _virtualArray]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
