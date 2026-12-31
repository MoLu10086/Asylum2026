//	File: fn_questsCfg.sqf
//	Author: Jesse "tkcjesse" & Mr. Slick & ObiWoki

params [
	["_mode", "", [""]],
	"_toFind"
];
if (_mode isEqualTo "") exitWith {};

// IDX 0 - SCALAR 	- Quest IDX - Unique (pay attention)
// IDX 1 - SIDE 	- What faction the quest is for
// IDX 2 - SCALAR 	- tutorialQuest(0), restartQuest(1), lifetimeQuest(2)
// IDX 3 - BOOLEAN 	- Multiple stage quest? true or false    !!!NOTE!!! This is only implemented for tutorial and restart quests. Should always be false whenever its a lifetime quest !!!NOTE!!!
// IDX 4 - BOOLEAN 	- Domination quest? true or false
// IDX 5 - SCALAR   - Time in seconds required in between procs of quest - Anti-Cheese system
// IDX 6 - SCALAR 	- Reward amount for quest - [Bloodmoney, Honor, Money] In example paying out honor = [0, 25555, 0]
// IDX 7 - ARRAY 	- Reward in virtual or physical items in a crate !!Pay Attention to array order!! [[["virtualItemName", "quantity"]], [["physicalItemName", quantity]]]) & [] for no reward
// IDX 8 - STRING 	- Name of quest
// IDX 9 - STRING 	- Requirements for completion of quest
// IDX 10 - STRING 	- Rewards for completion of quest

// PLEASE UPDATE THIS WHENEVER YOU ADD A QUEST
// ============ LAST USED ID: 1 ===========
private _quests = [];

	// example
	// [1,	civilian, 1, false, false, 0, [0, 0, 0], [], "tutorial", "markuptext", "awardtext"],

	// =======================
	// === TUTORIAL QUESTS ===
	// ===         1 - 100 ===

	// ======================
	// === RESTART QUESTS ===
	// ===      101 - 450 ===

// CIVILIAN EASY (RESERVED SPOTS 101 - 150)
private _easyCivQuests = [
	[101, civilian, 1, false, false, 0, [0, 0, 2500], [], "Speedster", "Blow a speed camera 10 times", "$2,500"],
	[102, civilian, 1, false, false, 0, [0, 0, 5000], [], "Pardon Me Officer?", "Get a pardon from the cops", "$5,000"],
	[103, civilian, 1, false, false, 0, [0, 0, 10000], [], "Im Dead!", "Get revived by an AFD paramedic ", "$10,000"],
	[104, civilian, 1, false, false, 0, [0, 0, 5000], [], "Blood For The Blood God", "Use 5 Blood bags on a person", "$5,000"],
	[105, civilian, 1, false, false, 0, [0, 0, 2500], [[], [["V_TacVest_brn", 1]]], "2nd Amendment", "Buy a weapon from gun store", "$2,500 and Tactical vest"],
	[106, civilian, 1, false, false, 0, [0, 0, 0], [[["marijuanam",1], ["canna_bong",1], ["canna_rig",1], ["canna_prejoint",1], ["canna_vape",1], ["canna_papers",1]], []], "Shake n bake", "Take a bong rip", "1 of each medical dispensary item"],
	[107, civilian, 1, false, false, 0, [0, 0, 5000], [], "Jr Life Saver", "Revive another player", "$5,000"],
	[108, civilian, 1, false, false, 0, [0, 0, 4500], [[["cocainep",1]], []], "Lines In The Bathroom", "Snort 2 lines of cocaine", "$4,500 and 1 cocaine"],
	[109, civilian, 1, false, false, 0, [0, 0, 5000], [[["diamondf",5]], []], "Diamonds Are A Girls Best Friend", "Sell 10 flawless diamonds", "$5,000 and 5 flawless diamonds"],
	[110, civilian, 1, false, false, 0, [0, 0, 6000], [[["diamondf",9]], []], "Cut Above The Rest", "Sell 25 Cut diamonds", "$6,000 and 9 flawless diamonds"],
	[111, civilian, 1, false, false, 0, [0, 0, 0], [[["rubber",3]], []], "Oil", "Sell 25 processed oil", "3 rubber"],
	[112, civilian, 1, true, false, 0, [0, 0, 15000], [], "Fizhies", "Collect and sell 5 fish with your bare hands", "$5,000"],
	[113, civilian, 1, false, false, 0, [0, 0, 9850], [], "Excaved", "Get a full inventory from excavation.", "$9,850"],
	[114, civilian, 1, false, false, 0, [0, 0, 4600], [], "Timber", "Chop down 25 tree's", "$4,600"],
	[115, civilian, 1, false, false, 0, [0, 0, 7500], [], "Speed Racer", "Complete any time trial", "$7,500"],
	[116, civilian, 1, false, false, 0, [0, 0, 3500], [], "Sky Diver", "Go Sky-Diving at the Tourism NPC", "$3,500"]
];
_quests append _easyCivQuests;

