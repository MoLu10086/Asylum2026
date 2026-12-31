//------------------------------------------------------------------------------------------------------------------------------
params ["_obj_main","_spawns","_stance","_location"];

_obj_main addAction ["Get Contract Job",life_fnc_bankMissions,1,1.5,false,false,"",'life_contract_stage isEqualTo 0',5];