//------------------------------------------------------------------------------------------------------------------------------
//[this,'STAND'] call NPC_fnc_gasStations;
params ["_obj_main","_stance","_location"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

_obj_main addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,2,true,true,"",'isNull objectParent player',5];
_obj_main addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,2,true,true,"",'(count life_gang_data > 0)',5];
_obj_main addAction ["Gas Station",life_fnc_weaponShopMenu,"gas",1.5,false,false,"",'',5];
_obj_main addAction ["Gas Market",life_fnc_virtualShopMenu,"gas",1.5,false,false,"",'',5];
_obj_main addAction ["Check Lottery Jackpot",{[0] call life_fnc_lottoTix},"",1.5,false,false,"",'isNull objectParent player',5];
_obj_main addAction ["<t color='#00BFFF'>Buy Lottery Ticket ($2,000)</t>",{[1] spawn life_fnc_lottoTix},"",0,false,false,"",'isNull objectParent player',5];
_obj_main addAction ["Refill Magazines",life_fnc_refillAmmo,"",1.5,false,false,"",'(34 in life_infamy_talents || 27 in life_honor_talents) && playerSide isEqualTo civilian',5];
_obj_main addAction ["Repack Magazines",{[] spawn life_fnc_packMags},"",1.5,false,false,"",'(isNull objectParent player) && (count (magazines player) > 1)',5];

_obj_main addAction ["Load cash in the truck",{life_bank_stage = 2},"",1.5,false,false,"",'(life_bank_stage isEqualTo 1) && (life_bank_pickup isEqualTo _target)',5];
_obj_main addAction ["Abandon Job!",life_fnc_bankMissions,0,1.5,false,false,"",'(life_bank_stage >= 1)',5];

_obj_main addAction ["Load evidence in the truck",{life_evidence_stage = 2},"",1.5,false,false,"",'(life_evidence_stage isEqualTo 1) && (life_evidence_pickup isEqualTo _target)',5];
_obj_main addAction ["Abandon Job!",life_fnc_bankMissions,0,1.5,false,false,"",'(life_evidence_stage >= 1)',5];