// CIVILIAN MEDIUM (RESERVED SPOTS 151 - 200)
private _mediumCivQuests = [
	[151, civilian, 1, false, false, 0, [0, 0, 7500], [], "I Am The Law", "Kill a cop", "$7,500"],
	[152, civilian, 1, false, false, 0, [0, 0, 10000], [], "Don't Judge Me", "Attend jury duty", "$10,000"],
	[153, civilian, 1, false, false, 0, [0, 0, 10000], [], "Shank'd", "Shank a fellow inmate", "$10,000"],
	[154, civilian, 1, false, false, 0, [0, 0, 9800], [], "Pocket Cash", "Rob a gas station", "$9,800"],
	[155, civilian, 1, false, false, 0, [0, 0, 6500], [], "GTA", "Lockpick a vehicle", "$6,500"],
	[156, civilian, 1, false, false, 0, [0, 0, 6500], [], "Cop Chop", "Chop a cop hatchback", "$12,500"],
	[157, civilian, 1, false, false, 0, [0, 0, 0], [[["canna_prejoint",5]], []], "420 Blaze It", "Smoke a pre-rolled joint", "5 pre-rolled joints"],
	[158, civilian, 1, false, false, 0, [0, 0, 0], [[["cocainep",5]], []], "Thats A Rush", "Snort a line of cocaine", "5 cocaine"],
	[159, civilian, 1, false, false, 0, [0, 0, 0], [[["heroinp",5]], []], "I Like Needles", "Use heroin", "5 heroin"],
	[160, civilian, 1, false, false, 0, [0, 0, 7900], [[["turtle",10]], [["arifle_sdar_F",1]]], "Plastic Straws", "Kill a sea turtle", "10 Turtle Meat, 1 Sdar and $7,900"],
	//[161, civilian, 1, false, false, 0, [0, 0, 0], [[["lsd_0",5]], []], "I Am An Addict", "Use lsd", "5 lsd"],
	[162, civilian, 1, false, false, 0, [0, 0, 15000], [], "The Clams Smell", "Sell 96 cooked oysters", "$15,000"],
	[163, civilian, 1, false, false, 0, [0, 0, 420], [[["barley",21]], []], "Le Funny Number", "Pick 69 Barley", "$420 and 21 barley"],
	[164, civilian, 1, false, false, 0, [0, 0, 12500], [[["arsonistkit",1]], []], "Burn Baby Burn!", "Light a house on fire", "$12,500 and 1 arsonistkit"],
	[165, civilian, 1, false, false, 0, [0, 0, 11000], [], "Cleaning Up The Streets", "Kill enemy gang member in gang war", "$11,000"]
];
_quests append _mediumCivQuests;

// CIVILIAN HARD (RESERVED SPOTS 201 - 230)
private _hardCivQuests = [
	[201, civilian, 1, false, false, 0, [0, 0, 14000], [], "Chop Chop", "Chop police hummingbird", "$14,000"],
	[202, civilian, 1, false, false, 0, [0, 0, 20000], [], "No Armor? No Power", "Chop a police ifrit", "$20,000"],
	[203, civilian, 1, false, false, 0, [0, 0, 19000], [], "No Law? No Order!", "Kill 10 APD officers", "$19,000"],
	[204, civilian, 1, false, false, 0, [0, 0, 15000], [], "Yoink", "Claim another players frit", "$15,000"],
	[205, civilian, 1, false, false, 0, [0, 0, 26000], [], "Chop a Orca", "Chop a civilian orca", "$26,000"],
	[206, civilian, 1, false, false, 0, [0, 0, 32000], [], "Chop a Civilian Ifrit", "Chop a civ frit ", "$32,000"],
	[207, civilian, 1, false, false, 0, [0, 0, 0], [[["phonebomb",1]], []], "World Burn", "Light 3 houses on fire", "1 Phone Bomb"],
	[208, civilian, 1, false, false, 0, [0, 0, 0], [[["meth",15]], []], "Meth Dealer", "Sell 90 Meth", "15 meth"],
	[209, civilian, 1, false, false, 0, [0, 0, 0], [[["uraniump",20]], []], "Uranium Dealer", "Sell 90 processed uranium", "20 Uranium"],
	[210, civilian, 1, false, false, 0, [0, 0, 0], [[["crankp",18]], []], "Crank Dealer", "Sell 90 crank", "18 Crank"],
	[211, civilian, 1, false, false, 0, [0, 0, 0], [[["scotch_3",16]], []], "Scotch Dealer", "Sell 90 25 year old scotch", "16 Scotch"],
	[212, civilian, 1, false, false, 0, [0, 0, 0], [[["moonshinep",20]], []], "Moonshine Dealer", "Sell 90 moonshine", "20 moonshine"],
	[213, civilian, 1, false, false, 300, [0, 0, 35000], [], "Drug Runner", "Complete 4 drug running missions", "$35,000"]
];
_quests append _hardCivQuests;

// CIVILIAN EXTRA HARD (RESERVED SPOTS 231 - 249)
private _extraHardQuests = [];
_quests append _extraHardQuests;

private _completionistQuest = [
	[250, civilian, 1, false, false, 600, [0, 0, 35000], [], "Completionist", "Activate this when you have completed all previous quests", "$35,000"]
];
_quests append _completionistQuest;

