// File: fn_hudUpdate.sqf
// Author: Paratus / BoonieHat
// Description: Updates the HUD when it needs to.

disableSerialization;

if (life_isDead) exitWith {};

private _ui = uiNameSpace getVariable ["ga_playerHUD", displayNull];

private _reviveCooldownUI = _ui displayCtrl 23524;
private _healthUI = _ui displayCtrl 23525;
private _waterUI = _ui displayCtrl 23526;
private _foodUI = _ui displayCtrl 23527;
private _energyUI = _ui displayCtrl 23528;
private _wantedUI = _ui displayCtrl 23529;
private _bountyListUI = _ui displayCtrl 23530;
private _downedUI = _ui displayCtrl 23531;
private _restrainedUI = _ui displayCtrl 23532;
private _groupListUI = _ui displayCtrl 23533;
private _groupListTwoUI = _ui displayCtrl 23534;
private _backpackUI = _ui displayCtrl 23535;
private _paroleUI = _ui displayCtrl 23536;

if (isNull _ui) exitWith {
	2 cutRsc ["ga_playerHUD", "PLAIN"];
	call life_fnc_hudUpdate;
};
// Left side status needs to not be hard set to a position
_restrainedUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW - 0.85, 0.15];
_downedUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW - 0.70, 0.15];
_reviveCooldownUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW - 0.55, 0.15];
// Main Cluster always active
_healthUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW - 0.30, 0.15];
_waterUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW - 0.15, 0.15];
_foodUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW - 0.0, 0.15];
_energyUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW + 0.15, 0.15];
_backpackUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW + 0.30, 0.15];
// Right Cluster only active with bounty
_wantedUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.10, safeZoneW + 0.55, 0.15];
_bountyListUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.20, safeZoneW + 0, 0.15];
// Parole countdown sits centred just above the bottom cluster
_paroleUI ctrlSetPosition [safeZoneX, safeZoneY + safeZoneH - 0.30, safeZoneW, 0.15];
// Above main cluster active when you have a bounty
_groupListUI ctrlSetPosition [safeZoneX + 0.05, safeZoneY + 0.5, safeZoneW, 0.5];
_groupListTwoUI ctrlSetPosition [safeZoneX + 0.32, safeZoneY + 0.5, safeZoneW, 0.5];

private _hp = ceil (round((1 - (damage player)) * 100));
private _stamina = ceil ((getStamina player/6)*10);

//if (life_heroin_effect > 0) then { _hp = _hp * (life_drug_level + 1); };

private _healthIcon = call {
	if (_hp < 20) exitWith {"health_1.paa"};
	if (_hp < 40) exitWith {"health_2.paa"};
	if (_hp < 60) exitWith {"health_3.paa"};
	if (_hp < 80) exitWith {"health_4.paa"};
	if (_hp < 100) exitWith {"health_5.paa"};
	if (true) exitWith {"health_6.paa"};
};

private _waterIcon = call {
	if (asyv_thirst < 20) exitWith {"water_1.paa"};
	if (asyv_thirst < 40) exitWith {"water_2.paa"};
	if (asyv_thirst < 60) exitWith {"water_3.paa"};
	if (asyv_thirst < 80) exitWith {"water_4.paa"};
	if (asyv_thirst < 100) exitWith {"water_5.paa"};
	if (true) exitWith {"water_6.paa"};
};

private _foodIcon = call {
	if (asyv_hunger < 20) exitWith {"food_1.paa"};
	if (asyv_hunger < 40) exitWith {"food_2.paa"};
	if (asyv_hunger < 60) exitWith {"food_3.paa"};
	if (asyv_hunger < 80) exitWith {"food_4.paa"};
	if (asyv_hunger < 100) exitWith {"food_5.paa"};
	if (true) exitWith {"food_6.paa"};
};

private _energyIcon = call {
	if (!life_fatigueEnabled) exitWith {"stamina_unlimited.paa"};
	if (_stamina < 20) exitWith {"stamina_1.paa"};
	if (_stamina < 40) exitWith {"stamina_2.paa"};
	if (_stamina < 60) exitWith {"stamina_3.paa"};
	if (_stamina < 80) exitWith {"stamina_4.paa"};
	if (_stamina < 100) exitWith {"stamina_5.paa"};
	if (true) exitWith {"stamina_6.paa"};
};

private _healthColor = call {
	if (_hp < 33) exitWith {"#FF4848"};
	if (_hp < 66) exitWith {"#FF9900"};
	if (true) exitWith {"#C4FE48"};
};

private _waterColor = call {
	if (asyv_thirst < 33) exitWith {"#9EAAAA"};
	if (asyv_thirst < 66) exitWith {"#7CCBCB"};
	if (true) exitWith {"#49FFFF"};
};

private _foodColor = call {
	if (asyv_hunger < 33) exitWith {"#9EAAAA"};
	if (asyv_hunger < 66) exitWith {"#cba67c"};
	if (true) exitWith {"#ffad49"};
};

