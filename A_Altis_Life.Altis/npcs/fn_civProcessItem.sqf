//[this,'STAND'] call NPC_fnc_civProcessItem;
params ["_obj_main","_stance","_type"];

if (_obj_main isKindOf "CAManBase") then {
	//[_obj_main,_stance] call BIS_fnc_ambientAnim;
};

switch (_type) do {
	case "mineral": {
		_obj_main addAction ["Process Iron",life_fnc_processAction,"iron",1.5,false,false,"",'life_inv_ironore > 0 && !life_is_processing',5];
		_obj_main addAction ["Process Copper",life_fnc_processAction,"copper",1.5,false,false,"",'life_inv_copperore > 0 && !life_is_processing',5];
		_obj_main addAction ["Process Diamond",life_fnc_processAction,"diamond",1.5,false,false,"",'life_inv_diamond > 0 && !life_is_processing',5];
		_obj_main addAction ["Process Sand",life_fnc_processAction,"sand",1.5,false,false,"",'life_inv_sand > 0 && !life_is_processing',5];
		_obj_main addAction ["Crush Rock",life_fnc_processAction,"sandr",1.5,false,false,"",'life_inv_rock > 0 && !life_is_processing',5];
		_obj_main addAction ["Process Tin",life_fnc_processAction,"tin_r",1.5,false,false,"",'life_inv_tinore > 0 && !life_is_processing',5];
		_obj_main addAction ["Process Zinc",life_fnc_processAction,"zinc_r",1.5,false,false,"",'life_inv_zincore > 0 && !life_is_processing',5];
	};
	case "cocaine": {
		_obj_main addAction ["Process Cocaine",life_fnc_processAction,"cocaine",1.5,false,false,"",'life_inv_cocaine > 0 && !life_is_processing',5];
	};
	case "meth": {
		_obj_main addAction ["Mix Meth cocktail",life_fnc_processAction,"methcocktail",1.5,false,false,"",'life_inv_ephedra > 0 && life_inv_phos > 0 && life_inv_hydro > 0 && !life_is_processing',5];
		_obj_main addAction ["Cook Meth",life_fnc_processAction,"meth",1.5,false,false,"",'life_inv_methcocktail > 0 && !life_is_processing',5];
	};
	case "marijuana": {
		_obj_main addAction ["Process Marijuana",life_fnc_processAction,"marijuana",1.5,false,false,"",'life_inv_cannabis > 0 && !life_is_processing',5];
		_obj_main addAction ["Marijuana Processing Contract ($800)",life_fnc_buyLicense,"marijuana",1.5,false,false,"",'!license_civ_marijuana && playerSide isEqualTo civilian',5];
	};
	case "medmarijuana": {
		_obj_main addAction ["Process Marijuana",life_fnc_processAction,"marijuanam",1.5,false,false,"",'life_inv_cannabis > 0 && !life_is_processing && (SRV_governorData param [3, false])',5];
		_obj_main addAction ["Marijuana Processing Contract ($800)",life_fnc_buyLicense,"marijuana",1.5,false,false,"",'!license_civ_marijuana && playerSide isEqualTo civilian',5];
	};
	case "heroin": {
		_obj_main addAction ["Process Heroin",life_fnc_processAction,"heroin",1.5,false,false,"",'life_inv_heroinu > 0 && !life_is_processing',5];
	};
	case "oyster": {
		_obj_main addAction ["Cook Oysters",life_fnc_processAction,"oyster",1.5,false,false,"",'life_inv_oysteru > 0 && !life_is_processing',5];
		_obj_main addAction ["Fry Oysters",life_fnc_processAction,"oysterfry",1.5,false,false,"",'life_inv_oysterp > 0 && !life_is_processing',5];
	};
	case "oil": {
		_obj_main addAction ["Process Oil",life_fnc_processAction,"drilledoil",1.5,false,false,"",'life_inv_oilu > 0 && !life_is_processing',5];
		_obj_main addAction ["Oil Processing ($1,000)",life_fnc_buyLicense,"oil",1.5,false,false,"",'!license_civ_oil && playerSide isEqualTo civilian',5];
	};
	case "salt": {
		_obj_main addAction ["Process Salt",life_fnc_processAction,"salt",1.5,false,false,"",'life_inv_salt > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	};
	case "timber": {
		_obj_main addAction ["Mill Pine Timber",life_fnc_processAction,"timber",1.5,false,false,"",'life_inv_timber > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Mill Olive Timber",life_fnc_processAction,"timberl",1.5,false,false,"",'life_inv_timberl > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Mill Hardwood Timber",life_fnc_processAction,"timberh",1.5,false,false,"",'life_inv_timberh > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
		_obj_main addAction ["Mill Paper",life_fnc_processAction,"papers",1.5,false,false,"",'life_inv_plank > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	};
	case "purificationfactory": {
		_obj_main addAction ["Form Cocaine Bricks",life_fnc_processAction,"cokebrick",1.5,false,false,"",'life_inv_cocainep > 0 && !life_is_processing',5];
		_obj_main addAction ["Purify Meth",life_fnc_processAction,"bluemeth",1.5,false,false,"",'life_inv_meth > 0 && !life_is_processing',5];
		//_obj_main addAction ["Form LSD sheets",life_fnc_processAction,"lsd_1",1.5,false,false,"",'life_inv_lsd_0 > 0 && !life_is_processing',5];
		//_obj_main addAction["Process Scotch",life_fnc_processAction,"scotch3",0,false,true,"",' playerSide isEqualTo civilian && life_inv_scotch_2 > 0 && !life_is_processing'];
		//_obj_main addAction ["Form PCP sheets",life_fnc_processAction,"pcpp",1.5,false,false,"",'life_inv_pcp > 0 && !life_is_processing',5];
		_obj_main addAction ["Purify Pixie Dust",life_fnc_processAction,"ppixied",1.5,false,false,"",'life_inv_pixied > 0 && !life_is_processing',5];
		// _obj_main addAction ["Age Mead",life_fnc_processAction,"agedMead",1.5,false,false,"",'life_inv_mead > 0 && !life_is_processing',5];
		// _obj_main addAction ["Roll Cigars",life_fnc_processAction,"cigars",1.5,false,false,"",'life_inv_tobaccoD > 0 && !life_is_processing',5];
	};
	case "scotchHeatPump": { // this isn't an NPC but it fits here so i moved it here
		_obj_main addAction ["See Alcohol Recipes",{[0] call life_fnc_showRecipes},"",0,false,true,"",' !life_is_processing'];
		_obj_main addAction ["Process White Lightning",life_fnc_processAction,"moonshinep",0,false,true,"",' life_inv_moonshine > 0 && !life_is_processing'];
		_obj_main addAction ["Process Scotch",life_fnc_processAction,"scotch",0,false,true,"",' playerSide isEqualTo civilian && life_inv_water > 0 && life_inv_yeast > 0 && life_inv_barley > 0 && !life_is_processing'];
		_obj_main addAction ["Process Scotch",life_fnc_processAction,"scotchsalt",0,false,true,"",' playerSide isEqualTo civilian && life_inv_saltwater > 0 && life_inv_yeast > 0 && life_inv_barley > 0 && !life_is_processing'];
		_obj_main addAction ["Process Mead",life_fnc_processAction,"mead",0,false,true,"",' playerSide isEqualTo civilian && life_inv_water > 0 && life_inv_honeyComb > 0 && life_inv_barley > 0 && !life_is_processing'];

	};
	case "cotton": {
		_obj_main addAction ["Gin the Cotton",life_fnc_processAction,"cotton",1.5,false,false,"",'life_inv_cottonR > 0 && !life_is_processing',5];
	};
	case "cigar": {
		_obj_main addAction ["Roll the Cigars",life_fnc_processAction,"cigar",1.5,false,false,"",'life_inv_tobaccoD > 0 && !life_is_processing',5];
	};
	// case "pcp": {
	// 	_obj_main addAction ["Mix PCP Powder",life_fnc_processAction,"pcpu",1.5,false,false,"",'life_inv_henbane > 0 && life_inv_hydro > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process PCP Pills",life_fnc_processAction,"pcp",1.5,false,false,"",'life_inv_pcpu > 0 && !life_is_processing',5];
	// };
	// case "refinery": {
	// 	_obj_main addAction ["Process Rolled Iron",life_fnc_processAction,"riron",1.5,false,false,"",'life_inv_iron_r > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process Rolled Copper",life_fnc_processAction,"rcopper",1.5,false,false,"",'life_inv_copper_r > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process Bronze",life_fnc_processAction,"bronze",1.5,false,false,"",'life_inv_copper_r > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process Brass",life_fnc_processAction,"brass",1.5,false,false,"",'life_inv_copper_r > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process Steel",life_fnc_processAction,"steel",1.5,false,false,"",'life_inv_coal > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process Gunmetal",life_fnc_processAction,"gunmetal",1.5,false,false,"",'life_inv_steel > 0 && !life_is_processing',5];
	// };
	// case "illrefinery": {
	// 	_obj_main addAction ["Process Rolled Silver",life_fnc_processAction,"rsilver",1.5,false,false,"",'life_inv_silverpiece > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Process Rolled Gold",life_fnc_processAction,"rgold",1.5,false,false,"",'life_inv_doubloon > 0 && !life_is_processing',5];
	// };
	// case "fabricator": {
	// 	_obj_main addAction ["See Jewelry Recipes",{[1] call life_fnc_showRecipes},"",0,false,true,"",'!life_is_processing'];
	// 	_obj_main addAction ["See Furniture Recipes",{[2] call life_fnc_showRecipes},"",0,false,true,"",'!life_is_processing'];
	// 	_obj_main addAction ["Fabricate Rolex Watch",life_fnc_processAction,"cftjewelRolex",1.5,false,false,"",'life_inv_rgold > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Fabricate AP Watch",life_fnc_processAction,"cftjewelAP",1.5,false,false,"",'life_inv_rgold > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Fabricate Engagement Ring",life_fnc_processAction,"cftjewelRing",1.5,false,false,"",'life_inv_rgold > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Fabricate Cuban Necklace",life_fnc_processAction,"cftjewelBling",1.5,false,false,"",'life_inv_rgold > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Assemble Villains Chair",life_fnc_processAction,"deskChair",1.5,false,false,"",'life_inv_plankl > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Assemble Cruella's Bed",life_fnc_processAction,"bed",1.5,false,false,"",'life_inv_plankh > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Assemble Gaming Console",life_fnc_processAction,"cryptoConsole",1.5,false,false,"",'life_inv_cryptoGPU > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Assemble Rasberry Pi",life_fnc_processAction,"rasberry",1.5,false,false,"",'life_inv_cryptoCPU > 0 && !life_is_processing',5];

	// };	
	// case "furniture": {
	// 	_obj_main addAction ["See Furniture Recipes",{[2] call life_fnc_showRecipes},"",0,false,true,"",'!life_is_processing'];
	// 	_obj_main addAction ["Assemble Picnic Table",life_fnc_processAction,"table",1.5,false,false,"",'life_inv_plankl > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Assemble Dinner Chair",life_fnc_processAction,"chair",1.5,false,false,"",'life_inv_plankl > 0 && !life_is_processing',5];
	// 	_obj_main addAction ["Assemble Sofa",life_fnc_processAction,"sofa",1.5,false,false,"",'life_inv_plankh > 0 && !life_is_processing',5];
	// };	
	// case "honey": {
	// 	_obj_main addAction ["Make Honeycomb",life_fnc_processAction,"honeyComb",1.5,false,false,"",'life_inv_workerBee > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	// 	_obj_main addAction ["Skin dogs",life_fnc_processAction,"shepard",1.5,false,false,"",'life_inv_dog > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	// 	_obj_main addAction ["Skin goats",life_fnc_processAction,"wool",1.5,false,false,"",'life_inv_goat > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	// 	_obj_main addAction ["Skin sheep",life_fnc_processAction,"gwool",1.5,false,false,"",'life_inv_sheep > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	// };

	// case "tobacco": {
	// 	_obj_main addAction ["Dry Tobacco Leaves",life_fnc_processAction,"tobaccoD",1.5,false,false,"",'life_inv_tobacco > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	// 	_obj_main addAction ["Roll Cigarettes",life_fnc_processAction,"cigs",1.5,false,false,"",'life_inv_tobaccoD > 0 && !life_is_processing && playerSide isEqualTo civilian',5];
	// };

	// case "regBP": {
	// 	_obj_main addAction ["Make a regular blueprint",life_fnc_processAction,"regBP",1.5,false,false,"",'!life_is_processing',5];
	// };
	// case "intBP": {
	// 	_obj_main addAction ["Make an intermediate blueprint",life_fnc_processAction,"intBP",1.5,false,false,"",'!life_is_processing',5];
	// };
	// case "advBP": {
	// 	_obj_main addAction ["Make an advanced blueprint",life_fnc_processAction,"advBP",1.5,false,false,"",'!life_is_processing',5];
	// };
};
