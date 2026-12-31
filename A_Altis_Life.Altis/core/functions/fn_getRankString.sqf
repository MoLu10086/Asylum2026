// File: fn_getRankString

params [
  ["_side", west, [west]],
  ["_unit", objNull, [objNull]]
];

if ((_side isEqualTo west) && (call life_fnc_isDominationActive)) exitWith {"SRT Trooper "};

private _return = if (_side isEqualTo west) then {
    private _text = "";
    if (_unit getVariable ["ga_copRetiredLevel", 0] != 0) then {
        _text = switch (_unit getVariable ["ga_copRetiredLevel", 0]) do {
            // case 1: {"APD Cadet "};
            // case 2: {"APD Constable "};
            // case 3: {"APD Corporal "};
            case 4: {"Retired APD Sergeant "};
            case 5: {"Retired APD Lieutenant "};
            case 6: {"Retired APD Captain "};
            // case 7: {"APD Chief of Police "};
            default {""};
        };
    } else {
       _text = switch (_unit getVariable ["ga_copLevel", 0]) do {
            case 1: {"APD Cadet "};
            case 2: {"APD Constable "};
            case 3: {"APD Corporal "};
            case 4: {"APD Sergeant "};
            case 5: {"APD Lieutenant "};
            case 6: {"APD Captain "};
            case 7: {"APD Chief of Police "};
            default {""};
        };
    };

    _text
} else {
    if (_side isEqualTo independent) then {
        switch (_unit getVariable ["ga_medLevel", 0]) do {
            case 1: {"AFD EMR "};
            case 2: {"AFD EMT "};
            case 3: {"AFD A-EMT "};
            case 4: {"AFD Paramedic "};
            case 5: {"AFD Assistant Chief "};
            case 6: {"AFD Chief "};
            default {""};
        };
    } else {
        "";
    };
};

_return
