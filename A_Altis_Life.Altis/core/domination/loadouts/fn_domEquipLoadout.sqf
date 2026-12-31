#include "..\..\..\macro.h"
if (scriptAvailable(8)) exitWith {["You spam this action...", "basic"] spawn life_fnc_handleMessage;};
// File: fn_domEquipLoadout.sqf
// Author: Jesse "tkcjesse"

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_type", "", [""]],
	["_controlData", [], [[]]],
	["_currency", "$", [""]]
];

// Event params
_controlData params [
	"_control",
	"_selectedIndex"
];

// Find display
private _asy_display = findDisplay 388000;
if (isNull _asy_display) exitWith {};

// Controls
private _filterList = _asy_display displayCtrl 388002;
private _mainListGroup = _asy_display displayCtrl 388004;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;
private _sideListGroup = _asy_display displayCtrl 388005;
private _sideItemList = _sideListGroup controlsGroupCtrl 1000;
private _sideItemListButton = _sideListGroup controlsGroupCtrl 1001;
private _deleteButton = _sideListGroup controlsGroupCtrl 1005;
private _saveButton = _sideListGroup controlsGroupCtrl 1004;
private _dollarsButton = _sideListGroup controlsGroupCtrl 1006;
private _bloodMoneyButton = _sideListGroup controlsGroupCtrl 1007;

{_x ctrlEnable false;} forEach [_deleteButton, _saveButton, _sideItemListButton, _dollarsButton, _bloodMoneyButton];

private _selectedLoadout = _sideItemList lnbValue [lbCurSel _sideItemList, 0];
private _listPrice = (_sideItemList lnbValue [lbCurSel _sideItemList, 1]);

if (_selectedLoadout < 0 || _listPrice < 0) exitWith {};

(life_domLoadoutHolder select _selectedLoadout) params [
    ["_uniqueID", -10, [0]],
    ["_loadoutType", "", [""]],
    ["_loadoutName", "", [""]],
    ["_gearArray", [], [[]]],
    ["_virtualArray", [], [[]]],
    ["_skins", [-1, -1], [[]]]
];

if (_uniqueID isEqualTo -10 || _gearArray isEqualTo [] || !(_currency in ["$", "BM"])) exitWith {};

// The loadout defines the whole kit (a straight setUnitLoadout further down); the diff is only for the price, billing for the pieces the player was actually short of.
([_gearArray, "unit", _virtualArray, "exact"] call life_fnc_loadoutDiff) params ["", "_priceItems", "_virtualGive", "_virtualRemove"];

