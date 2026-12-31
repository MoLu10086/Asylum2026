
// File: fn_buyClothes.sqf
// Author: Tonic & Pizza Man
// Description: Buys the current set of clothes and closes out of the shop interface.

// Error checks
if (life_clothing_purchase isEqualTo [0,0,0,0]) exitWith {titleText ["You didn't choose the clothes you wanted to buy", "PLAIN DOWN"]};

// Gather all old gear classes
private _oldLoadout = parseSimpleArray format["%1", _this select 0];
if !(_oldLoadout isEqualType []) exitWith {};

// Init old loadout
_oldLoadout params ["_type", "_oldUniform", "_oldHeadgear", "_oldGlasses", "_oldVest", "_oldBackpack"];

// Init
private _price = 0;
private _exit = false;
private _needCashItems = ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"];
private _currencyVar = if !(life_bloodMoneyShop) then {life_cash} else {life_bloodMoney};
private _currency = if !(life_bloodMoneyShop) then {"cash"} else {"Blood Money"};
private _govTaxed = ["civ", "cop", "skip", "dive", "copdive", "kart", "barber", "faces", "med"];

// Total the price of the outfit
{if !(_x isEqualTo 0) then {_price = _price + _x}} forEach life_clothing_purchase;
private _currencyText = if !(life_bloodMoneyShop) then {format ["$%1", [_price] call life_fnc_numberText]} else {format ["%1", [_price] call life_fnc_numberText]};

// Check if player owns cartel
if (_type == "rebcloth") then {
	private _pointData = arms_flag getVariable ["ga_capData", [0,"Neutral",-1]];
	_pointData params ["_flagGangID", "", "_progress"];
	if (_flagGangID isEqualTo 0) exitWith {};
	// life_armsCartel = [owner?,amount to send,gangid of owner]
	life_armsCartel = [false,0,_flagGangID];

	if ((count life_gang_data) > 0) then {
		if ([life_gang_data select 0, arms_flag] call life_fnc_doesGangGetCartelBenefits) then {
			life_armsCartel set [0, true];
		};
	};
};

{
	// Switch for old item
	private _oldItem = switch (_x) do {
		case (uniform player): {_oldUniform};
		case (headgear player): {_oldHeadgear};
		case (goggles player): {_oldGlasses};
		case (vest player): {_oldVest};
		case (backpack player): {_oldBackpack};
		default {_x};
	};

	// Check if player meets the cost requirement
	if ((_x in _needCashItems) && !(_oldItem isEqualTo _x) && (_currencyVar < _price)) exitWith {

	 	// Inform player that full cash amount is needed for item
		[format ["You do not have enough %1 on you to pay for this. You need %2.", _currency, _currencyText], "basic"] spawn life_fnc_handleMessage;

		// Exit
		_exit = true;
	};
} forEach [vest player, uniform player, backpack player, headgear player];

// Check to exit
if (_exit) exitWith {closeDialog 0};

// Check if player can pay cash or credit
if !(life_bloodMoneyShop) then {
	if !([_price] call life_fnc_debitCard) exitWith {_exit = true};
} else {
	if (life_bloodMoney < _price) exitWith {_exit = true};
	private _bmCost = _price;
	life_bloodMoney = life_bloodMoney - _bmCost;
	life_bloodMoneyCacheC = ((life_bloodMoney / 2) + 7);
};

if (_exit) exitWith {
	closeDialog 0;
	if (life_bloodMoneyShop) then {[format ["You do not have enough Blood Money to pay for this. You need %1.", _price], "basic"] spawn life_fnc_handleMessage};
};

private _rebelOutposts = ["Rebelop_1", "Rebelop_2", "Rebelop_3", "Rebelop_8", "Rebelop_5", "Rebelop_6", "Rebelop_12", "Rebelop_7"];
if !(({player distance (getMarkerPos _x) <= 200} count _rebelOutposts) isEqualTo 0) then {["moneyspentrebel", _price] call life_fnc_statArrUpdate;};

private _extra = "";
private _cut = 0;

// 8% to arms dealer
if ((_type isEqualTo "rebcloth") && !(life_armsCartel select 0)) then {
	_cut = floor ((_price) * 0.08);
	private _updateVal = (life_armsCartel select 1);
	_updateVal = _updateVal + _cut;
	life_armsCartel set [1, _updateVal];
	_extra = format [", with $%1 going to the owner of the Arms Dealer", [_cut] call life_fnc_numberText];
};

