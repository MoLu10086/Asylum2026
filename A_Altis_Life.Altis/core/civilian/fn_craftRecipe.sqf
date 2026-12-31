// File: fn_craftRecipe.sqf
// Author: Paratus
// Description: Converts recipe items into another product

if ([] call life_fnc_checkIntegrity) exitWith {};

disableSerialization;
if (isNull (findDisplay 1800)) exitWith {};

params [
	["_mode", "keep", [""]]
];

private _isExchange = _mode isEqualTo "exchange";
private _isMarket = _mode isEqualTo "market";
private _sell = _isExchange || _isMarket;

private _className = lbData [1850, lbCurSel 1850];
private _recipe = [_className] call life_fnc_recipeDiscount;
private _762 = [
	"srifle_DMR_01_F",
	"srifle_EBR_F",
	"srifle_DMR_03_khaki_F",
	"srifle_DMR_03_multicam_F",
	"srifle_DMR_03_tan_F",
	"srifle_DMR_03_woodland_F",
	"srifle_DMR_06_olive_F",
	"srifle_DMR_06_camo_F",
	"arifle_SPAR_03_snd_F",
	"arifle_SPAR_03_khk_F",
	"arifle_AK12_F",
	"arifle_AKM_F"
];

private _virtual =[

];

// Recipe lines that aren't virtual inventory items, so handleInv below must not take them off the player; cash is deducted separately.
private _nonInventoryItems = [
	"life_cash"
];

if (_classname in _762 and !(license_civ_rebel) && !(_sell)) exitWith {["Crafting a 7.62mm rifle requires a rebel license.", "basic"] spawn life_fnc_handleMessage};
if (_classname in ["arifle_MX_F", "arifle_MX_khk_F"] and !(license_civ_bounty) && !(_sell)) exitWith {["Crafting this requires a bounty hunter license.", "basic"] spawn life_fnc_handleMessage};
if (_classname in _virtual && (_sell)) exitWith {["You cannot sell this item here.", "basic"] spawn life_fnc_handleMessage};
if (_isMarket && {isClass (configFile >> "CfgVehicles" >> _classname)}) exitWith {["Vehicles cannot be sold directly to the market, list them on the Asylum Exchange instead.", "basic"] spawn life_fnc_handleMessage};

private _missingItem = !(_recipe findIf {(missionNamespace getVariable (_x select 0)) < (_x select 1)} isEqualTo -1);
if (_missingItem) exitWith {["You do not have the materials required to craft this item.", "basic"] spawn life_fnc_handleMessage;};

private _cashRequired = (_recipe param [_recipe findIf {(_x select 0) isEqualTo "life_cash"}, 0]) param [1, 0];
if (life_cash < _cashRequired) exitWith {["You do not have enough cash to produce this item.", "basic"] spawn life_fnc_handleMessage};

if (isClass (configFile >> "CfgMagazines" >> _className) && {!(player canAdd _className)}) exitWith {["You don't have enough room for this.", "basic"] spawn life_fnc_handleMessage};

if (isClass (configFile >> "CfgWeapons" >> _className) && ("optic" in _classname) && {!(player canAdd _className)}) exitWith {["You don't have enough room for this.", "basic"] spawn life_fnc_handleMessage};

private _itemType = switch (true) do {
	case (_className isKindOf ["Rifle", configFile >> "CfgWeapons"]): {[!((primaryWeapon player) isEqualTo ""), "primary weapon"]};
	case (_className isKindOf ["Launcher", configFile >> "CfgWeapons"]): {[!((secondaryWeapon player) isEqualTo ""), "secondary weapon"]};
	case (_className isKindOf ["Pistol", configFile >> "CfgWeapons"]): {[!((handgunWeapon player) isEqualTo ""), "handgun"]};
	case (_className isKindOf ["Vest_Camo_Base", configFile >> "CfgWeapons"]): {[!((vest player) isEqualTo ""), "vest"]};
	case (_className isKindOf ["Vest_NoCamo_Base", configFile >> "CfgWeapons"]): {[!((vest player) isEqualTo ""), "vest"]};
	default {[false, ""]};
};

