//[this,'STAND',"Rodopoli"] call NPC_fnc_civTurfDealer
params ["_obj_main","_stance","_turf"];
if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};


switch (_turf) do {
  case "Rodopoli": {
    _obj_main addAction ["Drug Dealer",life_fnc_virtualShopMenu,"heroin",1.5,false,false,"",' playerSide isEqualTo civilian',5];
  };
  case "Syrta": {
    _obj_main addAction ["Drug Dealer",life_fnc_virtualShopMenu,"heroin",1.5,false,false,"",' playerSide isEqualTo civilian',5];
  };
  case "Panagia": {
    _obj_main addAction ["Drug Dealer",life_fnc_virtualShopMenu,"heroin",1.5,false,false,"",' playerSide isEqualTo civilian',5];
  };
};