private _energyColor = call {
	if (_stamina < 33) exitWith {"#FF4848"};
	if (_stamina < 66) exitWith {"#FF9900"};
	if (true) exitWith {"#C4FE48"};
};

private _backpackColor = call {
	if (life_carryWeight >= life_maxWeight) exitWith {"#FF4848"};
	//if (life_carryWeight > life_maxWeight/2) exitWith {"#FF9900"};
	if (true) exitWith {"#c49bfa"};
};

// not currently used.
private _footText = "";

_healthIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\%1'/>", _healthIcon];
_healthText = format ["<t shadow='1' size='0.9' color='%3'> %1%2</t>", _hp,"%", _healthColor];
_waterIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\%1'/>", _waterIcon];
_waterText = format ["<t shadow='1' size='0.9' color='%3'> %1%2</t>", asyv_thirst,"%", _waterColor];
_foodIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\%1'/>", _foodIcon];
_foodText = format ["<t shadow='1' size='0.9' color='%3'> %1%2</t>", asyv_hunger,"%", _foodColor];
_energyIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\%1'/>", _energyIcon];
_energyText = format ["<t shadow='1' size='0.9' color='%3'> %1%2</t>", _stamina,"%", _energyColor];
_backpackText = format ["<t shadow='1' size='0.9' color='%3'> %1/%2</t>", life_carryWeight, life_maxWeight, _backpackColor];
_wantedIcon = "";
_wantedText = "";
_reviveCooldownIcon = "";
_reviveCooldownText = "";

private _apbText = if (life_allPointsBulletin param [1, ""] isEqualTo (getPlayerUID player)) then {" (APB)"} else { "" };

if (playerSide isEqualTo civilian && {life_wantedAmount > 0}) then {
	_wantedIcon = call {
		if (life_wantedAmount > 299999) exitWith {"wanted_5.paa"};
		if (life_wantedAmount > 149999) exitWith {"wanted_4.paa"};
		if (life_wantedAmount > 49999) exitWith {"wanted_3.paa"};
		if (life_wantedAmount > 24999) exitWith {"wanted_2.paa"};
		if (true) exitWith {"wanted_1.paa"};
	};

	_wantedIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\%1'/>", _wantedIcon];
	_wantedAmount = [life_wantedAmount] call life_fnc_numberText;
	_wantedText = format ["<t shadow='1' size='0.9' color='#ffea5e'> %1%2%3</t>", "$", _wantedAmount, _apbText];
};

if (life_allPointsBulletin param [1, ""] isEqualTo (getPlayerUID player)) then {
	_wantedIcon = "wanted_apb.paa";
	_wantedIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\%1'/>", _wantedIcon];
};


// Health, food, water
if (((player distance2D getMarkerPos("respawn_west")) > 1000) && {alive player}) then {

} else {
	_healthText = "<t color='#ff0000'>DEAD</t>";
};

// Bounty hunting targets
private _bountyList = "";
if !(life_bounty_list isEqualTo []) then {
	_bountyList = "<t color='#9c2f36' align='center'>WANTED ALIVE</t><br/><t align='center'>";
	{
		_x params ["_bountyPID", "_bountyName"];
		private _bounty = allPlayers param [allPlayers findIf {_bountyPID isEqualTo (getPlayerUID _x)}, objNull];
		if !(isNull _bounty) then {
			_bountyList = _bountyList + format ["<t align='center'><img size='0.5' image='icons\statusbars\wanted_poster.paa' /><t size='0.8' color='#FFD3A9'>%1</t>  ", [_bountyName] call life_fnc_cleanName];
		};
	} forEach life_bounty_list;
};
_bountyList = _bountyList + "</t>";

// Group members
private _groupListRowOne = "<t>";
private _groupListRowTwo = "<t>";
// check for phone setting hud enable for groups
if (!isNull (group player) && life_enableGroupHud) then {
	{

		private _textColor = '#A3C93C';
		private _damage = format ["(%1%2)", 100 - (ceil round((damage _x * 100))), "%"];
		private _distance = '';
		if (100 - (damage _x * 100) < 66) then { _textColor = '#c98a3c'; };
		if (100 - (damage _x * 100) < 33) then { _textColor = '#c93c3c'; };
		if (_x distance (getMarkerPos "respawn_west") < 1000) then {
			_textColor = '#9EAAAA';
			_damage = '(DEAD)';
			//_distance = format [" - %1m", round (player distance _x)];
		};
		// 0 - 9 (10 players left side), 10 - 19 (10 players right side) this is spliting the group
		if (_forEachIndex <= 9 && getPlayerUID player isNotEqualTo (getPlayerUID _x)) then {
			_groupListRowOne = _groupListRowOne + format ["<t size='0.7' shadow='0' color='%1'>%2 %3%4</t><br/>", _textColor, name _x, _damage, _distance];
		};
		if (_forEachIndex >= 10 && _forEachIndex <= 19 && getPlayerUID player isNotEqualTo (getPlayerUID _x)) then {
			_groupListRowTwo = _groupListRowTwo + format ["<t size='0.7' shadow='0' color='%1'>%2 %3%4</t><br/>", _textColor, name _x, _damage, _distance];
		};
	} forEach (units (group player));
} else {
	_groupListRowOne = "<t>";
	_groupListRowTwo = "<t>";
};