// MEDIC (RESERVED SPOTS 251- 350)
private _medicQuests = [
	[251, independent, 1, false, false, 120, [0, 0, 20000], [], "Defib Paramedic", "Revive 10 people", "$20,000"],
	[252, independent, 1, false, false, 150, [0, 0, 15000], [], "Adrenaline Boost", "Use 10 adrenaline Shots", "$15,000"],
	[253, independent, 1, false, false, 120, [0, 0, 30000], [], "Bloodbagger", "Use 10 bloodbags on others", "$30,000"],
	[254, independent, 1, false, false, 120, [0, 0, 35000], [], "Repair Man", "Repair 2 buildings", "$35,000"],
	[255, independent, 1, false, false, 0, [0, 0, 10000], [], "Singed Eyebrows", "Report for firefighting duty", "$10,000"],
	[256, independent, 1, false, false, 150, [0, 0, 1000], [], "F.A.K. Off", "Use 3 virtual FAKs", "$1,000"],
	[257, independent, 1, false, false, 0, [0, 0, 2500], [], "New Whip", "Buy any vehicle", "$2,500"]
];
_quests append _medicQuests;

// COP (RESERVED SPOTS 351 - 450)
private _copQuests = [
	[351, west, 1, false, false, 0, [0, 0, 24000], [], "The Warden", "Arrest 5 people", "$24,000"],
	[352, west, 1, false, false, 120, [0, 0, 10000], [], "Ticket Master", "Hand out 10 tickets", "$10,000"],
	[353, west, 1, false, false, 120, [0, 0, 12500], [], "Restrain Frenzy", "Restrain 10 criminals", "$12,500"],
	[354, west, 1, false, false, 60, [0, 0, 10000], [], "Tow Truck", "Impound 10 Vehicles", "$10,000"],
	[355, west, 1, false, false, 300, [0, 0, 5000], [], "Bigfoot Hunter", "Apply a tracker 3 times", "$5,000"],
	[356, west, 1, false, false, 0, [0, 0, 2500], [], "Pardon Me?", "Pardon 3 players", "$2,500"],
	[357, west, 1, false, false, 120, [0, 0, 5000], [], "APD Medic", "Revive 5 civs", "$5,000"],
	[358, west, 1, false, false, 120, [0, 0, 10000], [], "Bad Cop", "Search 10 criminals in a drug field", "$10,000"],
	[359, west, 1, false, false, 0, [0, 0, 5000], [], "Patrol Officer", "Spend 25,000 on land vehicles", "$5,000"],
	[360, west, 1, false, false, 120, [0, 0, 4500], [], "Bad Gamer", "Equip loadout 10 times", "$4,500"],
	[361, west, 1, false, false, 120, [0, 0, 4500], [], "Gear'd", "Re-gear 10 times", "$4,500"],
	[362, west, 1, false, false, 0, [0, 0, 7500], [], "Strip Searcher", "Disarm 2 civilians", "$7,500"],
	[363, west, 1, false, false, 0, [0, 0, 10000], [], "Big Bust", "Seize 50,000 worth of illegal items from vehicles", "$10,000"],
	[364, west, 1, false, false, 120, [0, 0, 3500], [], "Blood God", "Bloodbag yourself 5 times", "$3,500"],
	[365, west, 1, false, false, 240, [0, 0, 6500], [], "Battle Buddy", "Revive an APD officer 3 times", "$6,500"]
];
_quests append _copQuests;

// =======================
// === Lifetime QUESTS ===
// ===       451 - 950 ===