// [isDlc, isOwned, isInstalled, isAvailable, appID, DLCName]
private _dlcInfo = getAssetDLCInfo [_classname, configFile >> "CfgVehicles"];

private _action1 = true;
if (!(_classname isKindOf "Car" || _classname isKindOf "Ship" || _classname isKindOf "Air") && _dlcInfo select 0 && !(_dlcInfo select 1)) then {
	_action1 = [
		format ["You need the %1 DLC in order to re-equip this weapon if you place it on the ground or into a vehicle/crate. Purchase anyway?", _dlcInfo select 5],
		"DLC Item Confirmation",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;
};

if !(_action1) exitWith {closeDialog 0};

private _action2 = true;
private _action2 = if (_itemType select 0 && !(_sell)) then {
	[
		format ["You already have a %1 equipped, crafting another will replace it. Craft anyway?", _itemType select 1],
		"Duplicate Item Warning",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;
} else {true};

if !(_action2) exitWith {closeDialog 0};

if (isClass (configFile >> "CfgVehicles" >> _className) && !(_sell) && {life_garageCount >= call life_maxGarageVeh}) exitWith {
	closeDialog 0;
	[format ["You cannot craft more vehicles of this type into your garage until you sell (or crash) existing vehicles! The current maximum is %1 vehicles per garage.", call life_maxGarageVeh], "basic"] spawn life_fnc_handleMessage;
};

private _blockedSpawn = false;

if (isClass (configFile >> "CfgVehicles" >> _className)) then {
	private _markers = ["veh_sp_84", "veh_sp_85", "veh_sp_86", "veh_sp_91", "veh_sp_92", "veh_sp_93", "veh_sp_94", "veh_sp_95", "veh_sp_96", "veh_sp_97", "veh_sp_98"];
	private _spawnPoint = _markers param [_markers findIf {nearestObjects [getMarkerPos _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _x, ["Air"], 14] isEqualTo [] && ((player distance2D (getMarkerPos _x) <= 100))}, ""];

	if (_spawnPoint isEqualTo "") exitWith {
		["There is a vehicle currently blocking the spawn point(s).", "basic"] spawn life_fnc_handleMessage;
		closeDialog 0;
		_blockedSpawn = true;
	};
};

if (_blockedSpawn) exitWith {};

// Exchange listing setup - only when listing straight from the factory
private _isVehicleClass = isClass (configFile >> "CfgVehicles" >> _className);
private _itemDisplayName = switch (true) do {
	case (_isVehicleClass): {getText (configFile >> "CfgVehicles" >> _className >> "displayName")};
	case (isClass (configFile >> "CfgWeapons" >> _className)): {getText (configFile >> "CfgWeapons" >> _className >> "displayName")};
	case (isClass (configFile >> "CfgMagazines" >> _className)): {getText (configFile >> "CfgMagazines" >> _className >> "displayName")};
	default {_className};
};
private _askingPrice = -1;
private _listingFee = 0;
private _sellValidated = false;

if (_isExchange) then {
	private _exchangeRow = ["getItemRow", _className] call life_fnc_exchangeCfg;
	if (_exchangeRow isEqualTo []) exitWith {
		closeDialog 0;
		["This item cannot be listed on the Asylum Exchange.", "basic"] spawn life_fnc_handleMessage;
	};

	if !(SRV_exchangeIsReady) exitWith {
		closeDialog 0;
		["The Asylum Exchange is still being initialized, wait a moment!", "basic"] spawn life_fnc_handleMessage;
	};

	private _requested = missionNamespace getVariable ["life_exchangeRequested", false];
	if (!_requested) then {
		life_exchangeRequested = false;
		[[7, [0, getPlayerUID player, player]], "TON_fnc_exchangeSystemSRV", 2] call life_fnc_MP;
		waitUntil {uiSleep 0.1; life_exchangeRequested};
	};

	(missionNamespace getVariable ["life_exchangeMaxListings", [0, 0, 0]]) params ["_maxVirtualListing", "_maxPhysicalListing", "_maxVehicleListing"];

	if (_isVehicleClass && {_maxVehicleListing >= 20}) exitWith {
		closeDialog 0;
		[format ["You can only have 20 listings of vehicles in the Asylum Exchange, clear out your Asylum Exchange listings to list more. You currently have %1 vehicle listings listed.", _maxVehicleListing], "basic"] spawn life_fnc_handleMessage;
	};
	if (!_isVehicleClass && {_maxPhysicalListing >= 20}) exitWith {
		closeDialog 0;
		[format ["You can only have 20 listings of physical items in the Asylum Exchange, clear out your Asylum Exchange listings to list more. You currently have %1 physical item listings listed.", _maxPhysicalListing], "basic"] spawn life_fnc_handleMessage;
	};

	["asy_exchange_input"] call life_fnc_createDialog;
	((findDisplay 781000) displayCtrl 781001) ctrlSetText (format ["Enter the asking price for your %1", _itemDisplayName]);

	waitUntil { !(isNull (findDisplay 781000)) };
	waitUntil { (isNull (findDisplay 781000) || life_exchangeInput) };

	if !(life_exchangeInput) exitWith {};
	life_exchangeInput = false;

	private _inputedAskingPriceString = ctrlText 781002;
	private _lowerAskingPriceString = toLower _inputedAskingPriceString;
	if (("=" in _lowerAskingPriceString) || (";" in _lowerAskingPriceString) || ("setvariable" in _lowerAskingPriceString) || ("getvariable" in _lowerAskingPriceString)) then {
		[["-HACKLOG-", player, profileName, "entered a suspicious value into the exchange asking price input."], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	};
	private _isValidAskingPrice = (_inputedAskingPriceString != "") && {(_inputedAskingPriceString splitString "-0123456789.") isEqualTo []};
	_askingPrice = if (_isValidAskingPrice) then {parseNumber _inputedAskingPriceString} else {-1};

	if (_askingPrice isEqualTo -1) exitWith {
		closeDialog 0;
		[format ["You've entered %1, which isn't a real number!", _inputedAskingPriceString], "basic"] spawn life_fnc_handleMessage;
	};
	if (_askingPrice < (["getMinimumPrice", _className] call life_fnc_exchangeCfg)) exitWith {
		closeDialog 0;
		[format ["You've entered %1, but the minimum price you can input is %2!", [_askingPrice] call life_fnc_numberText, [(["getMinimumPrice", _className] call life_fnc_exchangeCfg)] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	};
	if (_askingPrice > (["getMaximumPrice", _className] call life_fnc_exchangeCfg)) exitWith {
		closeDialog 0;
		[format ["You've entered %1, but the maximum price you can input is %2!", [_askingPrice] call life_fnc_numberText, [(["getMaximumPrice", _className] call life_fnc_exchangeCfg)] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	};

	_listingFee = _askingPrice * 0.05;
	if (life_atmcash < _listingFee) exitWith {
		closeDialog 0;
		[format ["You do not have $%1 in your bank account, to afford the listing fee for this item!", [_listingFee] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	};

	private _dialogQuestion = [
		format ["Are you willing to pay a listing fee of $%1 to list your %2 on the Asylum Exchange?", [_listingFee] call life_fnc_numberText, _itemDisplayName],
		"Asylum Exchange",
		"Yes",
		"No"
	] call BIS_fnc_guiMessage;
	if !(_dialogQuestion) exitWith {
		closeDialog 0;
		["You chose not to list this item on the Asylum Exchange!", "basic"] spawn life_fnc_handleMessage;
	};

	_sellValidated = true;
};

// Guaranteed stop if the exchange listing setup above did not complete
if (_isExchange && !_sellValidated) exitWith {};

life_cash = life_cash - _cashRequired;
life_ucashCacheC = ((life_cash / 2) + 5);
[0] call life_fnc_ClupdatePartial;

{
	_x params ["_item", "_amount"];
	if !(_item in _nonInventoryItems) then {
		[false, ["getShortName", _item] call life_fnc_virtItemCfg, _amount] call life_fnc_handleInv;
	};
} forEach _recipe;

switch (true) do {
	case (_classname isKindOf "Car" || _classname isKindOf "Ship" || _classname isKindOf "Air"): {["vehiclescrafted", 1] call life_fnc_statArrUpdate;};
	case (_className isKindOf ["Rifle", configFile >> "CfgWeapons"]): {["weaponscrafted", 1] call life_fnc_statArrUpdate;};
	case (_className isKindOf ["Launcher", configFile >> "CfgWeapons"]): {["weaponscrafted", 1] call life_fnc_statArrUpdate;};
	case (_className isKindOf ["Pistol", configFile >> "CfgWeapons"]): {["weaponscrafted", 1] call life_fnc_statArrUpdate;};
};
switch (true) do {
	case (_className isKindOf "Air"): {["craft", "air", 1] call life_fnc_handleQuest;};
	case (_className in ["B_MRAP_01_F", "O_MRAP_02_F"]): {["craft", "armor", 1] call life_fnc_handleQuest;};
	case (_className in _762): {["craft", "762guns", 1] call life_fnc_handleQuest;};
};

private _blackMarket = [
	"B_G_Offroad_01_F",
	"B_G_Offroad_01_armed_F",
	"O_MRAP_02_F",
	"I_MRAP_03_F",
	"I_Heli_light_03_unarmed_F",
	"O_Heli_Light_02_unarmed_F",
	"B_Heli_Transport_03_black_F",
	"B_Heli_Transport_03_unarmed_green_F",
	"30Rnd_65x39_caseless_green",
	"20Rnd_762x51_Mag",
	"arifle_Katiba_F",
	"arifle_Katiba_C_F",
	"LMG_Mk200_F",
	"srifle_DMR_01_F",
	"srifle_EBR_F",
	"srifle_DMR_03_khaki_F",
	"srifle_DMR_03_multicam_F",
	"srifle_DMR_03_tan_F",
	"srifle_DMR_03_woodland_F",
	"srifle_DMR_06_olive_F",
	"srifle_DMR_06_camo_F",
	"arifle_AKM_F",
	"arifle_AK12_F",
	"arifle_SPAR_03_khk_F",
	"arifle_SPAR_03_snd_F",
	"LMG_03_F",
	"30Rnd_762x39_Mag_F"
];

if (_className in _blackMarket) then {
	private _infamyReward = switch (true) do {
		case (isClass (configFile >> "CfgMagazines" >> _className)): {4};
		case (isClass (configFile >> "CfgWeapons" >> _className)): {18};
		case (_isVehicleClass): {
			private _vehicleConfigRow = ["getVehicleRowParsed", "", _className] call life_fnc_vehicleConfig;
			private _buyPrice = _vehicleConfigRow select 7;

			_buyPrice * 0.004;
		};
		default {15};
	};

	[_infamyReward] call life_fnc_addInfamy;
};

// List the produced item straight on the Exchange - it never enters inventory or garage
if (_isExchange) exitWith {
	life_atmcash = life_atmcash - _listingFee;
	life_uatmcashCacheC = ((life_atmcash / 2) + 8);
	[1] call life_fnc_ClUpdatePartial;

	if (_isVehicleClass) then {
		private _markers = ["veh_sp_84","veh_sp_85","veh_sp_86","veh_sp_91","veh_sp_92","veh_sp_93","veh_sp_94","veh_sp_95","veh_sp_96","veh_sp_97","veh_sp_98"];
		private _spawnPoint = _markers param [_markers findIf {nearestObjects [getMarkerPos _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _x, ["Air"], 14] isEqualTo [] && ((player distance2D (getMarkerPos _x) <= 100))}, ""];

		if (_spawnPoint isEqualTo "") exitWith {["There is a vehicle currently blocking the spawn point(s).", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};

		private _asy_pos = getMarkerPos _spawnPoint;
		_asy_pos set [2, (_asy_pos select 2) + 1.5];

		private _vehicle = createVehicle [_classname, [random 999, random 999, 999], [], 0, "CAN_COLLIDE"];
		waitUntil {!isNil "_vehicle" && {!isNull _vehicle}};

		_vehicle lock true;
		_vehicle allowDamage false;
		_vehicle setDir (markerDir _spawnPoint);
		_vehicle setPos _asy_pos;
		_vehicle setVectorUp (surfaceNormal (_asy_pos));

		private _skinID = lbValue [1804, lbCurSel 1804];
		if (isNil "_skinID") then {_skinID = -1};

		[[player, _vehicle, getPlayerUID player, "civ", _skinID, [0,0,0,0,0,0,0,0,0]], "TON_fnc_vehicleCreate", 2] spawn life_fnc_MP;

		private _maxWaitTime = time + 10;
		waitUntil {uiSleep 0.1; (time > _maxWaitTime) || {(_vehicle getVariable ["ga_dbInfo", []]) isNotEqualTo []}};

		if ((_vehicle getVariable ["ga_dbInfo", []]) isEqualTo []) exitWith {
			deleteVehicle _vehicle;
			["Something went wrong producing your vehicle for the Asylum Exchange, please try again.", "basic"] spawn life_fnc_handleMessage;
			closeDialog 0;
		};

		private _vehiclePlateID = (_vehicle getVariable ["ga_dbInfo", []]) select 1;

		// Let TON_fnc_vehicleCreate's async INSERT land before chaining into the listing
		uiSleep 2;

		[[2, [1, player, getPlayerUID player, _classname, _askingPrice, _vehiclePlateID, _vehicle, _listingFee]], "TON_fnc_exchangeSystemSRV", 2] spawn life_fnc_MP;

		[format ["Your %1 has been listed on the Asylum Exchange for $%2 with a listing fee of $%3. If your listing fails to sell within 7 days then it will be sent to your garage!", _itemDisplayName, [_askingPrice] call life_fnc_numberText, [_listingFee] call life_fnc_numberText], "exchange"] spawn life_fnc_handleMessage;
	} else {
		[[3, [1, player, getPlayerUID player, _className, _askingPrice, 1, _listingFee]], "TON_fnc_exchangeSystemSRV", 2] spawn life_fnc_MP;

		[format ["Your %1 has been listed on the Asylum Exchange for $%2 with a listing fee of $%3. If your listing fails to sell within 7 days then it will be sent to your Asylum Exchange Storage!", _itemDisplayName, [_askingPrice] call life_fnc_numberText, [_listingFee] call life_fnc_numberText], "exchange"] spawn life_fnc_handleMessage;
	};

	[["-EXCHANGELISTED-", player, (profileName), format ["Crafted and listed a %1 directly on the Asylum Exchange for $%2, Fee: $%3", _className, [_askingPrice] call life_fnc_numberText, [_listingFee] call life_fnc_numberText]], "TON_fnc_logIt", 2] spawn life_fnc_MP;
	closeDialog 0;
};

// Sell straight to the market for instant cash - vehicles excluded, use the Exchange
if (_isMarket) exitWith {
	private _weaponPrices = life_factory_prices;
	private _price = (_weaponPrices param [_weaponPrices findIf {_className in _x}, 0]) param [1, 0];

	if (_price isEqualTo 0) exitWith {closeDialog 0};
	_price = _price * 0.65;

	if (_className in _blackMarket) then {
		private _gangID = if !(life_gang_data isEqualTo []) then {life_gang_data select 0} else {-1};
		private _cartelText = "";

		if !([_gangID, arms_flag] call life_fnc_doesGangGetCartelBenefits) then {
			private _cut = floor (_price * 0.15);
			[[0, 0, _cut], "TON_fnc_cartelSRV", false, false] spawn life_fnc_MP;
			_price = _price - _cut;
			_cartelText = format ["A $%1 cut has been taken by the Arms Cartel.", [_cut] call life_fnc_numberText];
		};

		life_cash = life_cash + _price;
		life_ucashCacheC = ((life_cash / 2) + 5);
		[0] call life_fnc_ClUpdatePartial;
		[format ["You have sold the produced item for the current market value of $%1. The funds have been given to you on hand. %2", [_price] call life_fnc_numberText, _cartelText], "basic"] spawn life_fnc_handleMessage;
	} else {
		life_atmcash = life_atmcash + _price;
		life_uatmcashCacheC = ((life_atmcash / 2) + 8);
		[1] call life_fnc_ClUpdatePartial;
		[format ["You have sold the produced item for the current market value of $%1. The funds have been deposited into your bank account.", [_price] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
	};

	[["-CRAFTING-", player, (profileName), format ["crafted a %1 and sold it directly to market for $%2 at POS: %3", _className, [_price] call life_fnc_numberText, getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
	closeDialog 0;
};

if (isClass (configFile >> "CfgMagazines" >> _className)) exitWith {
	player addMagazine _className;
	[format ["The factory has produced a %1 with your materials. You have received the item.", getText (configFile >> "CfgMagazines" >> _className >> "displayName")], "basic"] spawn life_fnc_handleMessage;

	[["-CRAFTING-", player, (profileName), format ["crafted a %1 to keep at POS: %2", getText (configFile >> "CfgMagazines" >> _className >> "displayName"), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

if (_classname in _virtual) exitWith {
	[true, _className, 1] call life_fnc_handleInv;
	[format ["The factory has produced a %1 with your materials. You have received the item.", (["getName", _className] call life_fnc_virtItemCfg)], "basic"] spawn life_fnc_handleMessage;

	[["-CRAFTING-", player, (profileName), format ["crafted a %1 to keep at POS: %2", (["getName", _className] call life_fnc_virtItemCfg), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};


if (isClass (configFile >> "CfgVehicles" >> _className)) then {
	private _markers = ["veh_sp_84","veh_sp_85","veh_sp_86","veh_sp_91","veh_sp_92","veh_sp_93","veh_sp_94","veh_sp_95","veh_sp_96","veh_sp_97","veh_sp_98"];
	private _spawnPoint = _markers param [_markers findIf {nearestObjects [getMarkerPos _x, ["Car", "Ship"], 5] isEqualTo [] && nearestObjects [getMarkerPos _x, ["Air"], 14] isEqualTo [] && ((player distance2D (getMarkerPos _x) <= 100))}, ""];

	if (_spawnPoint isEqualTo "") exitWith {["There is a vehicle currently blocking the spawn point(s).","basic"] spawn life_fnc_handleMessage; closeDialog 0};

	private _asy_pos = getMarkerPos _spawnPoint;
	_asy_pos set [2, (_asy_pos select 2) + 1.5];

	private _vehicle = createVehicle [_classname, [random 999, random 999, 999], [], 0, "CAN_COLLIDE"];
	waitUntil {!isNil "_vehicle" && {!isNull _vehicle}};

	_vehicle lock true;
	_vehicle allowDamage false;
	_vehicle setDir (markerDir _spawnPoint);
	_vehicle setPos _asy_pos;
	_vehicle setVectorUp (surfaceNormal (_asy_pos));

	private _skinID = lbValue [1804, lbCurSel 1804];
	if (isNil "_skinID") then {_skinID = -1};

	[_vehicle, [0,0,0,0], _skinID, "", [0, 0.5], false] spawn life_fnc_prepareVehicle;

	[format ["The factory has produced a %1 with your materials. You have received the keys and it is now parked outside.", getText (configFile >> "CfgVehicles" >> _className >> "displayName")], "basic"] spawn life_fnc_handleMessage;
	[[player, _vehicle, getPlayerUID player, "civ", _skinID, [0,0,0,0,0,0,0,0,0]], "TON_fnc_vehicleCreate", 2] spawn life_fnc_MP;
	[6] call life_fnc_ClupdatePartial;


	[["-CRAFTING-", player, (profileName), format ["crafted a %1 to keep at POS: %2", getText (configFile >> "CfgVehicles" >> _className >> "displayName"), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
} else {
	if ("optic" in _classname) then {
		player addItem _classname;
	} else {
		[_className, true, false, true, false] call life_fnc_handleItem;
	};

	[format ["The factory has produced a %1 with your materials. You have received the item.", getText (configFile >> "CfgWeapons" >> _className >> "displayName")], "basic"] spawn life_fnc_handleMessage;

	[["-CRAFTING-", player, (profileName), format ["crafted a %1 to keep at POS: %2", getText (configFile >> "CfgWeapons" >> _className >> "displayName"), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;
};

closeDialog 0;
