// File: fn_initDomHUD.sqf
// Author: Henry & Mr. Slick

waitUntil {!isNil "life_enableDomHUD"};

if !(life_enableDomHUD) exitWith {
    call life_fnc_closeDomHUD;
};

if !(SRV_dominationEvent select 0) exitWith {
    call life_fnc_closeDomHUD;
};

life_domHudID = round (random 999999);

// Create scoreboard panel
"RscTitleDisplayEmpty" cutRsc ["RscTitleDisplayEmpty", "PLAIN", -1, true];
private _asy_display = uiNamespace getVariable "RscTitleDisplayEmpty";

private _dominationSelfPlace = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationSelfPlace ctrlSetPosition [0.0142812 * safezoneW + safezoneX, 0.31214 * safezoneH + safezoneY, 0.151656 * safezoneW, 0.02835 * safezoneH];
_dominationSelfPlace ctrlSetTextColor [0.95, 0.95, 0.95, 1];
_dominationSelfPlace ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationSelfPlace ctrlCommit 0;

private _dominationFirstPlace = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationFirstPlace ctrlSetPosition [0.0142812 * safezoneW + safezoneX, 0.34294 * safezoneH + safezoneY, 0.151656 * safezoneW, 0.02835 * safezoneH];
_dominationFirstPlace ctrlSetTextColor [1, 0.8, 0, 1];
_dominationFirstPlace ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationFirstPlace ctrlCommit 0;

private _dominationSecondPlace = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationSecondPlace ctrlSetPosition [0.0142812 * safezoneW + safezoneX, 0.36494 * safezoneH + safezoneY, 0.151656 * safezoneW, 0.02835 * safezoneH];
_dominationSecondPlace ctrlSetTextColor [0.95, 0.95, 0.95, 1];
_dominationSecondPlace ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationSecondPlace ctrlCommit 0;

private _dominationThirdPlace = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationThirdPlace ctrlSetPosition [0.0142812 * safezoneW + safezoneX, 0.38694 * safezoneH + safezoneY, 0.151656 * safezoneW, 0.02835 * safezoneH];
_dominationThirdPlace ctrlSetTextColor [0.68, 0.54, 0.37, 1];
_dominationThirdPlace ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationThirdPlace ctrlCommit 0;

private _dominationPrizePool = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationPrizePool ctrlSetPosition [0.0142812 * safezoneW + safezoneX, 0.41554 * safezoneH + safezoneY, 0.151656 * safezoneW, 0.02835 * safezoneH];
_dominationPrizePool ctrlSetTextColor [0.95, 0.95, 0.95, 1];
_dominationPrizePool ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationPrizePool ctrlCommit 0;

private _dominationRespawnTimer = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationRespawnTimer ctrlSetPosition [0.0142812 * safezoneW + safezoneX, 0.643 * safezoneH + safezoneY, 0.151656 * safezoneW, 0.02835 * safezoneH];
_dominationRespawnTimer ctrlSetTextColor [0.95, 0.95, 0.95, 1];
_dominationRespawnTimer ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationRespawnTimer ctrlCommit 0;

private _dominationFlagIcon = _asy_display ctrlCreate ["Life_RscStructuredText", -1];
_dominationFlagIcon ctrlSetPosition [0.396875 * safezoneW + safezoneX, 0.00720002 * safezoneH + safezoneY, 0.20625 * safezoneW, 0.0594 * safezoneH];
_dominationFlagIcon ctrlSetTextColor [0.95, 0.95, 0.95, 1];
_dominationFlagIcon ctrlSetBackgroundColor [-1, -1, -1, -1];
_dominationFlagIcon ctrlCommit 0;

private _dominationTopBar = _asy_display ctrlCreate ["Life_RscBackground", -1];
_dominationTopBar ctrlSetPosition [0.012425 * safezoneW + safezoneX, 0.33634 * safezoneH + safezoneY, 0.12375 * safezoneW, 0.00095 * safezoneH];
_dominationTopBar ctrlSetTextColor [0.1, 0.1, 0.1, 1];
_dominationTopBar ctrlSetBackgroundColor [1, 1, 1, 0.7];
_dominationTopBar ctrlCommit 0;

private _dominationBottomBar = _asy_display ctrlCreate ["Life_RscBackground", -1];
_dominationBottomBar ctrlSetPosition [0.012425 * safezoneW + safezoneX, 0.41224 * safezoneH + safezoneY, 0.12375 * safezoneW, 0.00095 * safezoneH];
_dominationBottomBar ctrlSetTextColor [0.1, 0.1, 0.1, 1];
_dominationBottomBar ctrlSetBackgroundColor [1, 1, 1, 0.7];
_dominationBottomBar ctrlCommit 0;

