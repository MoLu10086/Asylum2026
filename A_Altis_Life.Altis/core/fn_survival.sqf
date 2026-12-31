// File fn_survival

private _fnc_food = {
	if (isNull (findDisplay 38500) && !(player getVariable ["ga_restrained", false])) then {
		private _change = 10;


		asyv_hunger = selectMax [asyv_hunger - (floor _change), 0];
		[] call life_fnc_hudUpdate;

		switch (asyv_hunger) do {
			case 30: {["You haven't eaten anything in awhile. You should find something to eat soon!", "basic"] spawn life_fnc_handleMessage};
			case 20: {["You are starting to starve, you need to find something to eat.", "basic"] spawn life_fnc_handleMessage};
			case 10: {["You are now starving, you must eat something", "basic"] spawn life_fnc_handleMessage; player setFatigue 1};
		};
	};
};

private _fnc_water = {
	if (isNull (findDisplay 38500) && !(player getVariable ["ga_restrained", false])) then {
		private _change = 10;


		asyv_thirst = selectMax [asyv_thirst - (floor _change), 0];
		[] call life_fnc_hudUpdate;

		switch (asyv_thirst) do {
			case 30: {["You haven't had anything to drink in a while. You should find something to drink soon.", "basic"] spawn life_fnc_handleMessage};
			case 20: {["You haven't had anything to drink in a long time. You should find something to drink soon.", "basic"] spawn life_fnc_handleMessage; player setFatigue 1};
			case 10: {["You are now suffering from severe dehydration find something to drink quickly!", "basic"] spawn life_fnc_handleMessage; player setFatigue 1};
		};
	};
};

private _fnc_regen = {
	if (asyv_thirst >= 75 && {asyv_hunger >= 75} && {damage player > 0} && {damage player <= 0.25} && {player getHit "legs" < 0.5} && {!(player getVariable ["ga_downed",false])} && {time > (player getVariable ["ga_can_revive", -1000])}) then {
		private _asy_dmg = player;
		_asy_dmg setDamage (damage player - 0.01);
	};
};

[] spawn{
	private _oldDamage = 0;
	private _canRevive = 0;
	private _asy_dmg = player;

	for "_i" from 0 to 1 step 0 do {
		_oldDamage = damage player;
		_canRevive = player getVariable ["ga_can_revive", 0];
		waitUntil {uiSleep 1; (_oldDamage != damage player) || _canRevive != (player getVariable ["ga_can_revive", 0]) || (player getVariable ["ga_can_revive", -1000]) > serverTime};

		if (damage player < 0.25 && ((player getVariable ["ga_can_revive", -1000]) > time)) then {_asy_dmg setDamage 0.25};
		if ((player getVariable ["ga_can_revive", -1000]) > time) then {
			[] call life_fnc_hudUpdate;
		};
	};
};


[] spawn{
	waitUntil {life_session_completed};
	player setCustomAimCoef 0.35;

	{
		private _new = _x;

		if (_new > 0) then {
			_new = selectMax [0, _new - 0.02];
			life_addiction set [_forEachIndex, _new];

			(switch playerSide do {
				case civilian: {["ga_addictionCiv", "ga_drugsUsedCiv"]};
				case west: {["ga_addictionCop", "ga_drugsUsedCop"]};
				case independent: {["ga_addictionMedic", "ga_drugsUsedMedic"]};
				default {["", ""]};
			}) params ["_addictionVariable", "_drugsUsedVariable"];

			if !(_addictionVariable isEqualTo "") then {
				profileNamespace setVariable [_addictionVariable, life_addiction];
			};

			if (_new > 0 && (abs (time - (life_used_drug select _forEachIndex))) > 600) then {
				switch (true) do {
					case (_new > 0.9): {
						systemChat "You feel shaky and anxious! You need a fix!";
						if !(life_drug_withdrawl) then {
							[] spawn{
								while {life_drug_withdrawl} do {
									resetCamShake;
									addCamShake [1, 4, 10];
									uiSleep 3.5;
								};
								resetCamShake;
							};
						};
						life_drug_withdrawl = true;
					};
					case (_new > 0.6): {
						systemChat "Getting high occupies all of your thoughts.";
						life_drug_withdrawl = false;
					};
					case (_new > 0.4): {
						systemChat "You are craving a high.";
						life_drug_withdrawl = false;
					};
				};
			};
		};
	} forEach life_addiction;

	uiSleep 240;
	life_drug_level = selectMax [0, life_drug_level - 0.05];

	//life_alcohol_level = life_alcohol_level - 0.15;
	//player setCustomAimCoef (life_alcohol_level * 35);
	//if (life_alcohol_level < 0) then { life_alcohol_level = 0; };
	//if (life_alcohol_level isEqualTo 0) then { "RadialBlur" ppEffectEnable false; player setCustomAimCoef 0.7; };
};