// CIVILIAN (RESERVED SPOTS 451 - 650)
private _civLifeQuests = [
	[451, civilian, 2, false, false, 180, [0, 0, 50000], [[["redgull",50]], []], "Red Gull Glugger", "Drink 5,000 Redgulls", "$50,000 + 50 redgulls"], //anti-cheese
	[452, civilian, 2, false, false, 300, [0, 0, 50000], [[["firstAidKit",42]], []], "FAK This", "Use 150 Virtual FAKS", "42 FAK kits + 25% chance to not consume virtual FAK on use."], //anti-cheese
	[453, civilian, 2, false, false, 300, [0, 0, 25000], [[], [["hgun_PDW2000_F", 5]]], "7-11 Maniac", "Rob a gas station 25 times", "$25,000 + 5 PDW's"],
	[454, civilian, 2, false, false, 120, [0, 0, 50000], [[], [["MiniGrenade", 2]]], "The Unrestrainer", "Lockpick 150 players from cop restraints", "$50,000 + 2 Flashbangs + 10% increased chance to lockpick a player out of cuffs."],
	[455, civilian, 2, false, false, 0, [0, 0, 75000], [[["giftAdmin",10]], []], "The Grinch", "Open 150 Admin Gifts", "$75,000 + 10 Admin Gifts"],
	[456, civilian, 2, false, false, 180, [0, 0, 10000], [], "Adrenaline Demon", "Use 150 Adrenaline Shots in combat", "$10,000 + 25% chance not consume Adrenaline Shot."],
	[457, civilian, 2, false, false, 0, [0, 0, 30000], [[["manflesh",5]], []], "Michael Myers", "Execute 250 people", "$30,000 + 5 organs + Ability to skin scalps with a Skinning Kinfe."],
	[458, civilian, 2, false, false, 60, [0, 0, 0], [[], [["launch_RPG7_F", 1],["RPG7_F", 1]]], "Field Medicine", "Defib 300 people", "1 RPG + 1 RPG Projectile + 15% increase to speed when using a defibrillator."],
	[459, civilian, 2, false, false, 60, [0, 0, 45000], [], "Locksmith", "Successfully lockpick 100 APD Vehicles", "$45,000 + 10% chance to lockpick any police vehicle."],
	[460, civilian, 2, false, false, 10, [0, 0, 0], [[["goldnugget",5]], []], "Dp Mission", "Complete 100 DP Missions", "5 Gold Nuggets"],
	[461, civilian, 2, false, false, 0, [0, 0, 150000], [], "High Value Miner", "Sell 2500 Flawless Diamonds", "$150,000"],
	[462, civilian, 2, false, false, 0, [0, 0, 150000], [], "Paul Bunyan", "Sell 1,000 Pine Timber", "$150,000"],
	[463, civilian, 2, false, false, 0, [0, 0, 250000], [], "Radioactive Man", "Sell 8,000 processed uranium", "$250,000"],
	//[464, civilian, 2, false, false, 0, [0, 0, 345000], [], "Los Pollos Hermanos", "Sell 7,500 Blue Meth", "$345,000"],
	[465, civilian, 2, false, false, 0, [0, 0, 245000], [], "Poppy Flower", "Sell 5,000 Heroin", "$245,000"],
	//[466, civilian, 2, false, false, 0, [0, 0, 345000], [], "Pablo Escobar", "Sell 6,500 Coke Bricks", "$345,000"],
	//[467, civilian, 2, false, false, 0, [0, 0, 105000], [], "Snoop Doggy OG", "Sell 5,000 Golden Wax", "$105,000"],
	[468, civilian, 2, false, false, 120, [0, 0, 0], [], "Transfusion Delusion", "Use a Blood Bag 300 times on yourself.", "15% faster blood bag usage and perform transfusions on self while prone."], //anti-cheese
	[469, civilian, 2, false, false, 120, [0, 0, 0], [], "Transfusion Delusion Pt 2", "Use a Blood Bag 300 times on others.", "Perform transfusion while prone on others."], //anti-cheese
	[470, civilian, 2, false, false, 300, [0, 15000, 0], [], "The Dropper", "Drop 300 Bounties", "15,000 Honor + Drop a players bounty every 4 minutes."],
	[471, civilian, 2, false, false, 0, [0, 5000, 0], [], "The Punisher", "Earn 100,000 Honor", "5,000 Honor + Ability to lethal with P07 pistols."],
	[472, civilian, 2, false, false, 0, [0, 5000, 0], [], "Vigilante Flash", "Arrest bounty 100 targets", "5,000 Honor + Send your bounty to jail 10% faster."],
	[473, civilian, 2, false, false, 0, [0, 10000, 0], [], "Crusader", "Arrest bounty 50 targets", "10,000 Honor"],
	[474, civilian, 2, false, false, 0, [0, 10000, 0], [[],[["arifle_MXM_khk_F", 2], ["30Rnd_65x39_caseless_mag", 10]]], "Master Blacksmith", "10,000 Honor + Spend $1,000,000 at Skiptracer weapon shop.", "2 Green MXM's + 10x 30rnd Magazines"],
	[475, civilian, 2, false, false, 0, [50000, 0, 185000], [[["speedbomb",1],["giftAdmin",3]], [["LMG_Mk200_F",2], ["200Rnd_65x39_cased_Box",5]]], "No Kneepads", "Kill 150 police members that are SGT+.", "$185,000 + 50,000 Blood Money + 1 Speedbomb + 3 Admin Gifts + 2 MK200s with 5 Magazines"],
	[476, civilian, 2, false, false, 0, [0, 0, 40000], [[], [["LMG_03_F",2], ["200Rnd_556x45_Box_F",5]]], "APD Mald Generator", "Kill 25 police Captains.", "$40,000 + 2 LIM's with 5 Magazines + Diabolical Achievement unlocked"],
	[477, civilian, 2, false, false, 0, [0, 0, 150000], [[],[["srifle_DMR_03_khaki_F", 3]]], "Pig Sniper", "Headshot 150 police officers.", "$150,000 + 3 MK-1 rifles"],
	[478, civilian, 2, false, false, 0, [0, 0, 150000], [[], [["LMG_Zafir_F",1], ["150Rnd_762x54_Box",3]]], "Anti-SWAT", "Kill 100 active SWAT members.", "$150,000 + 1 Zafir with 3 magazines"],
	[479, civilian, 2, false, false, 0, [0, 0, 0], [[],[["srifle_DMR_03_khaki_F", 10]]], "Deerstand Defender", "Kill 200 APD Officers while in a Federal Reserve deerstand.", "10 MK-1's + Deerstand Defender title unlocked"],
	[480, civilian, 2, false, false, 0, [50000, 0, 100000], [[], [["arifle_RPK12_lush_F",2], ["75Rnd_762x39_Mag_F",5]]], "Making Bank", "Kill 200 Officers at an active Bank.", "$100,000 + 50,000 Blood Money + 2 RPK with 5 Magazines + Menace Achievement unlocked"], // RPK only for domination?
	[481, civilian, 2, false, false, 0, [50000, 0, 50000], [[], [["RPG7_F", 2]]], "RIP", "Kill 50 officers inside Ifrit/Strider/Hunter", "$50,000 + 50,000 Blood Money + 2 RPG Shells"],
	[482, civilian, 2, false, false, 0, [0, 0, 230000], [[["phonebomb", 1]], [["V_HarnessOGL_brn", 1]]], "APD's Most Hated", "Kill 1,000 APD Officers.", "$230,000 + 1 Phone Bomb + 1 Suicide Vest + Obliterator Achievement"],
	[483, civilian, 2, false, false, 60, [0, 0, 115000], [[], [["U_B_FullGhillie_ard", 5], ["arifle_AK12_F", 10]]], "Ghillie in the mist", "Kill 200 people while wearing a Ghillie Suit", "$115,000 + 5 Ghillie Suits + 10 AK-12's + Ghillie In Mist Title"],
	[484, civilian, 2, false, false, 0, [150000, 0, 0], [], "Gang Hitman", "Kill 150 Rival Gang members", "150,000 Blood Money"],
	[485, civilian, 2, false, false, 60, [60000, 0, 0], [], "Nope!", "Kill 100 Bounty Hunters who have your bounty active", "60,000 Blood Money"],
	[486, civilian, 2, false, false, 60, [150000, 0, 105000], [[["vammo",10]],[]], "Rambo", "Kill 300 players with an armed vehicle", "$105,000 + 150,000 Blood Money + 10 Vehicle Reloads + 50% off garage fee's at Rebel Outposts + Title"],
	[487, civilian, 2, false, false, 60, [0, 0, 99000], [[["speedbomb",2]], []], "Ripper", "Kill 50 civilians seated in Ifrits", "99,000 Blood Money + 2 Speed Bombs"],
	[488, civilian, 2, false, false, 60, [0, 0, 120000], [], "Bounty HuntDEAD", "Kill 250 Bounty Hunters", "$120,000"],
	[489, civilian, 2, false, false, 0, [0, 0, 45000], [], "Career Racer", "Complete Any Time Trial 125 times", "$45,000"],
    [490, civilian, 2, false, false, 0, [0, 0, 0], [], "Black Market (Air)", "Craft 100 Aircraft (Excluding M900 and MH-9 Hummingbird)", "All crafted aircraft cash requirements are reduced by 10%."],
    [491, civilian, 2, false, false, 0, [0, 0, 0], [], "Black Market (Armor)", "Craft 150 Armored Vehicles at the Black Market (Ifirt/Hunter)", "All crafted armor material requirements are reduced by 10%."],
    [492, civilian, 2, false, false, 0, [0, 0, 0], [[], [["srifle_DMR_03_woodland_F", 5]]], "Black Market (7.62)", "Craft 250 7.62mm rifles at the Black Market.", "5x MK-1 + All crafted firearms require 10% less materials to craft"],
    [493, civilian, 2, false, false, 300, [0, 0, 100000], [], "Turf Terrorist", "Capture the turf flag for your gang 100 times", "$100,000 + Turf Terrorist Title"],
    [494, civilian, 2, false, false, 0, [0, 0, 35000], [], "Premium Plates", "Press 1000 Plates", "$35,000 + Plates Reduce Prison Time 20% More"],
    [495, civilian, 2, false, false, 0, [0, 0, 10000], [], "Free Shamu", "Chop 25 Orca's", "Shamu Title + 10,000 cash"],
    [496, civilian, 2, false, false, 0, [0, 0, 0], [[], [["RPG7_F", 2]]], "Tax Man", "Pay $500,000 In Property Tax", "Tax Man Title + 2 RPGs"],
	[497, civilian, 2, false, false, 0, [0, 0, 0], [], "Pablos Go-To", "Complete 15 drug runners under 15m", "Racing Caesar for drug runner missions"],
	[498, civilian, 2, false, false, 0, [0, 0, 15000], [], "Vehicle Procurer 1", "Complete 25 Vehicle Deliveries", "Offroads for deliveries and a higher payout"],
	[499, civilian, 2, false, false, 0, [0, 0, 25000], [], "Vehicle Procurer 2", "Complete 35 Vehicle Deliveries", "Box trucks for deliveries and a higher payout"],
	[500, civilian, 2, false, false, 0, [0, 0, 35000], [], "Vehicle Procurer 3", "Complete 50 Vehicle Deliveries", "HMMT Fuel for deliveries and a higher payout"],
	[501, civilian, 2, false, false, 0, [0, 0, 45000], [], "Vehicle Procurer 4", "Complete 100 Vehicle Deliveries", "HMMT Box for deliveries and a higher payout"],
	[502, civilian, 2, false, false, 0, [0, 0, 55000], [], "Vehicle Procurer 5", "Complete 150 Vehicle Deliveries", "Zamak Fuel for deliveries and a higher payout"],
	[503, civilian, 2, false, false, 0, [0, 0, 65000], [], "Vehicle Procurer 6", "Complete 250 Vehicle Deliveries", "Tempest Flatbed for deliveries and a higher payout"]

];
_quests append _civLifeQuests;