_groupListRowOne = _groupListRowOne + "</t>";
_groupListRowTwo = _groupListRowTwo + "</t>";

// All points bulletin (APB)
if (playerSide isEqualTo west && !(life_allPointsBulletin isEqualTo [])) then {
	// disabled for now
	_footText = format ["<t align='center'>APB: <t color='#ff0000'>%1</t> wanted for $%2</t>", life_allPointsBulletin select 0, [life_allPointsBulletin select 2] call life_fnc_numberText];
};

// APB ended
if (playerside isEqualTo west && (life_allPointsBulletin isEqualTo [])) then {
	deleteMarkerLocal "bounty_apb";
	deleteMarkerLocal "bounty_dot_apb";
};

// Revive cooldown
if ((player getVariable ["ga_can_revive",-1000]) > time) then {
	_reviveCooldownIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\norevive.paa'/>", ''];
	_reviveCooldownText = format ["<t shadow='1' size='0.9'> %1</t>", round((player getVariable ["ga_can_revive",-1000]) - time)];
};

//if (life_passivemode) then  {
	//private _passiveTime = 120 - A_stats_civTime;
	//if (_passiveTime < 0) then {_passiveTime = 0;};
	//private _passiveMinutes = if (_passiveTime isEqualTo 1) then {"minute"} else {"minutes"};
	//_text = _text + format ["<img size='1' image='icons\statusbars\hud_passivemode.paa' /> Passive Mode (%1 %2)    ", _passiveTime, _passiveMinutes];
//};
_restrainedIcon = '';
if (player getVariable ["ga_restrained", false]) then {
	_restrainedIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\restrained.paa'/>"];
};

_downedIcon = '';
if (player getVariable ["ga_downed", false]) then {
	_downedIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\downed.paa'/>"];
};

_backpackIcon = format ["<img shadow='0' size='1.5' image='icons\statusbars\hud_backpack.paa'/>"];

// Parole countdown - disappears on its own the moment parole runs out
private _paroleHud = "";
if (life_parole_end > serverTime) then {
	_paroleHud = format [
		"<t align='center' shadow='1' size='0.9' color='#ffea5e'>Parole: %1</t>",
		[life_parole_end - serverTime, "MM:SS"] call BIS_fnc_secondsToString
	];
};

_restrainedHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _restrainedIcon, ''];
_downedHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _downedIcon, ''];
_reviveCooldownHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _reviveCooldownIcon, _reviveCooldownText];
_healthHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _healthIcon, _healthText];
_waterHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _waterIcon, _waterText];
_foodHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _foodIcon, _foodText];
_energyHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _energyIcon, _energyText];
_backpackHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _backpackIcon, _backpackText];
_wantedHud = format ["<t align='center'>%1<br/><t align='center'>%2</t></t>", _wantedIcon, _wantedText];



_groupListTwoUI ctrlSetStructuredText parseText _groupListRowTwo;
_groupListTwoUI ctrlCommit 0;
_groupListUI ctrlSetStructuredText parseText _groupListRowOne;
_groupListUI ctrlCommit 0;
_bountyListUI ctrlSetStructuredText parseText _bountyList;
_bountyListUI ctrlCommit 0;
_restrainedUI ctrlSetStructuredText parseText _restrainedHud;
_restrainedUI ctrlCommit 0;
_downedUI ctrlSetStructuredText parseText _downedHud;
_downedUI ctrlCommit 0;
_reviveCooldownUI ctrlSetStructuredText parseText _reviveCooldownHud;
_reviveCooldownUI ctrlCommit 0;
_healthUI ctrlSetStructuredText parseText _healthHud;
_healthUI ctrlCommit 0;
_waterUI ctrlSetStructuredText parseText _waterHud;
_waterUI ctrlCommit 0;
_foodUI ctrlSetStructuredText parseText _foodHud;
_foodUI ctrlCommit 0;
_energyUI ctrlSetStructuredText parseText _energyHud;
_energyUI ctrlCommit 0;
_backpackUI ctrlSetStructuredText parseText _backpackHud;
_backpackUI ctrlCommit 0;
_wantedUI ctrlSetStructuredText parseText _wantedHud;
_wantedUI ctrlCommit 0;
_paroleUI ctrlSetStructuredText parseText _paroleHud;
_paroleUI ctrlCommit 0;

profileNamespace setVariable ["ga_thirst", asyv_thirst];
profileNamespace setVariable ["ga_hunger", asyv_hunger];
profileNamespace setVariable ["ga_playerDamage", damage player];
profileNamespace setVariable ["ga_playerDir", getDir vehicle player];