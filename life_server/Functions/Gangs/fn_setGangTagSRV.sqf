// File: fn_setGangTagSRV.sqf

params [
    ["_gangID", -1, [0]],
    ["_gangTag", "", [""]],
    ["_group", grpNull, [grpNull]],
    ["_inDatabase", false, [false]]
];

if (_gangID isEqualTo -1 || _group isEqualTo grpNull) exitWith {};
if (_inDatabase && {_gangTag isEqualTo ""}) exitWith {};

if (_inDatabase) then {
    private _query = format ["UPDATE gangs SET tag='%1' WHERE id='%2'", [_gangTag] call RDB_fnc_mresString, _gangID];
    [_query, 1] call RDB_fnc_asyncCall;

    _group setVariable ["ga_grpTag", format ["[%1] ", _gangTag], true];
} else {
    private _query = format ["SELECT tag FROM gangs WHERE id='%1'", _gangID];
    private _return = [_query, 2] call RDB_fnc_asyncCall;
    private _tag = _return param [0, ""];

    if !(_tag isEqualTo "") then {
        _group setVariable ["ga_grpTag", format ["[%1] ", _return select 0], true];
    } else {
        private _gangName = _group getVariable ["gang_name", ""];
        private _left = _gangName select [0, 1];
        private _mid = _gangName select [floor ((count _gangName) / 2), 1];
        private _right = _gangName select [((count _gangName) - 1), 1];
        private _grpTag = format ["%1%2%3", _left, _mid, _right];
        private _countGroupTags = {(((_x select 1) getVariable ["ga_grpTag", ""]) find _grpTag) >= 0} count randomized_life_group_list;
        private _grpTag = if (_countGroupTags >= 1) then {format ["[%1 (%2)] ", _grpTag, (_countGroupTags + 1)]} else {format ["[%1] ", _grpTag]};
        _group setVariable ["ga_grpTag", _grpTag, true];
    };
};
