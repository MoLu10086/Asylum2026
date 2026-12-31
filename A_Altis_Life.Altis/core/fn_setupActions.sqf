#include "..\macro.h"
// File: fn_setupActions.sqf
// Description: Master addAction file handler for all client-based actions.
private _asy_obj = player;
life_actions = [];

// Always Enabled AddActions


// Global on all Factions (Always Enabled)

if (life_adminMode && ((getPlayerUID player) in ["76561198990000020", "76561198990000021", "76561198990000022", "76561198990000023", "76561198990000024", "76561198990000001", "76561198990000025","76561198990000026"])) then {
	life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>Deactivate Spangle</t>",{player setVariable ["ga_supertaze",false,true];},"",1.5,false,false,"",'(player getVariable ["ga_superTaze",false])', 6]);
	life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Activate Spangle</t>",{player setVariable ["ga_supertaze",true,true];},"",1.5,false,false,"",'!(player getVariable ["ga_superTaze",false])', 6]);
};

// Playerside specific (Always Enabled)


// Toggled AddActions

// Global on all Factions (Toggled)
if (true) then {

	if ((call life_adminLevel) >= 2) then {
		// House Registration
		life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>House Registration</t>",{
			if (cursorObject getVariable ["ga_homeOwner",""] isEqualTo "") exitWith {[format ["<t color='#FF0000' align='center'><t size='1.5' align='center'>House ID:"+"</t></t><br/>%1", cursorObject getVariable ["ga_houseID", -1]], "basic"] spawn life_fnc_handleMessage;};
			[format ["<t color='#FF0000' align='center'><t size='1.5' align='center'>House Owner/ID:"+"</t></t><br/>%1 / %2", cursorObject getVariable ["ga_homeOwner", "Not found"], cursorObject getVariable ["ga_houseID", -1]], "basic"] spawn life_fnc_handleMessage;}
		,cursorObject,-1,false,false,"",'!(cursorObject getVariable ["ga_restricted_house", false]) && !isNull cursorObject && (player distance cursorObject) < 20 && typeOf cursorObject in life_houseTypes', 6]);

		// Vehicle registration
		life_actions pushBack (_asy_obj addAction ["Check Registration",{[cursorObject] call life_fnc_searchVehAction},"",0,false,false,"",
		' !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && !(cursorObject getVariable ["ga_disableVehicle", false])', 6]);
	};

	// Sit down
	if (isNull life_sittingChair) then {
		life_actions pushBack (_asy_obj addAction ["<t color='#2eeece'>Sit Down</t>",{[cursorObject] spawn life_fnc_handleChair},nil,1.5,true,true,"""",'player distance cursorObject < 3 && {([str cursorObject, "bench"] call KRON_StrInStr || [str cursorObject, "chair"] call KRON_StrInStr)} ', -1]);
	};

	// ATMs
	life_actions pushBack (_asy_obj addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,1.5,true,true,"""",'((player distance cursorObject < 3 && {typeOf cursorObject in ["Land_Mattaust_ATM","Land_atm"] || [str cursorObject,"atm_0"] call KRON_StrInStr}))', 6]);
	life_actions pushBack (_asy_obj addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,1.5,true,true,"""",'(count life_gang_data > 0) && playerSide isEqualTo civilian && (player distance cursorObject < 3 && {typeOf cursorObject in ["Land_Mattaust_ATM","Land_atm"] || [str cursorObject,"atm_0"] call KRON_StrInStr})', 6]);
	life_actions pushBack (_asy_obj addAction ["<t color='#FF7400'>Check Mailbox</t>",{[] call life_fnc_checkMailbox},nil,1.5,true,true,"""",'player distance cursorObject < 3 && ({typeOf cursorObject in ["Land_Mattaust_ATM","Land_atm"] || [str cursorObject,"atm_0"] call KRON_StrInStr})', 6]);

	// Event Rebel Crate (admin-spawned, all items free) - Civilian side only
	life_actions pushBack (_asy_obj addAction ["Event Loadout System", {[cursorObject, player, 0, "rebel"] call life_fnc_eventLoadoutMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo civilian && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event Rebel Clothing Shop", {[cursorObject, player, 0, "rebcloth"] call life_fnc_eventClothingMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo civilian && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event Rebel Weapon Shop", {[cursorObject, player, 0, "rebelwep"] call life_fnc_eventWeaponShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo civilian && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event Rebel Market", {[cursorObject, player, 0, "rebel"] call life_fnc_eventVirtualShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo civilian && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event EMT Item Shop", {[cursorObject, player, 0, "hospital"] call life_fnc_eventVirtualShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo civilian && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);

	// Event Rebel Crate (admin-spawned, all items free) - West/Cop side only
	life_actions pushBack (_asy_obj addAction ["Event Cop Loadout System", {[cursorObject, player, 0, "cop"] call life_fnc_eventLoadoutMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo west && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event Police Uniforms", {[cursorObject, player, 0, "cop"] call life_fnc_eventClothingMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo west && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event Police Weapons", {[cursorObject, player, 0, "police_weapons"] call life_fnc_eventWeaponShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo west && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event Police Item Shop", {[cursorObject, player, 0, "cop"] call life_fnc_eventVirtualShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo west && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);
	life_actions pushBack (_asy_obj addAction ["Event EMT Shop", {[cursorObject, player, 0, "hospital"] call life_fnc_eventVirtualShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo west && (typeOf cursorObject isEqualTo "B_supplyCrate_F") && (cursorObject getVariable ["ga_eventRebelCrate", false]) && (isNull objectParent player)', 5]);

	// Helicopter eject (engine still running)
	if (vehicle player isKindOf "Air" && driver vehicle player isEqualTo player) then {
		life_actions pushBack (_asy_obj addAction ["Eject", {_veh = vehicle player; if (_veh != player) then {_engineOn = isEngineOn _veh; player action ["GetOut", _veh]; uiSleep 1;};}, "", 6, false, false, "", 'vehicle player isKindOf "Air" && driver vehicle player == player;', 6]);
	};

	// Nitro
	if (((vehicle player) getVariable ["ga_nitro", 0]) > 0) then {
		life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>Activate Nitro</t>",{[vehicle player] call life_fnc_activateNitro},nil,2,false,false,"",' (vehicle player != player) && (driver vehicle player == player) && (((vehicle player) getVariable ["ga_nitro", 0]) > 0) ', -1]);
	};

	// Repair vehicle
	life_actions pushBack (_asy_obj  addAction["<t color='#FF0000'>Repair Vehicle</t>",{[cursorObject] call life_fnc_repairTruck},nil,0,false,false,"", ' (isNull objectParent player) && !isNull cursorObject && alive cursorObject && ((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship")) && (player distance cursorObject < 5) ', 6]);

	// Unflip vehicle
	life_actions pushBack (_asy_obj addAction ["Unflip Vehicle",{[cursorObject] call life_fnc_flip},"",-1,false,false,"",'!(cursorObject getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air") && (vehicle player == player) && (player distance cursorObject < 8) && (local cursorObject || cursorObject in life_vehicles || vectorUp cursorObject select 2 < 0.6 || vectorUp cursorObject select 1 > 0.2 || vectorUp cursorObject select 1 < -0.2) && (speed cursorObject < 1)', 6]);

	// Turn on camera
	life_actions pushBack (_asy_obj addAction ["<t color='#ADFF2F'>Toggle Camera Feed</t>",{[cursorObject, cursorObject getVariable ["ga_camLocation",""]] call life_fnc_fedCamDisplay},nil,1.5,true,true,"""",'((player distance cursorObject < 3 && typeOf cursorObject in ["Land_TripodScreen_01_large_black_F", "Land_PCSet_Intel_01_F", "Land_BriefingRoomScreen_01_F"]))', 6]);

	// Pick Up item
	life_actions pushBack (_asy_obj addAction ["Pick Up Item(s)",{[cursorObject] call life_fnc_menuPickupItems},nil,1.5,false,false,"",' !isNull cursorObject && count (cursorObject getVariable ["ga_droppedItems",[]]) > 0 && player distance cursorObject < 5 ', 6]);

	// Push back vehicle
	life_actions pushBack (_asy_obj addAction ["Push Back",life_fnc_pushObject,"",0,false,false,"",'!isNull cursorTarget && player distance cursorTarget < 6 && (cursorTarget isKindOf "Ship" || cursorTarget isKindOf "Plane")', 6]);

	life_actions pushBack (_asy_obj addAction ["Pick Up Object",life_fnc_pickupObject,cursorObject,0,false,false,"",' !isNull cursorObject && cursorObject getVariable ["ga_placedItem", false] && ((player isEqualTo ((cursorObject getVariable ["ga_owner", objNull]))) || ((getPlayerUID player) isEqualTo (cursorObject getVariable ["ga_ownerID", ""])))  && !(cursorObject getVariable ["ga_activeBoomBox", false]) && ((player distance cursorObject) < 5)', 6]);

	// Seasonal chest
	life_actions pushBack (_asy_obj addAction ["Eject All Physical Items",{
		private _confirm = [
			"Do you want to drop all the physical items from your loot chest? This will allow other players to see/take them off the ground.",
			"Seasonal Chest Loot",
			"Yes",
			"No"
		] call BIS_fnc_guiMessage;
		if !(_confirm) exitWith {};
		["ejectItems", 0, cursorObject] call life_fnc_dropPhysicalItem
	},"",0,false,false,"",' !isNull cursorObject && (typeOf cursorObject isEqualTo "Box_Syndicate_WpsLaunch_F") && cursorObject getVariable ["ga_questloot", false] && ((player distance cursorObject) < 5)', 6]);

	// Place Object
	if !(isNull life_placing) then {
		life_actions pushBack (_asy_obj addAction ["Place Object",life_fnc_placeObject,nil,0,false,false,"",'!isNull life_placing', 6]);
		life_actions pushBack (_asy_obj addAction ["Stop Placing Object", {
			deleteVehicle life_placing;
			life_placing = objNull;
		}, nil, 0, false, false, "", '!isNull life_placing', 6]);
	};

	if !(playerSide isEqualTo independent) then {
		// Remove blindfold
		life_actions pushBack (_asy_obj addAction ["Remove Blindfold",{[2,cursorObject] spawn life_fnc_blindfoldAction},cursorObject,-1,false,true,"",' ((cursorObject getVariable ["ga_blinded",false]) && (cursorObject isKindOf "CAManBase") && (isPlayer cursorObject) && (alive cursorObject) && ((cursorObject distance player) < 5) && ((speed cursorObject) < 1)) ', 6]);

		// Medic supply crate
	if !(player distance getMarkerPos "Weed_p_2" <= 150) then {
		life_actions pushBack (_asy_obj addAction ["AFD Item Shop", {[cursorObject, "", "", "medicairdrop"] call life_fnc_virtualShopMenu}, nil, 1.5, false, false, "", '(playerSide isEqualTo civilian || playerSide isEqualTo west) && (typeOf cursorObject) isEqualTo "C_IDAP_supplyCrate_F" && cursorObject getVariable ["ga_medSupply", false]', 5]);
	};
	};


	// Medical stuff
	// Adrenaline
	if (life_inv_adrenalineShot > 0) then {
		life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Give Adrenaline Shot</t>",life_fnc_adrenal1neShot,objNull,-1,false,true,"",'(!isNull cursorObject) && ((player distance cursorObject) <= 5) && (isPlayer cursorObject) && (alive cursorObject) && (cursorObject getVariable ["ga_downed",false]) && (life_inv_adrenalineShot > 0)', 6]);
	};

	// Painkilers
	//life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Use Pain Killers</t>",{[player] call life_fnc_painkillers},nil,-1,false,false,"",'(life_pain > 0) && (life_inv_painkillers > 0)', 6]);
	//life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Give Pain Killers</t>",{[cursorObject] call life_fnc_painkillers},nil,-1,false,false,"",'isNull objectParent player && !isNull cursorObject && player distance cursorObject < 3.5 && (isPlayer cursorObject) && (alive cursorObject) && ((cursorObject getVariable ["ga_pain", 0]) > 0) && life_inv_painkillers > 0', 6]);

	// Bloodbag
	if (life_inv_bloodbag > 0) then {
		life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Blood Transfusion Self</t>",life_fnc_bloodbag,player,-1,false,false,"",' ((playerSide in [independent, civilian] && damage player > 0) || (damage player > 0.2) || (damage player > 0.1) || (damage player > 0)) && (life_inv_bloodbag > 0)', 6]);
		life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Give Blood Transfusion</t>",life_fnc_bloodbag,cursorObject,-1,false,false,"",'isPlayer cursorObject && isNull objectParent player && ((playerSide in [independent, civilian] && damage cursorObject > 0) || (damage player > 0.2) || (damage player > 0.1) || (damage cursorObject > 0)) && (life_inv_bloodbag > 0)', 6]);
	};

	// First Aid Kit
	if (life_inv_firstAidKit > 0) then {
		life_actions pushBack (_asy_obj addAction ["<img image='\A3\Weapons_F\Items\data\UI\gear_FirstAidKit_CA' /> <t color='#65ff57'>Treat Yourself</t>",life_fnc_medKit,player,-1,false,false,"",' ((damage player > 0.25) || (player getHit "legs" >= 0.5)) && (life_inv_firstAidKit > 0)', 6]);
		life_actions pushBack (_asy_obj addAction ["<img image='\A3\Weapons_F\Items\data\UI\gear_FirstAidKit_CA' /> <t color='#65ff57'>Treat Player</t>",life_fnc_medKit,cursorObject,-1,false,false,"",'isPlayer cursorObject && isNull objectParent player && (player distance cursorObject <= 2) && (damage cursorObject > 0.25) && (life_inv_firstAidKit > 0)', 6]);
	};

	// Cannabis stuff
	if ((life_inv_canna_papers > 0) || (life_inv_canna_bong > 0) || (life_inv_canna_rig > 0) || (life_inv_canna_vape > 0) || (life_inv_canna_joint > 0) || (life_inv_canna_prejoint > 0)) then {
		life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\canna_rawpapers.paa' /> <t color='#8b2b13'>Roll Joints with Raw Papers</t>",{["canna_papers"] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_papers > 0) && ((life_inv_marijuana > 0) || (life_inv_marijuanam > 0)) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\canna_bong.paa' /> <t color='#8bfdee'>Take Bong Rip</t>",{["canna_bong"] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_bong > 0) && ((life_inv_marijuana > 0) || (life_inv_marijuanam > 0)) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\canna_vape.paa' /> <t color='#ff547f'>Rip Wax Pen</t>",{["smokeWeedJointOrVape", [true]] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_vape > 0) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\canna_joint.paa' /> <t color='#ca73fb'>Smoke Rolled Joint</t>",{["smokeWeedJointOrVape", [false, "canna_joint"]] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_joint > 0) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\canna_preroll.paa' /> <t color='#ca73fb'>Smoke Pre-Roll</t>",{["smokeWeedJointOrVape", [false, "canna_prejoint"]] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_prejoint > 0) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
	};


	// Pull out dead
	life_actions pushBack (_asy_obj addAction ["Pull Out Unconscious", {
		private _vehicle = cursorObject;
		private _vehicleCrew = crew _vehicle - [driver _vehicle];
		private _locked = locked _vehicle;
		_vehicle lock 0;
		player moveInDriver _vehicle;
		moveOut player;
		player MoveInTurret [_vehicle, [0]];
		{
			moveOut player;
			player moveInCargo [_vehicle, _vehicle getCargoIndex _x];
		} forEach _vehicleCrew;
		[_vehicle, _locked] spawn{
			params ["_vehicle", "_locked"];
			uiSleep 1.5;
			player action ["Eject", vehicle player];
			moveOut player;
			if (_locked isEqualTo 2) then {_vehicle lock 2};
		};
	}, cursorTarget, 0, false, false, "", ' !isNull cursorTarget && (isNull objectParent player) && alive cursorTarget && (player distance cursorTarget) < 4 && (count crew cursorTarget) > 0 && {!alive _x} count crew cursorTarget > 0 && (cursorTarget isKindOF "Car" || cursorTarget isKindOf "Ship" || cursorTarget isKindOf "Air")', 6]);

	// Medic supply crate
	life_actions pushBack (_asy_obj addAction ["Destroy Medical Supplies", {[cursorObject] spawn life_fnc_medSupplyDestroy}, nil, 1.5, false, false, "", '(typeOf cursorObject) isEqualTo "C_IDAP_supplyCrate_F" && cursorObject getVariable ["ga_medSupply", false]', 3]);

	// Cleanup campfire
	life_actions pushBack (_asy_obj addAction ["Clean Up Campfire", {if ((typeOf cursorObject isEqualTo "Land_Campfire_F") || (typeOf cursorObject isEqualTo "MetalBarrel_burning_F")) then {deleteVehicle cursorObject}}, nil, -1, false, false, "", '!isNull cursorObject && (player distance cursorObject) <= 4 && ((typeOf cursorObject) isEqualTo "Land_Campfire_F" || (typeOf cursorObject) isEqualTo "MetalBarrel_burning_F") && cursorObject getVariable["ga_CampfireDeletable", true]', 4]);
};

// Black market drug houses: civilians take and empty the flag, cops raid it; server re-checks all conditions.
private _bmRange = ["useRange"] call life_fnc_blackMarketCfg;

life_actions pushBack (_asy_obj addAction ["<t color='#C4FE48'>Take Flag</t>", {[cursorObject] spawn life_fnc_captureBlackMarket}, nil, 4, false, false, "", format ['!isNull cursorObject && {!((cursorObject getVariable ["ga_bmId", ""]) isEqualTo "")} && (playerSide isEqualTo civilian) && !(life_gang_data isEqualTo []) && ((cursorObject getVariable ["ga_bmData", [-1, "", -99999, -1, -1, ""]]) select ([0, 4] select (((cursorObject getVariable ["ga_bmData", [-1, "", -99999, -1, -1, ""]]) select 3) > -1))) != (life_gang_data select 0) && (player distance cursorObject < %1) && alive player && (isNull objectParent player)', _bmRange], _bmRange]);

life_actions pushBack (_asy_obj addAction ["<t color='#C4FE48'>Collect Stash</t>", {[cursorObject] spawn life_fnc_blackMarketCollect}, nil, 4, false, false, "", format ['!isNull cursorObject && {!((cursorObject getVariable ["ga_bmId", ""]) isEqualTo "")} && (playerSide isEqualTo civilian) && !(life_gang_data isEqualTo []) && ((cursorObject getVariable ["ga_bmData", [-1]]) select 0) isEqualTo (life_gang_data select 0) && (((cursorObject getVariable ["ga_bmData", [-1, "", -99999, -1]]) select 3) < 0) && (player distance cursorObject < %1) && alive player && (isNull objectParent player)', _bmRange], _bmRange]);

life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Seize Stash</t>", {[cursorObject] spawn life_fnc_blackMarketSeize}, nil, 4, false, false, "", format ['!isNull cursorObject && {!((cursorObject getVariable ["ga_bmId", ""]) isEqualTo "")} && (playerSide isEqualTo west) && (((cursorObject getVariable ["ga_bmData", [-1, "", -99999, -1]]) select 3) < 0) && (player distance cursorObject < %1) && alive player && (isNull objectParent player)', _bmRange], _bmRange]);

// Fast rope out of a helicopter side door, open to every side. The condition mirrors fn_rappel, which
// re-runs all of it before anyone leaves the seat, so a stale scroll option cannot get you onto a rope.
private _rappelCondition = format [
	'!(life_rappelling) && !(isNull (objectParent player)) && ((typeOf (objectParent player)) in %1) && !(player isEqualTo (driver (objectParent player))) && (((getPosATL (objectParent player)) select 2) >= %2) && (((getPosATL (objectParent player)) select 2) <= %3) && ((speed (objectParent player)) <= %4) && alive player && !(player getVariable ["ga_restrained", false])',
	["classes"] call life_fnc_rappelCfg,
	["minAltitude"] call life_fnc_rappelCfg,
	["maxAltitude"] call life_fnc_rappelCfg,
	["maxSpeed"] call life_fnc_rappelCfg
];
life_actions pushBack (_asy_obj addAction ["<t color='#7FD4FF'>Fast Rope</t>", {[] spawn life_fnc_rappel}, nil, 6, false, false, "", _rappelCondition, 6]);

// Playerside specific (Toggled)
if (true) then {
	switch (playerSide) do {
		case civilian: {
			// Cartel event capture flag
			if(!isNil "SRV_cartelEvent") then {
				life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Event Point</t>", {[SRV_cartelEvent param [1, objNull]] spawn life_fnc_cartelEventCapture}, nil, 2, false, false, "", 'private _flag = SRV_cartelEvent param [1, objNull]; !isNull _flag && {(_flag distance2D player < 2.5) && !(isObjectHidden _flag) && !(life_gang_data isEqualTo []) && isNull objectParent player}', 6]);
			};

			if (SRV_dominationEvent select 0) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Dom Event Flag</t>", {[cursorObject] spawn life_fnc_dominationCapture}, nil, 2, false, false, "", 'cursorObject in (SRV_dominationEvent param [1, []]) && {(cursorObject distance2D player < 2.5) && !(life_gang_data isEqualTo []) && isNull objectParent player && !(player inArea "domination_hardpoint")}', 6]);

				private _bombObject = (nearestObjects [player, ["Land_MultiScreenComputer_01_olive_F"], 5] param [0, objNull]);
				if !(isNull _bombObject) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Defuse Dirty Bomb</t>",{["defuseBomb", [(nearestObjects [player, ["Land_MultiScreenComputer_01_olive_F"], 5] param [0, objNull])]] spawn life_fnc_dominationMission},nil,0,false,false,"",' (player distance cursorObject) < 10 && (isNull objectParent player)', 6]);
				};

			};

			if (SRV_gangBoatFortressData select 0) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Gang Boat Flag</t>", {[cursorObject] spawn life_fnc_captureGangBoatFlag}, nil, 2, false, false, "", 'private _flags = SRV_gangBoatFortressData param [1, []]; cursorObject in _flags && {(cursorObject distance2D player < 2.5) && !(life_gang_data isEqualTo []) && isNull objectParent player}', 6]);
			};

			//Admin Loadouts
			life_actions pushBack (_asy_obj addAction ["Gear Up",{[cursorObject] call life_fnc_eventLoadout},nil,0,false,false,"",'(typeOf cursorObject isEqualTo "Land_Pod_Heli_Transport_04_medevac_F") && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["AFD Item Shop", {[cursorObject, "", "", "hospital"] call life_fnc_virtualShopMenu}, nil, 1.5, false, false, "", '(playerSide isEqualTo civilian || playerSide isEqualTo west) && (typeOf cursorObject) isEqualTo "Land_Pod_Heli_Transport_04_medevac_F" && (isNull objectParent player)', 5]);
			life_actions pushBack (_asy_obj addAction ["Market", {[cursorObject, "", "", "market"] call life_fnc_virtualShopMenu}, nil, 1.5, false, false, "", '(playerSide isEqualTo civilian || playerSide isEqualTo west) && (typeOf cursorObject) isEqualTo "Land_Pod_Heli_Transport_04_medevac_F" && (isNull objectParent player)', 5]);

			// stop time trial if in one
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Stop time trial</t>",{["stop"] call life_fnc_timeTrial},nil,-1,false,true,"",'player getVariable ["ga_timeTrialActive", false]', 6]);

			// stop air time trial if in one
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Stop air time trial</t>",{["stop"] call life_fnc_timeTrialAir},nil,-1,false,true,"",'player getVariable ["ga_airTimeTrialActive", false]', 6]);

			// easter event
			life_actions pushBack (_asy_obj addAction ["<t color='#ff33cc'>Pickup easter bunny</t>",{["pickupBunny",[cursorObject]] call life_fnc_easterSeasonalEventCL},nil,-1,false,true,"",'!isNull cursorObject && {(player distance cursorObject) < 2 && {cursorObject getVariable ["easterRabbitActive", false]}}', 2]);

			// Halloween event
			life_actions pushBack (_asy_obj addAction ["<t color='#ff33cc'>Pickup Jack-o'-lantern</t>",{["pickupPumpkin",[cursorObject]] call life_fnc_halloweenSeasonalEventCL},nil,-1,false,true,"",'!isNull cursorObject && {(player distance cursorObject) < 2 && {cursorObject getVariable ["hwPumpkinActive", false]}}', 2]);

			// christmas tree present opening
			life_actions pushBack (_asy_obj addAction ["<t color='#E40010'>Open</t> <t color='#1FD537'>Present</t>",{["openPresent"] call life_fnc_openChristmasTreePresentCL},nil,-1,false,true,"",'!isNull cursorObject && {(player distance cursorObject) < 3 && {cursorObject getVariable ["ga_christmasPresent", false] && {(typeOf cursorObject) in ["Land_PaperBox_01_small_closed_brown_F", "Box_EAF_Uniforms_F"]}}}', 2]);

			// Revive
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Use Defibrillator</t>",life_fnc_revivePlayer,cursorObject,-1,false,true,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && !(alive cursorObject) && (cursorObject getVariable ["ga_revivable",false] || ((cursorObject getVariable ["ga_group",grpNull] isEqualTo group player) && !(isNull (cursorObject getVariable ["ga_group",grpNull])))) && life_inv_defib > 0 && (player distance cursorObject) < 3.5 && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);

			// Rob person
			life_actions pushBack (_asy_obj addAction ["Rob Person",{[cursorObject] call life_fnc_robAction},nil,0,false,false,"",' !isNull cursorObject && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && ((cursorObject getVariable ["ga_surrendered",false]) || (cursorObject getVariable ["ga_restrained",false] && 16 in life_honor_talents && cursorObject getVariable ["ga_civRestrained",false])) && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && alive cursorObject && cursorObject distance player < 5 && !(cursorObject getVariable ["ga_escorting",false]) && speed cursorObject < 1', 6]);

			// Restrain
			if (life_inv_ziptie > 0) then {
				life_actions pushBack (_asy_obj addAction ["Restrain",{[cursorObject] call life_fnc_restrain},nil,-1,false,true,"",'(cursorObject getVariable ["ga_surrendered",false] || cursorObject getVariable ["ga_downed",false]) && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && alive cursorObject && cursorObject distance player < 5 && !(cursorObject getVariable ["ga_escorting",false]) && !(cursorObject getVariable ["ga_restrained",false]) && speed cursorObject < 1 && life_inv_ziptie > 0 && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);
			};

			// Lockpick
			if (life_inv_lockpick >= 1) then {
				life_actions pushBack (_asy_obj addAction ["Lockpick Handcuffs",{[cursorObject, false] spawn life_fnc_lockpick},nil,-1,false,true,"",' life_inv_lockpick >= 1 && !isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && player distance cursorObject < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && !(cursorObject getVariable ["ga_civRestrained",false]) && !(cursorObject getVariable ["ga_escorting",false]) && !(cursorObject getVariable ["ga_downed",false]) && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);
			};

			if (life_inv_boltCutter >= 1) then {
				life_actions pushBack (_asy_obj addAction ["Boltcut Handcuffs",{[cursorObject, true] spawn life_fnc_lockpick},nil,-1,false,true,"",' life_inv_boltCutter >= 1 && !isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && player distance cursorObject < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && !(cursorObject getVariable ["ga_civRestrained",false]) && !(cursorObject getVariable ["ga_escorting",false]) && !(cursorObject getVariable ["ga_downed",false]) && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);
			};

			// Apply blindfold
			if (life_inv_blindfold >= 1) then {
				life_actions pushBack (_asy_obj addAction ["Apply Blindfold",{[1,cursorObject] spawn life_fnc_blindfoldAction},cursorObject,-1,false,true,"",' ((cursorObject getVariable ["ga_restrained",false]) && !(cursorObject getVariable ["ga_blinded",false]) && (life_inv_blindfold >= 1) && (cursorObject isKindOf "CAManBase") && (isPlayer cursorObject) && (alive cursorObject) && ((cursorObject distance player) < 5) && ((speed cursorObject) < 1)) && (isNull objectParent player)', 6]);
			};

			// Lockpicking
			if (life_inv_lockpick > 0) then {
				life_actions pushBack (_asy_obj addAction ["Pick Vehicle Lock",{[cursorObject, false] spawn life_fnc_lockpick}, nil,-1,false,true,"",'(!isNull cursorObject) && (alive cursorObject) && ((player distance cursorObject) <= 5) && life_inv_lockpick > 0 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && !(cursorObject in life_vehicles) && (isNull objectParent player)', 6]);
			};

			// Ignition bomb
			if (life_inv_ignitionbomb > 0) then {
				life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\ignitionbomb.paa' /> <t color='#e99755'>Attach Ignition Bomb</t>",{[vehicle player] call life_fnc_ignBomb}, nil,-1,false,true,"",'life_inv_ignitionbomb > 0 && !(isNull objectParent player) && (driver (vehicle player) isEqualTo player)', 6]);
			};

			// Remote kill switch
			if (life_inv_remotekillswitch > 0) then {
				life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\phonebomb.paa' /><t color='#FF0000'>Insert Remote Engine Disabler</t>",{["attach", cursorObject] spawn life_fnc_remoteEngineKillSwitch}, nil,-1,false,true,"",'life_inv_remotekillswitch > 0 && (isNull objectParent player) && !isNull cursorObject && !life_action_in_use && !(cursorObject getVariable ["ga_remoteEngineKillSwitchActive", false]) && alive cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && player distance cursorObject < 5', 6]);
			};

			// Phone bomb
			if (life_inv_phonebomb > 0) then {
				life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\phonebomb.paa' /><t color='#FF0000'>Insert Remote Bomb</t>",{["attachBomb", cursorObject] spawn life_fnc_remoteExplosive}, nil,-1,false,true,"",'life_inv_phonebomb > 0 && (isNull objectParent player) && !isNull cursorObject && !life_action_in_use && !(cursorObject getVariable ["ga_phoneBombActive", false]) && alive cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && player distance cursorObject < 5', 6]);
			};

			// IED
			// if (life_IED isequalto [objnull]) then {
			//	life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\phonebomb.paa' /><t color='#FF0000'>Prime IED</t>",{["enableBomb", cursorObject] spawn life_fnc_boomBox}, nil,-1,false,true,"",'(isNull objectParent player) && !isNull cursorObject && !life_action_in_use && !(cursorObject getVariable ["ga_activeBoomBox", false]) && cursorObject isKindOf "Land_BatteryPack_01_closed_black_F" && player distance cursorObject < 5', 6]);
			//};

			if ((life_inv_lockpick > 0 && (life_IED isEqualTo [objnull]))) then {
				life_actions pushBack (_asy_obj addAction ["Try to disarm the IED",{["disableBombRandom", cursorObject] spawn life_fnc_boomBox}, nil,-1,false,true,"",'(!isNull cursorObject) && ((player distance cursorObject) <= 5) && life_inv_lockpick > 0 && (cursorObject getVariable ["ga_activeBoomBox", false]) && cursorObject isKindOf "Land_BatteryPack_01_closed_black_F" && (isNull objectParent player)', 6]);
			};

			if (life_IED isnotequalto [objnull]) then {
				life_actions pushBack (_asy_obj addAction ["Disarm the IED",{["disableBombOwner", cursorObject] spawn life_fnc_boomBox}, nil,-1,false,true,"",'(!isNull cursorObject) && ((player distance cursorObject) <= 5) && life_inv_lockpick > 0 && (cursorObject getVariable ["ga_activeBoomBox", false]) && cursorObject isKindOf "Land_BatteryPack_01_closed_black_F" && (isNull objectParent player)', 6]);
			};

			// Arsonist kit
			if (life_inv_arsonistkit > 0) then {
				life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\arsonistkit.paa' /> Set house on fire",{[cursorObject] spawn life_fnc_commitArsonClient}, nil,-1,false,true,"",'life_inv_arsonistkit > 0 && {(player distance cursorObject) < 10} && (isNull objectParent player) && !isNull cursorObject && !life_action_in_use && typeOf cursorObject in life_houseTypes', 6]);
			};

			// Fire extinguisher
			if (life_inv_fireextinguisher > 0) then {
				life_actions pushBack (_asy_obj addAction ["<img image='mpmissions\__cur_mp.altis\icons\fireextinguisher.paa' /> Use fire extinguisher",{[cursorObject] spawn life_fnc_useFireExtinguisher}, nil,-1,false,true,"",'life_inv_fireextinguisher > 0 && {(player distance cursorObject) < 22} && (isNull objectParent player) && !isNull cursorObject && !life_action_in_use && typeOf cursorObject in life_houseTypes && cursorObject getVariable ["ga_houseOnFire", false]', 6]);
			};

			if ((life_inv_canna_papers > 0) && (life_inv_tobaccoD > 0)) then {
					life_actions pushBack (_asy_obj addAction ["Roll cigarettes with Raw Papers",life_fnc_processAction,"cigs",1.5,false,false,"",'(life_inv_tobaccoD > 0) && (life_inv_canna_papers > 0) && !life_is_processing',5]);
				};

			if (isNull objectParent player) then {
				// Unrestrain
				life_actions pushBack (_asy_obj addAction ["Unrestrain",{[cursorObject, true] spawn life_fnc_unrestrain},nil,-1,false,true,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && player distance cursorObject < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && (cursorObject getVariable ["ga_civRestrained",false]) && !(cursorObject getVariable ["ga_escorting",false]) && !(cursorObject getVariable ["ga_downed",false]) && !(currentWeapon player in ["","Binocular","Rangefinder","hgun_Pistol_Signal_F"]) && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);

				// Pull out veh
				life_actions pushBack (_asy_obj addAction ["<t color='#FFF000'>Pull out of vehicle</t>",{[cursorObject] call life_fnc_pulloutAction},nil,-1,false,true,"",'!isNull cursorObject && (player distance cursorObject) < 4 && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && (side player isEqualTo civilian) && (locked cursorObject isEqualTo 0) && (count crew cursorObject) > 0 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && {alive _x} count crew cursorObject > 0 && (isNull objectParent player)', 6]);

				// Remove blindfold
				life_actions pushBack (_asy_obj addAction ["Remove Blindfold",{[2,cursorObject] spawn life_fnc_blindfoldAction},cursorObject,-1,false,true,"",' ((cursorObject getVariable ["ga_blinded",false]) && (cursorObject isKindOf "CAManBase") && (isPlayer cursorObject) && (alive cursorObject) && ((cursorObject distance player) < 5) && ((speed cursorObject) < 1)) && (isNull objectParent player)', 6]);

				// Execute
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Execute!</t>",{[cursorObject] call life_fnc_execute},nil,-1,false,true,"",'!isNull cursorObject && !(alive cursorObject) && cursorObject isKindOf "CAManBase" && !(typeOf cursorObject in ["Goat_random_F", "Cock_random_F", "Hen_random_F", "Sheep_random_F","Alsatian_Random_F"]) && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && player distance cursorObject < 2 && (isNull objectParent player) && isNull (objectParent cursorObject)', 6]);

				// Harvest Organs
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Harvest Organs</t>",{[cursorObject, true] call life_fnc_execute},nil,-1,false,true,"",'!isNull cursorObject && !(alive cursorObject) && cursorObject isKindOf "CAManBase" && player distance cursorObject < 2 && (isNull objectParent player) && life_inv_skinningknife >= 1 && (isNull objectParent cursorObject)', 6]);

				// Sub only
				if (call life_subscribed) then {
					// Executioner move
					if ((call life_donorLevel) >= 7) then {
						life_actions pushBack (_asy_obj addAction ["<t color='#ff27c0'>Executioner Move</t>",{["killerPlayer", [cursorObject]] spawn life_fnc_executionerMove},nil,-1,false,true,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && player distance cursorObject < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && (cursorObject getVariable ["ga_civRestrained",false]) && !(cursorObject getVariable ["ga_escorting",false]) && !(cursorObject getVariable ["ga_downed",false]) && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F", "hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"]) && ((([currentWeapon player] call BIS_fnc_itemType) param [1, ""]) isEqualTo "Handgun") && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);
					};

					// Spray can
					// life_actions pushBack (_asy_obj addAction ["<t color='#f690d3'>Spray Paint</t>", {["createSpray", [cursorObject]] spawn life_fnc_sprayPaint},nil,-1,false,true,"",'life_inv_spraycan >= 1 && isNull life_sprayObject', 6]);
					// life_actions pushBack (_asy_obj addAction ["<t color='#f690d3'>Confirm Spray</t>", {["setSpray", [life_sprayObject]] spawn life_fnc_sprayPaint},nil,-1,false,true,"",'life_inv_spraycan >= 1 && !isNull life_sprayObject', 6]);
				};
			};

			//Seasonal scalp
			if (457 in life_completedLifetimeQuests) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#330000'>Skin Scalp</t>",{[cursorObject] spawn life_fnc_harvestScalp},nil,-1,false,true,"",'!isNull cursorObject && !(alive cursorObject) && cursorObject isKindOf "CAManBase" && player distance cursorObject < 2 && (isNull objectParent player) && life_inv_skinningknife >= 1 && (isNull objectParent cursorObject) && (playerSide isEqualTo civilian)', 6]);
			};

			// Cook meat
			if (life_inv_snake > 0 || life_inv_rabbit > 0 || life_inv_chicken > 0 || life_inv_dog > 0 || life_inv_sheep > 0 || life_inv_goat > 0 || life_inv_manflesh > 0) then {
				life_actions pushBack (_asy_obj addAction ["Cook Raw Meat",life_fnc_cookMeat,"",-1,false,false,"",'!isNull cursorObject && ((typeOf cursorObject) isEqualTo "Land_Campfire_F" || (typeOf cursorObject) isEqualTo "MetalBarrel_burning_F") && inflamed cursorObject && (life_inv_snake > 0 || life_inv_rabbit > 0 || life_inv_chicken > 0 || life_inv_dog > 0 || life_inv_sheep > 0 || life_inv_goat > 0 || life_inv_manflesh > 0)', 4]);
			};

			life_actions pushBack (_asy_obj addAction ["Cook Oysters",life_fnc_processAction,"oyster",1.5,false,false,"",'!isNull cursorObject && ((typeOf cursorObject) isEqualTo "Land_Campfire_F" || (typeOf cursorObject) isEqualTo "MetalBarrel_burning_F") && inflamed cursorObject && life_inv_oysteru > 0 && !life_is_processing',5]);
			life_actions pushBack (_asy_obj addAction ["Fry Oysters",life_fnc_processAction,"oysterfry",1.5,false,false,"",'!isNull cursorObject && ((typeOf cursorObject) isEqualTo "Land_Campfire_F" || (typeOf cursorObject) isEqualTo "MetalBarrel_burning_F") && inflamed cursorObject && life_inv_oysterp > 0 && !life_is_processing',5]);
			life_actions pushBack (_asy_obj addAction ["Dry Tobacco",life_fnc_processAction,"tobaccoD",1.5,false,false,"",'!isNull cursorObject && ((typeOf cursorObject) isEqualTo "Land_Campfire_F" || (typeOf cursorObject) isEqualTo "MetalBarrel_burning_F") && inflamed cursorObject && life_inv_tobacco > 0 && !life_is_processing',5]);

			// Escort
			life_actions pushBack (_asy_obj addAction ["Escort",{[cursorObject] call life_fnc_escortAction},"",-1,false,true,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && alive cursorObject && cursorObject distance player < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && !(cursorObject getVariable ["ga_escorting",false]) && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);

			// Stop escorting
			life_actions pushBack (_asy_obj addAction ["Stop Escorting",life_fnc_stopEscorting,"",-1,false,true,"",'!isNull (player getVariable ["ga_escortObj",objNull]) && ((player getVariable ["ga_escortObj",objNull]) getVariable ["ga_escorting",false]) && (isNull objectParent player)', 6]);

			// Put in vehicle
			life_actions pushBack (_asy_obj addAction ["<t color='#FFF000'>Put in Vehicle</t>",{[cursorObject] call life_fnc_putInVeh},nil,-1,false,false,"",' !isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && !isNull (player getVariable ["ga_escortObj",objNull]) && isPlayer (player getVariable ["ga_escortObj",objNull]) && alive (player getVariable ["ga_escortObj",objNull]) && (isNull objectParent player)', 6]);

			// Tent
			life_actions pushBack (_asy_obj addAction ["Virtual Item Storage",{[cursorObject, false] spawn life_fnc_openInventory},nil,0,false,true,"",' !isNull cursorObject && (player distance cursorObject) < 6 && ((typeOf cursorObject) in ["Land_TentA_F","Land_TentDome_F","B_CargoNet_01_ammo_F","C_IDAP_CargoNet_01_supplies_F", "O_Truck_03_covered_F", "Box_FIA_Ammo_F", "VirtualReammoBox_F", "I_E_CargoNet_01_ammo_F", "Land_Pod_Heli_Transport_04_covered_black_F"]) ', 5]);

			// Shank
			if ((life_is_arrested select 0) isEqualTo 1 && life_inv_shank > 0) then {
				life_actions pushBack (_asy_obj addAction["<t color='#FF0000'>Shank!</t>",{[cursorObject] call life_fnc_useShank},3,-1,false,false,"",' !isNull cursorTarget && cursorTarget isKindOf "CAManBase" && isPlayer cursorTarget && alive cursorTarget && life_inv_shank > 0  && isNull objectParent player && player distance cursorTarget < 2 ', 2]);
			};

			// DP mission heli
			if (life_delivery_type > 0) then {
				life_actions pushBack (_asy_obj addAction ["Attach sling to cargo", {private _r = ropeCreate [vehicle player, "slingload0", life_delivery_object, [0,0,0], 7];}, "", 2, true, true, "", ' vehicle player != player && driver (vehicle player) == player && (vehicle player) isKindOf "AIR" && !(life_delivery_object in (ropeAttachedObjects (vehicle player))) && ((getPos (vehicle player)) distance (getPos life_delivery_object)) < 14 && (getPos (vehicle player)) select 2 < 12 ', -1]);
				life_actions pushBack (_asy_obj addAction ["Detach all cargo", {{ropeDestroy _x} forEach (ropes (vehicle player));}, "", 2, true, true, "", ' vehicle player != player && (vehicle player) isKindOf "AIR" && life_delivery_object in (ropeAttachedObjects (vehicle player)) ', -1]);
			};

			// Governor only
			if ((getPlayerUID player isEqualTo (SRV_governorData param [0, "GovUID"])) && {player distance2D (getMarkerPos "gov") <= 15}) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#2ef5ef'>Governor Laws</t>",{[] spawn life_fnc_govLawMenu},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (typeOf cursorObject isEqualTo "Land_Laptop_Intel_01_F") && !(isNull cursorObject) && (player distance cursorObject < 5)', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#2ef5ef'>Governor Bank</t>",{[] call life_fnc_govBank},nil,0,false,false,"",'(playerSide isEqualTo civilian) && !(isNull cursorObject) && (typeOf cursorObject isEqualTo "Land_Laptop_Intel_01_F") && (player distance cursorObject < 5)', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#2ef5ef'>ATM</t>",{[] call life_fnc_atmMenu},nil,1.5,true,true,"""",'(playerSide isEqualTo civilian) && !(isNull cursorObject) && (typeOf cursorObject isEqualTo "Land_Laptop_Intel_01_F") && (player distance cursorObject < 5)', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#2ef5ef'>Toggle Governor Building Locks</t>",{["toggleGovBuildingLocks", cursorObject] spawn life_fnc_govSystem},nil,0,false,false,"",'(playerSide isEqualTo civilian) && !(isNull cursorObject) && (typeOf cursorObject isEqualTo "Land_Hotel_02_F") && (player distance cursorObject < 15)', 6]);
			};

			// Gather
				// Barley
				life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Barley</t>",{["barley",1,"neriumo2d"] call life_fnc_gatherObject},nil,1,true,true,"""",'player distance cursorObject < 3 && {[str cursorObject,"neriumo2d"] call KRON_StrInStr} && (!((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship"))) && (isNull objectParent player)', 6]);
				// Berries
				life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Berries</t>",{["berry",3,"neriumo"] call life_fnc_gatherObject},nil,1,true,true,"""",'player distance cursorObject < 3 && {[str cursorObject,"neriumo"] call KRON_StrInStr} && (!((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship"))) && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Berries</t>",{["berry",3,"colored"] call life_fnc_gatherObject},nil,1,true,true,"""",'player distance cursorObject < 3 && {[str cursorObject,"b_colored"] call KRON_StrInStr} && (!((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship"))) && (isNull objectParent player)', 6]);
				// Rye
				life_actions pushBack (_asy_obj addAction["<t color='#0099FF'>Pick Rye</t>",{["rye",1,"arundod2s"] call life_fnc_gatherObject},nil,1,true,true,"""",'player distance cursorObject < 7 && {[str cursorObject,"arundod2s"] call KRON_StrInStr} && (!((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship"))) ', 6]);
				// Corn
				life_actions pushBack (_asy_obj addAction["<t color='#0099FF'>Pick Corn</t>",{["corn",1,"ficusc1s"] call life_fnc_gatherObject},nil,1,true,true,"""",'player distance cursorObject < 7 && {[str cursorObject,"ficusc1s"] call KRON_StrInStr} && (!((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship"))) ', 6]);

				//Interactive Gathers
				// Weed
				// cursorObject does not detect these
				if ({player distance getMarkerPos format ["weed_%1", _x] < 170} count [1, 2] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Weed Leaves</t>",{["cannabis", 1] call life_fnc_pickupBushes},"",10,false,false,"",'({_x select 1 isEqualTo "UserTexture_1x2_F"} count (player nearTargets 5) > 0)',6]);
				};

				// Poppies
				if (player distance (getMarkerPos "illegal_marker_1_0") < 175) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Poppies</t>",{["heroinu", 1] call life_fnc_pickupBushes},"",10,false,false,"",' ({_x select 1 isEqualTo "UserTexture_1x2_F"} count (player nearTargets 5) > 0)',6]);
				};

				// Cotton
				if ({player distance getMarkerPos format ["cotton_%1", _x] < 170} count [1, 3, 4] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Cotton</t>",{["cottonR", 1] call life_fnc_pickupBushes},"",10,false,false,"",' ({_x select 1 isEqualTo "UserTexture_1x2_F"} count (player nearTargets 5) > 0)',6]);
				};

				// Metal (Jail)
				if (player distance (getMarkerPos "corrections") < 150) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Cotton</t>",{["cottonR", 2] call life_fnc_pickupBushes},"",10,false,false,"",' ({_x select 1 isEqualTo "UserTexture_1x2_F"} count (player nearTargets 5) > 0) && ((life_is_arrested select 0) isEqualTo 1)',6]);
				};
				// Tobacco
				if ({player distance getMarkerPos format ["tobacco_%1", _x] < 170} count [1, 2,3] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Tobacco</t>",{["tobacco", 1] call life_fnc_pickupBushes},"",10,false,false,"",' ({_x select 1 isEqualTo "UserTexture_1x2_F"} count (player nearTargets 5) > 0)',6]);
				};

				// Quarry Rocks
				if ({player distance getMarkerPos format ["mine_%1", _x] < 170} count [1, 2 ,3, 4, 5, 6] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pickup Boulder</t>",{[(getModelInfo cursorObject) select 0, 1] call life_fnc_pickupBushes},"",10,false,false,"",' ({_x select 1 in  ["Land_Limestone_01_03_F","Land_LavaStone_small_F","Land_Cliff_stone_small_F"]} count (player nearTargets 5) > 0) ',6]);
				};

				// Uranium Rocks
				if (player distance (getMarkerPos "illegal_marker_4_0") < 175) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pickup Uranium</t>",{[(getModelInfo cursorObject) select 0, 1] call life_fnc_pickupBushes},"",10,false,false,"",' ({_x select 1 in  ["Land_RM_boulder2"]} count (player nearTargets 5) > 0) ',6]);
				};

				// Bomb Rocks
				if ({player distance getMarkerPos format ["bomb_field_%1", _x] < 170} count [1, 2] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Search Debris</t>",{[(getModelInfo cursorObject) select 0, 1] call life_fnc_pickupBushes},"",10,false,false,"",'  ((getModelInfo cursorObject) select 0 in ["garbagebarrel_02_buried_f.p3d","burntgarbage_01_f.p3d","garbageheap_01_f.p3d","junkpile_f.p3d"])  ',6]);
				};
				//Excavation Boxes
				if ({player distance getMarkerPos format ["shipwreck_marker_%1",_x] < 90} count [1,5,6,7,13,2,3,10,14,15,16,17,18,20,21,22,24,25,26,27,28] > 0) then {life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Search Crate</t>",{[(getModelInfo cursorObject) select 0, 1] call life_fnc_pickupBushes},"",10,false,false,"",' ((getModelInfo cursorObject) select 0 in ["garbagebarrel_02_f.p3d","woodencrate_01_f.p3d","plasticcase_01_small_f.p3d"]) ',6]);};

				// Ephedra
				if (player distance (getMarkerPos "illegal_marker_3_0") < 175) then {
					life_actions pushBack (_asy_obj addAction ["Gather Ephedra",life_fnc_ga1ther,"",0,false,false,"",'
					!life_action_in_use && (player distance (getMarkerPos "illegal_marker_3_0") < 150) && (isNull objectParent player) ', 6]);
				};
				// Pixie Dust
				if (player distance (getMarkerPos "drug_container_drop") < 50) then {
					life_actions pushBack (_asy_obj addAction ["Gather Pixie Dust",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && (player distance (getMarkerPos "drug_container_drop") < 50) && (isNull objectParent player) && (player distance [10.5483,12.5412,183.719] > 2500) ', 6]);
				};

				// Cocaine
				if (player distance (getMarkerPos "illegal_marker_2_0") < 170) then {
					life_actions pushBack (_asy_obj addAction ["Gather Cocaine",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && (player distance (getMarkerPos "illegal_marker_2_0") < 150) && (isNull objectParent player) ', 6]);
				};

				// Heroin
				if (player distance (getMarkerPos "illegal_marker_1_0") < 175) then {
					life_actions pushBack (_asy_obj addAction ["Gather Opium",life_fnc_ga1ther,"",3,false,true,"",'!life_action_in_use && (player distance (getMarkerPos "illegal_marker_1_0") < 150) && (isNull objectParent player) ', 6]);
				};
				// Uranium
				if (player distance (getMarkerPos "illegal_marker_4_0") < 150) then {
					life_actions pushBack (_asy_obj addAction ["Mine Uranium",life_fnc_mineUranium,"",0,false,false,"",'!life_action_in_use && (player distance (getMarkerPos "illegal_marker_4_0") < 150) && (isNull objectParent player) && ((str(cursorObject) find "factory_tunnel_f") >= 0) && ((player distance cursorObject) <= 15) && (life_inv_pickaxe > 0)', 6]);
				};
				// Apples
				if ({player distance getMarkerPos format ["apple_%1",_x] < 75} count [1,2,3,4,5] > 0) then {
					life_actions pushBack (_asy_obj addAction ["Pick Apples",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && {player distance getMarkerPos format ["apple_%1",_x] < 50} count [1,2,3,4,5] > 0 && (isNull objectParent player) ', 6]);
				};
				// Peaches
				if ({player distance getMarkerPos format ["peaches_%1",_x] < 75} count [1,2,3,4] > 0) then {
					life_actions pushBack (_asy_obj addAction ["Pick Peaches",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && {player distance getMarkerPos format ["peaches_%1",_x] < 50} count [1,2,3,4] > 0 && (isNull objectParent player) && (player distance [10.5483,12.5412,183.719] > 2500) ', 6]);
				};
				// Cannabis
				if ({player distance getMarkerPos format ["weed_%1",_x] < 170} count [1,2] > 0) then {
					life_actions pushBack (_asy_obj addAction ["Gather Cannabis",life_fnc_ga1ther,"",3,false,true,"",'!life_action_in_use && ((player distance (getMarkerPos "weed_1") < 150) || (player distance (getMarkerPos "weed_2") < 150)) && (isNull objectParent player) && (player distance [10.5483,12.5412,183.719] > 2500) ', 6]);
				};
				// Mining
				if ({player distance getMarkerPos format ["mine_%1",_x] < 90} count [1,2,3,4,5,6,7] > 0) then {
					life_actions pushBack (_asy_obj addAction ["Mine Quarry",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && ({player distance getMarkerPos format ["mine_%1",_x] < 100} count [1,2,3,4,5,6,7] > 0) && (isNull objectParent player) && (life_inv_pickaxe > 0)', 6]);
				};
				// Metal Detecting
				if ({player distance getMarkerPos format ["mine_%1",_x] < 90} count [1,2,3,4,5,6,7] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0BEE0F'>Start Metal Detector</t>",life_fnc_metalDetector,"",0,false,false,"",'!life_action_in_use && ({player distance getMarkerPos format ["mine_%1",_x] < 100} count [1,2,3,4,5,6,7] > 0) && (isNull objectParent player) && (life_inv_metaldetector > 0)', 6]);
				};

				// Salt
				if (({player distance getMarkerPos format ["salt_%1",_x] < 175} count [1,2,3,4] > 0) || {surfaceType position player == "#GdtDead"}) then {
					life_actions pushBack (_asy_obj addAction ["Gather Salt",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && ((player distance (getMarkerPos "salt_1") < 150) || (player distance (getMarkerPos "salt_2") < 150) || (player distance (getMarkerPos "salt_3") < 150) || (player distance (getMarkerPos "salt_4") < 150) || (surfaceType position player == "#GdtDead")) && (isNull objectParent player) && (player distance [10.5483,12.5412,183.719] > 2500)', 6]);
				};
				// Phosphorus
				if ({player distance getMarkerPos format ["rock_%1",_x] < 175} count [1,2,3,4] > 0) then {
					life_actions pushBack (_asy_obj addAction ["Gather Phosphorus",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && ((player distance (getMarkerPos "rock_1") < 150) || (player distance (getMarkerPos "rock_2") < 150) || (player distance (getMarkerPos "rock_3") < 150) || (player distance (getMarkerPos "rock_4") < 150)) && (isNull objectParent player) && (player distance [10.5483,12.5412,183.719] > 2500) ', 6]);
				};
				// Hydrogen
				if ({player distance getMarkerPos format ["oil_%1",_x] < 200} count [1,2,3,4] > 0) then {
					if (life_inv_pickaxe >= 1 && !((player nearEntities ["Car", 15] select {typeOf _x in ["B_Truck_01_fuel_F","C_Truck_02_fuel_F","C_Van_01_fuel_F"]}) isEqualTo [])) then {
						life_actions pushBack (_asy_obj addAction ["Gather Oil",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && ((player distance (getMarkerPos "oil_1") < 150) || (player distance (getMarkerPos "oil_2") < 150) || (player distance (getMarkerPos "oil_3") < 150) || (player distance (getMarkerPos "oil_4") < 150)) && isNull objectParent player && (life_inv_pickaxe > 0)', 6]);
					} else {
						life_actions pushBack (_asy_obj addAction ["Gather Hydrogen Sulfate",life_fnc_ga1ther,"",0,false,false,"",'!life_action_in_use && ((player distance (getMarkerPos "oil_1") < 150) || (player distance (getMarkerPos "oil_2") < 150) || (player distance (getMarkerPos "oil_3") < 150) || (player distance (getMarkerPos "oil_4") < 150)) && (isNull objectParent player) && (player distance [10.5483,12.5412,183.719] > 2500) ', 6]);
					};
				};
				// Wood
				if (life_inv_woodaxe > 0) then {
					life_actions pushBack (_asy_obj addAction ["Chop Tree",{[cursorObject] call life_fnc_chopTree},"",0,false,false,"",'((player distance2D cursorObject) < 4) && (((str(cursorObject) find " t_") >= 0) || ((str(cursorObject) find " palm_") >= 0)) && (isNull objectParent player)', 6]);
				};

				// Grab turtle
				if ({player inArea format ["turtle_%1",_x]} count [1,2,3] > 0) then {
					life_actions pushBack (_asy_obj addAction ["Grab Turtle",life_fnc_catchTurtle,"",1.5,false,false,"",'(player inArea "turtle_1" || player inArea "turtle_2" || player inArea "turtle_3") && {count (nearestObjects[player,["Turtle_F"],4]) > 0} && (isNull objectParent player)', 6]);
				};

				// Oysters
				if ({player inArea format ["turtle_%1",_x]} count [1,2,3] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#7FFFD4'>Find Oysters</t>",life_fnc_ga1ther,"",0,false,false,"",'(player inArea "turtle_1" || player inArea "turtle_2" || player inArea "turtle_3") && {(isNull objectParent player) && !life_action_in_use && {count (nearestObjects [player,["Land_Wreck_Traw_F", "Land_Wreck_Traw2_F"],20]) > 0}}', 6]);
				};

				//Coke trees
				if (player distance (getMarkerPos "illegal_marker_2_0") < 175) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Pick Cocoa</t>",{[(getModelInfo cursorObject) select 0, 1] call life_fnc_pickupBushes},"",10,false,false,"",'  ((getModelInfo cursorObject) select 0 in ["t_cacao_ripe_f.p3d"])  ',6]);
				};

				// Fishing
				if (surfaceIsWater (getPosATL (vehicle player))) then {
					// Drop fishing net
					life_actions pushBack (_asy_obj addAction ["Drop Fishing Net",life_fnc_dropFishingNet,"",5,false,true,"",'(surfaceIsWater (getPosATL vehicle player)) && ((vehicle player isKindOf "Ship") || (typeOf (vehicle player) isEqualTo "I_MRAP_03_F")) && life_carryWeight < life_maxWeight && speed (vehicle player) < 2 && speed (vehicle player) > -1 && !life_net_dropped ', 6]);
					// Catch fish
					life_actions pushBack (_asy_obj addAction ["Catch Fish",life_fnc_catchFish,"",1.5,false,false,"",'(surfaceIsWater (getPosATL player)) && count(nearestObjects[player, ["Fish_Base_F"], 3]) > 0 && (isNull objectParent player)', 6]);
					// Salt water
					life_actions pushBack (_asy_obj addAction ["<t color='#0099FF'>Collect Water</t>",life_fnc_gatherWater,nil,1,false,true,"""",'surfaceIsWater position player && vehicle player == player && (getPosASL player) select 2 < 1 && (isNull objectParent player)', 6]);

					// Wreck Excavating
					if (life_inv_excavator > 0) then {
						life_actions pushBack (_asy_obj addAction ["Search Wreck",life_fnc_searchWreck,"",5,false,true,"",'(surfaceIsWater (getPosATL vehicle player)) && ((str(cursorObject) find "wreck_") >= 0) && ((player distance cursorObject) <= 20) && (life_inv_excavator > 0) && (isNull objectParent player)', 6]);
					};
				};

				// Oil stuff
				life_actions pushBack (_asy_obj addAction ["Setup Oil Pump",{[cursorObject] call life_fnc_oilPump},nil,0,false,false,"",'((typeOf cursorObject in ["B_Truck_01_fuel_F","C_Truck_02_fuel_F","C_Van_01_fuel_F"]) && !(toLower("mpmissions\__cur_mp.altis\images\Van_01_adds_crank.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && !(cursorObject getVariable ["ga_oilPump",false])) && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["Break Down Oil Pump",{[cursorObject] call life_fnc_oilPump},nil,0,false,false,"",'((typeOf cursorObject in ["B_Truck_01_fuel_F","C_Truck_02_fuel_F","C_Van_01_fuel_F"]) && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["ga_oilPump",false])) && (isNull objectParent player)', 6]);

				if ((typeOf cursorObject in ["B_Truck_01_fuel_F", "C_Truck_02_fuel_F", "C_Van_01_fuel_F"]) && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["ga_oilPump",false])) then {
					life_actions pushBack (_asy_obj addAction ["Drill for Oil!",{[cursorObject] call life_fnc_drillOil},nil,0,false,false,"",'!life_is_processing && (isNull objectParent player)', 6]);
				};

				// Skin Animal
				if (life_inv_skinningknife >= 1) then {
					life_actions pushBack (_asy_obj addAction ["Skin Animal",{[cursorObject] call life_fnc_skinAnimal},"",0,false,false,"",'typeOf cursorObject in ["Cock_random_F", "Hen_random_F", "Fin_random_F", "Alsatian_Random_F", "Goat_random_F", "Sheep_random_F", "Rabbit_F", "Snake_random_F"] && !(alive cursorObject) && !life_action_in_use && life_inv_skinningknife >= 1 && (isNull objectParent player)', 6]);
				};


			// Tempest device
			if ("O_Truck_03_device_F" in (life_vehicles apply {typeOf _x})) then {
				life_actions pushBack (_asy_obj addAction ["Gather with device",{[cursorObject] call life_fnc_deviceMine},nil,0,false,false,"",'(typeOf cursorObject isEqualTo "O_Truck_03_device_F") && (objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player)', 6]);
			};

			// Goldpan
			if ("O_Truck_03_fuel_F" in (life_vehicles apply {typeOf _x})) then {
			    life_actions pushBack (_asy_obj addAction ["Goldpan with device",{[cursorObject] call life_fnc_goldpan},nil,0,false,false,"",'(typeOf cursorObject) isEqualTo "O_Truck_03_fuel_F" && (objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player)', 6]);
			};


			// JackHammer
			if ("O_Truck_03_transport_F" in (life_vehicles apply {typeOf _x})) then {
			    life_actions pushBack (_asy_obj addAction ["Jackhammer with device",{[cursorObject] call life_fnc_jackhammer},nil,0,false,false,"",'(typeOf cursorObject) isEqualTo "O_Truck_03_transport_F" && (objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player)', 6]);
			};

			// Process Truck
			if (cursorObject getVariable ["ga_processTruck",false]) then {
			    life_actions pushBack (_asy_obj addAction ["Process Heroin with vehicle",{[cursorObject,"heroin"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_1_1"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Process Cocaine with vehicle",{[cursorObject,"cocaine"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_2_1"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Marijuana with vehicle",{[cursorObject,"marijuana"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["process_area_weed"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Meth Cocktail with vehicle",{[cursorObject,"methcocktail"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_3_1"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Meth with vehicle",{[cursorObject,"meth"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_3_1"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Hardwood Timber with vehicle",{[cursorObject,"timberh"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["lumber_!","lumber_2"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Olive Timber with vehicle",{[cursorObject,"timber"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["lumber_!","lumber_2"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Process Timber with vehicle",{[cursorObject,"timberl"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["lumber_!","lumber_2"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Oil with vehicle",{[cursorObject,"drilledoil"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["OilP","OilP_2","OilP_3"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Process Copper with vehicle",{[cursorObject,"copper"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["quarryproc","quarryproc_1","quarryproc_2","quarryproc_3"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Iron with vehicle",{[cursorObject,"iron"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["quarryproc","quarryproc_1","quarryproc_2","quarryproc_3"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Diamonds with vehicle",{[cursorObject,"diamond"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["quarryproc","quarryproc_1","quarryproc_2","quarryproc_3"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Salt with vehicle",{[cursorObject,"salt"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["Salt"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Medical Marijuana with vehicle",{[cursorObject,"marijuanam"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["Weed_p_2"] > 0)', 6]);
			  	life_actions pushBack (_asy_obj addAction ["Process Scotch with vehicle",{[cursorObject,"scotch"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["liquor"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Uranium with vehicle",{[cursorObject,"uraniump"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_4_1"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Purify Pixie Dust with vehicle",{[cursorObject,"ppixied"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_7_0"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Process White Lightning with vehicle",{[cursorObject,"moonshinep"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["liquor"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Break down Rocks with vehicle",{[cursorObject,"sandr"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["quarryproc","quarryproc_1","quarryproc_2","quarryproc_3"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Process Glass with vehicle",{[cursorObject,"sand"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["quarryproc","quarryproc_1","quarryproc_2","quarryproc_3"] > 0)', 6]);
				life_actions pushBack (_asy_obj addAction ["Process Cigars with vehicle",{[cursorObject,"cigars"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["illegal_marker_2_2"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process Cotton with vehicle",{[cursorObject,"cotton"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["cotton_2","cotton_5","cotton_6"] > 0)', 6]);
			    life_actions pushBack (_asy_obj addAction ["Process bomb fragments with vehicle",{[cursorObject,"salvage"] call life_fnc_processTruck},nil,0,false,false,"",'(objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player) && ({player distance getMarkerPos _x < 50} count ["factory_3","factory_3_1"] > 0)', 6]);


			};

			// Harvester
			if ("O_Truck_03_ammo_F" in (life_vehicles apply {typeOf _x})) then {
			    life_actions pushBack (_asy_obj addAction ["Harvest trees with device",{[cursorObject] call life_fnc_harvester},nil,0,false,false,"",'(typeOf cursorObject in ["B_Truck_01_ammo_F", "C_Truck_02_box_F","O_Truck_03_ammo_F"]) && (objNull isEqualTo (cursorObject getVariable ["ga_mining", objNull])) && {cursorObject in life_vehicles} && (isNull objectParent player)', 6]);
			};

			// GardenTruck
			life_actions pushBack (_asy_obj addAction ["Garden with device",{[(vehicle player)] call life_fnc_garden},nil,0,false,false,"",'(vehicle player) isKindOf "C_Tractor_01_F" && !life_combineGathering &&  !(isNull objectParent player)', 6]);


			// Mobile meth lab (crank)
			life_actions pushBack (_asy_obj addAction ["Get the lab ready",{[cursorObject] call life_fnc_crankLab},nil,0,false,false,"",'((typeOf cursorObject == "C_Van_01_box_F") && (toLower("mpmissions\__cur_mp.altis\images\Van_01_adds_crank.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && !(cursorObject getVariable ["ga_labMode",false])) && (isNull objectParent player) && !(surfaceIsWater (getPosATL cursorObject))', 6]);
			life_actions pushBack (_asy_obj addAction ["Break down the lab",{[cursorObject] call life_fnc_crankLab},nil,0,false,false,"",'((typeOf cursorObject == "C_Van_01_box_F") && (toLower("mpmissions\__cur_mp.altis\images\Van_01_adds_crank.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["ga_labMode",false])) && (isNull objectParent player)', 6]);

			if ((typeOf cursorObject isEqualTo "C_Van_01_box_F") && (toLower("mpmissions\__cur_mp.altis\images\Van_01_adds_crank.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && cursorObject getVariable ["ga_labMode",false]) then {
				life_actions pushBack (_asy_obj addAction ["Mix Crank cocktail",life_fnc_processAction,"crank",0,false,false,"",' life_inv_ephedra > 0 && life_inv_phos > 0 && life_inv_hydro > 0 && !life_is_processing && (isNull objectParent player) && !(surfaceIsWater (getPosATL cursorObject))', 6]);
			};
			if ((typeOf cursorObject isEqualTo "C_Van_01_box_F") && (toLower("mpmissions\__cur_mp.altis\images\Van_01_adds_crank.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && cursorObject getVariable ["ga_labMode",false]) then {
				life_actions pushBack (_asy_obj addAction ["Cook Crank",life_fnc_processAction,"crankp",0,false,false,"",' life_inv_crank > 0 && !life_is_processing && (isNull objectParent player) && !(surfaceIsWater (getPosATL cursorObject))', 6]);
			};

			// Mobile distill for moonshine
			if ("C_Van_01_fuel_F" in (life_vehicles apply {typeOf _x})) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF9999'>Get the distillery ready</t>",{[cursorObject] call life_fnc_moonshineLab},nil,0,false,false,"",'((typeOf cursorObject == "C_Van_01_fuel_F") && (toLower("mpmissions\__cur_mp.altis\images\moonshineback.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && !(cursorObject getVariable ["ga_labMode",false])) && (isNull objectParent player) && !(surfaceIsWater (getPosATL cursorObject))', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#FF9999'>Break down the distillery</t>",{[cursorObject] call life_fnc_moonshineLab},nil,0,false,false,"",'((typeOf cursorObject == "C_Van_01_fuel_F") && (toLower("mpmissions\__cur_mp.altis\images\moonshineback.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["ga_labMode",false])) && (isNull objectParent player)', 6]);

				if ((typeOf cursorObject isEqualTo "C_Van_01_fuel_F") && (toLower("mpmissions\__cur_mp.altis\images\moonshineback.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && cursorObject getVariable ["ga_labMode",false]) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF9999'>Make Supplies into Corn Hash</t>",life_fnc_processAction,"moonshinehash",0,false,false,"",' life_inv_corn > 0 && life_inv_yeast > 0 && life_inv_water > 0 && !life_is_processing && (isNull objectParent player) && !(surfaceIsWater (getPosATL cursorObject))', 6]);
				};
				if ((typeOf cursorObject isEqualTo "C_Van_01_fuel_F") && (toLower("mpmissions\__cur_mp.altis\images\moonshineback.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5 && cursorObject getVariable ["ga_labMode",false]) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF9999'>Distill Hash into Homebrew Moonshine</t>",life_fnc_processAction,"moonshine",0,false,false,"",' life_inv_moonshinehash > 0 && !life_is_processing && (isNull objectParent player) && !(surfaceIsWater (getPosATL cursorObject))', 6]);
				};
			};


			// Oil Barrels
			if !(isNull life_holding_barrel) then {
				life_actions pushBack (_asy_obj addAction ["Drop Barrel",life_fnc_dropOil,cursorTarget,-1,false,true,"",' !isNull life_holding_barrel && speed player < 2 ', 6]);
				life_actions pushBack (_asy_obj addAction ["Place Barrel in Boat",life_fnc_placeOil,cursorTarget,-1,false,true,"",'!isNull cursorTarget && !isNull life_holding_barrel && (typeOf cursorTarget) in IL_Supported_Vehicles_BOAT && cursorTarget distance player < 5 && speed cursorTarget < 4', 6]);
			};

			// Suicide vest
			if (vest player in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"]) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Activate Suicide Vest</t>",{["self"] call life_fnc_suicideVest},"",0,false,false,"",' vest player in ["V_HarnessOGL_brn", "V_HarnessOGL_gry","V_HarnessOGL_ghex_F"] && alive player && playerSide isEqualTo civilian && !life_istazed && !(player getVariable ["ga_restrained",false]) && !(player getVariable ["ga_escorting",false]) && !(player getVariable ["ga_transporting",false])', 6]);
			};

			// Housing
			life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>House Menu</t>",{[cursorObject] call life_fnc_houseMenu},nil,-1,false,false,"",'(cursorObject getVariable ["ga_restricted_house", false] != true) && !(cursorObject getVariable ["notBuyable",false]) && (cursorObject isKindOf "House_F") && {!(isNull cursorObject)} && {(player distance cursorObject) < 10} && {(typeOf cursorObject) in life_houseTypes}', 6]);
			if !(life_houses isEqualTo []) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Toggle All House Locks</t>",{[cursorObject] call life_fnc_lockHouse},nil,-1,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 20 && cursorObject isKindOf "House" && (cursorObject in life_vehicles) && (isNull objectParent player)', 6]);

				// Request house repair
				life_actions pushBack (_asy_obj addAction ["<t color='#FF7400'>Request AFD House Repair</t>",{["requestRepair"] spawn life_fnc_civRepairBuilding},nil,1.5,true,true,"""",'
				private _building = (nearestTerrainObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        		_building = if (isNull _building) then {(nearestObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};
				((_building isKindOf "House_F") && {"ruin" in (typeOf cursorObject)} && !(_building getVariable ["ga_repairRequested", false]) && {(player distance cursorObject) < 10} && ((_building getVariable ["ga_homeOwner", ""]) isEqualTo (getPlayerUID player)) && (damage _building >= 1))', 6]);

				// Self-repair house
				life_actions pushBack (_asy_obj addAction ["<t color='#FF7400'>Repair My House</t>",{["repairOwnHouse"] spawn life_fnc_civRepairBuilding},nil,1.5,true,true,"""",'
				private _building = (nearestTerrainObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        		_building = if (isNull _building) then {(nearestObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};
				((_building isKindOf "House_F") && {"ruin" in (typeOf cursorObject)} && {(player distance cursorObject) < 10} && ((_building getVariable ["ga_homeOwner", ""]) isEqualTo (getPlayerUID player)) && ((_building getVariable ["ga_house_gang", -1]) isEqualTo -1) && (damage _building >= 1))', 6]);
			};

			if (cursorObject in life_gangBuilding || ([cursorObject, getPlayerUID player, "accessInv"] call life_fnc_keyHolderStatus) || !(life_houses isEqualTo [])) then {
				if ((cursorObject getVariable ["ga_house_tax", [false]]) select 0) exitWith {};

				life_actions pushBack (_asy_obj addAction ["Vehicle Garage",{["Car", cursorObject] call life_fnc_handleVehicles},nil,0,false,true,"",' !isNull cursorObject && (player distance cursorObject) < 20 && cursorObject isKindOf "House" && (typeOf cursorObject in ["Land_i_Garage_V1_F","Land_i_Garage_V2_F","Land_i_Garage_V1_dam_F","Land_i_Garage_V2_dam_F","Land_i_Shed_Ind_F","Land_House_Big_02_F","Land_House_Big_03_F"]) && (cursorObject in life_vehicles || cursorObject in life_gangBuilding || ([cursorObject, getPlayerUID player, "accessLock"] call life_fnc_keyHolderStatus)) && (isNull objectParent player)', 6]);

				life_actions pushBack (_asy_obj addAction ["Gang Garage",{["Car", cursorObject, true] call life_fnc_handleVehicles},nil,0,false,true,"",' !isNull cursorObject && (player distance cursorObject) < 20 && cursorObject isKindOf "House" && (typeOf cursorObject in ["Land_i_Garage_V1_F","Land_i_Garage_V2_F","Land_i_Garage_V1_dam_F","Land_i_Garage_V2_dam_F","Land_i_Shed_Ind_F","Land_House_Big_02_F","Land_House_Big_03_F"]) && (cursorObject in life_vehicles || cursorObject in life_gangBuilding || ([cursorObject, getPlayerUID player, "accessLock"] call life_fnc_keyHolderStatus)) && (isNull objectParent player) && ((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3)', 6]);

				life_actions pushBack (_asy_obj addAction ["Store Vehicle in Garage",life_fnc_storeVehicle,"""",0,false,true,"""",' !life_garage_store && !isNull cursorObject && (player distance cursorObject) < 20 && cursorObject isKindOf "House" && (typeOf cursorObject in ["Land_i_Garage_V1_F","Land_i_Garage_V2_F","Land_i_Garage_V1_dam_F","Land_i_Garage_V2_dam_F","Land_i_Shed_Ind_F","Land_House_Big_02_F","Land_House_Big_03_F"]) && (cursorObject in life_vehicles || cursorObject in life_gangBuilding || ([cursorObject, getPlayerUID player, "accessLock"] call life_fnc_keyHolderStatus)) && (isNull objectParent player)', 6]);
			};

			private _gangBuilding = life_gangBuilding param [0, objNull];
			if ((life_gang_data param [0, -1]) isNotEqualTo -1 && {(life_gang_data param [2, 5]) <= 2 && {!isNull _gangBuilding && {player distance2D _gangBuilding < 30}}}) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF7400'>Repair Gang House</t>",{["repairGangHouse"] spawn life_fnc_civRepairBuilding},nil,1.5,true,true,"""",'
				private _building = (nearestTerrainObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
        		_building = if (isNull _building) then {(nearestObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};
				(!isNull _building && {(_building isKindOf "House_F") && {"ruin" in (typeOf cursorObject)} && {_building in life_gangBuilding && {(player distance cursorObject) < 10} && {damage _building >= 1 && {(life_gang_data param [0, -1]) isNotEqualTo -1 && {(life_gang_data param [2, 5]) <= 2}}}}})', 6]);
			};

			// Fed
			if (player distance getMarkerPos "fed_reserve" <= 400) then {
				life_actions pushBack (_asy_obj addAction ["Hack Vault Doors", life_fnc_openVault, "",0,false,false,"",'(life_inv_drill >= 1) && ((typeOf cursorObject) in ["Land_Dome_Big_F","Land_Dome_Small_F"]) && (({(player distance (cursorObject modelToWorld (cursorObject selectionPosition _x))) <= 3} count (selectionNames cursorObject)) >= 1) && ((cursorObject getVariable ["ga_vaultlocked", 1]) isEqualTo 1) && (!life_action_in_use) && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["Crack Safe", life_fnc_openSafe,false,0,false,false,"",'(({(player distance (cursorObject modelToWorld (cursorObject selectionPosition _x))) <= 2.75} count ((selectionNames cursorObject) select {(_x find "door") >= 0})) >= 1) && ((cursorObject getVariable ["ga_vaultlocked", 1]) isEqualTo 1) && ((typeOf cursorObject) in ["Land_Research_house_V1_F","Land_Research_HQ_F"]) && (life_inv_drill >= 1) && (!life_action_in_use) && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["Plant Demo Charge", life_fnc_openSafe,true,0,false,false,"",'(({(player distance (cursorObject modelToWorld (cursorObject selectionPosition _x))) <= 2.75} count ((selectionNames cursorObject) select {(_x find "door") >= 0})) >= 1) && ((cursorObject getVariable ["ga_vaultlocked", 1]) isEqualTo 1) && ((typeOf cursorObject) in ["Land_Research_house_V1_F","Land_Research_HQ_F"]) && (life_inv_demoCharge >= 1) && (!life_action_in_use) && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["Bolt Cut Gate", life_fnc_openGate, "",0,false,false,"", '((typeOf cursorObject) isEqualTo "Land_BarGate_F") && !((cursorObject getVariable ["gate_max", 0]) isEqualTo 1) && ((player distance cursorObject) <= 5) && (life_inv_boltCutter >= 1) && (!life_action_in_use) && (isNull objectParent player)', 6]);
			};

			// Evidence Lockup
			if (player distance [20898.6,19221.7,0.00143909] <= 400) then {
				life_actions pushBack (_asy_obj addAction ["Plant Demo Charge", life_fnc_evidenceSystems,2,5,false,false,"",'(({(player distance (cursorObject modelToWorld (cursorObject selectionPosition _x))) <= 2.75} count ((selectionNames cursorObject) select {(_x find "door") >= 0})) >= 1) && (!(SRV_evidence_status select 1) && (SRV_evidence_status select 0)) && typeOf cursorObject isEqualTo "Land_Dome_Big_F" && (life_inv_demoCharge >= 1) && !(life_action_in_use) && (isNull objectParent player)', 6]);
			};

			// Graveyard Shift Event
			if ((SRV_adminEvent select 2 isEqualTo 4) && (life_inEvent)) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'>Unearth Remains</t>",{["digGrave",cursorObject] spawn life_fnc_eventGraveyardClient},nil,0,false,false,"",'((typeOf cursorObject isEqualTo "Land_ShellCrater_01_F") && !isNull cursorObject && (player distance cursorObject) < 5 && (player inArea "graveyardshift1") && (isNull objectParent player))', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#CB1EEC'>Gather Skeletal Remains</t>",{["gatherBones",cursorObject] spawn life_fnc_eventGraveyardClient},nil,0,false,false,"",'((typeOf cursorObject in ["Land_HumanSkeleton_F"]) && !isNull cursorObject && (player distance cursorObject) < 5 && (player inArea "graveyardshift1") && (isNull objectParent player))', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Burn Skeletal Remains</t>",{["burnBones",cursorObject] spawn life_fnc_eventGraveyardClient},nil,0,false,false,"",'((typeOf cursorObject isEqualTo "Land_Campfire_F") && !isNull cursorObject && inflamed cursorObject && (player distance cursorObject) < 5 && (player inArea "graveyardshift1") && (isNull objectParent player))', 6]);
			};

			// Mental Asylum
			if (player distance getMarkerPos "life_mentalHospital" <= 400) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'>Breach Mental Asylum Gate</t>",{["breachGateBomb", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [life_mentalTrolleyBack, life_mentalTrolleyFront]) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#CB1EEC'>Lay Thermite On Front Door</t>",{["startThermiteFrontDoor", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject isEqualTo life_mentalLaptopFrontDoor) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Hack Mental Asylum Laptop</t>",{["uploadLaptopVirusHack", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [life_mentalLaptop1, life_mentalLaptop2, life_mentalLaptop3, life_mentalLaptop4, life_mentalLaptop5]) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
			};

			// Disabled Vehicle
				if (player distance getMarkerPos "disabled_vehicle" <= 150) then {
			    life_actions pushBack (_asy_obj addAction ["Secure Vehicle",{["secureCiv", cursorObject] call life_fnc_secureDisabledVehicle},nil,0,false,false,"",'(isNull objectParent player) && (typeOf cursorObject in ["B_Heli_Transport_01_camo_F","B_T_LSV_01_armed_F","B_Boat_Armed_01_minigun_F","B_CargoNet_01_ammo_F","B_Heli_Transport_03_unarmed_F"])  && cursorObject getVariable ["ga_disableVehicle", false] && (player distance cursorObject) < 5', 6]);
				};

			// Stash House(s)
			//life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'> Attack Stash House</t>",{[[cursorObject]] spawn life_fnc_stashClient},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [life_stash1]) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
			//life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'> Attack Stash House</t>",{[[cursorObject]] spawn life_fnc_stashClient},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [life_stash2]) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);

			// Activate Turf
			//life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'> Activate Turf</t>",{[cursorObject] spawn life_fnc_turfClient},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [rodo_flag,panagia_flag,syrta_flag]) && !isNull cursorObject && !(cursorObject getVariable ["turfActive", false]) && (player distance cursorObject) < 5', 6]);
			//life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'> Activate Stash House</t>",{[cursorObject] spawn life_fnc_turfClient},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [pstash_flag,kstash_flag,astash_flag]) && !isNull cursorObject && !(cursorObject getVariable ["turfActive", false]) && (player distance cursorObject) < 5', 6]);

			// Mental Asylum Loot
			if (player distance getMarkerPos "life_mentalHospitalPatient" <= 150) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Enter Keycode for Tomb</t>",{["mental_input"] call life_fnc_createDialog},nil,0,false,false,"",'(playerSide isEqualTo civilian) && ((typeOf cursorObject) isEqualTo "Land_Tablet_01_F") && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
			//	// life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Stop the cops burying the tomb</t>",{["civStopBuryPatientRemains", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo civilian) && ((typeOf cursorObject) isEqualTo "Land_Tablet_01_F") && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["ga_buryInProgress",-1] != -1)', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Loot Patient Remains</t>",{["lootPatientsRemains", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject isEqualTo (SRV_mentalAsylumData param [5, objNull])) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
			};

			// Jewelry Emporium
			if ((getPosATL player) inPolygon life_jewelryEmporiumPoly) then {

				if !(isNull ((nearestObjects [player, ["Coffin_02_F"], 2.5]) param [0, objNull])) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'>Break Jewel Case</t>",{["breakGlassCase", [((nearestObjects [player, ["Coffin_02_F"], 2.5]) param [0, objNull])]] spawn life_fnc_jewelryEmporium},nil,0,false,false,"",'
					private _jewelCase = ((nearestObjects [player, ["Coffin_02_F"], 2.5]) param [0, objNull]);
					(playerSide isEqualTo civilian) && !life_action_in_use && (_jewelCase in [life_jewerlyCase1, life_jewerlyCase2, life_jewerlyCase3, life_jewerlyCase4, life_jewerlyCase5, life_jewerlyCase6, life_jewerlyCase7, life_jewerlyCase8, life_jewerlyCase9, life_jewerlyCase10]) && !isNull _jewelCase && (player distance _jewelCase) < 5 && !(isObjectHidden _jewelCase) && !(_jewelCase getVariable ["ga_jewelCaseLooted", false])', 6]);
				};

				if (player distance2D [20686.6,16632.3,.99] <= 3) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Start Drilling Door</t>",{["startDrill", [cursorObject]] spawn life_fnc_jewelryEmporium},nil,0,false,false,"",'!(SRV_jewelryEmporiumSRV param [1, false]) && (playerSide isEqualTo civilian) && (cursorObject isEqualTo life_jewerlyEmporium) && !isNull cursorObject && (player distance cursorObject) < 15', 6]);
				};

				life_actions pushBack (_asy_obj addAction ["<t color='#CB1EEC'>Load Qilin</t>",{["loadOutsideContainer", [cursorObject]] spawn life_fnc_jewelryEmporium},nil,5,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject getVariable ["ga_jewelryCar", false]) && !isNull cursorObject && (player distance cursorObject) < 8', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#CB1EEC'>Take Jewelry Piece</t>",{["takeJewelryContents", [cursorObject]] spawn life_fnc_jewelryEmporium},nil,5,false,false,"",'(playerSide isEqualTo civilian) && (typeOf cursorObject isEqualTo "Land_Trophy_01_gold_F") && !isNull cursorObject && (player distance cursorObject) < 8', 6]);
			};

			// Shop Robberies (Pawn Shop, Paros Gun Store, Blueprint Workshop)
			if ({!isNull _x && {player distance _x <= 400}} count [pawn_breaker, gunstore_breaker, blueprint_breaker] > 0) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Short Out The Breaker Box</t>",{["startBreaker", [cursorObject]] spawn life_fnc_shopRobbery},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in (["enabledBreakers"] call life_fnc_shopRobbery)) && !isNull cursorObject && (player distance cursorObject) < 5 && !life_action_in_use && (isNull objectParent player)', 6]);
				// ga_shopVault is only set while the gate is open, so it doubles as the condition
				life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'>Loot The Vault</t>",{["lootShop", [cursorObject]] spawn life_fnc_shopRobbery},nil,0,false,false,"",'(playerSide isEqualTo civilian) && (cursorObject in [pawn_fridge, gunstore_vault, blueprint_box]) && !isNull cursorObject && (player distance cursorObject) < 5 && !life_action_in_use && ((cursorObject getVariable ["ga_shopVault", ""]) isNotEqualTo "") && (isNull objectParent player)', 6]);
			};

			// Insert vehicle into the exchange
			if ({player distance getMarkerPos format ["life_exchangeMarker%1", _x] < 55} count [1, 2, 3, 4, 5] > 0) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#4DF53E'>Asylum Exchange - List Vehicle</t>",life_fnc_exchangeCreateListing,"vehicleItem",0,false,false,"",'!isNull cursorObject && (alive cursorObject) && !(isPlayer cursorObject) && (cursorObject in life_vehicles) && (player distance cursorObject < 5) && ((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship"))', 6]);
			};

			// Bank
			life_actions pushBack (_asy_obj addAction ["Begin Drilling Vault", {if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};if !([life_bank_robbed select 2, true] call life_fnc_policeRequired) exitWith {};if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot rob the bank. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast};[[player, cursorObject], "TON_fnc_bankRobbery", 2] spawn life_fnc_MP;["bank_drill", 1] call life_fnc_statArrUpdate;},nil,4,true,true,"",'(player distance (getMarkerPos "life_bank_door") < 4) && life_inv_drill > 0 && !(life_bank_robbed select 0) && (life_bank_robbed select 1) < serverTime - 1200 && (isNull objectParent player)', 6]);

			// ownable gas stations
			life_actions pushBack (_asy_obj addAction ["Open/close vault door",{[] call life_fnc_openStashDoorGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_athira select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["Raid vault",{[] call life_fnc_raidGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_athira select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["End Raid",{[] call life_fnc_endRaidGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_athira select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["Retrieve stash cash",{[] call life_fnc_retrieveStashGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_athira select 10) && player distance cursorObject < 3 ', 6]);

			life_actions pushBack (_asy_obj addAction ["Open/close vault door",{[] call life_fnc_openStashDoorGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_pyrgos select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["Raid vault",{[] call life_fnc_raidGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_pyrgos select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["End Raid",{[] call life_fnc_endRaidGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_pyrgos select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["Retrieve stash cash",{[] call life_fnc_retrieveStashGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_pyrgos select 10) && player distance cursorObject < 3 ', 6]);

			life_actions pushBack (_asy_obj addAction ["Open/close vault door",{[] call life_fnc_openStashDoorGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_kavala select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["Raid vault",{[] call life_fnc_raidGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_kavala select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["End Raid",{[] call life_fnc_endRaidGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_kavala select 9) && player distance cursorObject < 5 ', 6]);
			life_actions pushBack (_asy_obj addAction ["Retrieve stash cash",{[] call life_fnc_retrieveStashGasStation},nil,1.5,false,false,"",' !isNull cursorObject && cursorObject == (SRV_ownableGasStation_kavala select 10) && player distance cursorObject < 3 ', 6]);

			// [SRV_ownableGasStation_athira, SRV_ownableGasStation_pyrgos, SRV_ownableGasStation_kavala];

			// Gas Mart
			// life_actions pushBack (_asy_obj addAction ["Begin Drilling Ivan's Door", {if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};if !([life_mart_robbed select 2, true] call life_fnc_policeRequired) exitWith {};if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot rob the gas mart. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast}; if (life_inv_drill <= 0) exitWith {["You need a diamond tip drill to do this.", "basic"] spawn life_fnc_handleMessage;}; [[player, cursorObject], "TON_fnc_gasmart", 2] spawn life_fnc_MP;["martdrill", 1] call life_fnc_statArrUpdate;},nil,4,true,true,"",'(player distance (getMarkerPos "life_hugo_door") < 4) && life_inv_drill > 0 && (isNull objectParent player)', 6]);
			// life_actions pushBack (_asy_obj addAction ["Begin Drilling the Checkpoint Vault", {if ([] call life_fnc_activeFederalEvent) exitWith {["There is already another Federal Event happening.", "basic"] spawn life_fnc_handleMessage;};if !([life_mart_robbed select 2, true] call life_fnc_policeRequired) exitWith {};if (SRV_lastRobbery > (serverTime - (60 * 15))) exitWith {[2, format ["Security is high due to a recent robbery and you cannot rob Checkpoint Alpha. Try again in %1 minute(s).", ceil ((SRV_lastRobbery - (serverTime - (60 * 15))) / 60)]] call life_fnc_broadcast}; if (life_inv_drill <= 0) exitWith {["You need a diamond tip drill to do this.", "basic"] spawn life_fnc_handleMessage;}; [[player, cursorObject], "TON_fnc_gasmart", 2] spawn life_fnc_MP;},nil,4,true,true,"",'(player distance (getMarkerPos "life_hugo_door") < 4) && life_inv_drill > 0 && (isNull objectParent player)', 6]);

			// Bounty Hunter
			if (license_civ_bounty) then {

				// BH Tracking
				if ({player distance getMarkerPos format ["bounty_%1", _x] < (life_track_radius + 100)} count [0,1,2,3] > 0) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Track Fugitive 1</t>", {[0] call life_fnc_trackBounty}, nil, 0, false, true, "", ' player distance (getMarkerPos "bounty_0") < life_track_radius ', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Track Fugitive 2</t>", {[1] call life_fnc_trackBounty}, nil, 0, false, true, "", ' player distance (getMarkerPos "bounty_1") < life_track_radius ', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Track Fugitive 3</t>", {[2] call life_fnc_trackBounty}, nil, 0, false, true, "", ' player distance (getMarkerPos "bounty_2") < life_track_radius ', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Track Fugitive 4</t>", {[3] call life_fnc_trackBounty}, nil, 0, false, true, "", ' player distance (getMarkerPos "bounty_3") < life_track_radius ', 6]);
				};

				if ((471 in life_completedLifetimeQuests) && (currentWeapon player in ["hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"])) then {
					private _toggleP07 = {
						private _lethalState = player getVariable ["ga_lethalBH", false];
						player setVariable ["ga_lethalBH", !(_lethalState), true];
						private _text = if !(_lethalState) then {"lethal rounds"} else {"downing rounds"};
						[format ["You switched to %1.", _text], "basic"] spawn life_fnc_handleMessage;
					};
					life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Load Lethal Rounds for P07</t>",_toggleP07,nil,1.5,false,false,"",'!(player getVariable ["ga_lethalBH",false]) && (currentWeapon player in ["hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"])',6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>Load Non-Lethal Rounds for P07</t>",_toggleP07,nil,1.5,false,false,"",'(player getVariable ["ga_lethalBH",false]) && (currentWeapon player in ["hgun_P07_F", "hgun_P07_khk_F", "hgun_P07_blk_F"])',6]);
				};

				life_actions pushBack (_asy_obj addAction ["Send to Jail",{[cursorObject] call life_fnc_arrestAction},nil,0,false,false,"",
				'!isNull cursorObject && isPlayer cursorObject && license_civ_bounty && (side cursorObject isEqualTo civilian) && (cursorObject getVariable ["ga_restrained",false]) && (cursorObject getVariable ["ga_civRestrained",false]) && alive cursorObject && (player distance cursorObject < 3.5) && (({player distance (getMarkerPos _x) < 19} count ["jail_release2"] > 0) || {player distance getMarkerPos _x < 15} count ["marker_609","marker_606","marker_607","marker_608","marker_611","marker_610"] > 0) && !(cursorObject getVariable ["ga_escorting",false]) ', 6]);
				life_actions pushBack (_asy_obj addAction ["Send Combat Logger to Jail",{[cursorObject] spawn life_fnc_prisonCL},"",0,false,false,"",'!isNull cursorObject && !(isPlayer cursorObject) && license_civ_bounty && (player distance cursorObject < 3.5) && ((typeOf cursorObject) isEqualTo "Land_Bodybag_01_black_F")', 3]);
				life_actions pushBack (_asy_obj addAction ["Bounty Hunter Enter as Driver",{["driver"] call life_fnc_forceVehicleEnter},nil,200,false,false,"",'(cursorObject in life_vehicles) && {!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5}', 4.5]);
				life_actions pushBack (_asy_obj addAction ["Bounty Hunter Enter as Passenger",{["passenger"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",'(cursorObject in life_vehicles) && {!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5}', 4.5]);

				if (player getVariable ["ga_activeBounty", false] || !(life_bounty_list isEqualTo [])) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF00FF'>Hide Badge</t>", { player setVariable ["ga_activeBounty", nil, true]; }, 3, 0, false, true, "", ' player getVariable ["ga_activeBounty", false] ', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF00FF'>Show Badge</t>", { player setVariable ["ga_activeBounty", true, true]; }, 3, 0, false, true, "", ' !(player getVariable ["ga_activeBounty", false]) && !(life_bounty_list isEqualTo []) ', 6]);
				};
			};

			// Destroy Spike strip
			life_actions pushBack (_asy_obj addAction ["Destroy Spike Strip",life_fnc_packupSpikes,"",0,false,false,"",'_spikes = nearestObjects [player,["Land_Razorwire_F"],8] select 0; !isNil "_spikes" && !isNil {(_spikes getVariable "ga_placed")}', 6]);

			// Jury Voting
			if (life_juryVoteEnabled) then {
				life_actions pushBack (_asy_obj addAction ["Vote <t color='#00FF00'>NOT GUILTY</t>", {["voteNotGuilty", [player]] call life_fnc_trialSystem}, false, 6, false, true, "",' !(life_clientTrialData select 2)']);
				life_actions pushBack (_asy_obj addAction ["Vote <t color='#FF0000'>GUILTY</t>", {["voteGuilty", [player]] call life_fnc_trialSystem}, false, 6, false, true, "", '!(life_clientTrialData select 2)']);
			};

			// Enter DLC Vehicles
			life_actions pushBack (_asy_obj addAction ["Enter DLC vehicle as Driver",{["dlcDriver"] call life_fnc_forceVehicleEnter},nil,200,false,false,"",'(locked cursorObject) isEqualTo 0 && {!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && cursorObject distance player < 5 && !(getAssetDLCInfo [typeOf cursorObject] select 1)}', 4.5]);
		};

		case west: {


			life_actions pushBack (_asy_obj addAction ["Initialize Cartel Raid",{["initDisable", cursorObject] spawn life_fnc_handleSRT},nil,1,false,false,"",'(player getVariable ["ga_SRTActive", false]) &&	cursorObject in [arms_flag,wongs_flag,drug_flag,oil_flag] && !(SRV_dominationEvent select 0) &&	!life_action_in_use && isNull objectParent player && (SRV_SRTActive select 0) && !(cursorObject getVariable ["ga_raidOngoing",false]) && !(cursorObject getVariable ["ga_srtDisabled",false])', 6]);
			life_actions pushBack (_asy_obj addAction ["Neutralize Cartel",{["secureCartel", cursorObject] spawn life_fnc_handleSRT},nil,1,false,false,"",'(player getVariable ["ga_SRTActive", false]) &&	cursorObject in [arms_flag,wongs_flag,drug_flag,oil_flag] &&	!life_action_in_use && isNull objectParent player && (SRV_SRTActive select 0) && (cursorObject getVariable ["ga_raidOngoing",false]) && !(cursorObject getVariable ["ga_SRTCaptured",false]) && !(cursorObject getVariable ["ga_srtDisabled",false])', 6]);

			life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Neutralize SRT Flag</t>", {["unCapPoint", cursorObject] spawn life_fnc_dominationSRT}, nil, 2, false, false, "", 'cursorObject in (SRV_dominationEvent param [1, []]) && {(cursorObject distance2D player < 2.5) && isNull objectParent player && !(player inArea "domination_hardpoint")}', 6]);

			// Revive
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Use Defibrillator</t>",life_fnc_revivePlayer,cursorObject,-1,false,false,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && !(alive cursorObject) && cursorObject getVariable ["ga_revivable",false] && life_inv_defib > 0 && (player distance cursorObject) < 3.5 && (isNull objectParent player) && (isNull objectParent cursorObject)', 5]);

			// Restrain
			life_actions pushBack (_asy_obj addAction ["Restrain",{[cursorObject] call life_fnc_restrain},nil,-1,false,false,"",' if (isPlayer cursorObject) then { ((side cursorObject != west) && alive cursorObject && cursorObject isKindOf "CAManBase" && cursorObject distance player < 5 && !(cursorObject getVariable ["ga_restrained",false]) && speed cursorObject < 1) && (isNull objectParent player) && (isNull objectParent cursorObject)}; ', 6]);
			// Escort
			life_actions pushBack (_asy_obj addAction ["Escort",{[cursorObject] call life_fnc_escortAction},"",0,false,false,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && alive cursorObject && cursorObject distance player < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && attachedTo cursorObject != player && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);

			// Stop escorting
			life_actions pushBack (_asy_obj addAction ["Stop Escorting",life_fnc_stopEscorting,"",0,false,false,"",' !isNull life_escort', 6]);

			// Disarming
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Disarm</t>",{[cursorObject] call life_fnc_disarmAction},nil,-1,false,false,"",'!isNull cursorObject && !(alive cursorObject) && !(cursorObject getVariable ["ga_disarmed", false]) && cursorObject isKindOf "CAManBase" && player distance cursorObject < 2 && (isNull objectParent player)', 6]);

			// Ticket action
			life_actions pushBack (_asy_obj addAction ["Give Ticket",life_fnc_ticketAction,cursorObject,0,false,false,"",'
			if (!isNull cursorObject) then { if (isPlayer cursorObject) then { ((side cursorObject != west) && alive cursorObject && cursorObject distance player < 3.5 && !(cursorObject getVariable ["ga_escorting",false]) && (cursorObject getVariable ["ga_restrained",false])) && (isNull objectParent player) }; }; ', 6]);

			// Parole action (Corporal+) - same reach and restraint rules as Give Ticket
			private _paroleCondition = format [
				'
			if (!isNull cursorObject) then { if (isPlayer cursorObject) then { ((side cursorObject isEqualTo civilian) && alive cursorObject && cursorObject distance player < 3.5 && !(cursorObject getVariable ["ga_escorting",false]) && (cursorObject getVariable ["ga_restrained",false]) && ((call life_copLevel) >= %1) && ((cursorObject getVariable ["ga_wantedAmt", 0]) >= %2) && !(cursorObject getVariable ["ga_onParole", false]) && !(cursorObject getVariable ["ga_paroleViolator", false])) && (isNull objectParent player) }; }; ',
				["minCopLevel"] call life_fnc_paroleCfg,
				["minBounty"] call life_fnc_paroleCfg
			];
			life_actions pushBack (_asy_obj addAction ["<t color='#3CB371'>Offer Parole</t>",{[cursorObject] call life_fnc_paroleAction},nil,0,false,false,"",_paroleCondition, 6]);

			// Cop enter vehicle actions
			life_actions pushBack (_asy_obj addAction ["Cop Enter as Driver",{["driver"] call life_fnc_forceVehicleEnter},nil,200,false,false,"",' !isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5 && (isNull objectParent player) && !(cursorObject getVariable ["ga_disableVehicle", false])', 7]);
			life_actions pushBack (_asy_obj addAction ["Cop Enter as Passenger",{["passenger"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",' !isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5 && !(cursorObject getVariable ["ga_disableVehicle", false]) && !(cursorObject isKindOf "B_Heli_Attack_01_F") && (isNull objectParent player)', 7]);
			life_actions pushBack (_asy_obj addAction ["Cop Enter as Commander",{["commander"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",'!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5 && !(cursorObject getVariable ["ga_disableVehicle", false]) && ((cursorObject isKindOf "B_Heli_Attack_01_F")||(cursorObject isKindOf "B_Heli_Transport_01_F")||(cursorObject isKindOf "B_MRAP_01_hmg_F") || cursorObject isKindOf "I_MRAP_03_F") && (isNull objectParent player)', 7]);
			life_actions pushBack (_asy_obj addAction ["Cop Enter as Gunner",{["gunner"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",'!isNull cursorObject && ((cursorObject isKindOf "Car")||(cursorObject isKindOf "Air")||(cursorObject isKindOf "Ship")) && (locked cursorObject) != 0 && cursorObject distance player < 5 && !(cursorObject getVariable ["ga_disableVehicle", false]) && (count (allTurrets [cursorObject,true]) > 0) && !(cursorObject isKindOf "O_Heli_Light_02_unarmed_F") && (isNull objectParent player)', 7]);
			life_actions pushBack (_asy_obj addAction ["Exit",{["exit"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",'(vehicle player != player) && (locked(vehicle player)==2)', 8]);

			life_actions pushBack (_asy_obj addAction ["<t color='#FFF000'>Pull out of vehicle</t>",{[cursorObject] call life_fnc_pulloutAction},nil,0,false,false,"",' !isNull cursorObject && (player distance cursorObject) < 4 && (count crew cursorObject) > 0 && (cursorObject isKindOF "Car" || cursorObject isKindOf "Ship" || cursorObject isKindOf "Air") && {alive _x} count crew cursorObject > 0 && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FFF000'>Put in Vehicle</t>",{[cursorObject] call life_fnc_putInVeh},nil,-1,false,false,"",' !isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && !(cursorObject getVariable ["ga_disableVehicle", false]) && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && !isNull (player getVariable ["ga_escortObj",objNull]) && isPlayer (player getVariable ["ga_escortObj",objNull]) && alive (player getVariable ["ga_escortObj",objNull]) && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["Virtual Item Storage",{[cursorObject, false, true] spawn life_fnc_openInventory},nil,0,false,true,"",' !isNull cursorObject && (player distance cursorObject) < 6 && ((typeOf cursorObject) in ["I_E_CargoNet_01_ammo_F"]) ', 5]);

			// Turn lights off/on
			life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Emergency Lights (OFF)</t>",{vehicle player setVariable ["ga_lights", false, true];},nil,-1,false,false,"",'!(isNull objectParent player) && (objectParent player getVariable ["ga_side","civ"] == "cop") && objectParent player getVariable ["ga_lights", false] && (player isEqualTo (driver vehicle player)) && (!isNil {vehicle player getVariable "ga_lights"})', 6]);
			//life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Emergency Lights (ON)</t>",{[vehicle player] call life_fnc_sirenLights;},nil,-1,false,false,"",'!(isNull objectParent player) && (objectParent player getVariable ["ga_side","civ"] == "cop") && !(objectParent player getVariable ["ga_lights", false]) && (player isEqualTo (driver vehicle player)) && (!isNil {vehicle player getVariable "ga_lights"})', 6]);

			// UAV
			if ("B_UavTerminal" in (assignedItems player)) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#0000FF'>Connect to UAV</t>",{player connectTerminalToUAV cursorObject; [cursorObject, 900] call life_fnc_setVehicleIdle;},false,90,false,false,"",'!isNull cursorObject && alive cursorObject && (player distance cursorObject) < 6 && (typeOf cursorObject == "B_UAV_01_F") && (!isUAVConnected cursorObject) && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["Show UAV Feed",{showUAVFeed true},false,4,false,false,"",' !isNull (getConnectedUAV player) && !shownUAVFeed ', 6]);
				life_actions pushBack (_asy_obj addAction ["Hide UAV Feed",{showUAVFeed false},false,4,false,false,"",' shownUAVFeed ', 6]);

				life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Show Security Cameras</t>", {life_showCams = true}, nil, 1.5, false, false, "", '!life_showCams', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Hide Security Cameras</t>", {life_showCams = false}, nil, 1.5, false, false, "", 'life_showCams', 6]);

				if (life_showCams) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Jewelry Desk</t>", {[0] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [20714, 16625, 5] < 4500', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Jewelry Front Gate</t>", {[1] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [20714, 16625, 5] < 4500', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Jewelry Back Gate</t>", {[2] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [20714, 16625, 5] < 4500', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Fed Reserve Gate (W)</t>", {[3] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [16084, 17000, 5] < 3000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Fed Reserve Gate (E)</t>", {[4] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [16084, 17000, 5] < 3000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Fed Reserve Gate (SE)</t>", {[5] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [16084, 17000, 5] < 3000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Prison Laptop</t>", {[6] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [16793, 13590, 5] < 2000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Bank Vault</t>", {[7] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [14771, 10737, 5] < 4000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Bank Back Door</t>", {[8] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [14771, 10737, 5] < 4000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Bank Front Door</t>", {[9] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [14771, 10737, 5] < 4000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Athira Square</t>", {[10] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [14038 , 18751, 5] < 1500', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Kavala Square</t>", {[11] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [3646, 13114, 5] < 2000', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Sofia Square</t>", {[12] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [25707, 21382, 5] < 3500', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#FF69B4'>Pyrgos Square</t>", {[13] call life_fnc_trafficCams}, nil, 1.5, false, false, "", 'life_showCams && isNil "life_trafficCam" && player distance2d [16745, 12507, 5] < 1500', 6]);

				};
			};

			// Send to jail
			life_actions pushBack (_asy_obj addAction ["Send to Jail",{[cursorObject] call life_fnc_arrestAction},nil,0,false,false,"",'!isNull cursorObject && isPlayer cursorObject && !(side cursorObject isEqualTo west) && (cursorObject getVariable ["ga_restrained",false]) && alive cursorObject && (player distance cursorObject < 3.5) && (({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0) || ((player distance getMarkerPos "jail_release2") < 30) || (((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20))) && !(cursorObject getVariable ["ga_escorting",false]) && (isNull objectParent player)', 6]);

			// Send CLer to jail
			life_actions pushBack (_asy_obj addAction ["Send Combat Logger to Jail",{[cursorObject] call life_fnc_prisonCL},"",0,false,false,"",'!isNull cursorObject && !(isPlayer cursorObject) && (player distance cursorObject < 3.5) && ((typeOf cursorObject) isEqualTo "Land_Bodybag_01_black_F") && (isNull objectParent player)', 6]);

			//Admin Loadouts
			life_actions pushBack (_asy_obj addAction ["Gear Up",{[cursorObject] call life_fnc_eventLoadout},nil,0,false,false,"",'(typeOf cursorObject isEqualTo "Land_Pod_Heli_Transport_04_medevac_F") && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["AFD Item Shop", {[cursorObject, "", "", "hospital"] call life_fnc_virtualShopMenu}, nil, 1.5, false, false, "", '(playerSide isEqualTo civilian || playerSide isEqualTo west) && (typeOf cursorObject) isEqualTo "Land_Pod_Heli_Transport_04_medevac_F" && (isNull objectParent player)', 5]);
			life_actions pushBack (_asy_obj addAction ["Cop Item Shop", {[cursorObject, "", "", "cop"] call life_fnc_virtualShopMenu}, nil, 1.5, false, false, "", '(playerSide isEqualTo civilian || playerSide isEqualTo west) && (typeOf cursorObject) isEqualTo "Land_Pod_Heli_Transport_04_medevac_F" && (isNull objectParent player)', 5]);

			// Impound Vehicle
			life_actions pushBack (_asy_obj addAction ["Impound Vehicle",{[false, cursorObject] call life_fnc_impoundAction},nil,3,false,false,"",'!isNull cursorObject && alive cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && ((cursorObject getVariable ["ga_side", "civ"] in ["cop", "med"]) || !(typeOf cursorObject in ["O_MRAP_02_F","I_MRAP_03_F","B_G_Offroad_01_armed_F","O_LSV_02_armed_F","I_C_Offroad_02_LMG_F"]) && !(cursorObject getVariable ["ga_disableVehicle", false]))', 6]);

			// Seize Vehicle
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Seize Vehicle</t>",{[true, cursorObject] call life_fnc_impoundAction},nil,0,false,false,"",'!isNull cursorObject && alive cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (cursorObject getVariable ["ga_side", ""] isEqualTo "civ") && (typeOf cursorObject in ["O_MRAP_02_F","I_MRAP_03_F","B_G_Offroad_01_armed_F","O_LSV_02_armed_F","I_C_Offroad_02_LMG_F", "B_MRAP_01_F","B_Boat_Armed_01_minigun_F"] || (cursorObject getVariable ["ga_canSeize",false]) && !(cursorObject getVariable ["ga_disableVehicle", false]))', 6]);

			// Search Action
			life_actions pushBack (_asy_obj addAction ["Search",{[cursorObject] call life_fnc_searchAction},nil,0,false,false,"",' !isNull cursorObject && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (cursorObject getVariable ["ga_restrained",false] || cursorObject getVariable ["ga_civRestrained",false]) && (side cursorObject != west) && player distance cursorObject < 3.5 && !(cursorObject getVariable ["ga_escorting",false]) && (isNull objectParent player)', 6]);

			//Search Vehicle
			life_actions pushBack (_asy_obj addAction ["Search Trunk",{[cursorObject] call life_fnc_vehicleInvSearch},nil,0,false,false,"",' !isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && alive cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship" || typeOf cursorObject in ["Land_TentA_F","Land_TentDome_F","B_CargoNet_01_ammo_F","Land_Pod_Heli_Transport_04_covered_black_F"]) && (isNull objectParent player) && !(cursorObject getVariable ["ga_disableVehicle", false])', 6]);
			life_actions pushBack (_asy_obj addAction ["Check Registration",{[cursorObject] call life_fnc_searchVehAction},"",0,false,false,"",' ((call life_adminLevel) <= 1) && !isNull cursorObject && (player distance cursorObject) < 5 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship")', 6]);
			life_actions pushBack (_asy_obj addAction ["Search House Storage",{[cursorObject] call life_fnc_houseInvSearch},nil,0,false,false,"",'(cursorObject getVariable ["ga_restricted_house", false] != true) && !isNull cursorObject && (player distance cursorObject) < 8 && (typeOf cursorObject in life_houseTypes) && (call life_copLevel >= 5) && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["Seize House Storage",{[cursorObject] call life_fnc_houseInvSeize},nil,0,false,false,"",'(cursorObject getVariable ["ga_restricted_house", false] != true) && !isNull cursorObject && (player distance cursorObject) < 8 && (typeOf cursorObject in life_houseTypes) && (call life_copLevel >= 5) && (isNull objectParent player)', 6]);

			if (player distance2D [9054.95, 22465.4, 0] <= 60) then {
				life_actions pushBack (_asy_obj addAction ["Seize Tent Trunk",{[cursorObject] spawn life_fnc_seizeIllegalTent},nil,0,false,false,"",' !isNull cursorObject && ((player distance cursorObject) < 6) && (typeOf cursorObject in ["Land_TentA_F", "Land_TentDome_F"]) && (isNull objectParent player)', 6]);
			} else {
				life_actions pushBack (_asy_obj addAction ["Seize Trunk",{[cursorObject] spawn life_fnc_vehicleInvSeize},nil,0,false,false,"",' !isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && alive cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship" || typeOf cursorObject in ["Land_TentA_F", "Land_TentDome_F", "B_CargoNet_01_ammo_F", "Land_Pod_Heli_Transport_04_covered_black_F"]) && (isNull objectParent player) && !(cursorObject getVariable ["ga_disableVehicle", false])', 6]);
			};

			// Seize player items
			life_actions pushBack (_asy_obj addAction ["Seize virtual Items into Evidence",{[cursorObject,"HQ","ITEM"] call life_fnc_seizePlayerIllegal},"",0,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && ((cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]))) && (call life_copLevel) >= 1 && (({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0) || (((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20))) && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["Seize all Items into Evidence",{[cursorObject,"HQ","ALL"] call life_fnc_seizePlayerIllegal},"",0,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && ((cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]) || ((cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && alive cursorObject))) && (call life_copLevel) >= 1 && (({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0) || (((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20))) && (isNull objectParent player)', 6]);

			life_actions pushBack (_asy_obj addAction ["Seize virtual Items into Vehicle",{[cursorObject,"Field","ITEM"] call life_fnc_seizePlayerIllegal},"",0,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]) && (call life_copLevel) >= 2 && (count(nearestObjects [player, ["Car","Air"], 20]) > 0) && ({player distance2D getMarkerPos format ["police_hq_%1",_x] < 50} count [1,2,3,4,5,6] isEqualTo 0) &&!(((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20)) && (isNull objectParent player)', 6]);
			life_actions pushBack (_asy_obj addAction ["Seize all Items into Vehicle",{[cursorObject,"Field","ALL"] call life_fnc_seizePlayerIllegal},"",0,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]) && (call life_copLevel) >= 2 && (count(nearestObjects [player, ["Car","Air"], 20]) > 0) && ({player distance2D getMarkerPos format ["police_hq_%1",_x] < 50} count [1,2,3,4,5,6] isEqualTo 0) &&!(((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20)) && (isNull objectParent player)', 6]);

			// Seize ground object
			life_actions pushBack (_asy_obj addAction ["Seize Objects",{[cursorObject] call life_fnc_seizeObjects},nil,0,false,false,"",'((cursorObject isKindOf "GroundWeaponHolder") || (cursorObject isKindOf "WeaponHolderSimulated") || (cursorObject isKindOf "WeaponHolder")) && (isNull objectParent player)', 6]);

			// Disabled Vehicle
				if (player distance getMarkerPos "disabled_vehicle" <= 150) then {
			    life_actions pushBack (_asy_obj addAction ["Secure Vehicle",{["secureCop", cursorObject] call life_fnc_secureDisabledVehicle},nil,0,false,false,"",'(isNull objectParent player) && (typeOf cursorObject in ["B_Heli_Transport_01_camo_F","B_T_LSV_01_armed_F","B_Boat_Armed_01_minigun_F","B_Heli_Transport_03_unarmed_F","B_CargoNet_01_ammo_F"])  && cursorObject getVariable ["ga_disableVehicle", false] && (player distance cursorObject) < 5', 6]);
				};

			//Remove Lowjack
			life_actions pushBack (_asy_obj addAction ["Reset Lowjack",{[cursorObject] call life_fnc_removeLowjack},nil,0,false,false,"",'(isNull objectParent player) && cursorObject getVariable ["ga_unionStolen", false] && (player distance cursorObject) < 5', 6]);

			// Track APB target
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Track APB Target</t>", {[true] call life_fnc_trackAPB}, nil, 0, false, true, "", ' player distance (getMarkerPos "bounty_apb") < life_track_radius ', 6]);

			// Pick Up Deployed Spike strip
			life_actions pushBack (_asy_obj addAction ["Pack up Spike Strip",life_fnc_packupSpikes,"",0,false,false,"",'_spikes = nearestObjects [player,["Land_Razorwire_F"],8] select 0; !isNil "_spikes" && !isNil {(_spikes getVariable "ga_placed")}', 6]);

			//Lights
			//life_actions pushBack (_asy_obj addAction ["Emergency Lights ON",{[vehicle player] remoteExec ["life_fnc_copLights",-2];},"",0,false,false,"",' vehicle player != player && ((typeOf vehicle player) in ["I_Quadbike_01_F","C_Offroad_01_F","B_G_Offroad_01_armed_F","C_SUV_01_F","B_MRAP_01_F","C_Hatchback_01_sport_F","I_MRAP_03_F","B_Heli_Light_01_F","B_Heli_Transport_03_unarmed_F","I_Heli_light_03_unarmed_F","O_Heli_Light_02_unarmed_F","B_Heli_Transport_01_F","C_Offroad_02_unarmed_F","C_Van_02_transport_F","B_T_LSV_01_unarmed_F"]) && !isNil {vehicle player getVariable "ga_lights"} && ((driver vehicle player) == player) && !(vehicle player getVariable ["ga_lights", false])', 6]);
			//life_actions pushBack (_asy_obj addAction ["Emergency Lights OFF",{vehicle player setVariable ["ga_lights",false,true];},"",0,false,false,"", ' !(isNull objectParent player) && (vehicle player getVariable ["ga_lights", false]) ', 6]);

			// Cops open locked doors.
			if ((call life_copLevel) >= 4) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Toggle All House Locks</t>",{[cursorObject] call life_fnc_lockHouse},nil,-1,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 20 && (typeOf cursorObject in life_houseTypes) && ((call life_copLevel) >= 4) && (cursorObject getVariable ["ga_homeOwner",""] != "") && (isNull objectParent player)', 6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Toggle Governor Building Locks</t>",{["toggleGovBuildingLocks", cursorObject] spawn life_fnc_govSystem},nil,0,false,false,"",'!(isNull cursorObject) && (typeOf cursorObject isEqualTo "Land_Hotel_02_F") && (player distance cursorObject < 15) && ((call life_copLevel) >= 4) && (isNull objectParent player)', 6]);
			};

			// Apply charge
			life_actions pushBack (_asy_obj addAction ["<t color='#990000'>Charge with Crime</t>",life_fnc_crimeCharge,cursorObject,-1,false,false,"",'!isNull cursorObject && (player distance cursorObject) < 5 && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]) && (call life_copLevel) > 1 && (isNull objectParent player)', 6]);

			//Revoke drivers licence
			life_actions pushBack (_asy_obj addAction ["Revoke Drivers License",{[cursorObject, "driver"] call life_fnc_revokeL1cense},nil,0,false,false,"",'(isPlayer cursorObject) && (side cursorObject isEqualTo civilian) && alive cursorObject && cursorObject distance player < 5 && (cursorObject getVariable ["ga_restrained",false]) && speed cursorObject < 1 && ((call life_copLevel) >= 2) && (isNull objectParent player)', 6]);

			// Revoke BH licence (Temporary)
			life_actions pushBack (_asy_obj addAction ["Revoke Bounty Hunter License",{[cursorObject, "bounty"] call life_fnc_revokeL1cense},nil,0,false,false,"",'(isPlayer cursorObject) && (side cursorObject isEqualTo civilian) && alive cursorObject && cursorObject distance player < 5 && (cursorObject getVariable ["ga_restrained",false]) && (cursorObject getVariable ["ga_isBountyHunter", false]) && speed cursorObject < 1 && (call life_copLevel) >= 2 && (isNull objectParent player)', 6]);

			// Revoke BH licence (Server Restart)
			if ((call life_copLevel) >= 3) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Revoke BH License (Server Cycle)</t>",{[cursorObject, "bounty", true] call life_fnc_revokeL1cense},nil,0,false,false,"",'(isPlayer cursorObject) && (side cursorObject isEqualTo civilian) && alive cursorObject && cursorObject distance player < 5 && (cursorObject getVariable ["ga_restrained",false]) && (cursorObject getVariable ["ga_isBountyHunter", false]) && speed cursorObject < 1 && (call life_copLevel) >= 3 && (isNull objectParent player)', 6]);
			};

			// Revoke Union licence (Temporary)
			life_actions pushBack (_asy_obj addAction ["Revoke Union Membership",{[cursorObject, "union"] call life_fnc_revokeL1cense},nil,0,false,false,"",'(isPlayer cursorObject) && (side cursorObject isEqualTo civilian) && alive cursorObject && cursorObject distance player < 5 && (cursorObject getVariable ["ga_restrained",false]) && (cursorObject getVariable ["ga_isUnionMember", false]) && speed cursorObject < 1 && (call life_copLevel) >= 2 && (isNull objectParent player)', 6]);

			//Bomb Squad Gear Up
			life_actions pushBack (_asy_obj addAction ["Activate Bomb Squad",{["gearUpBombSquad", cursorObject] spawn life_fnc_boomBox},"",10,false,false,"",' ({_x select 1 isEqualTo "Land_BatteryPack_01_closed_black_F"} count (player nearTargets 25) > 0) && (cursorObject isKindOf "Car") && (cursorObject getVariable ["ga_side", ""] isEqualTo "cop") ',6]);

			life_actions pushBack (_asy_obj addAction ["De-activate Bomb Squad",{player setVariable ["ga_bombSquad", false, true]},"",10,false,false,"",' (cursorObject isKindOf "Car") && (cursorObject getVariable ["ga_side", ""] isEqualTo "cop") && (player getVariable ["ga_bombSquad",false])',6]);

			life_actions pushBack (_asy_obj addAction ["Try to disarm the IED",{["disableBombSquad", cursorObject] spawn life_fnc_boomBox}, nil,-1,false,true,"",'(!isNull cursorObject) && ((player distance cursorObject) <= 5) && (cursorObject getVariable ["ga_activeBoomBox", false]) && cursorObject isKindOf "Land_BatteryPack_01_closed_black_F" && (isNull objectParent player) && player getVariable ["ga_bombSquad", false]', 6]);

			//if (str(player) == "Swat_med") then {
			// life_actions pushBack (_asy_obj addAction ["Heal",life_fnc_swatHeal,0,0,false,false,"",'(isPlayer cursorObject) && player distance cursorObject < 3.5 && alive cursorObject && (damage cursorObject) > 0', 6]);
			// life_actions pushBack (_asy_obj addAction ["Heal Self",life_fnc_swatHeal,1,0,false,false,"",'(damage player) > 0', 6]);
			//};

			// Shop Robberies: repair a shorted breaker to stop the robbery
			life_actions pushBack (_asy_obj addAction ["<t color='#00BFFF'>Repair The Breaker Box</t>",{["repairBreaker", [cursorObject]] spawn life_fnc_shopRobbery},nil,0,false,false,"",'
			private _bState = ["findShopState", [cursorObject]] call life_fnc_shopRobbery;
			(cursorObject in [pawn_breaker, gunstore_breaker, blueprint_breaker]) && !isNull cursorObject && (player distance cursorObject) < 5 && !life_action_in_use && (isNull objectParent player) && (_bState param [1, false]) && !(_bState param [2, false])', 6]);

			// Shop Robberies: lock the vault back up before the looting window runs out
			life_actions pushBack (_asy_obj addAction ["<t color='#00BFFF'>Secure The Vault</t>",{["secureVault", [cursorObject]] spawn life_fnc_shopRobbery},nil,0,false,false,"",'
			private _vState = ["findShopState", [cursorObject]] call life_fnc_shopRobbery;
			(cursorObject in [pawn_fridge, gunstore_vault, blueprint_box]) && !isNull cursorObject && (player distance cursorObject) < 5 && !life_action_in_use && (isNull objectParent player) && (_vState param [2, false]) && !(cursorObject getVariable ["ga_shopSecured", false])', 6]);

			// Fed gates
			life_actions pushBack (_asy_obj addAction ["Unlock Reserve Gate",life_fnc_openGate,"",0,false,false,"",'((typeOf cursorObject) isEqualTo"Land_BarGate_F") && !((cursorObject getVariable ["gate_max", 0]) isEqualTo 1) && ((player distance cursorObject) <= 7) && (cursorObject in life_fed_gates) && (!life_action_in_use) && (isNull objectParent player)', 6]);

			// Remote opening of gates (not fed gates)
			life_actions pushBack (_asy_obj addAction ["Open Police Gate", {
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				if (!isNull _gate && {!(_gate in life_fed_gates)}) then {
					_gate animate ["Door_1_rot", 1]
				};
			}, "", 3, false, false, "", '
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				!isNull _gate && {!(_gate in life_fed_gates) && _gate animationPhase "Door_1_rot" isEqualTo 0}
			', 6]);

			// Remote closing of gates (not fed gates)
			life_actions pushBack (_asy_obj addAction ["Close Police Gate", {
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				if (!isNull _gate && {!(_gate in life_fed_gates)}) then {
					_gate animate ["Door_1_rot", 0]
				};
			}, "", 3, false, false, "", '
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				!isNull _gate && {!(_gate in life_fed_gates) && _gate animationPhase "Door_1_rot" isEqualTo 1}
			', 6]);

			// Remove blindfold
			life_actions pushBack (_asy_obj addAction ["Remove Blindfold",{[2,cursorObject] spawn life_fnc_blindfoldAction},cursorObject,-1,false,true,"",' ((cursorObject getVariable ["ga_blinded",false]) && (cursorObject isKindOf "CAManBase") && (isPlayer cursorObject) && (alive cursorObject) && ((cursorObject distance player) < 5) && ((speed cursorObject) < 1)) && (isNull objectParent player)', 6]);

			// Detective
			if (life_isDetective) then {
				life_actions pushBack (_asy_obj addAction ["Show Rank Identity",{ player setVariable ["ga_showrank", true, true]; /*if (uniform player isEqualTo "U_O_PilotCoveralls") then {[uniform player, "setIdx", 11] call life_fnc_clothingTextures;};*/ },nil,-2,false,false,"",' !(player getVariable ["ga_showrank",true]) ', 6]);
				life_actions pushBack (_asy_obj addAction ["Hide Rank Identity",{ player setVariable ["ga_showrank", false, true]; /*if (uniform player isEqualTo "U_O_PilotCoveralls") then {[uniform player, "setIdx", 32] call life_fnc_clothingTextures;};*/ },nil,-2,false,false,"",' (player getVariable ["ga_showrank",true]) ', 6]);
				//life_actions pushBack (_asy_obj addAction ["Feign Picking",{if ((time - life_action_delay) < 1) then {hint "You can't rapidly use action keys!"} else { player playMove "AinvPercMstpSnonWnonDnon_Putdown_AmovPercMstpSnonWnonDnon"; waitUntil{animationState player != "ainvpercmstpsnonwnondnon_putdown_amovpercmstpsnonwnondnon"}; life_action_delay = time;};},cursorObject,-2,false,false,"",' (player getVariable ["ga_copLevel",0]) isEqualTo 0 && (isNull objectParent player)', 6]);
			};

			if (life_coprole in ["warrant", "all"]) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Track Fugitive 1</t>", {[0] call life_fnc_trackBounty}, nil, 0, false, true, "", ' player distance (getMarkerPos "bounty_0") < life_track_radius ', 6]);
			};

			// Lethal & Non-Lethal stuff
			if ((call life_copLevel) >= 2) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Load Lethal Rounds</t>",{[] call life_fnc_nonLethal},nil,1.5,false,false,"",'player getVariable ["ga_nonlethal",false]',6]);
				life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>Load Non-Lethal Rounds</t>",{[] call life_fnc_nonLethal},nil,1.5,false,false,"",'!(player getVariable ["ga_nonlethal",false])',6]);
			};

			// SWAT
			life_actions pushBack (_asy_obj addAction ["Deactivate SWAT", {(_this select 1) setUnitLoadout life_swatLoadout; life_swatLoadout = nil; life_activeSWAT = false; life_SWATActionAvail = false;}, "", 1.5, false, false, "", "life_activeSWAT && life_SWATActionAvail"]);
			// Enhanced reponse loadout
			life_actions pushBack (_asy_obj addAction ["Deactivate Enhanced response", {(_this select 1) setUnitLoadout life_enhancedResponseLoadout; life_enhancedResponseLoadout = nil; life_activeEnhancedResponse = false; life_EnhancedResponseActionAvail = false;}, "", 1.5, false, false, "", "life_activeEnhancedResponse && life_EnhancedResponseActionAvail"]);

			// Bank
			life_actions pushBack (_asy_obj addAction ["Disable Drill", life_fnc_stopBankRobbery,false,4,true,true,"",'(player distance (getMarkerPos "life_bank_door") < 4) && {(life_bank_robbed select 0) && isNull objectParent player}', 6]);

			//Gas Mart
			//	life_actions pushBack (_asy_obj addAction ["Disable Drill", life_fnc_stopMartRobbery,false,4,true,true,"",'(player distance (getMarkerPos "life_hugo_door") < 4 || player distance (getMarkerPos "life_ivan_door") < 4) && {(life_mart_robbed select 0) && isNull objectParent player}', 6]);

			// Send to jail from anywhere
			if (!isNil "serverStartTime" && !isNil "serverCycleLength" && {(serverCycleLength - (serverTime - serverStartTime)) <= 240}) then {
				life_actions pushBack (_asy_obj addAction ["Send to Jail (Anywhere)",{[cursorObject] call life_fnc_arrestAction},nil,0,false,false,"",'!isNull cursorObject && isPlayer cursorObject && !(side cursorObject isEqualTo west) && (cursorObject getVariable ["ga_restrained",false]) && alive cursorObject && (player distance cursorObject < 3.5) && !(cursorObject getVariable ["ga_escorting",false]) && (isNull objectParent player) ', 6]);
			};

			//Convoy
			if (player distance (getMarkerPos "police_hq_2") <= 75) then {
			life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'> Deliver Convoys</t>",{["deliver", [cursorObject]] spawn life_fnc_handleSRT},nil,0,false,false,"",'(playerSide isEqualTo west) && cursorObject getVariable ["ga_SRTconvoy",false] && !isNull cursorObject  && (player distance cursorObject) < 5', 6]);
			};

			// Evidence Lockup Secure
			if (player distance [20898.6,19221.7,0.00143909] <= 400) then {
				life_actions pushBack (_asy_obj addAction ["Secure Dome", life_fnc_evidenceSystems,3,5,false,false,"",'life_evidence_dome isEqualTo cursorObject && (!(SRV_evidence_status select 1) && (SRV_evidence_status select 0)) && typeOf cursorObject isEqualTo "Land_Dome_Big_F" && !life_action_in_use && isNull objectParent player && cursorObject getVariable ["ga_evidenceOpen", false]', 6]);
				life_actions pushBack (_asy_obj addAction ["Defuse Bomb", life_fnc_evidenceSystems,5,5,false,false,"",'life_evidence_dome isEqualTo cursorObject && (!(SRV_evidence_status select 1) && (SRV_evidence_status select 0)) && typeOf cursorObject isEqualTo "Land_Dome_Big_F" && !life_action_in_use && isNull objectParent player && cursorObject getVariable ["ga_bombPlanted", false]', 6]);
			};

			// Stop mental asylum robbery
			if (player distance getMarkerPos "life_mentalHospital" <= 400) then {
				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Disable Mainframe Virus</t>",{["stopRobberyCop", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo west) && (cursorObject isEqualTo life_mentalLaptopCop) && !(cursorObject getVariable ["ga_mentalFirewallActive", false]) && !isNull cursorObject && (player distance cursorObject) < 5', 6]);
			};

			// Stop ownable gas station raids
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Disable Vault Charge</t>",{[] call life_fnc_endRaidGasStation},nil,1.5,false,false,"",'(playerSide isEqualTo west) && !isNull cursorObject && cursorObject == (SRV_ownableGasStation_athira select 9) && (SRV_ownableGasStation_athira select 5) && player distance cursorObject < 5', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Disable Vault Charge</t>",{[] call life_fnc_endRaidGasStation},nil,1.5,false,false,"",'(playerSide isEqualTo west) && !isNull cursorObject && cursorObject == (SRV_ownableGasStation_pyrgos select 9) && (SRV_ownableGasStation_pyrgos select 5) && player distance cursorObject < 5', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Disable Vault Charge</t>",{[] call life_fnc_endRaidGasStation},nil,1.5,false,false,"",'(playerSide isEqualTo west) && !isNull cursorObject && cursorObject == (SRV_ownableGasStation_kavala select 9) && (SRV_ownableGasStation_kavala select 5) && player distance cursorObject < 5', 6]);

			// Mental Asylum Loot
			// if (player distance getMarkerPos "life_mentalHospitalPatient" <= 150) then {
				// life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Start burying the tomb</t>",{["copStartBuryPatientRemains", [cursorObject]] spawn life_fnc_mentalAsylum},nil,0,false,false,"",'(playerSide isEqualTo west) && ((typeOf cursorObject) isEqualTo "Land_Tablet_01_F") && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["ga_buryInProgress",-1] == -1)', 6]);
			// };

			// Open Door Locks
			if ((call life_copLevel) >= 3 || (call life_adminLevel) >= 2) then {
				life_actions pushBack (_asy_obj addAction ["Force Open/Close Door",{[cursorObject, true] spawn life_fnc_doorAnimate},nil,1,false,false,"",'(typeOf cursorObject isEqualTo "Land_Dome_Big_F" || typeOf cursorObject isEqualTo "Land_Dome_Small_F" || player distance (getMarkerPos "life_bank_door") < 4) && !life_action_in_use && isNull objectParent player', 6]);
			};

			// Unrestrain
			life_actions pushBack (_asy_obj addAction ["Unrestrain",{[cursorObject, true] spawn life_fnc_unrestrain},nil,0,false,false,"",' if (!isNull cursorObject) then { if (isPlayer cursorObject) then { (cursorObject isKindOf "CAManBase" && player distance cursorObject < 3.5 && (cursorObject getVariable ["ga_restrained",false]) && !(cursorObject getVariable ["ga_escorting",false])) && (isNull objectParent player) && (isNull objectParent cursorObject)}; }; ', 6]);

			// Setup mobile HQ
			if ((call life_copLevel) >= 4) then {
				life_actions pushBack (_asy_obj addAction ["Setup Mobile HQ",{["setupMobileHQ", [], player, vehicle player] spawn life_fnc_clientMobileHQ;},nil,0,false,false,"",'!(SRV_mobileHQ select 2) && (vehicle player) isKindOf "B_Truck_01_covered_F" && (driver (vehicle player)) isEqualTo player', 6]);
				// life_actions pushBack (_asy_obj addAction ["Destroy mobile HQ",{["destroyMobileHQ", "", player, vehicle player] spawn life_fnc_clientMobileHQ},nil,0,false,false,"",'(SRV_mobileHQ select 2) && (vehicle player) isKindOf "B_Truck_01_covered_F" && (driver (vehicle player)) isEqualTo player', 6]);
			};

			//Evidence Mission Delivery prompts
			if ((life_evidence_stage isEqualTo 2)) then {
			life_actions pushBack (_asy_obj addAction ["Deliver to HQ",{life_evidence_stage = 3},nil,0,false,false,"",'(life_evidence_stage isEqualTo 2) &&  (player distance (markerPos life_evidence_deliver) <= 50)', 6]);
			};

			life_actions pushBack (_asy_obj addAction ["Enable Blue Lights",{player setVariable ["ga_blueLights",true,true];},nil,0,false,false,"",'!(isNull objectParent player) && (driver (vehicle player)) isEqualTo player && !(player getVariable ["ga_blueLights", false])', 6]);
			life_actions pushBack (_asy_obj addAction ["Enable Mixed Lights",{player setVariable ["ga_blueLights",false,true];},nil,0,false,false,"",'!(isNull objectParent player) && (driver (vehicle player)) isEqualTo player && (player getVariable ["ga_blueLights", false])', 6]);


		};

		case independent: {
			// Revive
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Use Defibrillator</t>",life_fnc_revivePlayer,cursorObject,-1,false,true,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && !(alive cursorObject) && cursorObject getVariable ["ga_revivable",false] && life_inv_defib > 0 && (player distance cursorObject) < 3.5 && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);

			// Medic enter vehicle actions
			life_actions pushBack (_asy_obj addAction ["Medic Enter as Driver",{["driver"] call life_fnc_forceVehicleEnter},nil,200,false,false,"",' (cursorObject getVariable ["ga_side", ""] isEqualTo "med") && {!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5}', 7]);
			life_actions pushBack (_asy_obj addAction ["Medic Enter as Passenger",{["passenger"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",' (cursorObject getVariable ["ga_side", ""] isEqualTo "med") && {!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (locked cursorObject) != 0 && cursorObject distance player < 5}', 7]);
			life_actions pushBack (_asy_obj addAction ["Exit",{["exit"] call life_fnc_forceVehicleEnter},nil,100,false,false,"",' !(isNull objectParent player) && (locked (vehicle player) isEqualTo 2) && (vehicle player getVariable ["ga_side", ""] isEqualTo "med")', 8]);

			//Turn lights off on
			life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Emergency Lights (OFF)</t>",{vehicle player setVariable ["ga_lights", false, true];},nil,-1,false,false,"",'!(isNull objectParent player) && (objectParent player getVariable ["ga_side","civ"] == "med") && objectParent player getVariable ["ga_lights", false] && (player isEqualTo (driver vehicle player)) && (!isNil {vehicle player getVariable "ga_lights"})', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Emergency Lights (ON)</t>",{[vehicle player] call life_fnc_medicSirenLights;},nil,-1,false,false,"",'!(isNull objectParent player) && (objectParent player getVariable ["ga_side","civ"] == "med") && !(objectParent player getVariable ["ga_lights", false]) && (player isEqualTo (driver vehicle player)) && (!isNil {vehicle player getVariable "ga_lights"})', 6]);

			// Impound Vehicle
			//life_actions pushBack (_asy_obj addAction ["Impound Vehicle",{[false, cursorObject] call life_fnc_impoundAction},nil,3,false,false,"",'!isNull cursorObject && alive cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship" ) && !(typeOf cursorObject in ["O_MRAP_02_F","B_G_Offroad_01_armed_F","O_LSV_02_armed_F","I_C_Offroad_02_LMG_F"]) && ((call life_medicLevel) >= 3)', 6]);

			// Firefighting
			if (life_isActiveFirefighter && (count SRV_houseOnFire != 0)) then {

				if !(isNull life_hoseObject) then {

					// Refill hose
					if ((typeOf cursorObject isEqualTo "O_Truck_03_fuel_F") && (toLower ("mpmissions\__cur_mp.altis\images\med_tempest_cab.jpg") in (getObjectTextures cursorObject)) && !isNull cursorObject && (player distance cursorObject) < 5) then {
						life_actions pushBack (_asy_obj addAction ["<t color='#2afffa'>Refill Hose</t>",{ ["fillHose"] spawn life_fnc_medicFireClient},nil,0,false,false,"",'(isNull objectParent player) && (count SRV_houseOnFire != 0) && (cursorObject getVariable ["ga_lights", false])', 6]);
					};

					// Toggle firehose
					life_actions pushBack (_asy_obj addAction ["<t color='#2afffa'>Toggle Fire Hose</t>",{ ["toggleFirehose", [(player getVariable ["ga_hoseOn", false]), cursorObject]] spawn life_fnc_medicFireClient},nil,0,false,false,"",'
					private _nearHouseFire = false;
					{
						if (player distance2D _x <= 25) exitWith {_nearHouseFire = true;};
					} foreach SRV_houseOnFire;
					(isNull objectParent player) && (count SRV_houseOnFire != 0) && _nearHouseFire
					', 6]);
				};
			};

			// Jury Voting
			if (life_juryVoteEnabled) then {
				life_actions pushBack (_asy_obj addAction ["Vote <t color='#00FF00'>NOT GUILTY</t>", {["voteNotGuilty", [player]] call life_fnc_trialSystem}, false, 6, false, true, "",' !(life_clientTrialData select 2)']);
				life_actions pushBack (_asy_obj addAction ["Vote <t color='#FF0000'>GUILTY</t>", {["voteGuilty", [player]] call life_fnc_trialSystem}, false, 6, false, true, "", '!(life_clientTrialData select 2)']);
			};

			// Medic supply crate
			life_actions pushBack (_asy_obj addAction ["AFD Item Shop", {[cursorObject, "", "", "meditemshop"] call life_fnc_virtualShopMenu}, nil, 1.5, false, false, "", 'playerSide isEqualTo independent && (typeOf cursorObject) isEqualTo "C_IDAP_supplyCrate_F" && cursorObject getVariable ["ga_medSupply", false]', 5]);

			life_actions pushBack (_asy_obj addAction ["Partner Up",{[1, cursorObject] call life_fnc_medicPartners}, nil, -1, false, true, "", '!isNull cursorObject && cursorObject isKindOf "CAManBase" && isPlayer cursorObject && alive cursorObject && isNull objectParent player && side cursorObject isEqualTo independent', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Check Partners</t>",{[4, objNull] call life_fnc_medicPartners}, nil, -1, false, true, "", '!(life_medPartners isEqualTo [])', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Wipe Partners</t>",{[5, objNull] call life_fnc_medicPartners}, nil, -1, false, true, "", '!(life_medPartners isEqualTo []) && isNull objectParent player', 6]);

			// Delete destroyed vehicles
			life_actions pushBack (_asy_obj addAction ["<t color='#90EE90'>Clear Wreckage</t>",{[cursorObject] spawn life_fnc_medicDeleteVeh},nil,200,false,false,"",'!(alive cursorObject) && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && (cursorObject distance player < 12)', 12]);

			// Medic repair
			life_actions pushBack (_asy_obj addAction ["<t color='#FF7400'>Repair Destroyed House</t>",{["actionRepair"] spawn life_fnc_medicRepairBuilding},nil,1.5,true,true,"""",'
			private _building = (nearestTerrainObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull];
			_building = if (isNull _building) then {(nearestObjects [cursorObject, ["House"], 4, true, true] select {!(isObjectHidden _x)}) param [0, objNull]} else {_building};
			((_building isKindOf "House_F") && {"ruin" in (typeOf cursorObject)} && {(player distance cursorObject) < 10} && (_building getVariable ["ga_repairRequested", false]) && (damage _building >= 1))', 6]);

			// Remote opening of gates (not fed gates)
			life_actions pushBack (_asy_obj addAction ["Open Gate", {
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				private _copGate = false;

				if (_gate in life_cop_gates) then {_copGate = true};

				if (!isNull _gate && {!(_gate in life_fed_gates)} && !_copGate) then {
					_gate animate ["Door_1_rot", 1]
				};
				if (_copGate) then {["Medics are unable to tamper with police gates.", "basic"] spawn life_fnc_handleMessage;};
			}, "", 3, false, false, "", '
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				!isNull _gate && {!(_gate in life_fed_gates) && _gate animationPhase "Door_1_rot" isEqualTo 0}
			', 6]);

			// Remote closing of gates (not fed gates)
			life_actions pushBack (_asy_obj addAction ["Close Gate", {
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				private _copGate = false;

				if (_gate in life_cop_gates) then {_copGate = true};

				if (!isNull _gate && {!(_gate in life_fed_gates)} && {!_copGate}) then {
					_gate animate ["Door_1_rot", 0]
				};
				if (_copGate) then {["Medics are unable to tamper with police gates.", "basic"] spawn life_fnc_handleMessage;};
			}, "", 3, false, false, "", '
				private _gates = nearestObjects [player, ["Land_BarGate_F", "Land_RoadBarrier_01_F"], 15];
				private _gate = _gates param [_gates findIf {!isNull _x}, objNull];
				!isNull _gate && {!(_gate in life_fed_gates) && _gate animationPhase "Door_1_rot" isEqualTo 1}
			', 6]);
		};
	};
};
