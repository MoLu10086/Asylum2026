params ["_obj_main", "_stance", "_type"];

if (_obj_main isKindOf "CAManBase") then {
		// [_obj_main,_stance] call BIS_fnc_ambientAnim;
};

switch (_type) do {
	case "locker": {
		_obj_main addAction ["<t color='#ADFF22'>Open Storage Locker</t>",{["open", [_this select 0]] call life_fnc_storageLocker},"",1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};
};