{ _x ctrlCommit 0 } forEach [ _dominationSelfPlace, _dominationFirstPlace, _dominationSecondPlace, _dominationThirdPlace, _dominationPrizePool, _dominationRespawnTimer, _dominationFlagIcon, _dominationTopBar, _dominationBottomBar];

_handlerID = addMissionEventHandler ["Draw3D", {
    _thisArgs params ["_hudID", "_dominationSelfPlace", "_dominationFirstPlace", "_dominationSecondPlace", "_dominationThirdPlace", "_dominationPrizePool", "_dominationRespawnTimer", "_dominationFlagIcon", "_dominationTopBar", "_dominationBottomBar"];

    if (life_domHudID isNotEqualTo _hudID) exitWith {call life_fnc_closeDomHUD};
    if !(SRV_dominationEvent select 0) exitWith {call life_fnc_closeDomHUD};

    life_gang_data params ["_playerGangID", "_playerGangName"];
   
	private _topGang1 = [-1, "N/a", -1];
	private _topGang2 = [-1, "N/a", -1];
	private _topGang3 = [-1, "N/a", -1];
	private _previousGang = [-1, "N/a", 0];
	private _dominationPot =  [(SRV_dominationPot select 0)] call life_fnc_numberText;
	private _currentGangFortData = SRV_dominationEvent select 2;

	// get top 1
	{
		_x params ["_xGangID", "_xGangName", "_xGangPoints"];
		if (_xGangPoints > (_topGang1 select 2)) then {
			_topGang1 = _x;
		};

	} forEach _currentGangFortData;


	// get top 2
	{
		_x params ["_xGangID", "_xGangName", "_xGangPoints"];
		if (_xGangID != (_topGang1 select 0)) then {
			if (_xGangPoints > (_topGang2 select 2)) then {
				_topGang2 = _x;
			};
		};
	} forEach _currentGangFortData;

	// get top 3
	{
		_x params ["_xGangID", "_xGangName", "_xGangPoints"];
		if (_xGangID != (_topGang2 select 0) && _xGangID != (_topGang1 select 0)) then {
			if (_xGangPoints > (_topGang3 select 2)) then {
				_topGang3 = _x;
			};
		};
	} forEach _currentGangFortData;

	// retrieve name and points
	private _topGang1Name = (_topGang1 select 1);
	private _topGang1Points = (_topGang1 select 2);

	private _topGang2Name = (_topGang2 select 1);
	private _topGang2Points = (_topGang2 select 2);

	private _topGang3Name = (_topGang3 select 1);
	private _topGang3Points = (_topGang3 select 2);


    _topGang1Name = _topGang1Name select [0, 18];
    _topGang2Name = _topGang2Name select [0, 18];
    _topGang3Name = _topGang3Name select [0, 18];


    // Prize pool text
    _dominationPrizePool ctrlSetStructuredText (parseText format ["<t align='left' size='0.95' color='#FFC0EB'>Prize Pool: $%1</t>", [(SRV_dominationPot select 0)] call life_fnc_numberText]);

    {
      _x params ["_gangText", "_gangName", "_gangPoints", "_textColor"];

      if !(_gangPoints isEqualTo -1) then {
        _gangText ctrlSetStructuredText (parseText format ["<t align='left' size='0.95' color='%1'>#%2: %3 | %4</t>", _textColor, _forEachIndex + 1, _gangName, [_gangPoints] call life_fnc_numberText]);
      } else {
        _gangText ctrlSetText "";
      };
    } forEach [
		[_dominationFirstPlace, _topGang1Name, _topGang1Points, "#FFD700"],
		[_dominationSecondPlace, _topGang2Name, _topGang2Points, "#C0C0C0"],
		[_dominationThirdPlace, _topGang3Name, _topGang3Points, "#CD7F32"]
    ];
  
	// domination_flag_1 Alpha
	private _capInfo1 = switch (true) do {
		case (((domination_flags select 0) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0)) : {["icons\dom\Ablufor.paa", "'icons\dom\Ablufor.paa'", [0.14, 0.62, 0.87, 0.75]]};
		case (((domination_flags select 0) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo -1) : {["icons\dom\Aneutral.paa", "'icons\dom\Aneutral.paa'", [1, 1, 1, 0.75]]};
		case (!(((domination_flags select 0) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0))) : {["icons\dom\Aopfor.paa", "'icons\dom\Aopfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
		default {["icons\dom\Aopfor.paa", "'icons\dom\Aopfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
	};

	// domination_flag_2 Bravo
	private _capInfo2 = switch (true) do {
		case (((domination_flags select 1) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0)) : {["icons\dom\Bblufor.paa", "'icons\dom\Bblufor.paa'", [0.14, 0.62, 0.87, 0.75]]};
		case (((domination_flags select 1) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo -1) : {["icons\dom\Bneutral.paa", "'icons\dom\Bneutral.paa'", [1, 1, 1, 0.75]]};
		case (!(((domination_flags select 1) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0))) : {["icons\dom\Bopfor.paa", "'icons\dom\Bopfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
		default {["icons\dom\Bopfor.paa", "'icons\dom\Bopfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
	};

	// domination_flag_3 Charlie
	private _capInfo3 = switch (true) do {
		case (((domination_flags select 2) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0)) : {["icons\dom\Cblufor.paa", "'icons\dom\Cblufor.paa'", [0.14, 0.62, 0.87, 0.75]]};
		case (((domination_flags select 2) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo -1) : {["icons\dom\Cneutral.paa", "'icons\dom\Cneutral.paa'", [1, 1, 1, 0.75]]};
		case (!(((domination_flags select 2) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0))) : {["icons\dom\Copfor.paa", "'icons\dom\Copfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
		default {["icons\dom\Copfor.paa", "'icons\dom\Copfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
	};

	// domination_flag_4 Delta
	private _capInfo4 = switch (true) do {
		case (((domination_flags select 3) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0)) : {["icons\dom\Dblufor.paa", "'icons\dom\Dblufor.paa'", [0.14, 0.62, 0.87, 0.75]]};
		case (((domination_flags select 3) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo -1) : {["icons\dom\Dneutral.paa", "'icons\dom\Dneutral.paa'", [1, 1, 1, 0.75]]};
		case (!(((domination_flags select 3) getVariable ["ga_domEvent_data", [-1, "Unknown"]] select 0) isEqualTo (life_gang_data select 0)) ): {["icons\dom\Dopfor.paa", "'icons\dom\Dopfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
		default {["icons\dom\Dopfor.paa", "'icons\dom\Dopfor.paa'", [0.87, 0.24, 0.14, 0.75]]};
	};

    if (life_enableFlagIcons) then {
        if !(isObjectHidden domination_flag_1) then {
            private _flagPos = getPosATL domination_flag_1;
            _flagPos set [2, 300];

            drawIcon3D [getMissionPath (_capInfo1 select 0), _capInfo1 select 2, _flagPos, 1.5, 1.5, 0, "", 1, 15, "TahomaB", "center", true];
        };

        if !(isObjectHidden domination_flag_2) then {
            private _flagPos = getPosATL domination_flag_2;
            _flagPos set [2, 300];

            drawIcon3D [getMissionPath (_capInfo2 select 0), _capInfo2 select 2, _flagPos, 1.5, 1.5, 0, "", 1, 15, "TahomaB", "center", true];
        };

        if !(isObjectHidden domination_flag_3) then {
            private _flagPos = getPosATL domination_flag_3;
            _flagPos set [2, 300];

            drawIcon3D [getMissionPath (_capInfo3 select 0), _capInfo3 select 2, _flagPos, 1.5, 1.5, 0, "", 1, 15, "TahomaB", "center", true];
        };
        
        if !(isObjectHidden domination_flag_4) then {
            private _flagPos = getPosATL domination_flag_4;
            _flagPos set [2, 300];

            drawIcon3D [getMissionPath (_capInfo4 select 0), _capInfo4 select 2, _flagPos, 1.5, 1.5, 0, "", 1, 15, "TahomaB", "center", true];
        };
    };

   
    _dominationFlagIcon ctrlSetStructuredText (parseText (format ["<t shadow='0'><t align='center'><t size='2.25'><img image=%1/><img image=%2/><img image=%3/><img image=%4/></t><br/>", _capInfo1 select 1, _capInfo2 select 1, _capInfo3 select 1,_capInfo4 select 1]));


    if (life_gang_data isEqualTo []) then {
        _dominationSelfPlace ctrlSetText ""
    } else {
        private _dominationArrayIDX = SRV_dominationEvent select 2 findIf { (_x select 0) isEqualTo _playerGangID };
        if !(_dominationArrayIDX isEqualTo -1) then {
          (SRV_dominationEvent select 2 select _dominationArrayIDX) params ["_cGangID", "_cGangName", "_cGangPoints"];
          _dominationSelfPlace ctrlSetStructuredText (parseText format ["<t align='left' size='0.95' color='#FF0000' size='1.0'>%1 | %2</t>", _cGangName, [_cGangPoints] call life_fnc_numberText]);
        } else {
          _dominationSelfPlace ctrlSetStructuredText (parseText format ["<t align='left' size='0.95'color='#FF0000' size='1.0'>%1 | %2</t>", _playerGangName, 0]);
        };
    };

}, [life_domHudID, _dominationSelfPlace, _dominationFirstPlace, _dominationSecondPlace, _dominationThirdPlace, _dominationPrizePool, _dominationFlagIcon, _dominationTopBar, _dominationBottomBar]];

life_dominationHandlesHUD pushBack _handlerID;