// Cop (RESERVED SPOTS 651 - 800)
private _copLifeQuests = [
	[651, west, 2, false, false, 0, [0, 0, 70000], [], "Sherlock Holmes", "Arrest the APB", "$70,000"],
	[652, west, 2, false, false, 0, [0, 0, 125000], [], "The Snitch", "Seize $2,500,000 worth of illegal items from vehicles", "$125,000"],
	[653, west, 2, false, false, 150, [0, 0, 225000], [], "Robo Cop", "Give $5,000,000 worth of tickets", "$225,000"],
	[654, west, 2, false, false, 120, [0, 0, 20000], [], "Homer Simpson", "Eat 300 Donuts", "$20,000"],
	[655, west, 2, false, false, 0, [0, 0, 150000], [], "HVT'd", "Arrest 25 players whom had a bounty above $150,000", "$150,000"],
	[656, west, 2, false, false, 0, [0, 0, 100000], [], "Personal Vehicle", "Buy $1,000,000 worth of hatchback sports", "$100,000"],
	[657, west, 2, false, false, 0, [0, 0, 250000], [], "Top Gun", "Buy $2,500,000 worth of aircraft", "$250,000"],
	[658, west, 2, false, false, 0, [0, 0, 335000], [], "Up-Armored", "Buy $5,000,000 worth of armor", "$335,000"],
	[659, west, 2, false, false, 0, [0, 0, 50000], [], "Alcatraz Guard", "Stop prison 3 times via laptop", "$50,000"],
	[660, west, 2, false, false, 120, [0, 0, 45000], [], "Blood Drive", "Use 250 Bloodbags on others", "$45,000"], //anti-cheese
	[661, west, 2, false, false, 120, [0, 0, 60000], [], "Blood bank", "Use 500 Bloodbags on others", "$60,000 + perform transfusions on others while prone."], //anti-cheese
	[662, west, 2, false, false, 60, [0, 0, 75000], [[], [["MiniGrenade", 2]]],"SWAT Officer", "Report for SWAT duty 150 Times", "$75,000 + 2 Flashbangs"]

];
_quests append _copLifeQuests;

