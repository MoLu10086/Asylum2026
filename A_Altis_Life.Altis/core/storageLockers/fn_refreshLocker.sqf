// File: fn_refreshLocker.sqf
// Author: WitZ
// Description: Small storage lockers for players.
params [
	["_isVirtual",true,[true]]
];

if (isNil {life_storageLockerData select 0}) exitWith {
	closeDialog 0;
};

if (isNil {life_storageLockerData select 1}) exitWith {
	closeDialog 0;
};

disableSerialization;

private _asy_display = findDisplay 4500;
private _tInv = _asy_display displayCtrl 4502;
private _pInv = _asy_display displayCtrl 4503;
private _storeBtn = _asy_display displayCtrl 4508;
private _takeBtn = _asy_display displayCtrl 4507;
private _pEdit = _asy_display displayCtrl 4506;
private _tEdit = _asy_display displayCtrl 4505;
private _pDropBtn = _asy_display displayCtrl 4522;
private _tDropBtn = _asy_display displayCtrl 4521;

lbClear _tInv;
lbClear _pInv;

private _data = [[],0];

_pDropBtn ctrlEnable !life_is_virtual;
_tDropBtn ctrlEnable !life_is_virtual;

if (_isVirtual) then {
	_data = life_storageLockerData select 0;
	private _inventory = _data select 0;
	private _weight = _data select 1;

	ctrlSetText[4504,format["Weight: %1/%2", _weight, life_storageLockerData select 2]];

	// Player Inventory Items
	{
		_value = missionNameSpace getVariable _x;
		if (_value > 0) then {
			_itemName = ["getName", _x] call life_fnc_virtItemCfg;
			_itemShort = ["getShortName",_x] call life_fnc_virtItemCfg;
			_itemPic = ["getIcon", _itemShort] call life_fnc_virtItemCfg;

			_index = _pInv lbAdd (format ["[%1] - %2", _value, _itemName]);
			_pInv lbSetData [_index, _itemShort];
			_pInv lbSetPicture [_index, _itemPic];
			_pInv lbSetTooltip [_index, ["getTooltip", _itemShort] call life_fnc_virtItemCfg];
		};
	} forEach ([1] call life_fnc_virtItemCfg);

	// Trunk Inventory Items
	{
		_x params ["_varName", "_value"];
		if (_value > 0) then {
			_itemName = ["getName", _varName] call life_fnc_virtItemCfg;

			_index = _tInv lbAdd (format ["[%1] - %2", _value, _itemName]);
			_tInv lbSetData [_index, _varName];
			_tInv lbSetPicture [_index, ["getIcon", _varName] call life_fnc_virtItemCfg];
			_tInv lbSetTooltip [_index, ["getTooltip", _varName] call life_fnc_virtItemCfg];
		};
	} forEach _inventory;
} else {
	_pDropBtn ctrlEnable true;
	_tDropBtn ctrlEnable true;

	_data = life_storageLockerData select 1;
	private _inventory = _data select 0;
	private _weight = _data select 1;

	ctrlSetText[4504,format["Weight: %1/%2", _weight, life_storageLockerData select 3]];

	private _pCache = [];
	private _index = -1;
	private _tempItem = "";
	//Player physical Items
	//Headgear
	private _headgear = headgear player;
    if !(_headgear IsEqualTo "") then {
    	_index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_headgear isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_headgear,1];
		} else {
			_pCache set [_index,[_headgear,((_pCache select _index) select 1) + 1]];
		};
    };
    //Goggles
	private _goggles = goggles player;
    if !(_goggles IsEqualTo "") then {
    	_index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_goggles isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_goggles,1];
		} else {
			_pCache set [_index,[_goggles,((_pCache select _index) select 1) + 1]];
		};
    };
    private _uniform = uniform player;
    //Uniform Slot
    if !(_uniform IsEqualTo "") then {
    	_index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_uniform isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_uniform,1];
		} else {
			_pCache set [_index,[_uniform,((_pCache select _index) select 1) + 1]];
		};
    };
    private _vest = vest player;
    //Vest Slot
    if !(_vest IsEqualTo "") then {
    	_index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_vest isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_vest,1];
		} else {
			_pCache set [_index,[_vest,((_pCache select _index) select 1) + 1]];
		};
    };
    private _bag = backpack player;
    //Backpack contents
    if (count (backpackItems player) > 0) then {
        {
        	_tempItem = _x;
        	_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
        } forEach (backpackItems player);
    };
    //Backpack Slot
    if !(_bag IsEqualTo "") then {
    	_index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_bag isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_bag,1];
		} else {
			_pCache set [_index,[_bag,((_pCache select _index) select 1) + 1]];
		};
    };
    private _primaryWeapon = primaryWeapon player;
    private _secondaryWeapon = secondaryWeapon player;
    private _handgunWeapon = handgunWeapon player;
    //Weapon slot
    if !(_primaryWeapon isEqualTo "") then {
        {
            if (_x != "") then {
            	_tempItem = _x;
            	_index = -1;
		    	{
		    		if !(_index isEqualTo -1) exitWith {};
		    		if (_tempItem isEqualTo (_x select 0)) exitWith {
		    			_index = _forEachIndex;
		    		};
				} forEach _pCache;
				if (_index isEqualTo -1) then {
					_pCache pushBack [_tempItem,1];
				} else {
					_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
				};
            };
        } forEach (primaryWeaponItems player);
        {
        	_tempItem = _x;
        	_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
        } forEach (primaryWeaponMagazine player);
        _index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_primaryWeapon isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_primaryWeapon,1];
		} else {
			_pCache set [_index,[_primaryWeapon,((_pCache select _index) select 1) + 1]];
		};
    };
    if !(_secondaryWeapon isEqualTo "") then {
        {
            if (_x != "") then {
            	_tempItem = _x;
            	_index = -1;
		    	{
		    		if !(_index isEqualTo -1) exitWith {};
		    		if (_tempItem isEqualTo (_x select 0)) exitWith {
		    			_index = _forEachIndex;
		    		};
				} forEach _pCache;
				if (_index isEqualTo -1) then {
					_pCache pushBack [_tempItem,1];
				} else {
					_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
				};
            };
        } forEach (secondaryWeaponItems player);
        {
        	_tempItem = _x;
			_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
        } forEach (secondaryWeaponMagazine player);
        _index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_secondaryWeapon isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_secondaryWeapon,1];
		} else {
			_pCache set [_index,[_secondaryWeapon,((_pCache select _index) select 1) + 1]];
		};
    };
    if !(_handgunWeapon isEqualTo "") then {
        {
        	if (_x != "") then {
	        	_tempItem = _x;
	            _index = -1;
		    	{
		    		if !(_index isEqualTo -1) exitWith {};
		    		if (_tempItem isEqualTo (_x select 0)) exitWith {
		    			_index = _forEachIndex;
		    		};
				} forEach _pCache;
				if (_index isEqualTo -1) then {
					_pCache pushBack [_tempItem,1];
				} else {
					_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
				};
			};
        } forEach (handgunItems player);
        {
        	_tempItem = _x;
        	_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
        } forEach (handgunMagazine player);
        _index = -1;
    	{
    		if !(_index isEqualTo -1) exitWith {};
    		if (_handgunWeapon isEqualTo (_x select 0)) exitWith {
    			_index = _forEachIndex;
    		};
		} forEach _pCache;
		if (_index isEqualTo -1) then {
			_pCache pushBack [_handgunWeapon,1];
		} else {
			_pCache set [_index,[_handgunWeapon,((_pCache select _index) select 1) + 1]];
		};
    };
    //Uniform contents
     if (count (uniformItems player) > 0) then {
     	{
     		_tempItem = _x;
        	_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
    	} forEach (uniformItems player);
    };
    //Vest contents
     if (count (vestItems player) > 0) then {
        {
        	_tempItem = _x;
        	_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
    	} forEach (vestItems player);
    };
    //Assigned items
    private _assignedItems = assignedItems player;
    if !(count _assignedItems IsEqualTo 0) then {
     	{
        	_tempItem = _x;
        	_index = -1;
	    	{
	    		if !(_index isEqualTo -1) exitWith {};
	    		if (_tempItem isEqualTo (_x select 0)) exitWith {
	    			_index = _forEachIndex;
	    		};
			} forEach _pCache;
			if (_index isEqualTo -1) then {
				_pCache pushBack [_tempItem,1];
			} else {
				_pCache set [_index,[_tempItem,((_pCache select _index) select 1) + 1]];
			};
    	} forEach _assignedItems;
	};
    {
    	private _details = [_x select 0] call life_fnc_fetchCfgDetails;
    	_str = format["%1",(getText(configFile >> (_details select 6) >> _x select 0 >> "DisplayName"))];
		_shrt = _x select 0;
		private _icon = getText(configFile >> (_details select 6) >> _x select 0 >> "picture");
		_pInv lbAdd format["[%1] - %2",_x select 1,_str];
		_pInv lbSetData [(lbSize _pInv)-1,_shrt];
		_pInv lbSetValue [(lbSize _pInv)-1,_x select 1];
		_pInv lbSetPicture [(lbSize _pInv)-1,_icon];
	} forEach _pCache;

	//Trunk Inventory Items
	{
		private _details = [_x select 0] call life_fnc_fetchCfgDetails;
    	_str = format["%1",(getText(configFile >> (_details select 6) >> _x select 0 >> "DisplayName"))];
		_shrt = _x select 0;
		private _icon = getText(configFile >> (_details select 6) >> _x select 0 >> "picture");
		_tInv lbAdd format["[%1] - %2",_x select 1,_str];
		_tInv lbSetData [(lbSize _tInv)-1,_shrt];
		_tInv lbSetValue [(lbSize _tInv)-1,_x select 1];
		_tInv lbSetPicture [(lbSize _tInv)-1,_icon];
	} forEach _inventory;
};