// Pay 8% to owner of arms dealer if rebel
if (!((life_armsCartel select 2) isEqualTo -1) && !((life_armsCartel select 1) isEqualTo 0)) then {
	[[0, 0, life_armsCartel select 1], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
	// life_armsCartel = [owner?,amount to send,gangid of owner]
	life_armsCartel = [false, 0, -1];
};

if ((call life_adminLevel) <= 2) then {
    // Add money to pot while in domination rebel
    if ((SRV_dominationEvent select 0) &&  ({player distance getMarkerPos format ["gangf_rebel_c_%1", _x] < 170} count [0,1] > 0)) then {
        ([] call life_fnc_getDominationTaxRate) params ["_govRate", "_lottoRate", "_potRate"];
        ["payDominationPot", [_price]] spawn life_fnc_govSystem;
        _extra = format [", contributing $%1 to the Domination event prize pool, $%2 to the governor and $%3 to the lottery!", [_price * _potRate] call life_fnc_numberText, [_price * _govRate] call life_fnc_numberText, [_price * _lottoRate] call life_fnc_numberText];
    } else {
		// Tax paid to gov
		if (_type in _govTaxed) then {
			private _updateVal = (life_govTax select 1);
			_cut = floor ((_price) * (call life_fnc_getGovTax));
			_updateVal = _updateVal + _cut;
			life_govTax set [1, _updateVal];
			_extra = format [", including a tax of $%1", [_cut] call life_fnc_numberText];
		};

		// Pay taxes to govenor
		if (!(_type isEqualTo "rebcloth") && !(life_govTax param [0, false])) then {
			if (!((life_govTax select 2) isEqualTo -1) && !((life_govTax select 1) isEqualTo 0)) then {
				["payGovernorTax", [(life_govTax param [1, 0])]] spawn life_fnc_govSystem;
				life_turfTax set [1, 0]; // Reset cash
			};
		};
    };
};

[format ["You have purchased your clothing for $%1", [_price] call life_fnc_numberText] + _extra + ".", "basic"] spawn life_fnc_handleMessage;

[["-CLOTHESBOUGHT-", player, (profileName), format ["purchased clothes for $%1, Uniform: %2, Headgear: %3, Goggles: %4, Vest: %5, Backpack: %6, POS: %7", [_price] call life_fnc_numberText, (uniform player), (headgear player), (goggles player), (vest player), (backpack player), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

// Exit and texture the uniforms if needed
life_clothingShop_skins params ["_uniformTexture", "_backpackTexture"];

if !(_uniformTexture isEqualTo "") then {
	player setObjectTextureGlobal [0, _uniformTexture];
	private _idx = [uniform player, "getID", _uniformTexture] call life_fnc_clothingTextures;
	private _textureRow = [uniform player, "getRowByID", _idx] call life_fnc_clothingTextures;

	life_uniformBackpack_skins set [0, _idx];

	if !(_textureRow param [11, ""] isEqualTo "") then {
		player setObjectTextureGlobal [1, _textureRow select 11];
	};
} else {
	if !(_oldUniform isEqualTo uniform player) then {
		life_uniformBackpack_skins set [0, -1];
	};
};

if !(_backpackTexture isEqualTo "") then {
	unitBackpack player setObjectTextureGlobal [0, _backpackTexture];
	private _idx = [backpack player, "getID", _backpackTexture] call life_fnc_clothingTextures;
	life_uniformBackpack_skins set [1, _idx];
} else {
	if !(_oldBackpack isEqualTo backpack player) then {
		life_uniformBackpack_skins set [1, -1];
	};
};

private _var = switch (playerSide) do {
	case civilian: {"ga_clothingSkinsCiv"};
	case west: {"ga_clothingSkinsCop"};
	case independent: {"ga_clothingSkinsMed"};
};

profileNamespace setVariable [_var, life_uniformBackpack_skins];

[true] call life_fnc_saveGear;

life_clothingShop_skins = ["",""];
life_clothesPurchased = true;
while {dialog} do {closeDialog 0};

// Update your face for everyone else on server
//if (_type isEqualTo "faces") then {[player, face player] remoteExecCall ["life_fnc_setFace", -2]};