// Medic (RESERVED SPOTS 801 - 950)
private _medicLifeQuests = [
	[801, independent, 2, false, false, 120, [0, 0, 260000], [], "No Life", "Revive 500 players", "$260,000"],
	[802, independent, 2, false, false, 120, [0, 0, 45000], [], "Blood Drive", "Use 250 Bloodbags on others", "$45,000 + 10% faster blood bag usage and perform transfusions on self while prone."], //anti-cheese
	[803, independent, 2, false, false, 120, [0, 0, 60000], [], "Blood bank", "Use 500 Bloodbags on others", "$60,000 + perform transfusions on others while prone."], //anti-cheese
	[804, independent, 2, false, false, 120, [0, 0, 100000], [], "Frequent Flyer", "Use 271 Adrenaline Shots", "$100,000 + 50% chance of Adrenaline Shots not being consumed upon use."], //anti-cheese
	[805, independent, 2, false, false, 120, [0, 0, 30000], [], "Cleanup Crew", "Remove wreck 50 times", "$30,000 + $500 per wreck removed."], //anti-cheese
	[806, independent, 2, false, false, 120, [0, 0, 25000], [], "Combat Medic", "Pull out 250 Aircraft", "$25,000"], //anti-cheese
	[807, independent, 2, false, false, 120, [0, 0, 150000], [], "Bob The Builder", "Repair 100 Houses", "$150,000"],
	[808, independent, 2, false, false, 0, [0, 0, 50000], [], "Driver", "Buy 1,000,000 Worth of vehicles", "$50,000"],
	[809, independent, 2, false, false, 0, [0, 0, 100000], [], "Persistent Pilot", "Buy 2,000,000 Worth of aircraft", "$100,000"],
	[810, independent, 2, false, false, 0, [0, 0, 250000], [], "FDNY", "Report for firefighting duty 500 Times", "$250,000"]
];
_quests append _medicLifeQuests;

	// Hidden quests (RESERVED SPOTS 1000 - 1050)
private _hiddenQuests = [
	[1000, civilian, 2, false, false, 600, [0, 0, 0], [], "DevOPS", "Kill a Developer 5 Times", "'Develop some skill' title"],
	[1001, civilian, 2, false, false, 600, [0, 0, 0], [[["giftAdmin",1]], []], "BADmin", "Kill an Admin 25 Times", "1 Admin Gift"]
];
_quests append _hiddenQuests;

// IDX 0 - SCALAR - Quest IDX - Refers to associated quests
// IDX 1 - 2D array - Requirements for quest complete used for (fn_handleQuest)
private _questRequirements = [];
// action:
//		action
//		process
//		buy
//		sell
//		collect
//		chop

// [1, [["collect", "cocaine", 150], ["process", "cocainep", 150], ["sell", "cocainep", 150]]],
// [1, [["chop", "car", 4]]],

// CIVILIAN EASY (RESERVED SPOTS 101 - 150)
private _civEasyReq = [
	[101, [["action", "runspeedcam", 10]]],
	[102, [["action", "getpardonbycop", 1]]],
	[103, [["revived", "bymedic", 1]]],
	[104, [["action", "bloodbagothers", 5]]],
	[105, [["buy", "gunstoregun", 1]]],
	[106, [["action", "bongrip", 1]]],
	[107, [["revived", "player", 1]]],
	[108, [["use", "cocainep", 2]]],
	[109, [["sell", "diamondf", 10]]],
	[110, [["sell", "diamondc", 25]]],
	[111, [["sell", "oilp", 25]]],
	[112, [["collect", "fish", 5], ["sell", "fish", 5]]],
	[113, [["action", "excavatorfull", 1]]],
	[114, [["action", "choptree", 25]]],
	[115, [["action", "dotimetrial", 1]]],
	[116, [["action", "skydive", 1]]]
];
_questRequirements append _civEasyReq;

