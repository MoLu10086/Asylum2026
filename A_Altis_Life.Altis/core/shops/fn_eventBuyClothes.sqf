
// File: fn_eventBuyClothes.sqf
// Description: Free copy of fn_buyClothes.sqf used by the admin Event Rebel Crate.
// Applies the currently previewed outfit at no cost - no tax, no cartel cut, no cash/Blood Money charge.

// Gather all old gear classes
private _oldLoadout = parseSimpleArray format["%1", _this select 0];
if !(_oldLoadout isEqualType []) exitWith {};

// Init old loadout
_oldLoadout params ["_type", "_oldUniform", "_oldHeadgear", "_oldGlasses", "_oldVest", "_oldBackpack"];

// Items excluded from this free event shop, per shop type - backstop in case one got equipped
private _excludedItems = switch (_type) do {
	case "rebcloth": {["V_HarnessOGL_brn"]};
	default {[]};
};
if ((vest player) in _excludedItems) exitWith {
	removeVest player;
	if !(_oldVest isEqualTo "") then {player addVest _oldVest;};
	["That item is not available here.", "basic"] spawn life_fnc_handleMessage;
	closeDialog 0;
};

[["-EVENTCLOTHESBOUGHT-", player, (profileName), format ["received FREE event clothing, Uniform: %1, Headgear: %2, Goggles: %3, Vest: %4, Backpack: %5, POS: %6", (uniform player), (headgear player), (goggles player), (vest player), (backpack player), getPosATL player]], "TON_fnc_logIt", 2, false, false] spawn life_fnc_MP;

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

["You have received your event clothing for free.", "basic"] spawn life_fnc_handleMessage;

life_clothingShop_skins = ["",""];
life_clothesPurchased = true;
while {dialog} do {closeDialog 0};
