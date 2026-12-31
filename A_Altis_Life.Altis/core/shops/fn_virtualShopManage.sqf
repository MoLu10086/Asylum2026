#include "..\..\macro.h"
if (scriptAvailable(0.275)) exitWith {};
// File: fn_virtualShopManage.sqf
// Author: Mr. Slick
// Description: Spawned when a player buys or sells an item

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_shopType", ""],
	["_control", controlNull],
	["_manageType", ""]
];

if (isNull _control) exitWith {};
if (_shopType isEqualTo "") exitWith {};
if !(ctrlEnabled _control) exitWith {};

private _asy_display = findDisplay 39500;
if (isNull _asy_display) exitWith {};

private _topTitle = _asy_display displayCtrl 39501;
private _subTitle = _asy_display displayCtrl 39502;
private _mainListGroup = _asy_display displayCtrl 39503;
private _mainItemList = _mainListGroup controlsGroupCtrl 1000;
private _mainItemListEdit = _mainListGroup controlsGroupCtrl 1004;
private _mainItemListBackground = _mainListGroup controlsGroupCtrl 1003;

private _mainItemListBuyButton = _mainListGroup controlsGroupCtrl 1005; // Sell
private _mainItemListSellButton = _mainListGroup controlsGroupCtrl 1006; // Buy

private _mainItemListSelect = lbCurSel _mainItemList;
if ((_control isEqualTo _mainItemListBuyButton) && (_mainItemListSelect isEqualTo -1)) exitWith {["You need to select an item to buy", "basic"] spawn life_fnc_handleMessage;};
if ((_control isEqualTo _mainItemListSellButton) && (_mainItemListSelect isEqualTo -1)) exitWith {["You need to select an item to sell", "basic"] spawn life_fnc_handleMessage;};

private _selectedData = [_mainItemList lnbData [_mainItemListSelect, 0], _mainItemList lnbValue [_mainItemListSelect, 1], _mainItemList lnbValue [_mainItemListSelect, 2]];
_selectedData params ["_item", "_price"];

private _shopInfo = [_shopType] call life_fnc_virt_shops;
_shopInfo params [
	["_shopTitle", ""],
	["_buyItems", []],
	["_sellItems", []]
];