// CIVILIAN MEDIUM (RESERVED SPOTS 151 - 200)
private _civMedReq = [
	[151, [["kill", "cop", 1]]],
	[152, [["action", "attendjuryduty", 1]]],
	[153, [["action", "shank", 1]]],
	[154, [["action", "robgasstation", 1]]],
	[155, [["action", "lockpickvehicle", 1]]],
	[156, [["chop", "cophatchback", 1]]],
	[157, [["action", "smokeprerolledjoint", 1]]],
	[158, [["use", "cocainep", 1]]],
	[159, [["use", "heroinp", 1]]],
	[160, [["kill", "turtle", 1]]],
	//[161, [["use", "lsd", 1]]],
	[162, [["sell", "oysterp", 96]]],
	[163, [["collect", "barley", 69]]],
	[164, [["action", "commitarson", 1]]],
	[165, [["kill", "warredgang", 1]]]
];
_questRequirements append _civMedReq;

// CIVILIAN HARD (RESERVED SPOTS 201 - 230)
private _civHardReq = [
	[201, [["chop", "cophummingbird", 1]]],
	[202, [["chop", "copifrit", 1]]],
	[203, [["kill", "cop", 10]]],
	[204, [["claim", "ifrit", 1]]],
	[205, [["chop", "civorca", 1]]],
	[206, [["chop", "civifrit", 1]]],
	[207, [["action", "commitarson", 3]]],
	[208, [["sell", "meth", 90]]],
	[209, [["sell", "uraniump", 90]]],
	[210, [["sell", "crankp", 90]]],
	[211, [["sell", "scotch_3", 90]]],
	[212, [["sell", "moonshinep", 90]]],
	[213, [["action", "completedrugrunner", 4]]]
];
_questRequirements append _civHardReq;

// CIVILIAN COMPLETIONIST (RESERVED SPOTS 250)
private _civCompletionistReq = [
	[250, [["action", "completeallcivilianrestartquests", 1]]]
];
_questRequirements append _civCompletionistReq;

// MEDIC (RESERVED SPOTS 251- 350)
private _medicReq = [
	[251, [["revived", "player", 10]]],
	[252, [["action", "adrenaline", 10]]],
	[253, [["action", "bloodbagothers", 10]]],
	[254, [["action", "repairhouse", 2]]],
	[255, [["action", "reportfirefighter", 1]]],
	[256, [["use", "fak", 3]]],
	[257, [["buy", "vehicle", 1]]]
];
_questRequirements append _medicReq;

// COP (RESERVED SPOTS 351 - 450)
private _copReq = [
	[351, [["action", "arrest", 5]]],
	[352, [["action", "ticket", 10]]],
	[353, [["action", "restrain", 10]]],
	[354, [["action", "impound", 10]]],
	[355, [["action", "applytracker", 3]]],
	[356, [["action", "pardon", 3]]],
	[357, [["revived", "civilian", 5]]],
	[358, [["action", "searchdrugfield", 10]]],
	[359, [["buy", "invehiclevalue", 25000]]],
	[360, [["action", "equiploadout", 10]]],
	[361, [["action", "regear", 10]]],
	[362, [["action", "disarm", 2]]],
	[363, [["action", "seizevehiclevalue", 50000]]],
	[364, [["action", "bloodbagself", 5]]],
	[365, [["revived", "cop", 3]]]
];
_questRequirements append _copReq;


// =======================
// === Lifetime QUESTS ===
// ===       451 - 950 ===

// CIVILIAN (RESERVED SPOTS 451 - 650)
private _lifeCivReq = [
	[451, [["use", "redgull", 5000]]],
	[452, [["use", "fak", 150]]],
	[453, [["action", "robstore", 25]]],
	[454, [["action", "lockpickplayer", 150]]],
	[455, [["use", "admingift", 150]]],
	[456, [["action", "adrenaline", 150]]],
	[457, [["action", "execute", 250]]],
	[458, [["revived", "player", 300]]],
	[459, [["action", "lockpickcopvehicle", 100]]],
	[460, [["action", "dpmission", 100]]],
	[461, [["sell", "diamondf", 2500]]],
	[462, [["sell", "timber", 1000]]],
	[463, [["sell", "uraniump", 8000]]],
	//[464, [["sell", "bluemeth", 7500]]],
	[465, [["sell", "heroinp", 5000]]],
	//[466, [["sell", "cokebrick", 6500]]],
	//[467, [["sell", "canna_dab", 5000]]],
	[468, [["action", "bloodbagself", 300]]],
	[469, [["action", "bloodbagothers", 300]]],
	[470, [["action", "dropbounty", 300]]],
	[471, [["action", "honor", 100000]]],
	[472, [["action", "bountyarrest", 100]]],
	[473, [["action", "bountyarrest", 50]]],
	[474, [["action", "skiptracerspend", 1000000]]],
	[475, [["kill", "sgtpluskill", 150]]],
	[476, [["kill", "captainkill", 25]]],
	[477, [["kill", "copheadshot", 150]]],
	[478, [["kill", "swatkill", 100]]],
	[479, [["kill", "copdeerstand", 200]]],
	[480, [["kill", "copbankkill", 200]]],
	[481, [["kill", "coparmorkill", 50]]],
	[482, [["kill", "cop", 1000]]],
	[483, [["kill", "ghillekill", 200]]],
	[484, [["kill", "warredgang", 150]]],
	[485, [["kill", "hasmybounty", 100]]],
	[486, [["kill", "armedvehicle", 300]]],
	[487, [["kill", "civifritkill", 50]]],
	[488, [["kill", "bhkill", 250]]],
	[489, [["action", "dotimetrial", 125]]],
	[490, [["craft", "air", 100]]],
	[491, [["craft", "armor", 150]]],
	[492, [["craft", "762guns", 250]]],
	[493, [["action", "capturf", 100]]],
	[494, [["process", "plates", 1000]]],
	[495, [["chop", "orcalifetime", 25]]],
	[496, [["buy", "housetax", 500000]]],
	[497, [["action", "lowdrugrunner", 15]]],
	[498, [["action", "vehicleDelivery", 25]]],
	[499, [["action", "vehicleDelivery", 35]]],
	[500, [["action", "vehicleDelivery", 50]]],
	[501, [["action", "vehicleDelivery", 100]]],
	[502, [["action", "vehicleDelivery", 150]]],
	[503, [["action", "vehicleDelivery", 250]]]

];
_questRequirements append _lifeCivReq;

