//[this,'STAND'] call NPC_fnc_chopshop;
params ["_obj_main", "_stance","_location"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

_obj_main addAction ["Gas Station",life_fnc_weaponShopMenu,"gas",1.5,false,false,"",'',5];
_obj_main addAction ["Gas Market",life_fnc_virtualShopMenu,"gas",1.5,false,false,"",'',5];
_obj_main addAction ["Check Lottery Jackpot",{[0] call life_fnc_lottoTix},"",1.5,false,false,"",'isNull objectParent player',5];
_obj_main addAction ["<t color='#00BFFF'>Buy Lottery Ticket ($2,000)</t>",{[1] spawn life_fnc_lottoTix},"",0,false,false,"",'isNull objectParent player',5];
_obj_main addAction ["Repack Magazines",{[] spawn life_fnc_packMags},"",1.5,false,false,"",'(isNull objectParent player) && (count (magazines player) > 1)',5];
_obj_main addAction ["Rent this gas station",{[] spawn life_fnc_rentGasStation;},"",0,false,false,"",'isNull objectParent player',5];

switch (_location) do {
  case "Kavala": {
  };
  case "Athira": {
  };
  case "Pyrgos": {
  };
};
