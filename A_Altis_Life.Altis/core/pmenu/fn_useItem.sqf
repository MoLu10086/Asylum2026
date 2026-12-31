// File: fn_useItem.sqf
// Author: Tonic
// Description: Main function for item effects and functionality through the player menu.

if ([] call life_fnc_checkIntegrity) exitWith {};

disableSerialization;
if (player getVariable ["ga_restrained", false]) exitWith {};
if ((lbCurSel 361001) isEqualTo -1) exitWith {["You need to select an item first!", "basic"] spawn life_fnc_handleMessage};
private _item = lbData[361001, lbCurSel 361001];

switch (true) do {
	case (_item isEqualTo ""): {["Loot crate keys are used to open loot crates, which can get you awesome and rare rewards. You can find loot crates while exploring the world, but they can also be purchased from the market.", "basic"] spawn life_fnc_handleMessage;};

	case ((_item isEqualTo "water") || (_item isEqualTo "coffee") || (_item isEqualTo "soda")): {

		// If item remove was successful
		if ([false, _item, 1] call life_fnc_handleInv) then {

			// Update thirst
			asyv_thirst = 100;
			if (life_revive_fatigue isEqualTo 0) then {player setFatigue 0};
			[] call life_fnc_hudUpdate;

			[_item, 1] call life_fnc_statArrUpdate;
		};
	};

	case (_item in ["beer","moonshine","scotch_1","scotch_2","scotch_3","rum_0","rum_1","rum_2","rum_3"]): {
		[_item] spawn life_fnc_drinkAlcohol;
	};

	case (_item in ["canna_bong", "canna_rig", "canna_joint", "canna_vape", "canna_papers"]): {
		[_item] spawn life_fnc_cannabisItems;
	};

	case (_item in ["spraycan"]): {
		['sprayMenu'] call life_fnc_createDialog;
	};

	case (_item in ["marijuanam", "marijuana"]): {["You must roll this into a joint or pack a bowl for a bong to smoke it!", "basic"] spawn life_fnc_handleMessage;};

	case (_item isEqualTo "ducttape"): {

		// Check if player could create a shank
		if (([false, "plateMetal",1] call life_fnc_handleInv) && ([false, "ducttape", 1] call life_fnc_handleInv)) exitWith {

			// Give player a shank
			[true, "shank", 1] call life_fnc_handleInv;
			["You crafted a shank from this piece of sharp scrap metal and duct tape.", "basic"] spawn life_fnc_handleMessage;
		};
		["You could craft a shank with this if you had something hard and sharp.", "basic"] spawn life_fnc_handleMessage;
	};

	case (_item isEqualTo "campfire"): {
		[] spawn life_fnc_campFire;
	};

	case (_item isEqualTo "blindfold"): {
		if (([false, _item, 1] call life_fnc_handleInv)) then {
			[] spawn life_fnc_blindfold;
		};
	};

	// loot crates (Legacy Clothing Skins / Legacy Vehicle Horns / Legacy Vehicle Skins)
	case ((_item in ["","lootcrate1"]) && (life_inv_lootcrate1 > 0)): {[1] call life_fnc_inspectLootCrate};
	case ((_item in ["","lootcrate2"]) && (life_inv_lootcrate2 > 0)): {[2] call life_fnc_inspectLootCrate};
	case ((_item in ["","lootcrate3"]) && (life_inv_lootcrate3 > 0)): {[3] call life_fnc_inspectLootCrate};

	// crate keys
	case (_item isEqualTo "cratekey_0" && {life_lootKeys select 0 > 0}): {[1] call life_fnc_inspectLootCrate};
	case (_item isEqualTo "cratekey_1" && {life_lootKeys select 1 > 0}): {[2] call life_fnc_inspectLootCrate};
	case (_item isEqualTo "cratekey_2" && {life_lootKeys select 2 > 0}): {[3] call life_fnc_inspectLootCrate};

	// Gift Items
	case (_item in ["giftAdmin", "giftHallo", "giftXmas"]): {[_item] call life_fnc_openGift;};

	// case (_item == "woodaxe"): {[] spawn life_fnc_woodAxe};

	case (_item in ["defib","bloodbag"]): {titleText["This item is used via the action menu while looking at an injured person.","PLAIN DOWN"]};

	case (_item isEqualTo "redgull"): {
		while {dialog} do {closeDialog 0};
		[] spawn life_fnc_redgull;
	};

	case (_item isEqualTo "pparachute"): {[] spawn life_fnc_pocketparachute;};

	case (_item isEqualTo "vammo"): {[] spawn life_fnc_vehAmmo};

	case (_item isEqualTo "protest"): {[] spawn life_fnc_protest};

	case (_item in ["roadBarrierSmall","roadConelight","roadCone","roadBarrier","cncBarrier","cncBarrierL","barGate","bagwallshort","bagwalllong","bagwallround","razorwire","ied"]): {
		if (playerSide isEqualTo independent) exitWith {["The ability to place road objects is restricted at this time.", "basic"] spawn life_fnc_handleMessage;};
        [_item] spawn life_fnc_holdObject;
    };

	//case(_item isEqualTo "ladder"): {
	// if !(life_roleSWAT isEqualTo 2) exitWith {["This can only be used by the SWAT team leader", "basic"] spawn life_fnc_handleMessage};
	// [_item] spawn life_fnc_placeObject;
	//};


	case (_item isEqualTo "pcp"): {
		if ([false, _item, 1] call life_fnc_handleInv) then {
			[] spawn life_fnc_pcp;
		};
	};

	case (_item isEqualTo "spikeStrip"): {
		if (([false,_item,1] call life_fnc_handleInv)) then {[] spawn life_fnc_spikeStrip};
	};

	case (_item isEqualTo "excavator"): {[] spawn life_fnc_searchWreck};

	case (_item isEqualTo "nitro"): {[cursorObject] spawn life_fnc_nitro};

	case (_item isEqualTo "speedbomb"): {[] spawn life_fnc_speedBomb;};

	case (_item isEqualTo "ignitionbomb"): {
		if (isNull objectParent player) then {
			["You must be in the driver seat of a vehicle to use this."] spawn life_fnc_handleMessage;
		} else {
			closeDialog 0;
			[vehicle player] spawn life_fnc_ignBomb;
		};
	};

	case (_item in ["caralarm", "airalarm"]): {[cursorObject, _item] spawn life_fnc_alarm};

	case (_item isEqualTo "manflesh"): {["Human organs can't be eaten. Maybe if they were cooked on a fire?", "basic"] spawn life_fnc_handleMessage};

	case (_item isEqualTo "fuelF"): {
		if !((vehicle player) isEqualTo player) exitWith {["You can't refuel the vehicle while in it!", "basic"] spawn life_fnc_handleMessage};
		[] spawn life_fnc_jerryRefuel;
	};

	case (_item isEqualTo "adrenalineShot"): {[nil, nil, nil, player] spawn life_fnc_adrenal1neShot;};

	case (_item isEqualTo "lockpick"): {[cursorObject, false] spawn life_fnc_lockpick};

	case (_item isEqualTo "boltCutter"): {
		if (cursorObject isKindOf "CAManBase") then {[cursorObject, true] spawn life_fnc_lockpick;};
	};

	case (_item in ["manfleshp","berry","apple","salema","ornate","mackerel","tuna","mullet","catshark","turtle","turtlesoup","donuts","tbacon","peach","redburger","chickenp","dogp","sheepp","goatp","rabbitp","snakep","kebab","donerkebab","pizza_cheese","pizza_pepperoni", "pizza_hawaiian", "pizza_supreme"]): {[_item] call life_fnc_eatFood};

	case (_item isEqualTo "tracker"): {[cursorObject] spawn life_fnc_tracker};

	case (_item in ["cocainep", "cokebrick"]): {[] spawn life_fnc_cocaine};

	case (_item isEqualTo "heroinp"): {[] spawn life_fnc_heroin};

	case (_item in ["meth", "bluemeth"]): {[] spawn life_fnc_meth};

	case (_item in ["lsd_0", "lsd_1"]): {[_item] spawn life_fnc_lsd};

	case (_item isEqualTo "crankp"): {[] spawn life_fnc_crank};

	case (_item in ["tent1", "tent2"]): {[_item] spawn life_fnc_tent};

	case (_item isEqualTo "bank_money"): {
    if (playerSide isEqualTo west) then {
        ["This item must be seized via HQ/Vehicle", "basic"] spawn life_fnc_handleMessage;
    } else {
        if ((serverTime - (life_bank_robbed select 1)) < 400) exitWith {["The dye packs are still active, so you can't break the money bands yet.", "basic"] spawn life_fnc_handleMessage;};
        life_cash = life_cash + life_inv_bank_money;
        life_ucashCacheC = ((life_cash / 2) + 5);
        [format["You have broken down %1 banded bank money into cash.", [life_inv_bank_money] call life_fnc_numberText], "basic"] spawn life_fnc_handleMessage;
        ["bankmoneyconv", life_inv_bank_money] call life_fnc_statArrUpdate;
        life_inv_bank_money = 0;
    };
};

	case (_item isEqualTo "treasuremap"): {[] spawn life_fnc_treasureMapOpen;};

	case (_item isEqualTo "medDrop"): {

		if !(playerSide isEqualTo independent) exitWith {["This signal flare is for medics only!", "basic"] spawn life_fnc_handleMessage;};
		if !((call life_medicLevel) >= 3) exitWith {["Your medic rank does not permit using this!", "basic"] spawn life_fnc_handleMessage;};

		// Limit to 1 active crate
		private _nearCrates = vehicles select {((typeOf _x) isEqualTo "C_IDAP_supplyCrate_F") && ((((_x getVariable ["ga_vehOwners", [["", ""]]]) select 0) select 0) isEqualTo (getPlayerUID player))};
		if (count _nearCrates >= 1) exitWith {["You can only have one active supply crate!", "basic"] spawn life_fnc_handleMessage;};

		// Last crate time check
		if (SRV_lastMedSupply > serverTime - 900) exitWith {["You can only call a supply crate every 15 minutes.", "basic"] spawn life_fnc_handleMessage;};

		if !([false, "medDrop", 1] call life_fnc_handleInv) exitWith {};

		[[player], "TON_fnc_medSupplySpawn", 2] call life_fnc_MP;
	};

	case (_item isEqualTo "painkillers"): {[] spawn life_fnc_usePainkillers};

	case (_item in ["ifrit", "ammo", "orca", "weapDrop", "hummingbird", "boxtruck", "qilin"]): {
		if !(playerSide isEqualTo civilian) exitWith {["This care package can only be called in by civilians!", "basic"] spawn life_fnc_handleMessage;};
		if ((player distance (getMarkerPos "city") < 800) || (player distance (getMarkerPos "civ_spawn_1") < 800) || (player distance (getMarkerPos "civ_spawn_3") < 800) || (player distance (getMarkerPos "donor_town") < 800) || (player distance (getMarkerPos "civ_spawn_4") < 800) || (player distance (getMarkerPos "civ_spawn_2") < 800)) exitWith {["You're too close to a town. The aircraft cannot be called here.", "basic"] spawn life_fnc_handleMessage;};
		if !(isNull objectParent player) exitWith {["You cannot request a care package while inside another vehicle.", "basic"] spawn life_fnc_handleMessage;};
		if (player distance (getMarkerPos "casino_marker") < 350) exitWith {["You're too close to the casino's restricted airspace.", "basic"] spawn life_fnc_handleMessage;};
		if (surfaceIsWater (getPosATL player)) exitWith {["You cannot request a care package in water.","basic"] spawn life_fnc_handleMessage;};
		if (player distance (getMarkerPos "courtroom") < 300) exitWith {["Really???","basic"] spawn life_fnc_handleMessage;};
		if (player distance (getMarkerPos "Respawn_west") < 1000) exitWith {["Really???","basic"] spawn life_fnc_handleMessage;};
		if ((count (nearestTerrainObjects [(getPosATL player), ["House"], 4, true, true])) > 0) exitWith {["You're too close to a house. It could end up on the roof.", "basic"] spawn life_fnc_handleMessage;};

		// Care package talent requirements
		private _carePackageTalents = [
			["ifrit", 50],
			["hummingbird", 48],
			["orca", 49],
			["boxtruck", 46],
			["qilin", 47],
			["weapDrop", -1],
			["ammo", -1]
		];

		private _talentID = (_carePackageTalents select {_x select 0 isEqualTo _item}) param [0, [-1, -1]] select 1;
		if (_talentID > -1 && !((_talentID in life_infamy_talents) || (_talentID in life_honor_talents))) exitWith {["You do not have the required prestige talent to call this care package.", "basic"] spawn life_fnc_handleMessage;};

		if !([false, _item, 1] call life_fnc_handleInv) exitWith {};
		[[player, _item], "TON_fnc_rebelCarePackages", 2] call life_fnc_MP;
	};

	case (_item in ["quad", "hatchback", "offroad", "hatchback2"]): {[_item] spawn life_fnc_pocketCars};

	case (_item isEqualTo "distressBeacon"): {[] spawn life_fnc_distressBeacon;};

	default {["This item is not usable", "basic"] spawn life_fnc_handleMessage;};
};

// Update dialogs
[false] spawn life_fnc_inventory;
[] call life_fnc_hudUpdate;
