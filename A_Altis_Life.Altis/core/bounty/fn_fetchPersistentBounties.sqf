// File: fn_fetchPersistentBounties.sqf

params [
  ["_bounties",[],[[]]]
];

if (_bounties isEqualTo []) exitWith {};
if !(license_civ_bounty) exitWith {};

(switch (true) do {
  case (playerSide isEqualTo west): {[5000000, 1]};
  case (4 in life_honor_talents): {[5000000, 4]};
  case (3 in life_honor_talents): {[150000, 2]};
  case (2 in life_honor_talents): {[100000, 2]};
  default {[0,0]};
}) params ["_maxBounty", "_maxBounties"];

private _trackRadius = switch (true) do {
  case (4 in life_honor_talents): {175};
  case (3 in life_honor_talents): {210};
  case (2 in life_honor_talents): {250};
  default {300};
};

life_track_radius = _trackRadius;
private _validBounties = [];

{
  _x params ["_bountyPID", "_markerCenter"];
  private _bounty = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _bountyPID}, objNull];
  if !(isNull _bounty) then {
    private _wantedAmt = _bounty getVariable ["ga_wantedAmt", -1];
    // "<=" let this restore one more than the cap: at count 1 against a cap of 1 it still pushed,
    // handing back two. fn_requestBounty blocks at ">= _maxBounties", so "<" matches it.
    if (_wantedAmt >= 25000 && _wantedAmt < _maxBounty && (count life_bounty_list) < _maxBounties && !(_bounty getVariable ["ga_arrested", false])) then {
      life_bounty_list pushBack [getPlayerUID _bounty, name _bounty, serverTime, _markerCenter];
      private _bountyIndex = count life_bounty_list;
      private _marker = createMarkerLocal [format ["bounty_%1", _bountyIndex], _markerCenter];
      _marker setMarkerShapeLocal "ELLIPSE";
      _marker setMarkerSizeLocal [_trackRadius, _trackRadius];
      _marker setMarkerTypeLocal "mil_dot";
      _marker setMarkerBrushLocal "DiagGrid";
      _marker setMarkerColorLocal "ColorRed";
      _marker setMarkerTextLocal format ["Fugitive %1", name _bounty];

      private _marker2 = createMarkerLocal [format ["bounty_dot_%1", _bountyIndex], _markerCenter];
      _marker2 setMarkerShapeLocal "ICON";
      _marker2 setMarkerTypeLocal "mil_dot";
      _marker2 setMarkerColorLocal "ColorRed";
      _marker2 setMarkerTextLocal format ["Fugitive %1", name _bounty];

      _validBounties pushBack [_bountyPID, _markerCenter];
      life_bounty_uid pushBack _bountyPID;
    };
  };
} forEach _bounties;

player setVariable ["ga_myBounties", _validBounties, true];

[] call life_fnc_hudUpdate;
