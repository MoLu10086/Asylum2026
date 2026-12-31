//------------------------------------------------------------------------------------------------------------------------------
// [this,'STAND', -1] call NPC_fnc_civConvoy;
// -1 means starting point. > 0 is the modifier for delievery
params ["_obj_main","_stance", "_deliveryModifier"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

if (_deliveryModifier < 0) then {
	_obj_main addAction ["Steal Low Value Shipment ($10,000 bribe)",life_fnc_startConvoyRobbery,0,1.5,false,false,"",'playerSide isEqualTo civilian',5];
	_obj_main addAction ["Steal Medium Value Shipment ($15,000 bribe)",life_fnc_startConvoyRobbery,1,1.5,false,false,"",'playerSide isEqualTo civilian',5];
	_obj_main addAction ["Steal High Value Shipment ($25,000 bribe)",life_fnc_startConvoyRobbery,2,1.5,false,false,"",'playerSide isEqualTo civilian',5];
} else {
	_obj_main addAction ["Deliever Stolen Shipment",life_fnc_finishConvoyRobbery,_deliveryModifier,1.5,false,false,"",'(SRV_convoy_status select 0) && playerSide isEqualTo civilian',5];
};