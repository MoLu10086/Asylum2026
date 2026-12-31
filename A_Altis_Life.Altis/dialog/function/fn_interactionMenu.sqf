// File: fn_interactionMenu.sqf
// Author: Infamous
// Description: rewrote the entire actionmenu system made by tonic(modular; add whatever actions you'd like easily!)

// params
params [["_curTarget",objNull,[objNull]]];

disableSerialization;

if (isNull _curTarget) exitWith {closeDialog 0;}; //Bad target
if (player distance _curTarget > 5 ) exitWith {closeDialog 0;};
if (player getVariable ["ga_restrained",false]) exitWith {closeDialog 0;};



// define vars
_id = getObjectDLC _curTarget;
life_pInact_curTarget = _curTarget;
life_vInact_curTarget = _curTarget;

private _displayActions = [];

// get the actions the player needs on the object, then add them to an array for later
// Action class, Name, function, Condition, Tooltip, image
private _actions = [

    // Global Vehicle Actions
    ["REPAIR","Repair Vehicle","[life_vInact_curTarget] spawn life_fnc_repairTruck; closeDialog 0", {(damage _curTarget < 1) && !(_curTarget isKindOf "man") && !(_curTarget isKindOf "house") && (_curTarget isKindOf "allvehicles")}  , "Repair Vehicle", "a3\ui_f\data\igui\cfg\cursors\iconrepairvehicle_ca.paa"],
    ["UNFLIP","Unflip Vehicle","[cursorTarget] spawn life_fnc_flip; closeDialog 0;", {(!(cursorObject getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air") && (vehicle player == player) && (player distance cursorObject < 8) && (local cursorObject || cursorObject in life_vehicles || vectorUp cursorObject select 2 < 0.6 || vectorUp cursorObject select 1 > 0.2 || vectorUp cursorObject select 1 < -0.2) && (speed cursorObject < 1))}, "Unflip Vehicle", "images\interactionMenu\icons\unflip.paa"],

    // Police Actions
    ["REGISTRATION","Registration","[life_vInact_curTarget] spawn life_fnc_searchVehAction;", {(playerSide isEqualTo west && _curTarget isKindOf "landVehicle")}, "Get Vehicle Registration", "images\interactionMenu\icons\registration.paa"],
    ["SEARCH","Search Vehicle","[life_vInact_curTarget] spawn life_fnc_vehicleInvSearch;", {(playerSide isEqualTo west && _curTarget isKindOf "landVehicle")}, "Search Vehicle", "a3\3den\data\displays\display3den\search_start_ca.paa"],
    ["PULLOUT","Pullout players","[life_vInact_curTarget] spawn life_fnc_pulloutAction;", {(playerSide isEqualTo west && _curTarget isKindOf "landVehicle" && (count crew _curTarget > 0))}, "Pullout players", "a3\ui_f\data\igui\cfg\actions\eject_ca.paa"],
    ["IMPOUND","Impound Vehicle","[false, life_vInact_curTarget] spawn life_fnc_impoundAction;", {(!(typeOf _curTarget in ["O_MRAP_02_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F","B_G_Offroad_01_armed_F"]) && _curTarget isKindOf "landVehicle" && playerSide isEqualTo west)}, "Impound Vehicle", "images\interactionMenu\icons\impound.paa"],
    ["SEIZE","Seize Vehicle","[true, life_vInact_curTarget] spawn life_fnc_impoundAction;", {playerSide isEqualTo west && ((typeOf _curTarget in ["O_MRAP_02_F","I_C_Offroad_02_LMG_F","O_LSV_02_armed_F","B_G_Offroad_01_armed_F"]) || (cursorObject getVariable ["ga_canSeize",false]))}, "Seize Vehicle", "images\interactionMenu\icons\impound.paa"],
    ["SEIZETRUNK","Seize Trunk","[life_vInact_curTarget] spawn life_fnc_vehicleInvSeize",{( ((call life_copLevel) >= 1) && !isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && alive cursorObject && (cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship" || typeOf cursorObject in ["Land_TentA_F", "Land_TentDome_F", "B_CargoNet_01_ammo_F"]) && (isNull objectParent player))},"Seize Trunk","images\interactionMenu\icons\evidence.paa"],
    ["SEIZEITEMSHQ","Seize Items","[cursorObject,'HQ','ALL'] spawn life_fnc_seizePlayerIllegal",{(!isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && ((cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]) || ((cursorObject isKindOf "Car" || cursorObject isKindOf "Air" || cursorObject isKindOf "Ship") && alive cursorObject))) && (call life_copLevel) >= 1 && (({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0) || (((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20))) && (isNull objectParent player))},"Seize Illegal Items into evidence","images\interactionMenu\icons\evidence.paa"],
    ["SEIZEITEMSFIELD","Seize Items","[cursorObject,'Field','ALL'] call life_fnc_seizePlayerIllegal",{(!isNull cursorObject && (player distance cursorObject) < 6 && speed cursorObject < 2 && cursorObject isKindOf "CAManBase" && (isPlayer cursorObject) && (side cursorObject != west) && (cursorObject getVariable ["ga_restrained",false]) && (call life_copLevel) >= 2 && (count(nearestObjects [player, ["Car","Air"], 20]) > 0) && ({player distance2D getMarkerPos format ["police_hq_%1",_x] < 50} count [1,2,3,4,5,6] isEqualTo 0) &&!(((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20)) && (isNull objectParent player))},"Seize all Items into Vehicle","images\interactionMenu\icons\evidence.paa"],
    ["SEIZEOBJECTS","Seize Objects","[cursorObject] call life_fnc_seizeObjects",{playerSide isEqualTo west && (((cursorObject isKindOf "GroundWeaponHolder") || (cursorObject isKindOf "WeaponHolderSimulated") || (cursorObject isKindOf "WeaponHolder")) && (isNull objectParent player))},"Seize Objects","images\interactionMenu\icons\evidence.paa"],

    // Misc Actions
    ["PUSH","Push Boat","[] spawn life_fnc_pushObject; closeDialog 0;", {(_curTarget isKindOf "Ship" && {local _curTarget} && {count crew _curTarget isEqualTo 0})}, "Push Boat", "images\interactionMenu\icons\push.paa"],
    ["GETINKART","Get in","player moveInDriver life_vInact_curTarget; closeDialog 0;", {(count crew _curTarget isEqualTo 0 && {canMove _curTarget} && {locked _curTarget isEqualTo 0})}, "Get in Vehicle", "a3\ui_f\data\igui\cfg\cursors\getin_ca.paa"],
    ["DEVICEMINE","Mine from Device","[life_vInact_curTarget] spawn life_fnc_deviceMine", {(typeOf _curTarget == "O_Truck_03_device_F" && playerSide isEqualTo civilian && cursorObject in life_vehicles)}, "Mine from Tempest", "images\interactionMenu\icons\mine.paa"],
    ["DEVICEPAN","Goldpan from Device","[life_vInact_curTarget] spawn life_fnc_goldpan", {(typeOf _curTarget == "O_Truck_03_fuel_F" && playerSide isEqualTo civilian && cursorObject in life_vehicles)}, "Goldpan from Tempest", "images\interactionMenu\icons\mine.paa"],
    ["DEVICEJACK","Jackhammer from Device","[life_vInact_curTarget] spawn life_fnc_jackhammer", {(typeOf _curTarget == "O_truck_03_transport_F" && playerSide isEqualTo civilian && cursorObject in life_vehicles)}, "Jackhammer from Tempest", "images\interactionMenu\icons\mine.paa"],
    ["DEVICEHARVEST","Harvest from Device","[life_vInact_curTarget] spawn life_fnc_harvester", {(typeOf _curTarget == "O_Truck_03_ammo_F" && playerSide isEqualTo civilian && cursorObject in life_vehicles)}, "Harvest from Tempest", "images\interactionMenu\icons\mine.paa"],
    ["TRUCKHARVEST","Harvest from Truck","[life_vInact_curTarget] spawn life_fnc_harvester", {(typeOf _curTarget == "C_Offroad_01_repair_F"&& playerSide isEqualTo civilian && cursorObject in life_vehicles)}, "Harvest from truck", "images\interactionMenu\icons\mine.paa"],

  // Cop Player Actions
    ["UNRESTRAIN","Unrestrain player","[life_pInact_curTarget] spawn life_fnc_unrestrain; closeDialog 0;", {((playerSide isEqualTo west) && ((isNull objectParent player) && !isNull life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && player distance life_pInact_curTarget < 3.5 && (life_pInact_curTarget getVariable ["ga_restrained",false]) && !(life_pInact_curTarget getVariable ["ga_civRestrained",false]) && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && !(life_pInact_curTarget getVariable ["ga_downed",false]) && !(currentWeapon player in ["","Binocular","Rangefinder","hgun_Pistol_Signal_F"])))}, "Unrestrain Player", "images\interactionMenu\icons\handcuffsOpen.paa"],
    ["RESTRAINCOP","Restrain player","[life_pInact_curTarget] call life_fnc_restrain",{(((playerSide isEqualTo west) && (isPlayer life_pInact_curTarget) && ((side life_pInact_curTarget != west) && alive life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && life_pInact_curTarget distance player < 5 && !(life_pInact_curTarget getVariable ["ga_restrained",false]) && speed life_pInact_curTarget < 1) && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget)))},"Restain Player","images\interactionMenu\icons\handcuffs.paa"],
    ["ESCORTSTOP","Stop Escorting","[life_pInact_curTarget] call life_fnc_stopEscorting; closeDialog 0;", {((playerSide isEqualTo west) && (isPlayer _curTarget) && side _curTarget isEqualTo civilian && (_curTarget getVariable["ga_escorting",false]))}, "Stop Escorting player", "images\interactionMenu\icons\escort.paa"],
    ["ESCORT","Escort Player","[life_pInact_curTarget] call life_fnc_escortAction; closeDialog 0;", {((playerSide isEqualTo west) && !isNull life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && alive life_pInact_curTarget && life_pInact_curTarget distance player < 3.5 && (life_pInact_curTarget getVariable ["ga_restrained",false]) && attachedTo life_pInact_curTarget != player && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget))}, "Escort Player", "images\interactionMenu\icons\escort.paa"],
    ["LICENSE","Check Licenses","[player],""life_fnc_licenseCheck"",life_pInact_curTarget,false] spawn life_fnc_MP", {((playerSide isEqualTo west) && (isPlayer _curTarget) && side _curTarget isEqualTo civilian)}, "Check licenses", "images\interactionMenu\icons\registration.paa"],
    ["CHARGE","Charge Player","[life_pInact_curTarget, player, -1, [life_pInact_curTarget]] spawn life_fnc_crimeCharge; closeDialog 0;", {((playerSide isEqualTo west) && !isNull life_pInact_curTarget && (player distance life_pInact_curTarget) < 5 && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && (side life_pInact_curTarget != west) && (life_pInact_curTarget getVariable ["ga_restrained",false]) && (call life_copLevel) > 1 && (isNull objectParent player))}, "Charge Player with crimes", "images\interactionMenu\icons\ticket.paa"],
    ["TICKET","Ticket Player","[nil, nil, nil, [life_pInact_curTarget]] call life_fnc_ticketAction;", {((playerSide isEqualTo west) && if (!isNull life_pInact_curTarget) then { if (isPlayer life_pInact_curTarget) then { ((side life_pInact_curTarget != west) && alive life_pInact_curTarget && life_pInact_curTarget distance player < 3.5 && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && (life_pInact_curTarget getVariable ["ga_restrained",false])) && (isNull objectParent player)}})}, "Give Player a Ticket", "images\interactionMenu\icons\ticket.paa"],
    ["ARREST","Send to Jail","[life_pInact_curTarget] call life_fnc_arrestAction;", {((playerSide isEqualTo west) && !isNull life_pInact_curTarget && isPlayer life_pInact_curTarget && !(side life_pInact_curTarget isEqualTo west) && (life_pInact_curTarget getVariable ["ga_restrained",false]) && alive life_pInact_curTarget && (player distance life_pInact_curTarget < 3.5) && (({(position player) inPolygon (life_police_hq_polys select _x)} count [0,1,2,3,4,5] > 0) || ((player distance getMarkerPos "jail_release2") < 30) || (((SRV_mobileHQ param [1, objNull]) != objNull) && ((SRV_mobileHQ param [1, objNull]) getVariable ["ga_mobileHeadQuartersTruckLocked", false]) && (((SRV_mobileHQ param [1, objNull]) distance2D player) < 20))) && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && (isNull objectParent player))}, "Send Player to jail", "images\interactionMenu\icons\arrest.paa"],
    ["PUTINVEHICLE","Put in vehicle","[life_pInact_curTarget] call life_fnc_putInVeh;", {( !isNull life_pInact_curTarget && (player distance life_pInact_curTarget) < 6 && speed life_pInact_curTarget < 2 && (life_pInact_curTarget isKindOf "Car" || life_pInact_curTarget isKindOf "Air" || life_pInact_curTarget isKindOf "Ship") && !isNull (player getVariable ["ga_escortObj",objNull]) && isPlayer (player getVariable ["ga_escortObj",objNull]) && alive (player getVariable ["ga_escortObj",objNull]) && (isNull objectParent player))}, "Put player in vehicle", "a3\ui_f\data\igui\cfg\cursors\getin_ca.paa"],

    // Player actions
    ["RESTRAIN","Restrain player","[life_pInact_curTarget] call life_fnc_restrain; closeDialog 0;",{((life_inv_ziptie > 0)&& (life_pInact_curTarget getVariable ["ga_surrendered",false] || life_pInact_curTarget getVariable ["ga_downed",false]) && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && alive life_pInact_curTarget && life_pInact_curTarget distance player < 5 && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && !(life_pInact_curTarget getVariable ["ga_restrained",false]) && speed life_pInact_curTarget < 1 && life_inv_ziptie > 0 && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget))},"Restrain Player","images\interactionMenu\icons\handcuffs.paa"],
    ["LOCKPICK","Lockpick Handcuffs","[life_pInact_curTarget, false] spawn life_fnc_lockpick; closeDialog 0;",{(life_inv_lockpick >= 1 && !isNull life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && player distance life_pInact_curTarget < 3.5 && (life_pInact_curTarget getVariable ["ga_restrained",false]) && !(life_pInact_curTarget getVariable ["ga_civRestrained",false]) && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && !(life_pInact_curTarget getVariable ["ga_downed",false]) && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget))},"Lockpick handcuffs","images\interactionMenu\icons\lockpick.paa"],
    ["ROBPERSON","Rob person","[life_pInact_curTarget] call life_fnc_robAction; closeDialog 0;",{( !isNull life_pInact_curTarget && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && ((life_pInact_curTarget getVariable ["ga_surrendered",false]) || (life_pInact_curTarget getVariable ["ga_restrained",false] && 16 in life_honor_talents && life_pInact_curTarget getVariable ["ga_civRestrained",false])) && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && alive life_pInact_curTarget && life_pInact_curTarget distance player < 5 && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && speed life_pInact_curTarget < 1)},"Rob Player","a3\3den\data\displays\display3den\search_start_ca.paa"],
    ["BOLTCUTTER","Boltcut handcuffs","[life_pInact_curTarget, true] spawn life_fnc_lockpick; closeDialog 0;",{( life_inv_boltCutter >= 1 && !isNull life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && player distance life_pInact_curTarget < 3.5 && (life_pInact_curTarget getVariable ["ga_restrained",false]) && !(life_pInact_curTarget getVariable ["ga_civRestrained",false]) && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && !(life_pInact_curTarget getVariable ["ga_downed",false]) && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget))},"Boltcut handcuffs","images\interactionMenu\icons\boltcutters.paa"],
    ["APPLYBLINDFOLD","Apply blindfold","[1,life_pInact_curTarget] spawn life_fnc_blindfoldAction; closeDialog 0;",{( ((life_pInact_curTarget getVariable ["ga_restrained",false]) && !(life_pInact_curTarget getVariable ["ga_blinded",false]) && (life_inv_blindfold >= 1) && (life_pInact_curTarget isKindOf "CAManBase") && (isPlayer life_pInact_curTarget) && (alive life_pInact_curTarget) && ((life_pInact_curTarget distance player) < 5) && ((speed life_pInact_curTarget) < 1)) && (isNull objectParent player))},"Blindfold player","images\interactionMenu\icons\blindfold.paa"],
    ["PULLOUT","Pullout players","[life_vInact_curTarget] spawn life_fnc_pulloutAction;", {(_curTarget isKindOf "landVehicle" && (count crew _curTarget > 0))}, "Pullout players", "a3\ui_f\data\igui\cfg\actions\eject_ca.paa"],
    ["LOCKPICKVEHICLE","Lockpick vehicle","[life_pInact_curTarget, false] spawn life_fnc_lockpick; closeDialog 0;",{(!isNull life_pInact_curTarget && alive life_pInact_curTarget && (player distance life_pInact_curTarget) < 4 && life_inv_lockpick > 0 && (locked life_pInact_curTarget != 0) && speed life_pInact_curTarget < 2 && (life_pInact_curTarget isKindOf "Car" || life_pInact_curTarget isKindOf "Air" || life_pInact_curTarget isKindOf "Ship") && !(life_pInact_curTarget in life_vehicles) && (isNull objectParent player))},"Lockpick Vehicle","images\interactionMenu\icons\lockpick.paa"],
    ["UNRESTRAIN","Unrestrain Player","[life_pInact_curTarget, true] spawn life_fnc_unrestrain; closeDialog 0;",{((isNull objectParent player) && !isNull life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && player distance life_pInact_curTarget < 3.5 && (life_pInact_curTarget getVariable ["ga_restrained",false]) && (life_pInact_curTarget getVariable ["ga_civRestrained",false]) && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && !(life_pInact_curTarget getVariable ["ga_downed",false]) && !(currentWeapon player in ["","Binocular","Rangefinder","hgun_Pistol_Signal_F"]) && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget))},"Unrestrain Player","images\interactionMenu\icons\handcuffsOpen.paa"],
    ["REMOVEBLINDFOLD","Remove Blindfold","[2,life_pInact_curTarget] spawn life_fnc_blindfoldAction; closeDialog 0;",{ ((isNull objectParent player) && ((life_pInact_curTarget getVariable ["ga_blinded",false]) && (life_pInact_curTarget isKindOf "CAManBase") && (isPlayer life_pInact_curTarget) && (alive life_pInact_curTarget) && ((life_pInact_curTarget distance player) < 5) && ((speed life_pInact_curTarget) < 1)) && (isNull objectParent player))},"Remove Blindfold","images\interactionMenu\icons\blindfold.paa"],
    ["ESCORTPLAYER","Escort Player","[life_pInact_curTarget] call life_fnc_escortAction; closeDialog 0;",{(!isNull life_pInact_curTarget && life_pInact_curTarget isKindOf "CAManBase" && (isPlayer life_pInact_curTarget) && !(currentWeapon player in ["", "Binocular", "Rangefinder", "hgun_Pistol_Signal_F"]) && alive life_pInact_curTarget && life_pInact_curTarget distance player < 3.5 && (life_pInact_curTarget getVariable ["ga_restrained",false]) && !(life_pInact_curTarget getVariable ["ga_escorting",false]) && (isNull objectParent player) && (isNull objectParent life_pInact_curTarget))},"Escort player","images\interactionMenu\icons\escort.paa"],
    ["ESCORTPLAYERSTOP","Stop Escorting","[life_pInact_curTarget] call life_fnc_stopEscorting; closeDialog 0;",{(!isNull (player getVariable ["ga_escortObj",objNull]) && ((player getVariable ["ga_escortObj",objNull]) getVariable ["ga_escorting",false]) && (isNull objectParent player))},"Stop escorting","images\interactionMenu\escort.paa"]
    //["","","",{},"",""],

];

// find the actions we want to display
{
  _x params["_actionClass", "_name", "_function", "_condition", "_toolTip"];
    if (call _condition) then {

        _displayActions pushBackUnique _x;


    };
} forEach _actions;

if (_displayActions isEqualTo []) exitWith {closeDialog 0};

// figure out how many actions we have
private _countActions = count _displayActions;

// setup image var
private _image = "";

// create the GUI, and set up the variables needed for each individual set of options
switch (_countActions) do
{
    case 1: {
        if (!dialog) then {
            createDialog "pInteraction_Menu_full";
        };
        _image = "images\interactionMenu\full.paa"
    };
    case 2: {
        if (!dialog) then {
            createDialog "pInteraction_Menu_half";
        };
        _image = "images\interactionMenu\half.paa";
    };
    case 3;
    case 4: {
        if (!dialog) then {
            createDialog "pInteraction_Menu_fourth";
        };
        _image = "images\interactionMenu\fourth%1.paa";
        // add close action if filler is needed
        if (_countActions == 3) then {
            _displayActions pushBack ["CLOSE","Close","closeDialog 0;",{true},"Close Radial Menu", ""];
        };
    };
    default {
        if (!dialog) then {
            createDialog "pInteraction_Menu_eighth";
        };
        _image = "images\interactionMenu\eighth%1.paa";
        // if the menu isnt full, fill it with close actions
        if (_countActions in [5,6,7]) then {
            private _iterations = (8 - _countActions);
            for "_i" from 1 to _iterations do {
                _displayActions pushBack ["CLOSE","Close","closeDialog 0;",{true},"Close Radial Menu", ""];
            };
        };
    };
};

// setup vars after ensuring the display exists
waitUntil {!isNull findDisplay 37400};

private _imageIDC = 36450;
private _buttonIDC = 37450;
private _iconIDC = 38450;

// loop through the actions
{
    // params
    _x params["_actionClass", "_name", "_function", "_condition", "_toolTip", "_icon"];

    // get correct image for location
    private _index = _forEachIndex + 1;

    if (_index > ((count _displayActions) / 2)) then {
        _index = _index - ((count _displayActions) / 2);
    };

    if ("%" in _image) then {
        private _imageAddress = format [_image, _index];
        ctrlSetText [_imageIDC, _imageAddress];
    } else {
        ctrlSetText [_imageIDC, _image];
    };


    // set radial images
	ctrlSetText [_iconIDC, _icon];

    // make them opaque
    (displayCtrl _iconIDC) ctrlSetFade 0.3;
    (displayCtrl _iconIDC) ctrlCommit 0;

    (displayCtrl _imageIDC) ctrlSetFade 0.3;
    (displayCtrl _imageIDC) ctrlCommit 0;

    // set the button action and tool tip
    (displayCtrl _buttonIDC) buttonSetAction _function;
    (displayCtrl _buttonIDC) ctrlSetTooltip _toolTip;


    //if (_loopCount == 9) then {_buttonIDC = _buttonIDC - 1};

    // add EVHs to add some cool effects
    (displayCtrl _buttonIDC) setVariable ["IDC_Data", _imageIDC];


    private _EVH = (displayCtrl _buttonIDC) ctrlAddEventHandler ["MouseEnter",{
        params ["_control"];

        private _imageControl = _control getVariable "IDC_Data";

        ((findDisplay 37400) displayCtrl _imageControl) ctrlSetFade 0.5;
        ((findDisplay 37400) displayCtrl _imageControl) ctrlCommit 0;
    }];

    _EVH = (displayCtrl _buttonIDC) ctrlAddEventHandler ["MouseExit",{
        params ["_control"];

        private _imageControl = _control getVariable "IDC_Data";

        ((findDisplay 37400) displayCtrl _imageControl) ctrlSetFade 0.3;
        ((findDisplay 37400) displayCtrl _imageControl) ctrlCommit 0;
    }];


    // add an iteration
    _buttonIDC = _buttonIDC + 1;
    _imageIDC = _imageIDC + 1;
    _iconIDC = _iconIDC + 1;

    // set the angle of a radial part
    if ((_forEachIndex + 2) > ((count _displayActions) / 2)) then {
        (displayCtrl _imageIDC) ctrlSetAngle [180, 0.5, 0.5];
    };

} forEach _displayActions;
