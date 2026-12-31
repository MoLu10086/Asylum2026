//------------------------------------------------------------------------------------------------------------------------------
//[this,'STAND'] call NPC_fnc_civRebelWeapon;
//[this,'STAND','<condition>'] call NPC_fnc_civRebelWeapon; // optional condition, re-checked live on every action
params ["_obj_main","_stance",["_extraCondition","",[""]]];

if ((_obj_main isKindOf "CAManBase") && (call life_fnc_isDominationActive)) then {
	[_obj_main, (selectRandom ["STAND_U1", "STAND_U3"]), "REBWEAP"] call NPC_fnc_ambientAnim;
};

// AND the caller's condition into each action, an empty condition means always true
private _fnc_cond = {
	params ["_condition"];

	if (_extraCondition isEqualTo "") exitWith {_condition};
	if (_condition isEqualTo "") exitWith {_extraCondition};

	format ["(%1) && (%2)", _condition, _extraCondition]
};

private _cNotRebel = ['!license_civ_rebel && playerSide isEqualTo civilian'] call _fnc_cond;
private _cRebel = ['license_civ_rebel && playerSide isEqualTo civilian'] call _fnc_cond;
private _cAny = [''] call _fnc_cond;
private _cDispensary = ['playerSide isEqualTo civilian && isNull objectParent player && license_civ_rebel'] call _fnc_cond;
private _cOnFoot = ['isNull objectParent player'] call _fnc_cond;
private _cInGang = ['(count life_gang_data > 0)'] call _fnc_cond;
private _cRedeploy = ['isNull objectParent player && (call life_fnc_isDominationActive) && (playerSide isEqualTo civilian)'] call _fnc_cond;

_obj_main addAction ["Rebel Training ($12,500) (Replace bounty hunter/Union License)",life_fnc_buyLicense,"rebel",1.5,false,false,"",_cNotRebel,5];
if (call life_fnc_isDominationActive) then {
	_obj_main addAction ["Loadout System",life_fnc_domLoadoutMenu,"rebel",1.5,false,false,"",_cRebel,5];
} else {
	_obj_main addAction ["Loadout System",life_fnc_loadoutMenu,"rebel",1.5,false,false,"",_cRebel,5];
};
_obj_main addAction ["Rebel Clothing Shop",life_fnc_clothingMenu,"rebcloth",1.5,false,false,"",_cRebel,5];
_obj_main addAction ["Civilian Clothing Shop",life_fnc_clothingMenu,"civ",1.5,false,false,"",_cRebel,5];
_obj_main addAction ["Rebel Weapon Shop",life_fnc_weaponShopMenu,"rebelwep",1.5,false,false,"",_cRebel,5];
_obj_main addAction ["Rebel Market",life_fnc_virtualShopMenu,"rebel",1.5,false,false,"",_cRebel,5];
_obj_main addAction ["Blood Money Clothes",life_fnc_clothingMenu,["rebcloth", true],1.5,false,false,"",_cRebel,5];
_obj_main addAction ["Blood Money Weapons",life_fnc_weaponShopMenu,["rebelwep", true],1.5,false,false,"",_cRebel,5];
_obj_main addAction ["Refill Magazines",life_fnc_refillAmmo,"",1.5,false,false,"",_cRebel,5];
_obj_main addAction ["EMT Item Shop",life_fnc_virtualShopMenu,"hospital",1.5,false,false,"",_cAny,5];
_obj_main addAction ["Medical Assistance",life_fnc_healHospital,"",1.5,false,false,"",_cAny,5];
_obj_main addAction ["Medical Dispensary",life_fnc_virtualShopMenu,"medicaldispensary",1.5,false,false,"",_cDispensary,5];
_obj_main addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,2,true,true,"",_cOnFoot,5];
_obj_main addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,2,true,true,"",_cInGang,5];
_obj_main addAction ["<t color='#1EC57E'>Redeploy</t>",{[] spawn life_fnc_redeployMenu},nil,2,true,true,"",_cRedeploy,5];
