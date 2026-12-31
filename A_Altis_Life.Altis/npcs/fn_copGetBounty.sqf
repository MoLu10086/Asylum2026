//[this,'STAND'] call NPC_fnc_copGetBounty;
params ["_obj_main","_stance"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

_obj_main addAction ["Track Fugitive",{[] call life_fnc_requestBounty},false,1.5,false,false,"",'playerSide isEqualTo west && life_coprole in ["warrant","all"]',5];

_obj_main addAction ["Activate SRT Squad (SGT +)",{["actSRT", []] spawn life_fnc_handleSRT},nil,2,false,true,"",'playerSide isEqualTo west && (call life_copLevel >= 4) && !(SRV_SRTActive select 0)',5];
_obj_main addAction ["Disband SRT Squad (SGT +)",{["unInitSRT", []] spawn life_fnc_handleSRT},nil,2,false,true,"",'playerSide isEqualTo west && (call life_copLevel >= 4) && (SRV_SRTActive select 0) && !(SRV_dominationEvent select 0)',5];

_obj_main addAction ["Sign-up For SRT (Personal)",{["initSRT", [player]] spawn life_fnc_handleSRT},nil,2,false,true,"",'playerSide isEqualTo west && (call life_copLevel >= 2) && life_isSwat && (SRV_SRTActive select 0) && !(player getvariable ["ga_SRTActive", false]) && !(SRV_dominationEvent select 0)',5];
_obj_main addAction ["De-activate SRT",{["deactSRT", [player]] spawn life_fnc_handleSRT},nil,2,false,true,"",'playerSide isEqualTo west && (call life_copLevel >= 2) && (SRV_SRTActive select 0) && (player getvariable ["ga_SRTActive", false])',5];

_obj_main addAction ["Sign-up For SRT (Domination)",{["initSRT", [player]] spawn life_fnc_handleSRT},nil,2,false,true,"",'playerSide isEqualTo west && (call life_copLevel >= 2) && (SRV_dominationEvent select 0) && !(player getvariable ["ga_SRTActive", false])',5];
