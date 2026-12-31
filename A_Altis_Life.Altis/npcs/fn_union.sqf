//[this,'STAND'] call NPC_fnc_civSkiptracer;
params ["_obj_main","_stance"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

_obj_main addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,2,true,true,"",'isNull objectParent player',5];
_obj_main addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,2,true,true,"",'(count life_gang_data > 0)',5];
_obj_main addAction ["Loadout System",life_fnc_loadoutMenu,"union",1.5,false,false,"",'license_civ_union && playerSide isEqualTo civilian',5];
_obj_main addAction ["Union Member Weapon Shop",life_fnc_weaponShopMenu,"union",1.5,false,false,"",'license_civ_union && playerSide isEqualTo civilian',5];
_obj_main addAction ["Union Member Item Shop",life_fnc_virtualShopMenu,"vig",1.5,false,false,"",'license_civ_union && playerSide isEqualTo civilian',5];
_obj_main addAction ["Union Clothing Shop",life_fnc_clothingMenu,"civ",1.5,false,false,"",' license_civ_union && playerSide isEqualTo civilian',5];
_obj_main addAction ["Union Membership ($12,500) <t color='#FF0000'>(replace rebel/skiptracer)</t>",life_fnc_buyLicense,"union",1.5,false,false,"",'!license_civ_union && playerSide isEqualTo civilian',5];
_obj_main addAction ["General Store",life_fnc_weaponShopMenu,"genstore",1.5,false,false,"",'isNull objectParent player',5];
_obj_main addAction ["Refill Magazines",life_fnc_refillAmmo,"",1.5,false,false,"",'license_civ_union && playerSide isEqualTo civilian',5];
_obj_main addAction ["EMT Item Shop",life_fnc_virtualShopMenu,"hospital",1.5,false,false,"",'',5];
_obj_main addAction ["Medical Assistance",life_fnc_healHospital,"",1.5,false,false,"",'',5];
