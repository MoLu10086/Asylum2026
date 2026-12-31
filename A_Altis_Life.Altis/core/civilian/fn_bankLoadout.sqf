//Loadout for bank missions

private _action = [
	"Do you want to equip a $15,000 loadout from the bank, it will override your current outfit?",
	"Buy Driver Loadout?",
	"Yes",
	"No"
] call BIS_fnc_guiMessage;

if (_action) then {
private _outfit= [["arifle_SPAR_01_snd_F","","acc_flashlight","optic_Arco",["30Rnd_556x45_Stanag_Sand",23],[],""],[],["hgun_ACPC2_F","","","",[],[],""],["U_Marshal",[["9Rnd_45ACP_Mag",1,9]]],["V_PlateCarrier1_blk",[["30Rnd_556x45_Stanag_Sand",8,30]]],["B_AssaultPack_blk",[]],"H_Cap_usblack","G_Spectacles_Tinted",[],["ItemMap","ItemGPS","","ItemCompass","ItemWatch","Integrated_NVG_F"]];
player setUnitLoadout _outfit;
life_atmcash = life_atmcash - 15000;
life_uatmcashCacheC = ((life_atmcash / 2) + 8);
[1] call life_fnc_ClupdatePartial;
["You have equipped the loadout from the bank", "basic"] spawn life_fnc_handleMessage;
};