// Surplus counts as work to do. Holding more of something than the loadout calls for still needs
// trimming even when there is nothing left to hand over.
if (_priceItems isEqualTo [] && {_virtualGive isEqualTo []} && {_virtualRemove isEqualTo []}) exitWith {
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

// Nothing to hand over means nothing to pay for - a trim-only equip is free. Asking the price
// function for an empty basket would return -1 and silently abort.
private _price = 0;
if (_priceItems isNotEqualTo [] || {_virtualGive isNotEqualTo []}) then {
	_price = [_loadoutType, _gearArray, _virtualGive, true, _priceItems] call life_fnc_domGetLoadoutPrice;
};
if (_price < 0) exitWith {};

// Same floor and markup the loadout menu puts on the full price.
if (_price < 10 && _price > 0) then {_price = 10};
_price = round (_price * 1.03);

private _displayPrice = if (_currency isEqualTo "$") then {"$" + ([_price] call life_fnc_numberText)} else {([_price] call life_fnc_numberText) + " Blood Money"};

private _action = [
	format ["Are you sure you want to equip the %1 loadout for %2? Your gear will be replaced by it - anything the loadout does not carry is removed, including magazines for it. You are only charged for what you were missing. Y inventory items the loadout does not carry are kept if there is room.", _loadoutName, _displayPrice],
	"Equip Loadout",
	"Purchase",
	"Cancel"
] call BIS_fnc_guiMessage;

if !(_action) exitWith {};
if (_currency isEqualTo "$" && {life_atmcash < _price}) exitWith {["You don't have enough money in your bank account for this loadout.", "basic"] spawn life_fnc_handleMessage;};
if (_currency isEqualTo "BM" && {life_bloodMoney < _price}) exitWith {["You don't have enough Blood Money for this loadout.", "basic"] spawn life_fnc_handleMessage;};

closeDialog 0;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;

// ..
private _text = "Equipping loadout...";
_pgText ctrlSetText format ["%2 (1%1)...","%",_text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
private _success = false;
private _startPos = getPosATL player;

private _sleepDelay = if (call life_fnc_isDominationActive) then {0} else {0.15};

for "_i" from 0 to 1 step 0 do {
	uiSleep _sleepDelay;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if ((getPosATL player) distance _startPos > 10) exitWith {};
	if !(life_action_in_use) exitWith {};
	if (player getVariable ["ga_restrained",false]) exitWith {};
	if (life_isDowned) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if !(alive player) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {["The loadout equipping process has failed. Try again.", "basic"] spawn life_fnc_handleMessage;};

// The gear handed over is the whole loadout regardless of what the player is holding now, so the
// quote has to still be honest. Someone who dropped kit during the cast would otherwise walk away
// with the full loadout at the reduced price they were quoted for a top-up. Re-price against what
// they are holding now and refuse if it went up; standing still costs nothing.
([_gearArray, "unit", _virtualArray, "exact"] call life_fnc_loadoutDiff) params ["", "_recheckItems", "_recheckVirtual"];
private _recheckPrice = [_loadoutType, _gearArray, _recheckVirtual, false, _recheckItems] call life_fnc_domGetLoadoutPrice;

if (_recheckPrice > 0) then {
	if (_recheckPrice < 10) then {_recheckPrice = 10};
	_recheckPrice = round (_recheckPrice * 1.03);
};

if (_recheckPrice > _price) exitWith {
	["Your gear changed while the loadout was equipping. Nothing was purchased - please try again.", "basic"] spawn life_fnc_handleMessage;
};

if (_currency isEqualTo "$" && {life_atmcash < _price}) exitWith {["You don't have enough money in your bank account for this loadout.", "basic"] spawn life_fnc_handleMessage;};
if (_currency isEqualTo "BM" && {life_bloodMoney < _price}) exitWith {["You don't have enough Blood Money for this loadout.", "basic"] spawn life_fnc_handleMessage;};

if (_currency isEqualTo "$") then {
    life_atmcash = (round(life_atmcash - _price)) max 0;
    life_uatmcashCacheC = ((life_atmcash / 2) + 8);
    [1] call life_fnc_ClupdatePartial;
} else {
    life_bloodMoney = life_bloodMoney - _price;
    life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);

    [18] call life_fnc_ClupdatePartial;
};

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

// Anything that would not fit in the Y inventory was never charged for, but say so rather than
// leaving them to wonder where it went.
if (_virtualShort) then {
    ["Your Y inventory was too full to take everything this loadout carries. You were not charged for what would not fit.", "basic"] spawn life_fnc_handleMessage;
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

// Check if we need to pay arms dealer
if (_type isEqualTo "rebel") then {
	private _pointData = arms_flag getVariable ["ga_capData", [0,"Neutral",-1]];
	_pointData params ["_flagGangID", "", "_progress"];
	if (_flagGangID isEqualTo 0) exitWith {};
	life_armsCartel = [false, 0, _flagGangID]; // life_armsCartel = [owner?,amount to send,gangid of owner]
	if ((count life_gang_data) > 0) then {
		if ([life_gang_data select 0, arms_flag] call life_fnc_doesGangGetCartelBenefits) then {
			life_armsCartel set [0, true];
		};
	};
};

private _extra = "";
private _cut = switch (true) do {
	case ((_type isEqualTo "rebel") && !(life_armsCartel select 0) && ((call life_adminLevel) <= 2)): {floor (_price * 0.08)};
	case !(_type isEqualTo "rebel"): {floor (_price * (call life_fnc_getGovTax))};
	default {0};
};

private _govTaxedShops = ["skiptracer", "medic", "cop"];

// Pay 8% to owner of arms dealer if rebel
if ((_type isEqualTo "rebel") && !(life_armsCartel select 0) && ((call life_adminLevel) <= 2)) then {
	private _updateVal = (life_armsCartel select 1);
	_updateVal = _updateVal + _cut;
	life_armsCartel set [1, _updateVal];
	_extra = format [", with $%1 going to the owner of the Arms Dealer", [_cut] call life_fnc_numberText];
};

// Pay taxes to govenor
if ((_type in _govTaxedShops) && ((call life_adminLevel) <= 2)) then {
	private _updateVal = (life_govTax select 1);
	_updateVal = _updateVal + _cut;
	life_govTax set [1, _updateVal];
	_extra = format [", including a tax of $%1", [_cut] call life_fnc_numberText];
};

// Give tax to owner of arms dealer
if (!((life_armsCartel select 2) isEqualTo -1) && !((life_armsCartel select 1) isEqualTo 0)) then {
	[[0, 0, life_armsCartel select 1], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
	// life_armsCartel = [owner?,amount to send,gangid of owner]
	life_armsCartel = [false, 0, -1];
};

// Give taxes to govenor
if (((_govTaxedShops find _type) isNotEqualTo -1) && !(life_govTax param [0, false])) then {
	if (!((life_govTax select 2) isEqualTo -1) && !((life_govTax select 1) isEqualTo 0)) then {
        ["payGovernorTax", [(life_govTax param [1, 0])]] spawn life_fnc_govSystem;
		life_turfTax set [1, 0]; // Reset cash
	};
};

// Add money to pot if in domination rebel
// life_fnc_inDomSafezone already requires SRV_dominationEvent to be running, so this covers the
// server 1 event. It used to also require life_fnc_isDominationActive, which is hard-gated to
// ASY_Server 2 - the two can never both hold on server 1, so this whole branch was dead there
// and loadout purchases contributed nothing.
if (([player] call life_fnc_inDomSafezone) && ((call life_adminLevel) <= 2)) then {
	([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate", "_potRate"];

	if (call life_fnc_isDominationActive) then {
		// Server 2 banks through SRV_dominationData's prize pool, batched and flushed on the
		// 45s tick in core\domination\fn_dominationClient.sqf.
		private _lottoCut = _price * _lottoRate;

		life_dominationPotCache = life_dominationPotCache + (_price - _lottoCut);
		life_dominationLottoCache = life_dominationLottoCache + _lottoCut;

		[format ["Your loadout cost has added $%1 to the Domination event prize pool and $%2 to the lottery!", [_price - _lottoCut] call life_fnc_numberText, [_lottoCut] call life_fnc_numberText]] spawn life_fnc_handleMessage;
	} else {
		// Server 1 pays gang 65000 through the governor system, the same route the other
		// safezone shops take - and the same 2/3/70 split with the rest destroyed.
		["payDominationPot", [_price]] spawn life_fnc_govSystem;

		[format ["Your loadout cost has added $%1 to the Domination event prize pool, $%2 to the governor and $%3 to the lottery!", [_price * _potRate] call life_fnc_numberText, [_price * _govRate] call life_fnc_numberText, [_price * _lottoRate] call life_fnc_numberText]] spawn life_fnc_handleMessage;
	};
};

private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
if !(({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0) then {["moneyspentrebel", _price] call life_fnc_statArrUpdate;};

[["-DOMLOADOUTEQUIP-", player, (profileName), format ["equipped a loadout for $%1 at POS: %2 - %3 - %4", _price, getPosATL player, _gearArray, _virtualArray]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
