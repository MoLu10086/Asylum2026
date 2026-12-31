#include "..\..\macro.h"
// File: fn_buyHouse.sqf
// Author: Tonic
// Description: Buys the house?

if ([] call life_fnc_checkIntegrity) exitWith {};

params [
	["_house",objNull,[objNull]]
];

//-- Server 2 LockDown Code (SEARCH ME TO REMOVE ALL INSTANCES)
if (ASY_Server isEqualTo 2) exitWith {
	["Home buying is currently disabled on Server 2.", "basic"] spawn life_fnc_handleMessage;
};

if !(alive _house) exitWith {["The building you're trying to buy is too damaged at this time for purchasing. Please wait until after a server restart to purchase this home.", "basic"] spawn life_fnc_handleMessage;};
if (damage _house > 0.15) exitWith {["The building you're trying to buy is too damaged at this time for purchasing. Please wait until after a server restart to try and purchase this home.", "basic"] spawn life_fnc_handleMessage;};
if (life_houseTxn) exitWith {["You are currently in the process of buying or selling a home.", "basic"] spawn life_fnc_handleMessage;};
if (isNull _house) exitWith {};
if !(_house isKindOf "House_F") exitWith {};
if !(playerSide isEqualTo civilian) exitWith {};
if !(license_civ_home) exitWith {["You do not have a home owners license!", "basic"] spawn life_fnc_handleMessage;};
if (!isNil {(_house getVariable "ga_house_sold")}) exitWith {["This house was recently sold and is still being processed by the server.", "basic"] spawn life_fnc_handleMessage;};
if (life_action_in_use) exitWith {["You are currently busy performing another action...", "basic"] spawn life_fnc_handleMessage;};
if (_house getVariable ["ga_restricted_house", false]) exitWith {["This house cannot be purchased.", "basic"] spawn life_fnc_handleMessage;};
if (!(_house getVariable ["ga_homeOwner", ""] isEqualTo "") && (_house getVariable ["ga_house_price",-1] isEqualTo -1)) exitWith {["This house is already owned and not for sale!", "basic"] spawn life_fnc_handleMessage;};
if (isNil {_house getVariable "ga_house_price"} && !(isNil {_house getVariable "ga_houseID"})) exitWith {["This house is already owned and not for sale!", "basic"] spawn life_fnc_handleMessage;};
if (_house getVariable ["notBuyable",false]) exitwith {};
if ((SRV_dominationEvent select 0) && (Player inPolygon life_polygonDomination)) exitWith {["You can not buy this house during domination", "basic"] spawn life_fnc_handleMessage; closeDialog 0};

closeDialog 0;

private _forSale = if (_house getVariable ["ga_house_price",-1] > 0) then {true} else {false};

if !((typeOf _house) in life_houseTypes) exitWith {};

private _buyPrice = ["getBuyPrice", typeof _house] call life_fnc_houseConfig;
private _sellPrice = ["getSellPrice", typeof _house] call life_fnc_houseConfig;
private _physInv = ["getPhysicalUpgrades", typeof _house] call life_fnc_houseConfig;
private _virtInv = ["getVirtualUpgrades", typeof _house] call life_fnc_houseConfig;

private _maxPhys = ((_physInv select ((count _physInv) - 1)) select 0);
private _maxVirt = ((_virtInv select ((count _virtInv) - 1)) select 0);
private _curPhys = 0;
private _curVirt = 0;
private _hasBarrel = "EMPTY";
private _hasGreenhouse = "EMPTY";
private _hasLeadContainer = "EMPTY";
private _canAgeBarrel = if !((typeOf _house) in ["Land_i_Garage_V1_F","Land_i_Garage_V2_F","Land_i_Garage_V1_dam_F","Land_i_Garage_V2_dam_F"]) then {"supports"} else {"does not support"};
private _canAgeGreenhouse = if !((typeOf _house) in ["Land_i_Garage_V1_F","Land_i_Garage_V2_F","Land_i_Garage_V1_dam_F","Land_i_Garage_V2_dam_F"]) then {"supports"} else {"does not support"};
private _canAgeLeadContainer = if !((typeOf _house) in ["Land_i_Garage_V1_F","Land_i_Garage_V2_F","Land_i_Garage_V1_dam_F","Land_i_Garage_V2_dam_F"]) then {"supports"} else {"does not support"};

