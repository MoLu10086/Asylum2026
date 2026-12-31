//------------------------------------------------------------------------------------------------------------------------------
//[this,'STAND','cocaine'] call NPC_fnc_shops;
params ["_obj_main","_stance",["_type","",[""]]];

if (_obj_main isKindOf "CAManBase") then
{
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

switch (_type) do
{

	case "wongs":
	{
		_obj_main addAction ["Wong's Food Court",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
		_obj_main setVariable ["ga_name","Wong The Dong"]
	};

	case "redburger":
	{
		_obj_main addAction ["Red Burger",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'',5];
		//_obj_main addAction ["<t color='#00FF00'>Lottery</t>",life_fnc_buyLottery,"",1.5,false,false,"",'playerSide != west',5];
	};

	case "diamond":
	{
		_obj_main addAction ["Jewelry Store",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "oil":
	{
		_obj_main addAction ["Oil Trader",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "paintshop":
	{
		_obj_main addAction ["Pay 'n' Spray",life_fnc_vehicleSkinShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "home":
	{
		_obj_main addAction ["Locate Homes for Sale", {["Houses listed for sale by owner have been marked on your map.", "basic"] spawn life_fnc_handleMessage;
			private _houses = (player nearObjects ["House_F", 25000]) select {_x getVariable ["ga_house_price", -1] > 1};
			{
				private _marker = createMarkerLocal [format ["listhouse_%1", _forEachIndex], getPos _x];
				_marker setMarkerTypeLocal "hd_warning";
				_marker setMarkerColorLocal "colorRed";
				_marker setMarkerTextLocal format ["House For Sale: $%1", [_x getVariable "ga_house_price"] call life_fnc_numberText];
				life_houseListMarkers pushBack _marker;
			} forEach _houses;
		}, nil, 1.5, false, false, "", 'playerSide isEqualTo civilian && isNull objectParent player && life_houseListMarkers isEqualTo []', 6];
		_obj_main addAction ["Remove House Markers",{["Markers removed from your map.", "basic"] spawn life_fnc_handleMessage; {deleteMarkerLocal _x} forEach life_houseListMarkers; life_houseListMarkers = []},"",1.5,false,false,"",'!(life_houseListMarkers isEqualTo []) && playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "fishmarket":
	{
		_obj_main addAction ["Fish Market",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "salt":
	{
		_obj_main addAction ["Salt Trader",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "market":
	{
		_obj_main addAction ["Market",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};

	case "heroin":
	{
		_obj_main addAction ["Drug Dealer",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
		_obj_main addAction ["Process Pixie Dust",life_fnc_processAction,"ppixied",1.5,false,false,"",'life_inv_pixied > 0 && !life_is_processing',5];

	};

	case "commod":
	{
		_obj_main addAction ["Commodities Trading",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player',5];
	};

	case "gun":
	{
		_obj_main addAction ["Firearm License ($250)",life_fnc_buyLicense,_type,1.5,false,false,"",'!license_civ_gun && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Gun Store",life_fnc_weaponShopMenu,_type,1.5,false,false,"",'playerSide isEqualTo civilian && isNull objectParent player && license_civ_gun',5];
	};

	case "genstore":
	{
		_obj_main addAction ["General Store",life_fnc_weaponShopMenu,"genstore",1.5,false,false,"",'isNull objectParent player',5];
	};

	case "civ":
	{
		_obj_main addAction ["Clothing Shop",life_fnc_clothingMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};

	case "dive":
	{
		_obj_main addAction ["Diving License ($200)",life_fnc_buyLicense,'dive',1.5,false,false,"",'!license_civ_dive && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Diving Shop",life_fnc_clothingMenu,_type,1.5,false,false,"",'license_civ_dive && playerSide isEqualTo civilian',5];
	};

	case "vig":
	{
		_obj_main addAction ["Bounty Hunter Training ($6,500) <t color='#FF0000'>(replace rebel)</t>",life_fnc_buyLicense,"bounty",1.5,false,false,"",'!license_civ_bounty && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Bounty Hunter Shop",life_fnc_weaponShopMenu,"bounty",1.5,false,false,"",'license_civ_bounty && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Bounty Hunter Item Shop",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'license_civ_bounty && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Request Bounty",{[] call life_fnc_requestBounty},nil,1.5,false,false,"",'license_civ_bounty && playerSide isEqualTo civilian',5];
		_obj_main addAction ["<t color='#ADFF2F'>ATM</t>",{[] call life_fnc_atmMenu},nil,2,true,true,"",'isNull objectParent player',5];
		_obj_main addAction ["<t color='#FFFF2F'>Gang Account</t>",{[] call life_fnc_gangAtmMenu},nil,2,true,true,"",'(count life_gang_data > 0)',5];
	};

	case "laser":
	{
		_obj_main addAction ["Queue for Laser tag",life_fnc_laserJoin,"",0,false,false,"",' playerSide isEqualTo civilian',5];
	};

	//Dispensary
	case "medicaldispensary":
	{
		_obj_main addAction ["Medical Dispensary",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};

	//Prestige Buy
	case "prestige":
	{
		_obj_main addAction ["Prestige Vault",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};

	//BeeKeeper
	case "beekeeper":
	{
		_obj_main addAction ["Bee Keeper",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};

	//Prestige Sell
	case "secrets":
	{
		_obj_main addAction ["Sell Government Secrets",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};

	// Pizza Vendor
	case "pizza":
	{
		_obj_main addAction ["Gibbo Slavone's Pizza Joint", life_fnc_virtualShopMenu, _type, 1.5, false, false, "", 'isNull objectParent player', 5];
		_obj_main addAction ["<t color='#FFA30F'>Get Pizza Delivery Job</t>", NPC_fnc_pizzaDelivery, [], 1, false, false, "", '(isNull objectParent player) && ((playerSide isEqualTo civilian))', 5];
	};


	//Union
	case "union":
	{
		_obj_main addAction ["Union Market",life_fnc_virtualShopMenu,_type,1.5,false,false,"",'isNull objectParent player',5];
	};
};
