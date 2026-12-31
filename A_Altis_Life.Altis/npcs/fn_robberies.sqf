// File: fn_robberies.sqf
// Description: Sets up a robbery NPC from its object init.
//[this,'STAND','cocaine'] call NPC_fnc_robberies;
params ["_obj_main","_stance",["_type","",[""]]];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

switch (_type) do {

	case "gun":	{
		//_obj_main addAction ["Firearm License ($250)",life_fnc_buyLicense,_type,1.5,false,false,"",'!license_civ_gun && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Gun Store",life_fnc_weaponShopMenu,"gunstorewep",1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player && license_civ_gun',5];
	};

	case "blueprint": {
		_obj_main addAction ["Combine Blueprint Fragments",{["bp_huronC"] spawn life_fnc_combineBlueprint},nil,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player && (life_inv_bp_huronF1 > 0 || life_inv_bp_huronF2 > 0 || life_inv_bp_huronF3 > 0)',5];
		_obj_main addAction ["Blueprint Shop",life_fnc_virtualShopMenu,"blueprint",1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "pawn":{
		_obj_main addAction ["Pawn Shop",life_fnc_virtualShopMenu,"pawn",1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
		_obj_main addAction ["Pawn Shop Back Room",life_fnc_weaponShopMenu,"pawnwep",1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};
};