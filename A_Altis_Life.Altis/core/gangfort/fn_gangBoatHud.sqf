// // File: fn_gangFortHud.sqf
// Author: ObiWoki

// if !(life_drawGangFortHud) exitWith {};
if !(SRV_gangBoatFortressData select 0) exitWith {};

if (life_gangFortHudID != -1) then {
    removeMissionEventHandler ["Draw3D", life_gangFortHudID];
	life_gangFortHudID = -1;
};

disableSerialization;

412 cutRsc ["ga_gangFortHUD", "PLAIN", -1, true];
private _asy_display = uiNamespace getVariable "ga_gangFortHUD";

private _gangFortSelfPlace = _asy_display displayCtrl 123401;
private _gangFortTopBar = _asy_display displayCtrl 123402;
private _gangFortFirstPlace = _asy_display displayCtrl 123403;
private _gangFortSecondPlace = _asy_display displayCtrl 123404;
private _gangFortThirdPlace = _asy_display displayCtrl 123405;
private _gangBoatFlags = _asy_display displayCtrl 123406;

{ _x ctrlCommit 0 } forEach [_gangFortSelfPlace, _gangFortTopBar, _gangFortFirstPlace, _gangFortSecondPlace, _gangFortThirdPlace];

_handlerID = addMissionEventHandler ["Draw3D", {
    _thisArgs params ["_gangFortSelfPlace", "_gangFortFirstPlace", "_gangFortSecondPlace", "_gangFortThirdPlace", "_gangBoatFlags"];

    // if (life_domHudID isNotEqualTo _hudID) exitWith {call life_fnc_closeDomHUD};
    // if !(call life_fnc_isDominationActive) exitWith {call life_fnc_closeDomHUD};

    life_gang_data params ["_playerGangID", "_playerGangName"];

	private _flags = SRV_gangBoatFortressData select 1;

	private _capInfo1 = switch (true) do {
		case (((_flags select 0) getVariable ["ga_boatflag_data", ["", -1, "Unknown"]] select 1) isEqualTo (life_gang_data select 0)) : {"'icons\dom\Ablufor.paa'"};
		case (((_flags select 0) getVariable ["ga_boatflag_data", ["", -1, "Unknown"]] select 1) isEqualTo -1) : {"'icons\dom\Aneutral.paa'"};
		case (!(((_flags select 0) getVariable ["ga_boatflag_data", ["", -1, "Unknown"]] select 1) isEqualTo (life_gang_data select 0))) : {"'icons\dom\Aopfor.paa'"};
		default {"'icons\dom\Aopfor.paa'"};
	};

	// domination_flag_2 Bravo
	private _capInfo2 = switch (true) do {
		case (((_flags select 1) getVariable ["ga_boatflag_data", ["" ,-1, "Unknown"]] select 1) isEqualTo (life_gang_data select 0)) : {"'icons\dom\Bblufor.paa'"};
		case (((_flags select 1) getVariable ["ga_boatflag_data", ["" ,-1, "Unknown"]] select 1) isEqualTo -1) : {"'icons\dom\Bneutral.paa'"};
		case (!(((_flags select 1) getVariable ["ga_boatflag_data", ["" ,-1, "Unknown"]] select 1) isEqualTo (life_gang_data select 0))) : {"'icons\dom\Bopfor.paa'"};
		default {"'icons\dom\Bopfor.paa'"};
	};

	// domination_flag_3 Charlie
	private _capInfo3 = switch (true) do {
		case (((_flags select 2) getVariable ["ga_boatflag_data", ["" ,-1, "Unknown"]] select 1) isEqualTo (life_gang_data select 0)) : {"'icons\dom\Cblufor.paa'"};
		case (((_flags select 2) getVariable ["ga_boatflag_data", ["" ,-1, "Unknown"]] select 1) isEqualTo -1) : {"'icons\dom\Cneutral.paa'"};
		case (!(((_flags select 2) getVariable ["ga_boatflag_data", ["" ,-1, "Unknown"]] select 1) isEqualTo (life_gang_data select 0))) : {"'icons\dom\Copfor.paa'"};
		default {"'icons\dom\Copfor.paa'"};
	};

	_gangBoatFlags ctrlSetStructuredText (parseText (format ["<t shadow='0'><t align='center'><t size='2.25'><img image=%1/><img image=%2/><img image=%3/></t><br/>", _capInfo1, _capInfo2, _capInfo3]));


	private _topGang1 = [-1, "N/a", -1];
	private _topGang2 = [-1, "N/a", -1];
	private _topGang3 = [-1, "N/a", -1];
	private _previousGang = [-1, "N/a", 0];

	private _currentGangFortData = SRV_gangBoatFortressData select 2;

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

    {
      _x params ["_gangText", "_gangName", "_gangPoints", "_textColor"];

      if !(_gangPoints isEqualTo -1) then {
        _gangText ctrlSetStructuredText (parseText format ["<t align='left' size='0.95' color='%1'>#%2: %3 | %4</t>", _textColor, _forEachIndex + 1, _gangName, [_gangPoints] call life_fnc_numberText]);
      } else {
        _gangText ctrlSetText "";
      };
    } forEach [
		[_gangFortFirstPlace, _topGang1Name, _topGang1Points, "#FFD700"],
		[_gangFortSecondPlace, _topGang2Name, _topGang2Points, "#C0C0C0"],
		[_gangFortThirdPlace, _topGang3Name, _topGang3Points, "#CD7F32"]
	];

	if (_currentGangFortData isEqualTo [] || life_gang_data isEqualTo []) then {
        _gangFortSelfPlace ctrlSetText "";
    } else {
        private _gangFortDataIDX = _currentGangFortData findIf { (_x select 0) isEqualTo _playerGangID };
        if !(_gangFortDataIDX isEqualTo -1) then {
          (_currentGangFortData select _gangFortDataIDX) params ["_cGangID", "_cGangName", "_cGangPoints"];
          _gangFortSelfPlace ctrlSetStructuredText (parseText format ["<t align='left' size='0.95' color='#FF0000' size='1.0'>%1 | %2</t>", _cGangName, [_cGangPoints] call life_fnc_numberText]);
        } else {
          _gangFortSelfPlace ctrlSetStructuredText (parseText format ["<t align='left' size='0.95'color='#FF0000' size='1.0'>%1 | %2</t>", _playerGangName, 0]);
        };
    };


}, [_gangFortSelfPlace, _gangFortFirstPlace, _gangFortSecondPlace, _gangFortThirdPlace, _gangBoatFlags]];

life_gangFortHudID = _handlerID;