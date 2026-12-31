// File: fn_reGear.sqf
// Author: Kevin
// Description: Allows police to quick-purchase their last loadout.

if ([] call life_fnc_checkIntegrity) exitWith {};

if !(playerSide isEqualTo west) exitWith {};
if (life_activeSWAT || life_eviSpawn) exitWith {};
if (life_activeEnhancedResponse || life_eviSpawn) exitWith {};
if (life_regeared) exitWith {["You have already geared up since your last death.", "basic"] spawn life_fnc_handleMessage;};

private _weapons = (["police_weapons"] call life_fnc_weaponShopCfg) select 1;
private _equipment = (["police_equipment"] call life_fnc_weaponShopCfg) select 1;
private _weaponAddons = ["police_weapons"] call life_fnc_weaponAddons;
// Fallback prices for gear the police shops don't stock at this rank
private _nades = [["MiniGrenade", nil, 1000], ["HandGrenade", nil, 5000], ["SmokeShell", nil, 100], ["Chemlight_green", nil, 100]];
// Flat rate for anything that isn't priced anywhere
private _basePrice = 500;
private _clothing = [];

for "_i" from 0 to 4 do {
	_clothing pushBack ([_i] call life_fnc_clothing_cop);
};

_clothing params ["_uniforms", "_hats", "_glasses", "_vests", "_backpacks"];

// Flatten every price table into one lookup so a classname can only ever be charged once
private _prices = [];
{
	if (_x isEqualType []) then {_prices append _x};
} forEach [_weapons, _equipment, _weaponAddons, _uniforms, _hats, _glasses, _vests, _backpacks, _nades];

private _oldGear = life_dead_gear;

// Only rebuys what's actually missing, so a cop who kept half their kit isn't billed for the lot; the plan is priced here and handed over unchanged after the progress bar.
([_oldGear, "dead", []] call life_fnc_loadoutDiff) params ["_plan", "_priceItems"];

if (_priceItems isEqualTo []) exitWith {["You already have everything you were carrying when you died.", "basic"] spawn life_fnc_handleMessage;};

private _totalPrice = 0;

private _fnc_addPrice = {
	// [classname, count] straight off the diff, so a classname is looked up once and multiplied
	params [["_class", "", [""]], ["_count", 1, [0]]];
	if (_class isEqualTo "") exitWith {};

	private _index = _prices findIf {(_x param [0, ""]) == _class};
	if (_index isEqualTo -1) exitWith {_totalPrice = _totalPrice + (_basePrice * _count);};

	_totalPrice = _totalPrice + (((_prices select _index) param [2, 0]) * _count);
};

// Only the pieces actually being handed back - anything the player still has is not charged for,
// and every slot the diff does name is priced, so nothing comes back for free either.
{_x call _fnc_addPrice} forEach _priceItems;

// Community Event
_totalPrice = if (SRV_communityEvent select 1) then {_totalPrice - (_totalPrice * 0.5)} else {_totalPrice};

private _action = [format ["Do you wish to top your gear back up to what you were carrying before your death for a price of $%1?", [_totalPrice] call life_fnc_numberText], "Rebuy Gear?", "Yes", "No"] call BIS_fnc_guiMessage;
if !(_action) exitWith {};

if (life_atmcash < _totalPrice) exitWith {["You don't have enough money in your bank account for this gear.", "basic"] spawn life_fnc_handleMessage;};
["Now acquiring your loadout. Do not go further than 10 meters or get in a vehicle, else this process will fail.", "basic"] spawn life_fnc_handleMessage;

// Create the progress bar
disableSerialization;
private _control_group = [] call life_fnc_createProgressBar;
private _progress = _control_group controlsGroupCtrl 100;
private _pgText = _control_group controlsGroupCtrl 200;
private _text = "Regearing, please wait...";
_pgText ctrlSetText format ["%2 (1%1)...", "%", _text];
_progress progressSetPosition 0.01;
private _cP = 0.01;

life_action_in_use = true;
private _success = false;
private _startPos = getPos player;

for "_i" from 0 to 1 step 0 do {
	uiSleep 0.15;
	_cP = _cP + 0.01;
	_progress progressSetPosition _cP;
	_pgText ctrlSetText format ["%3 (%1%2)...", round(_cP * 100), "%", _text];
	if (player distance _startPos > 10) exitWith {};
	if !(life_action_in_use) exitWith {};
	if !(isNull objectParent player) exitWith {};
	if (_cp >= 1) exitWith {_success = true;};
};

// Close progress bar
[_control_group] call life_fnc_deleteProgressBar;

life_action_in_use = false;
if !(_success) exitWith {["The regearing process has failed.", "basic"] spawn life_fnc_handleMessage;};

life_atmcash = (round(life_atmcash - _totalPrice)) max 0;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;

private _handle = [_plan] spawn life_fnc_applyLoadoutDiff;
waitUntil {scriptDone _handle};

// One rebuy per death, since a second run would now hand over another full set of magazines; life_dead_gear itself is left alone since fn_revived and the gulag still read it.
life_regeared = true;

["You have been outfitted with all of your old gear.", "basic"] spawn life_fnc_handleMessage;

// HandleQuestActions (Search me to find all handlers)
["action", "regear", 1] call life_fnc_handleQuest;

life_uniformBackpack_skins = life_preRespawnUniformBackpackSkins;
[uniform player, "setUniform", ""] call life_fnc_clothingTextures;

[["-REGEAR-", player, (profileName), format ["cop regeared for $%1 at POS: %2 - %3", _totalPrice, getPosATL player, _oldGear]], "TON_fnc_logIt", 2] spawn life_fnc_MP;