// Cop (RESERVED SPOTS 651 - 800)
private _lifeCopReq = [
	[651, [["action", "arrestapb", 1]]],
	[652, [["action", "seizevehiclevalue", 2500000]]],
	[653, [["action", "giveticketvalue", 5000000]]],
	[654, [["use", "donuts", 300]]],
	[655, [["action", "arresthvt", 25]]],
	[656, [["buy", "inhatchbackvalue", 1000000]]],
	[657, [["buy", "inaircraftvalue", 2500000]]],
	[658, [["buy", "inarmorvalue", 5000000]]],
	[659, [["action", "stopprison", 3]]],
	[660, [["action", "bloodbagothers", 250]]],
	[661, [["action", "bloodbagothers", 500]]],
	[662, [["action", "reportswat", 150]]]
	// [663, [["action", "copPrestige", 1]]],
	// [664, [["action", "copPrestige", 2]]],
	// [665, [["action", "copPrestige", 3]]],
	// [667, [["action", "copPrestigeComp", 1]]]


];
_questRequirements append _lifeCopReq;

// Medic (RESERVED SPOTS 801 - 950)
private _lifeMedReq = [
	[801, [["revived", "player", 500]]],
	[802, [["action", "bloodbagothers", 250]]],
	[803, [["action", "bloodbagothers", 500]]],
	[804, [["action", "adrenaline", 271]]],
	[805, [["action", "removewreck", 50]]],
	[806, [["action", "garagepullaircraft", 250]]],
	[807, [["action", "repairhouse", 100]]],
	[808, [["buy", "invehiclevalue", 1000000]]],
	[809, [["buy", "inaircraftvalue", 2000000]]],
	[810, [["action", "reportfirefighter", 500]]]
];
_questRequirements append _lifeMedReq;

// Hidden quests (RESERVED SPOTS 1000 - INFINITY)
private _lifeHideReq = [
	[1000, [["kill", "developer", 5]]],
	[1001, [["kill", "admin", 25]]]
];
_questRequirements append _lifeHideReq;

private "_returnValue";
switch (_mode) do {
	// quest related stuff
	case "getQuestArray": {_returnValue = _quests;};
	case "getAllQuestIDs": {
		_returnValue = [];
		{
			_returnValue pushBack (_x select 0);
		} forEach _quests;
	};
	case "getQuestRowByID": {
		_returnValue = _quests param [_quests findIf {_toFind isEqualTo (_x select 0)}, []];
	};

	// requirement related stuff
	case "getQuestRequirementArray": {_returnValue = _questRequirements;};
	case "getRequirementsByID": {
		private _row = _questRequirements param [_questRequirements findIf {_toFind isEqualTo (_x select 0)}, []];
		_returnValue = _row select 1;
	};
	case "getQuestRequirementItemsByID": {
		private _row = _quests findIf {_toFind isEqualTo (_x select 0)};
		private _reqs = (_questRequirements select _row) select 1;
		_returnValue = [];
		{
			_returnValue pushBackUnique (_x select 1);
		} forEach _reqs;
	};
	case "getLifetimeQuestIDsByRequirements": {
		private _lifetimeQuests = _quests select {(_x param [2]) == 2 && (_x param [3]) == false};
		private _lifetimeQuestIDS = [];

		{
			_lifetimeQuestIDS pushBackUnique (_x select 0);
		} forEach _lifetimeQuests;

		_lifetimeQuests = _questRequirements select {_x param [0] in _lifetimeQuestIDS && (((_x param [1]) select 0) select 0) == (_toFind select 0) && (((_x param [1]) select 0) select 1) == (_toFind select 1)};

		_returnValue = [];
		{
			_returnValue pushBackUnique (_x select 0);
		} forEach _lifetimeQuests;

	};
	case "getRandomRestartQuests" : {
		private _side = _toFind;
		private _questIds = [];

		{
			_questIds pushBackUnique (_x select 0);
		} forEach (_quests select {(_x param [1]) == _side && (_x param [2]) == 1});

		_questIds deleteAt (_questIds find 250);

		_returnValue = [];
		for "_i" from 0 to 1 step 0 do {
			if (_questIds isEqualTo []) exitWith {};
			if (count _returnValue >= 8) exitWith {};
			_randomId = selectRandom _questIds;
			_returnValue pushBackUnique _randomId;
		};
	};
};

_returnValue;
