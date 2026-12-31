params ["_obj_main", "_stance", "_type"];

if (_obj_main isKindOf "CAManBase") then {
		// [_obj_main,_stance] call BIS_fnc_ambientAnim;
};

switch (_type) do {
	case "gokart": {
		_obj_main addAction ["<t color='#ADFF22'>Start AlphaCourse time trial</t>",{["start",0] call life_fnc_timeTrial},"",1.5,false,false,"",'isNull objectParent player',5];
		_obj_main addAction ["<t color='#ADFF22'>Start Go-Kart time trial</t>",{["start",1] call life_fnc_timeTrial},"",1.5,false,false,"",'isNull objectParent player',5];
		_obj_main addAction ["<t color='#ADFF22'>Start BetaCourse time trial</t>",{["start",2] call life_fnc_timeTrial},"",1.5,false,false,"",'isNull objectParent player',5];
	};

	case "pyrgos": {
		_obj_main addAction ["<t color='#ADFF22'>Start Pyrgos AlphaCourse time trial</t>",{["start",50] call life_fnc_timeTrial},"",1.5,false,false,"",'isNull objectParent player',5];
		_obj_main addAction ["<t color='#ADFF22'>Start Pyrgos BetaCourse time trial</t>",{["start",51] call life_fnc_timeTrial},"",1.5,false,false,"",'isNull objectParent player',5];
	};

	case "kavala": {
		_obj_main addAction ["<t color='#ADFF22'>Start Kavala Main Course time trial</t>",{["start",100] call life_fnc_timeTrial},"",1.5,false,false,"",'isNull objectParent player',5];
	};
};