if (_forSale) then {
	_curPhys = _house getVariable ["ga_phys_cap", -1];
	_curVirt = _house getVariable ["ga_vcap", -1];
	_buyPrice = _house getVariable ["ga_house_price", -3];
	_hasBarrel = if (_house getVariable ["ga_housebarrel", false]) then {"This building has the aging upgrade already purchased."} else {"This building does not currently have the aging upgrade."};
	_hasGreenhouse = if (_house getVariable ["ga_greenhouse", false]) then {"This building has the greenhouse upgrade already purchased."} else {"This building does not currently have the greenhouse upgrade."};
	_hasLeadContainer = if (_house getVariable ["ga_houseleadcontainer", false]) then {"This building has the lead container upgrade already purchased."} else {"This building does not currently have the lead container upgrade."};
};

if (_curVirt isEqualTo -1 || _curPhys isEqualTo -1 || _buyPrice isEqualTo -3) exitWith {["An error has occurred. Try again...","basic"] spawn life_fnc_handleMessage;};
if (_buyPrice isEqualTo -1 || {_sellPrice isEqualTo -1}) exitWith {};

life_action_in_use = true;

private _text = if (_forSale) then {
	format ["This house is for sale by owner for $%1. It currently is upgraded to %2 physical inventory of %3 max and %4 virutal inventory of %5 max. %6. %7. %8.", [_buyPrice] call life_fnc_numberText, _curPhys, _maxPhys, _curVirt, _maxVirt, _hasBarrel, _hasGreenhouse, _hasLeadContainer]
} else {
	_tax = (_buyPrice * (call life_fnc_getGovTax));
	_buyPrice = (_buyPrice + _tax);
	format ["This house is available for $%1, including a tax of $%7. It can hold up to %2 physical inventory and %3 virtual inventory. This building %4 the aging of liquor. This building %5 a greenhouse. This building %6 a lead container.", [_buyPrice] call life_fnc_numberText, _maxPhys, _maxVirt, _canAgeBarrel, _canAgeGreenhouse, _canAgeLeadContainer, [_tax] call life_fnc_numberText]
};

if (ASY_Server isEqualTo 2) then {
	_text = format ["WARNING: It is unknown how long Server 2 will be available for. If Server 2 is to be shut down, you will not receive compensation for the house or its contents. %1", _text];
};

private _action = [
	_text,
	"Buy House",
	"Purchase",
	"Cancel"
] call life_fnc_guiMessage;

if !(_action) exitWith {closeDialog 0; ["You have decided to not purchase the home at this time.", "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};
if (scriptAvailable(60)) exitWith {["You cannot rapidly purchase houses!", "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};
if (count life_houses >= (call life_houseLimit) && (call life_adminLevel) != 4) exitWith {[format ["You currently own the max limit of buildings on the server. Limit: %1", call life_houseLimit], "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};
if ((life_atmcash < _buyPrice) && (life_cash < _buyPrice)) exitWith {[format ["You do not have %1 in your bank or on-hand to purchase this building.",[_buyPrice] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};
if (life_houseTxn) exitWith {["You are currently in the process of buying or selling a home.", "basic"] spawn life_fnc_handleMessage;};

// Max shed limit
private _shedCount = 0;
{
	private _position = parseSimpleArray (_x select 0);
	private _house = [_position] call life_fnc_getHouseAtPosition;

	if !(isNull _house) then {
		if (typeOf _house in ["Land_i_Shed_Ind_F"]) then {
			_shedCount = _shedCount + 1;
		};
	};
} forEach life_houses;
if (_shedCount >= call life_shedLimit && typeOf _house in ["Land_i_Shed_Ind_F"] && (call life_adminLevel) != 5) exitWith {[format ["You currently own the max limit of sheds on the server. Limit: %1", call life_shedLimit], "basic"] spawn life_fnc_handleMessage; life_action_in_use = false;};

life_houseTxn = true;

if (life_cash >= _buyPrice) then {
	life_cash = life_cash - _buyPrice;
	life_ucashCacheC = ((life_cash / 2) + 5);
} else {
	life_atmcash = life_atmcash - _buyPrice;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);
};

[6] call life_fnc_ClupdatePartial;

if !(_forSale) then {
	[[player, getPlayerUID player, _house, _buyPrice],"TON_fnc_addHouse",false,false] spawn life_fnc_MP;
	["Contacting the Altis Realtor Group to send an offer...", "basic"] spawn life_fnc_handleMessage;
} else {
	[[player, getPlayerUID player, _house, _buyPrice],"TON_fnc_transferHouse",false,false] spawn life_fnc_MP;
	["Contacting the Altis Realtor Group to transfer ownership...", "basic"] spawn life_fnc_handleMessage;
};
