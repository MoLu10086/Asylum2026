// File: fn_buyLicense.sqf
// Author: Tonic
// Description: Called when purchasing a license. May need to be revised.

params ["","","","_type"];

private _price = ["getPrice", _type] call life_fnc_licenseCfg;
private _licenseName = ["getName", _type] call life_fnc_licenseCfg;
private _side = switch (playerSide) do {
  case (civilian): {"civ"};
  case (west): {"cop"};
  case (independent): {"med"};
};

if (_type isEqualTo "bounty" && {getPlayerUID player in life_revokedBH}) exitWith {["Your bounty hunter license was revoked recently by the APD. You will be able to repurchase this license after server restart.", "basic"] spawn life_fnc_handleMessage;};

if !([_price] call life_fnc_debitCard) exitWith {};

titleText [format["You bought a %1 for $%2", _licenseName, [_price] call life_fnc_numberText],"PLAIN DOWN"];
PlaySound "purchase";

missionNamespace setVariable [format["license_%1_%2", _side, _type],true];
if (_type isEqualTo "rebel" && license_civ_union) then {missionNamespace setVariable ["license_civ_union", false];};
if (_type isEqualTo "bounty" && license_civ_union) then {missionNamespace setVariable ["license_civ_union", false];};

if (_type isEqualTo "union" && license_civ_rebel) then {missionNamespace setVariable ["license_civ_rebel", false];};
if (_type isEqualTo "union" && license_civ_bounty) then {missionNamespace setVariable ["license_civ_bounty", false];};
if (_type isEqualTo "bounty" && license_civ_rebel) then {missionNamespace setVariable ["license_civ_rebel", false];};
if (_type isEqualTo "rebel" && license_civ_bounty) then {missionNamespace setVariable ["license_civ_bounty", false]; player setVariable ["ga_isBountyHunter", false, true];};
if (_type isEqualTo "bounty") then {[format ["You are a bounty hunter, %1!<br/><br/>As a <t color='#FF0000'>bounty hunter</t> you must adhere to certain rules or risk the removal of your license or possibly even being banned from the server.<br/><br/><t color='#FF0000'>It is very important</t> to understand that you are still a civilian, and must obey all rules other civilians do.  Shooting another player to stun them with rubber bullets is still considered RDM if you do not engage verbally first with a warning. Do not attack unprovoked, even to stun, and always give them a chance to comply before opening fire.<br/><br/>As a bounty hunter you are not to interfere when APD are present, your job is to bring in criminals when <t color='#00FF00'>police forces are not present</t>.<br/><br/>", [profileName] call life_fnc_cleanName], "policerecruit"] spawn life_fnc_handleMessage;};
if (_type isEqualTo "union") then {[format ["You are a union member, %1!<br/><br/>As a <t color='#FF0000'>union member</t> you must adhere to certain rules or risk the removal of your license.<br/><br/><t color='#FF0000'>It is very important</t> to understand that you are still a civilian, and must obey all rules other civilians do. You are still required to initiate before killing another player. Do not attack unprovoked, and always give them a chance to comply before opening fire. Failure to do so is considered RDM. If you are shot at you are allowed to defend yourself</t>.<br/><br/>", [profileName] call life_fnc_cleanName], "policerecruit"] spawn life_fnc_handleMessage;};

[2] call life_fnc_ClupdatePartial;

if (license_civ_bounty) then {player setVariable ["ga_isBountyHunter", true, true];};
if (license_civ_union) then {player setVariable ["ga_isUnionMember", true, true];};