private _fnc_check = {
	// if ((player getVariable ["ga_parole",-1000]) > time || (player getVariable ["ga_can_revive",-1000]) > time) then { [] call life_fnc_hudUpdate };
	[] spawn life_fnc_calWe1ght;
};

private _load = 0;
private _foodTime = time;
private _waterTime = time;
private _checkTime = time;
private _regenTime = time;
private _walkDis = 0;
private _lastPos = visiblePosition player;
private _curPos = visiblePosition player;
_lastPos = (_lastPos select 0) + (_lastPos select 1);

for "_i" from 0 to 1 step 0 do {
	if ((time - _waterTime) > 850) then {[] call _fnc_water; _waterTime = time};
	if ((time - _foodTime) > 1000) then {[] call _fnc_food; _foodTime = time};
	if ((time - _checkTime) > 50) then {[] call _fnc_check; _checkTime = time};
	if ((time - _regenTime) > 12) then {[] call _fnc_regen; _regenTime = time};

	if (playerSide isEqualTo civilian) then {
		if (backpack player isEqualTo "") then {
			life_maxWeight = 64;
		} else {
			private _cfg = getNumber (configFile >> "CfgVehicles" >> backpack player >> "maximumload");
			_load = round (_cfg / 10);
			life_maxWeight = 64 + _load;
			private _backpackClass = (backpack player);
			if ("Carryall" in _backpackClass) then {life_maxWeight = 96;};
			if ("B_Bergen" in _backpackClass && "_F" in _backpackClass) then {life_maxWeight = 120;};
		};
	};

	if (life_carryWeight > life_maxWeight) then {
		if ((life_is_arrested select 0) isEqualTo 0) then {
			player forceWalk true;
			player setFatigue 1;
			if ((time - life_last_sold) > 10) then {
				["You are over carrying your max weight! You will not be able to run or move fast till you drop some items!", "basic"] spawn life_fnc_handleMessage;
				life_last_sold = time;
			};
		};
	} else {
		if (isForcedWalk player && {isNull life_holding_barrel}) then {
			player forceWalk false;
		};
	};

	if ((asyv_thirst <= 0 || asyv_hunger <= 0 || life_inv_goldbar > 0) && (getFatigue player < 0.9)) then {
			player enableFatigue true;
			player setFatigue 1;
		};

	if !((player inPolygon life_polygonDomination) && (SRV_dominationEvent select 0)) then {
			if !((life_redgull_effect select 0) || (life_cocaine_effect select 0)) then {
				player enableFatigue true;
			};
		} else {
			player enableFatigue false;
			player setFatigue 0;
		};


	if !(life_respawned) then {
		_walkDis = 0;
	} else {
		_curPos = (visiblePosition player select 0) + (visiblePosition player select 1);
		if (isNull objectParent player && { !(_curPos isEqualTo _lastPos) }) then {
			_walkDis = _walkDis + 1;
			life_distanceTraveledPlayer set [1, ((life_distanceTraveledPlayer select 1) + 1)];

			if (life_distanceTraveledPlayer select 0 < time - 300) then {
				["distancewalked", (life_distanceTraveledPlayer select 1)] call life_fnc_statArrUpdate;
				life_distanceTraveledPlayer = [time, 0];
			};

			if (_walkDis isEqualTo 1200) then {
				_walkDis = 0;
				asyv_thirst = asyv_thirst - 5;
				asyv_hunger = asyv_hunger - 5;
				[] call life_fnc_hudUpdate;
			};
		};
		_lastPos = (visiblePosition player select 0) + (visiblePosition player select 1);
	};
	uiSleep 1;
};