switch (_manageType) do {

	// Buy item
	case ("buyItem"): {

		if !(_item in _buyItems) exitWith {["You can't buy this item!", "basic"] spawn life_fnc_handleMessage;};

		private _amount = parseNumber (ctrlText _mainItemListEdit);

		if !([str _amount] call life_fnc_isNumber) exitWith {["Invalid number.","basic"] spawn life_fnc_handleMessage;};
		if (_amount > life_maxWeight) exitWith {["You cannot buy more than 112 at a time.", "basic"] spawn life_fnc_handleMessage;};
		if (_amount <= 0) exitWith {["You need to buy at least one", "basic"] spawn life_fnc_handleMessage;};

		// Check if player can hold the amount they wish to purchase
		private _diff = [_item, _amount, life_carryWeight, life_maxWeight] call life_fnc_calWeightDiff;
		if (_diff <= 0) exitWith {["You don't have enough space for that amount!", "basic"] spawn life_fnc_handleMessage;};
		private _amount = _diff;

		private _itemName = ["getName", _item] call life_fnc_virtItemCfg;
		private _exit = false;
		_price = round(_price * _amount);

		if ([true, _item, _amount] call life_fnc_handleInv) then {

			// Cartel Taxes
			private _pointData = drug_flag getVariable ["ga_capData", [0,"Neutral",0.5]];
			_pointData params [
				"_flagGangID",
				"_flagGangName",
				"_progress"
			];

			private _extra = "";
			private _govTaxedShops = ["market", "gas", "turf", "redburger", "hospital", "oil", "fishmarket", "diamond", "salt", "cop", "commod", "home", "vig", "delivery", "meditemshop", "medicaldispensary"];

			private _cut = switch (true) do {
				case ((_shopType == "rebel") && !(life_armsCartel select 0) && ((call life_adminLevel) <= 2)): {floor (_price * 0.08)};
				case (_shopType in _govTaxedShops): {floor (_price * (call life_fnc_getGovTax))};
				default {0};
			};

			// Pay 8% to owner of arms dealer if rebel
			if ((_shopType isEqualTo "rebel") && !(life_armsCartel select 0) && ((call life_adminLevel) <= 2)) then {
				private _updateVal = (life_armsCartel select 1);
				_updateVal = _updateVal + _cut;
				life_armsCartel set [1, _updateVal];
				_extra = format [", with $%1 going to the owner of the Arms Dealer", [_cut] call life_fnc_numberText];
			};

			// Pay taxes to govenor
			if ((_shopType in _govTaxedShops) && !(life_govTax param [0, false]) && ((call life_adminLevel) <= 2)) then {
				private _updateVal = (life_govTax select 1);
				_updateVal = _updateVal + _cut;
				life_govTax set [1, _updateVal];
				_extra = format [", with $%1 going to the Govenor of %2", [_cut] call life_fnc_numberText, worldName];
			};

			_control ctrlEnable false;

			if ((_shopType isNotEqualTo "rebel") || ((_shopType isEqualTo "rebel") && (call life_fnc_isDominationActive))) then {
				if !([_price] call life_fnc_debitCard) exitWith {_exit = true;};
			} else {
				if (life_cash < _price) exitWith {
					[format["You do not have enough cash on you to purchase this. Requires $%1.", [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
					_exit = true;
				};
				life_cash = (round(life_cash - _price)) max 0;
				life_ucashCacheC = ((life_cash / 2) + 5);
			};
			if (_exit) exitWith {
				[false, _item, _amount] call life_fnc_handleInv;
				[_shopType, _mainItemListSelect] call life_fnc_virtualShopUpdate;
			};

			private _nearMedSupply = nearestObjects [player, ["C_IDAP_supplyCrate_F"], 6];
			if (count _nearMedSupply >= 1) then {
				if ((_nearMedSupply select 0) getVariable ["ga_medSupply", false]) then {
					private _shopOwner = (_nearMedSupply select 0) getVariable ["ga_Owner", objNull];
					if (!(isNull _shopOwner) && !(_shopOwner isEqualTo player)) then {
						[[player, _shopOwner, _price], "TON_fnc_medSupplyPay", 2] spawn life_fnc_MP;
					};
				};
			};

			//PlaySound "purchase";
			private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
			if !(({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0) then {["moneyspentrebel", _price] call life_fnc_statArrUpdate;};

			private _taxName = switch (true) do {
				case ((_shopType isEqualTo "rebel") && !(life_armsCartel select 0)): {"Arms"};
				case (_shopType in _govTaxedShops): {"Tax"};
			};

			private _index = life_purchasedVItems findIf {_x select 0 == _itemName};
			if (_index isEqualTo -1) then {
				life_purchasedVItems pushBack [_itemName, _amount, _cut, _price, _taxName];
			}	else {
				private _oldValues = life_purchasedVItems select _index;
				_oldValues params ["_itemName", "_xAmount", "_tax", "_prePrice"];
				life_purchasedVItems set [_index, [_itemName, _xAmount + _amount, _tax + _cut, _prePrice + _price, _taxName]];
			};

			[_shopType, _mainItemListSelect] call life_fnc_virtualShopUpdate;
			["buy", _item, _amount] call life_fnc_handleQuest;

			[["-ITEMBOUGHT-", player, (profileName), format ["purchased %1 %2 for $%3 at POS: %4", [_amount] call life_fnc_numberText, ["getName", _item] call life_fnc_virtItemCfg, [_price] call life_fnc_numberText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

		} else {
			[format ["You do not have room in your inventory for %1 %2", _amount, _itemName], "basic"] spawn life_fnc_handleMessage;
		};
	};

	// Sell item
	case ("sellItem"): {

		if !(_item in _sellItems) exitWith {["You can't sell this item!", "basic"] spawn life_fnc_handleMessage;};

		// The pawn shop stops buying while it is being robbed and for 15 minutes after a successful
		// breach. SRV_pawnRobbery is [robbedAt, breakerShorted, gateOpen, copsRequired] and is public.
		// Built as a message rather than nested exitWiths, which would only leave the inner block.
		private _pawnShut = "";

		if (toLower _shopType isEqualTo "pawn") then {
			private _state = missionNamespace getVariable ["SRV_pawnRobbery", [-1800, false, false, 2]];
			private _reopensIn = ((_state param [0, -1800]) + 900) - serverTime;

			_pawnShut = switch (true) do {
				case ((_state param [1, false]) || {_state param [2, false]}): {"The pawn shop is being robbed and is not buying anything right now."};
				case (_reopensIn > 0): {format ["The pawn shop is still taking stock after the robbery. Try again in %1 minute(s).", ceil (_reopensIn / 60)]};
				default {""};
			};
		};

		if !(_pawnShut isEqualTo "") exitWith {[_pawnShut, "basic"] spawn life_fnc_handleMessage;};

		private _amount = parseNumber (ctrlText _mainItemListEdit);

		if !([str _amount] call life_fnc_isNumber) exitWith {["Invalid number.","basic"] spawn life_fnc_handleMessage;};

		// Restart market demand -- see core\config\fn_marketDemandCfg.sqf.
		private _demandMult = ["getMultiplier", _item] call life_fnc_marketDemandCfg;

		private _price = (["getLowestPrice", _item] call life_fnc_virtItemCfg)
		               * ([_shopType, false] call life_fnc_getDiscount)
		               * _demandMult;

		// What this shop charges for the same item, or -1 where it does not sell one. The cap is taken
		// at the very end, after every bonus, so the payout can never beat the counter price.
		private _sellCap = if ((_item in _buyItems) && (_item in _sellItems)) then {
			(["getBasePrice", _item] call life_fnc_virtItemCfg) * ([_shopType, true] call life_fnc_getDiscount)
		} else {
			-1
		};

		private _inInventory = missionNameSpace getVariable [format ["life_inv_%1", _item], 0];
		private _itemName = ["getName", _item] call life_fnc_virtItemCfg;
		if (_amount <= 0) exitWith {["You need to sell at least one", "basic"] spawn life_fnc_handleMessage;};
		if (_amount > _inInventory) exitWith {["You don't have that many items to sell!", "basic"] spawn life_fnc_handleMessage;};

		// Check if player is inside a rebel outpost
		private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
		if (_item isEqualTo "goldbar" && (({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0)) exitWith {["You cannot sell this here!", "basic"] spawn life_fnc_handleMessage};

		// Get buff based on quests
		private _buffPercent = ["questBuffs", false, _item] call life_fnc_getDiscount;
		private _addBuff = if (_buffPercent isEqualTo 0) then {0} else {(_price * _buffPercent)};

		// Syrta turf bonus for alcohol items
		private _syrtaBonus = 1;
		private _ownedTurfs = [] call life_fnc_getOwnedTurfs;
		if ("syrta" in _ownedTurfs && (_item in ["scotch", "scotch_0", "scotch_3", "moonshine", "moonshinep"])) then {
			_syrtaBonus = 1.15;
		};

		// Rodo turf bonus for drug dealer/Wong's sales
		private _rodoBonus = 1;
		if ("rodo" in _ownedTurfs && (_shopType in ["heroin", "wongs"])) then {
			_rodoBonus = 1.05;
		};

		// Per unit, every bonus in, and only then capped, so the limit does not depend on how many are sold.
		_price = (_price + _addBuff) * _syrtaBonus * _rodoBonus;
		if (_sellCap >= 0) then {_price = selectMin [_price, _sellCap]};

		_price = round (_price * _amount);

		if ([false, _item, _amount] call life_fnc_handleInv) then {

			// Cartel Taxes
			(wongs_flag getVariable ["ga_capData", [0, "Neutral", 0.5]]) params [
				"_flagGangID",
				"_flagGangName",
				"_progress"
			];

			private _extra = "";
			private _inTurf = (player inArea "turf_area_rodo_flag" || player inArea "turf_area_zaros_flag" || player inArea "turf_area_panagia_flag" || player inArea "turf_area_syrta_flag");
			private _cut = switch (true) do {
				case ((_shopType == "wongs") && !(life_wongsCartel select 0) && !("syrta" in _ownedTurfs)): {floor (_price * 0.10)};
				case ((_shopType == "heroin") && !(life_turfTax select 0) && _inTurf): {floor (_price * 0.20)};
				default {0};
			};

			if ((_shopType == "wongs") && !(life_wongsCartel select 0) && ((call life_adminLevel) <= 2) && !(_item in ["rum_0", "scotch_0", "scotch_3"]) && !("syrta" in _ownedTurfs)) then {
				// 10% added to wongs triad
				private _updateVal = (life_wongsCartel select 1);
				_updateVal = _updateVal + _cut;
				_price = _price - _cut;
				life_wongsCartel set [1, _updateVal];

				_extra = format [", after a $%1 cut was taken by the owner of Wong Triad.", [_cut] call life_fnc_numberText];
			};

			if ((_shopType == "heroin") && !(life_turfTax select 0) && _inTurf && ((call life_adminLevel) <= 2)) then {
				// 20% added to turf owner
				private _updateVal = (life_turfTax select 1);
				_updateVal = _updateVal + _cut;
				_price = _price - _cut;
				life_turfTax set [1, _updateVal];

				private _nearestFlag = (nearestObjects [player, ["Flag_Red_F", "FlagPole_F"], 500] select 0);
				private _flagName = ["Rodopoli", "Syrta", "Panagia", "Zaros"] param [[rodo_flag, syrta_flag, panagia_flag, zaros_flag] find _nearestFlag, "Capture Point"];
				_extra = format [", after a $%1 cut was taken by the owner of the %2", [_cut] call life_fnc_numberText, format ["%1 Turf", _flagName]];
			};

			// Drug tracing
			if (_shopType in ["wongs", "heroin"]) then {
				if ((((life_lastPersistVar select 0) isEqualTo "ga_drugtrace") && ((life_lastPersistVar select 1) < time)) || !((life_lastPersistVar select 0) isEqualTo "ga_drugtrace")) then {
					[[getPlayerUID player, "ga_drugtrace", time],"TON_fnc_varPersist", 2] spawn life_fnc_MP;
					life_lastPersistVar = ["ga_drugtrace", (time + 30)];
					[] spawn{
						private _time = time;
						waitUntil {uiSleep 1; (life_cash isEqualTo 0) || ((time - _time) > 400)};
						if (life_cash isEqualTo 0) then {[[getPlayerUID player, "ga_drugtrace", -1000],"TON_fnc_varPersist", 2] spawn life_fnc_MP;};
					};
				};
			};

			_control ctrlEnable false;

			life_cash = (round(life_cash + _price)) max 0;
			life_ucashCacheC = ((life_cash / 2) + 5);
			[0] call life_fnc_ClupdatePartial;

			systemChat format ["You sold %1 %2 for $%3%4", _amount, _itemName, [_price] call life_fnc_numberText, _extra];
			//PlaySound "purchase";

			private _index = life_soldVItems findIf {_x select 0 == _itemName};
			if (_index isEqualTo -1) then {
				life_soldVItems pushBack [_itemName, _amount, _cut, _price, _item];
			}	else {
				private _oldValues = life_soldVItems select _index;
				_oldValues params ["_itemName", "_xAmount", "_tax", "_prePrice", "_cfgName"];
				life_soldVItems set [_index, [_itemName, _xAmount + _amount, _tax + _cut, _prePrice + _price, _cfgName]];
			};

			[format ["%1%2", _item, "_sold"], _amount] call life_fnc_statArrUpdate; // Ex: bluemeth_sold

			// if (_item in ["uraniump", "cokebrick", "bluemeth", "moonshine", "moonshinep", "oyster", "oysterfry"]) then {
			// 	[format ["%1%2", _item, "_sold"], _amount] call life_fnc_statArrUpdate; // Ex: bluemeth_sold
			// } else {
			// 	[_item, _amount] call life_fnc_statArrUpdate;
			// };
			// if (_item isEqualTo "goldbar") then {["goldsold", 1] call life_fnc_statArrUpdate;};

			// HandleQuestActions (Search me to find all handlers)
			["sell", _item, _amount] call life_fnc_handleQuest;
			if (_item in ["salema", "ornate", "mackerel", "tuna", "mullet", "catshark"]) then {
				["sell", "fish", _amount] spawn life_fnc_handleQuest;
			};

			if (_price > 2500) then {
				[0] call life_fnc_ClupdatePartial;
				[true] call life_fnc_saveGear;
			};

			[_shopType, _mainItemListSelect] call life_fnc_virtualShopUpdate;

			[["-ITEMSOLD-", player, (profileName), format ["sold %1 %2 for $%3 at POS: %4", [_amount] call life_fnc_numberText, ["getName", _item] call life_fnc_virtItemCfg, [_price] call life_fnc_numberText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
		};
	};
};
