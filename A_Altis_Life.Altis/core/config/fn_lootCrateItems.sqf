// File: fn_lootCrateItems.sqf
// Author: Paratus
// Description: List of items inside loot crates.
//
// Consolidated into 3 legacy crates (all 17 legacy crate pools merged by item type).
// Original item IDs are preserved so previously-unlocked rewards remain valid.

params [
	["_type", 0, [0]]
];

// Crate ID, Display Name
switch (_type) do {

	// Legacy Clothing Skins
	case 1: {
		[
			[ // Common
				[31, "Blue Assault Pack"],
				[32, "Green Assault Pack"],
				[33, "Orange Assault Pack"],
				[34, "Red Assault Pack"],
				[35, "Purple Assault Pack"],
				[132, "Granit - Asydidas (Tan/Black)"],
				[133, "Granit - Asydidas (Camo/Tan)"],
				[134, "Granit - Asydidas (White/Camo)"],
				[135, "Granit - Graffiti "]
			],

			[ // Rare
				[5, "Hiker's Pack"],
				[6, "Combat Helmet"],
				[7, "Snake Helmet"],
				[14, "Tropic Fatigues"],
				[15, "Compact NVGs"],
				[36, "Dark Water Wetsuit"],
				[118, "Worship Backpack"],
				[119, "Toxic Backpack"],
				[136, "Granit - Asydidas (Green/Black)"],
				[137, "Granit - Asydidas (Orange/Black)"],
				[138, "Granit - Electric"]
			],

			[ // Limited
				[8, "CSAT Fatigues"],
				[9, "CSAT Coveralls"],
				[49, "Dark Camo CSAT Coveralls"],
				[82, "Pink Camo CSAT Coveralls"],
				[83, "Purple Camo CSAT Coveralls"],
				[84, "Red Camo CSAT Coveralls"],
				[92, "Orange Camo CSAT Coveralls"],
				[93, "Green Camo CSAT Coveralls"],
				[94, "Blue Camo CSAT Coveralls"],
				[120, "Worship CSAT Coveralls"],
				[121, "Toxic CSAT Coveralls"],
				[139, "Granit - Toxic"],
				[140, "Granit - Off-White"],
				[149, "Granit - God of War"]
			]
		]
	};

	// Legacy Vehicle Horns
	case 2: {
		[
			[ // Common
				[50, "Roadrunner"],
				[51, "Slow Bruh"],
				[52, "Ooof"],
				[58, "Chainsaw"],
				[59, "Free Real-estate"],
				[60, "Noot Noot"],
				[104, "God Please No"],
				[105, "Dense Mother F@#ker"],
				[106, "Say No To Drugs"]
			],

			[ // Rare
				[53, "Tractor Sound"],
				[54, "Ship Horn"],
				[55, "The Magic School Bus"],
				[61, "Train Horn"],
				[62, "Michael Myers"],
				[63, "Tactical Nuke"],
				[107, "Really Wanna Do This"],
				[108, "The Hell Said That"],
				[109, "Send You To Jesus"],
				[145, "Horn - We are LEAVING"]
			],

			[ // Limited
				[56, "Ludacris"],
				[57, "Discord"],
				[64, "Leroy Jenkins"],
				[65, "TS3 Poke"],
				[110, "WOOO! I Love Asylum!"],
				[111, "Emotional Damage"]
			]
		]
	};

	// Legacy Vehicle Skins
	case 3: {
		[
			[ // Common
				[19, "Blue Ifrit"],
				[20, "Green Ifrit"],
				[21, "Orange Ifrit"],
				[22, "Red Ifrit"],
				[23, "Violet Ifrit"],
				[24, "White Ifrit"],
				[25, "Yellow Ifrit"],
				[123, "Hatch - Sport V2 #1"],
				[124, "Hatch - Sport V2 #2"],
				[125, "Hatch - Sport V2 #3"],
				[126, "Orca - Graffiti"],
				[144, "Box Truck - Bier"]
			],

			[ // Rare
				[13, "Pirate Orca"],
				[26, "Prime Hunter"],
				[27, "Molten Ifrit"],
				[28, "Smoking Bandit Sport"],
				[37, "Hoonigan RS Sport"],
				[38, "Red Gull Sport"],
				[45, "Active Pursuit Hatchback"],
				[46, "Altis Ice Cream Boxer"],
				[47, "Vandalized Orca"],
				[70, "Spacebound"],
				[71, "Night Rider"],
				[72, "Toxic"],
				[79, "Pink Camo Ifrit"],
				[80, "Purple Camo Ifrit"],
				[81, "Red Camo Ifrit"],
				[89, "Orange Camo Ifrit"],
				[90, "Green Camo Ifrit"],
				[91, "Blue Camo Ifrit"],
				[99, "Beam Hatchback"],
				[100, "ETA Ifrit"],
				[101, "Worship Orca"],
				[116, "Molecule Orca"],
				[117, "Retro Ifrit"],
				[127, "Hatch - Dragon"],
				[128, "Ifrit - Toxic"],
				[129, "Ifrit - Black Ice"],
				[146, "Hunter - Banana"],
				[147, "Ifrit - Muerte"],
				[148, "Hatchback (Sport) - PHONK"],
				[156, "Hatchback - Red electric"],
				[157, "Orca - Cyber"],
				[158, "Qilin - Gold tron"]
			],

			[ // Limited
				[16, "Assimov Ifrit"],
				[17, "Wartorn Ifrit"],
				[18, "Pirate Ifrit"],
				[29, "General Lee Sport"],
				[30, "Coast Guard Orca"],
				[39, "Hyper Beast Ifrit"],
				[40, "Rediimov Orca"],
				[48, "Water Elemental Ifrit"],
				[73, "Frontside Misty"],
				[74, "Molten"],
				[102, "Frost Orca"],
				[103, "Raven Ifrit"],
				[122, "Keyboard Warrior Ifrit"],
				[130, "Orca - Hyper Beast"],
				[131, "Ifrit - Off-White"],
				[151, "Orca - Murica'"],
				[159, "Hunter - Sherrif"],
				[160, "Ifrit - Cyber"]
			]
		]
	};

	default { [[], [], []] };
};
