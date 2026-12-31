#include "..\..\macro.h"
// File: fn_dominationSetupActions.sqf
// Description: Master addAction file handler for all client-based actions ONLY ON DOMINATION
private _asy_obj = player;
life_actions = [];

// ---------------------------------------------------------------------------
// -------------------- Always Enabled AddActions ----------------------------
// ---------------------------------------------------------------------------


// --------------------------------
// Global on all Factions (Always Enabled)
// --------------------------------

if ((getPlayerUID player) in ["76561198990000020", "76561198990000021", "76561198990000022", "76561198990000023", "76561198990000024", "76561198990000001", "76561198990000025","76561198990000026"]) then {
	life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>Deactivate Spangle</t>",{player setVariable ["ga_supertaze",false,true];},"",1.5,false,false,"",'(player getVariable ["ga_superTaze",false])', 6]);
	life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Activate Spangle</t>",{player setVariable ["ga_supertaze",true,true];},"",1.5,false,false,"",'!(player getVariable ["ga_superTaze",false])', 6]);
};

// --------------------------------
// Playerside specific (Always Enabled)
// --------------------------------


// ---------------------------------------------------------------------------
// ----------------------- Toggled AddActions --------------------------------
// ---------------------------------------------------------------------------

// --------------------------------
// Global on all Factions (Toggled)
// --------------------------------
if !(life_scrollDisabled) then {

	// ATMs
	life_actions pushBack (_asy_obj addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,1.5,true,true,"""",'((player distance cursorObject < 3 && {typeOf cursorObject in ["Land_Mattaust_ATM","Land_atm"] || [str cursorObject,"atm_0"] call KRON_StrInStr}))', 6]);
	life_actions pushBack (_asy_obj addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,1.5,true,true,"""",'(count life_gang_data > 0) && playerSide isEqualTo civilian && (player distance cursorObject < 3 && {typeOf cursorObject in ["Land_Mattaust_ATM","Land_atm"] || [str cursorObject,"atm_0"] call KRON_StrInStr})', 6]);
	life_actions pushBack (_asy_obj addAction ["<t color='#FF7400'>Check Mailbox</t>",{[] call life_fnc_checkMailbox},nil,1.5,true,true,"""",'player distance cursorObject < 3 && ({typeOf cursorObject in ["Land_Mattaust_ATM","Land_atm"] || [str cursorObject,"atm_0"] call KRON_StrInStr})', 6]);

	// Helicopter eject (engine still running)
	if (vehicle player isKindOf "Air" && driver vehicle player isEqualTo player) then {
		life_actions pushBack (_asy_obj addAction ["Eject", {_veh = vehicle player; if (_veh != player) then {_engineOn = isEngineOn _veh; player action ["GetOut", _veh]; uiSleep 1;};}, "", 6, false, false, "", 'vehicle player isKindOf "Air" && driver vehicle player == player;', 6]);
	};

	// Nitro
	if (((vehicle player) getVariable ["ga_nitro", 0]) > 0) then {
		life_actions pushBack (_asy_obj addAction ["<t color='#00FF00'>Activate Nitro</t>",{[vehicle player] call life_fnc_activateNitro},nil,2,false,false,"",' (vehicle player != player) && (driver vehicle player == player) && (((vehicle player) getVariable ["ga_nitro", 0]) > 0) ', -1]);
	};

	// Repair vehicle
	life_actions pushBack (_asy_obj  addAction["<t color='#FF0000'>Repair Vehicle</t>",{[cursorObject] call life_fnc_repairTruck},nil,0,false,false,"", ' (isNull objectParent player) && !isNull cursorObject && alive cursorObject && ((cursorObject isKindOf "Car") || (cursorObject isKindOf "Air") || (cursorObject isKindOf "Ship")) && (player distance cursorObject < 4.5) ', 6]);

	// Unflip vehicle
	life_actions pushBack (_asy_obj addAction ["Unflip Vehicle",{[cursorObject] call life_fnc_flip},"",-1,false,false,"",'(cursorObject isKindOf "Car" || cursorObject isKindOf "Air") && (vehicle player == player) && (player distance cursorObject < 8) && (local cursorObject || cursorObject in life_vehicles || vectorUp cursorObject select 2 < 0.6 || vectorUp cursorObject select 1 > 0.2 || vectorUp cursorObject select 1 < -0.2) && (speed cursorObject < 1)', 6]);

	// Pick Up item
	life_actions pushBack (_asy_obj addAction ["Pick Up Item(s)",{[cursorObject] call life_fnc_menuPickupItems},nil,1.5,false,false,"",' !isNull cursorObject && count (cursorObject getVariable ["ga_droppedItems",[]]) > 0 && player distance cursorObject < 5 ', 6]);

	// Push back vehicle
	life_actions pushBack (_asy_obj addAction ["Push Back",life_fnc_pushObject,"",0,false,false,"",'!isNull cursorTarget && player distance cursorTarget < 6 && (cursorTarget isKindOf "Ship" || cursorTarget isKindOf "Plane")', 6]);

	// Bloodbag
	if (life_inv_bloodbag > 0) then {
		life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Blood Transfusion Self</t>",life_fnc_bloodbag,player,-1,false,false,"",'isNull objectParent player && ((playerSide in [independent, civilian] && damage player > 0) || ((94 in life_side_talents) && damage player > 0.2) || ((95 in life_side_talents) && damage player > 0.1) || ((96 in life_side_talents) && damage player > 0)) && (life_inv_bloodbag > 0)', 6]);
		life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Give Blood Transfusion</t>",life_fnc_bloodbag,cursorObject,-1,false,false,"",'isPlayer cursorObject && isNull objectParent player && ((playerSide in [independent, civilian] && damage cursorObject > 0) || ((94 in life_side_talents) && damage player > 0.2) || ((95 in life_side_talents) && damage player > 0.1) || ((96 in life_side_talents) && damage cursorObject > 0)) && (life_inv_bloodbag > 0)', 6]);
	};

	// First Aid Kit
	if (life_inv_firstAidKit > 0) then {
		life_actions pushBack (_asy_obj addAction ["<img image='\A3\Weapons_F\Items\data\UI\gear_FirstAidKit_CA' /> <t color='#65ff57'>Treat Yourself</t>",life_fnc_medKit,player,-1,false,false,"",'isNull objectParent player && ((damage player > 0.25) || (player getHit "legs" >= 0.5)) && (life_inv_firstAidKit > 0)', 6]);
		life_actions pushBack (_asy_obj addAction ["<img image='\A3\Weapons_F\Items\data\UI\gear_FirstAidKit_CA' /> <t color='#65ff57'>Treat Player</t>",life_fnc_medKit,cursorObject,-1,false,false,"",'isPlayer cursorObject && isNull objectParent player && (player distance cursorObject <= 2) && (damage cursorObject > 0.25) && (life_inv_firstAidKit > 0)', 6]);
	};

	// Cannabis stuff
	if ((life_inv_canna_papers > 0) || (life_inv_canna_bong > 0) || (life_inv_canna_rig > 0) || (life_inv_canna_vape > 0) || (life_inv_canna_joint > 0) || (life_inv_canna_prejoint > 0)) then {
		life_actions pushBack (_asy_obj addAction [format ["<img image='mpmissions\__cur_mp.%1\icons\canna_rawpapers.paa' /> <t color='#8b2b13'>Roll Joints with Raw Papers</t>", toLower worldName],{["canna_papers"] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_papers > 0) && ((life_inv_marijuana > 0) || (life_inv_marijuanam > 0)) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction [format ["<img image='mpmissions\__cur_mp.%1\icons\canna_bong.paa' /> <t color='#8bfdee'>Take Bong Rip</t>", toLower worldName],{["canna_bong"] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_bong > 0) && ((life_inv_marijuana > 0) || (life_inv_marijuanam > 0)) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction [format ["<img image='mpmissions\__cur_mp.%1\icons\canna_vape.paa' /> <t color='#ff547f'>Rip Wax Pen</t>", toLower worldName],{["smokeWeedJointOrVape", [true]] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_vape > 0) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction [format ["<img image='mpmissions\__cur_mp.%1\icons\canna_joint.paa' /> <t color='#ca73fb'>Smoke Rolled Joint</t>", toLower worldName],{["smokeWeedJointOrVape", [false, "canna_joint"]] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_joint > 0) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
		life_actions pushBack (_asy_obj addAction [format ["<img image='mpmissions\__cur_mp.%1\icons\canna_preroll.paa' /> <t color='#ca73fb'>Smoke Pre-Roll</t>", toLower worldName],{["smokeWeedJointOrVape", [false, "canna_prejoint"]] spawn life_fnc_cannabisItems},"",0,false,false,"",'(life_inv_canna_prejoint > 0) && !(player getVariable ["ga_cannabisUsing", false])', 6]);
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
};

// --------------------------------
// Playerside specific (Toggled)
// --------------------------------
if !(life_scrollDisabled) then {
	switch (playerSide) do {
		case civilian: {
			// Revive
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Use Defibrillator</t>",life_fnc_revivePlayer,cursorObject,-1,false,true,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && !(alive cursorObject) && (cursorObject getVariable ["ga_revivable",false] || ((cursorObject getVariable ["ga_group",grpNull] isEqualTo group player) && !(isNull (cursorObject getVariable ["ga_group",grpNull])))) && life_inv_defib > 0 && (player distance cursorObject) < 3.5 && (isNull objectParent player) && (isNull objectParent cursorObject)', 6]);

			// Lockpicking
			if (life_inv_lockpick > 0) then {
				life_actions pushBack (_asy_obj addAction ["Pick Vehicle Lock",{[cursorObject, false] spawn life_fnc_lockpick}, nil,-1,false,true,"",'!isNull cursorObject && alive cursorObject && (player distance cursorObject) < 4 && life_inv_lockpick > 0 && (locked cursorObject != 0) && speed cursorObject < 2 && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && !(cursorObject in life_vehicles) && (isNull objectParent player)', 6]);
			};

			// Execute
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Execute!</t>",{[cursorObject] call life_fnc_execute},nil,-1,false,true,"",'!isNull cursorObject && !(alive cursorObject) && !(cursorObject getVariable ["ga_dominationJug", false]) && cursorObject isKindOf "CAManBase" && !(typeOf cursorObject in ["Goat_random_F", "Cock_random_F", "Hen_random_F", "Sheep_random_F","Alsatian_Random_F"]) && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && player distance cursorObject < 2 && (isNull objectParent player) && isNull (objectParent cursorObject)', 6]);

			// Storage
			life_actions pushBack (_asy_obj addAction ["Virtual Item Storage",{[cursorTarget] spawn life_fnc_openInventory},nil,0,false,true,"",' !isNull cursorObject && (player distance cursorObject) < 6 && ((typeOf cursorObject) in ["Land_TentA_F","Land_TentDome_F","C_IDAP_CargoNet_01_supplies_F", "O_Truck_03_covered_F", "B_CargoNet_01_ammo_F", "Box_FIA_Ammo_F", "VirtualReammoBox_F", "Land_Pod_Heli_Transport_04_covered_black_F"]) ', 5]);

			// Domination
			if (call life_fnc_isDominationActive) then {

				life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Scalpel Juggernaut</t>",{["scalpelJug", cursorObject] spawn life_fnc_dominationMission},nil,0,false,false,"",'((cursorObject getVariable ["ga_dominationJug", false]) && !isNull cursorObject && (player distance cursorObject) < 10 && (isNull objectParent player))', 6]);

				// First to open ghost hawk crate
				life_actions pushBack (_asy_obj addAction ["<t color='#6fa8dc'>Take Ghost Hawk Points</t>",{["openedGhostHawkCrate", [dominationAirDrop]] spawn life_fnc_dominationMission},nil,0,false,false,"",'(dominationAirDrop getVariable ["ga_dom_helicrash", false]) && !(dominationAirDrop getVariable ["ga_dom_crateOpened", false]) && !isNull dominationAirDrop && (player distance dominationAirDrop) < 5 && (isNull objectParent player)', 6]);

				if !(isNull SRV_dominationCTF) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#6fa8dc'>Pick Up CTF Flag</t>",{["captureFlagPickUp", [SRV_dominationCTF]] spawn life_fnc_dominationMission},nil,0,false,false,"",'
					private _holdingFlag = (life_dominatonCTF param [0, false]);
					private _ctfFlag = (life_dominatonCTF param [1, objNull]);
					!_holdingFlag && isNull _ctfFlag && (player distance2D SRV_dominationCTF) < 3 && (isNull objectParent player)', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#6fa8dc'>Deposit CTF Flag</t>",{["captureFlagDeposit", [SRV_dominationCTF, ((call life_fnc_getDomCTF) param [1, objNull])]] spawn life_fnc_dominationMission},nil,0,false,false,"",'
					private _holdingFlag = (life_dominatonCTF param [0, false]);
					private _ctfFlag = (life_dominatonCTF param [1, objNull]);
					_holdingFlag && !isNull _ctfFlag && (player distance2D ((call life_fnc_getDomCTF) param [1, objNull])) < 3 && (isNull objectParent player)', 6]);
				};

				if ((getPosATL player) inPolygon life_dominationPoly) then {
					life_actions pushBack (_asy_obj addAction ["<t color='#1EC57E'>Enter Bunker</t>",{["enterBunker"] spawn life_fnc_dominationMission},nil,0,false,false,"",'((typeOf cursorObject in ["Land_Bunker_F"]) && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["bunkerObjectEnter", false]) && (isNull objectParent player))', 6]);
					life_actions pushBack (_asy_obj addAction ["<t color='#CB1EEC'>Exit Bunker</t>",{["exitBunker"] spawn life_fnc_dominationMission},nil,0,false,false,"",'((typeOf cursorObject in ["Land_Bunker_F"]) && !isNull cursorObject && (player distance cursorObject) < 5 && (cursorObject getVariable ["bunkerObjectExit", false]) && (isNull objectParent player))', 6]);

					private _bombObject = (nearestObjects [player, ["Land_MultiScreenComputer_01_olive_F"], 5] param [0, objNull]);
					if !(isNull _bombObject) then {
						life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Defuse Dirty Bomb</t>",{["defuseBomb", [(nearestObjects [player, ["Land_MultiScreenComputer_01_olive_F"], 5] param [0, objNull])]] spawn life_fnc_dominationMission},nil,0,false,false,"",' (player distance cursorObject) < 10 && (isNull objectParent player)', 6]);
					};

					// Domination capping
					if (((SRV_dominationData param [0, []]) param [0, "notReady"]) isEqualTo "isReady") then {
						// Flag 1
						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Domination Point</t>", {[domination_flags param [0, objNull]] spawn life_fnc_dominationCapture}, nil, 2, false, false, "", '
						private _flag = domination_flags param [0, objNull];
						!isNull _flag && {(_flag distance2D player < 2.5) && {!(isObjectHidden _flag) && {!(life_gang_data isEqualTo []) && isNull objectParent player && !(player inArea "domination_hardpoint")}}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Vehicle Garage", {["Car", ["dom"], false] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [0, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && !(isObjectHidden _flag) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Gang Garage", {["Car", ["dom"], true] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [0, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && {!(isObjectHidden _flag) && {((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}}}', 6]);

						// Flag 2
						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Domination Point</t>", {[domination_flags param [1, objNull]] spawn life_fnc_dominationCapture}, nil, 2, false, false, "", '
						private _flag = domination_flags param [1, objNull];
						!isNull _flag && {(_flag distance2D player < 2.5) && {!(isObjectHidden _flag) && {!(life_gang_data isEqualTo []) && isNull objectParent player && !(player inArea "domination_hardpoint")}}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Vehicle Garage", {["Car", ["dom"], false] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [1, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && !(isObjectHidden _flag) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Gang Garage", {["Car", ["dom"], true] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [1, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && {!(isObjectHidden _flag) && {((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}}}', 6]);

						// Flag 3
						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Domination Point</t>", {[domination_flags param [2, objNull]] spawn life_fnc_dominationCapture}, nil, 2, false, false, "", '
						private _flag = domination_flags param [2, objNull];
						!isNull _flag && {(_flag distance2D player < 2.5) && {!(isObjectHidden _flag) && {!(life_gang_data isEqualTo []) && isNull objectParent player && !(player inArea "domination_hardpoint")}}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Vehicle Garage", {["Car", ["dom"], false] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [2, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && !(isObjectHidden _flag) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Gang Garage", {["Car", ["dom"], true] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [2, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && {!(isObjectHidden _flag) && {((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}}}', 6]);

						// Flag 4
						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Capture Domination Point</t>", {[domination_flags param [3, objNull]] spawn life_fnc_dominationCapture}, nil, 2, false, false, "", '
						private _flag = domination_flags param [3, objNull];
						!isNull _flag && {(_flag distance2D player < 2.5) && {!(isObjectHidden _flag) && {!(life_gang_data isEqualTo []) && isNull objectParent player && !(player inArea "domination_hardpoint")}}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Vehicle Garage", {["Car", ["dom"], false] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [3, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && !(isObjectHidden _flag) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}', 6]);

						life_actions pushBack (_asy_obj addAction ["Gang Garage", {["Car", ["dom"], true] call life_fnc_handleVehicles;}, nil, 1.5, false, false, "", '
						private _flag = domination_flags param [3, objNull];
						!isNull _flag && {(_flag distance2D player) < 2.5 && {isNull objectParent player && {!(isObjectHidden _flag) && {((life_gang_data param [0, -1]) isNotEqualTo -1) && ((life_gang_data param [2, 5]) <= 3) && ((_flag getVariable ["ga_domination_data", [-2]]) select 0) isEqualTo (life_gang_data param [0, -1])}}}}', 6]);
					};
				} else {

				};
			};

			// Enter DLC Vehicles
			life_actions pushBack (_asy_obj addAction ["Enter DLC vehicle as Driver",{["dlcDriver"] call life_fnc_forceVehicleEnter},nil,200,false,false,"",'(locked cursorObject) isEqualTo 0 && {!isNull cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && cursorObject distance player < 5 && !(getAssetDLCInfo [typeOf cursorObject] select 1)}', 4.5]);
		};

		case west: {
			// Revive
			life_actions pushBack (_asy_obj addAction ["<t color='#FF0000'>Use Defibrillator</t>",life_fnc_revivePlayer,cursorObject,-1,false,false,"",'!isNull cursorObject && cursorObject isKindOf "CAManBase" && !(alive cursorObject) && cursorObject getVariable ["ga_revivable",false] && life_inv_defib > 0 && (98 in life_side_talents) && (player distance cursorObject) < 3.5 && (isNull objectParent player) && (isNull objectParent cursorObject)', 5]);

			// Turn lights off/on
			life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Emergency Lights (OFF)</t>",{vehicle player setVariable ["ga_lights", false, true];},nil,-1,false,false,"",'!(isNull objectParent player) && (objectParent player getVariable ["ga_side","civ"] == "cop") && objectParent player getVariable ["ga_lights", false] && (player isEqualTo (driver vehicle player)) && (!isNil {vehicle player getVariable "ga_lights"})', 6]);
			life_actions pushBack (_asy_obj addAction ["<t color='#FFFF00'>Emergency Lights (ON)</t>",{[vehicle player] call life_fnc_sirenLights;},nil,-1,false,false,"",'!(isNull objectParent player) && (objectParent player getVariable ["ga_side","civ"] == "cop") && !(objectParent player getVariable ["ga_lights", false]) && (player isEqualTo (driver vehicle player)) && (!isNil {vehicle player getVariable "ga_lights"})', 6]);

			// Domination
			if (call life_fnc_isDominationActive) then {
				if ((getPosATL player) inPolygon life_dominationPoly) then {

					// Domination capping
					if (((SRV_dominationData param [0, []]) param [0, "notReady"]) isEqualTo "isReady") then {
						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Uncapture Domination Point</t>", {["unCapPoint", [domination_flags param [0, objNull]]] spawn life_fnc_dominationSRT}, nil, 2, false, false, "", '
						private _flag = domination_flags param [0, objNull];
						(_flag distance2D player < 2.5) && !(isObjectHidden _flag) && isNull objectParent player && !(player inArea "domination_hardpoint")', 6]);

						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Uncapture Domination Point</t>", {["unCapPoint", [domination_flags param [1, objNull]]] spawn life_fnc_dominationSRT}, nil, 2, false, false, "", '
						private _flag = domination_flags param [1, objNull];
						(_flag distance2D player < 2.5) && !(isObjectHidden _flag) && isNull objectParent player && !(player inArea "domination_hardpoint")', 6]);

						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Uncapture Domination Point</t>", {["unCapPoint", [domination_flags param [2, objNull]]] spawn life_fnc_dominationSRT}, nil, 2, false, false, "", '
						private _flag = domination_flags param [2, objNull];
						(_flag distance2D player < 2.5) && !(isObjectHidden _flag) && isNull objectParent player && !(player inArea "domination_hardpoint")', 6]);

						life_actions pushBack (_asy_obj addAction ["<t color='#F53E4D'>Uncapture Domination Point</t>", {["unCapPoint", [domination_flags param [3, objNull]]] spawn life_fnc_dominationSRT}, nil, 2, false, false, "", '
						private _flag = domination_flags param [3, objNull];
						(_flag distance2D player < 2.5) && !(isObjectHidden _flag) && isNull objectParent player && !(player inArea "domination_hardpoint")', 6]);
					};
				} else {

				};
			};

		};
	};
};
