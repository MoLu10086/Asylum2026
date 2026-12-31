// File: fn_titleCfg.sqf
// Description: Every unlockable title, the side it belongs to and the code that decides whether it is earned.
// Author: Jesse "tkcjesse"
params [
	["_mode", -1, [0]],
	"_val"
];

if (!(_mode isEqualTo 4) && ((count asyv_statTotals) isEqualTo 0)) exitWith {["We could not get your player stats to populate your titles.", "basic"] spawn life_fnc_handleMessage; closeDialog 0;};
if (_mode isEqualTo 4) then {
	//asyv_statTotals = [];
	//for "_i" from 0 to 144 step 1 do {asyv_statTotals pushBack 0;};
};

// [Title ID, Title Display Name, Faction Side, Description, Show Description prior to unlock, eval code]

private _copKills = ["cop_kills"] call life_fnc_getStatValue;
// [Title ID, Title Display Name, Faction Side, Description, Show Description prior to unlock, eval code, progress]
// progress: [stat, target] pairs for the phone's progress bar. Display only - element 5 is what unlocks. [] where there is nothing to count.

private _titles = [
	[0, "Pig Farmer", [civilian], "Kill 1,000 Cops", true, (_copKills >= 1000), [["cop_kills", 1000]]],
	[1, "BluFor Butcher", [civilian], "Kill 500 Cops", true, (_copKills >= 500), [["cop_kills", 500]]],
	[2, "Freedom Fighter", [civilian], "Kill 250 Cops", true, (_copKills >= 250), [["cop_kills", 250]]],
	[3, "Guardian Angel", [civilian], "Use a defibrillator 1,000 times", true, (["defib"] call life_fnc_getStatValue >= 1000), [["defib", 1000]]],
	[4, "Life Saver", [civilian], "Use a defibrillator 500 times", true, (["defib"] call life_fnc_getStatValue >= 500), [["defib", 500]]],
	[5, "Kleptomaniac", [civilian], "Successfully lockpick 1,000 vehicles", true, (["lockpick_suc"] call life_fnc_getStatValue >= 1000), [["lockpick_suc", 1000]]],
	[6, "Locksmith", [civilian], "Successfully lockpick 500 vehicles", true, (["lockpick_suc"] call life_fnc_getStatValue >= 500), [["lockpick_suc", 500]]],
	[7, "Burglar", [civilian], "Successfully lockpick 250 vehicles", true, (["lockpick_suc"] call life_fnc_getStatValue >= 250), [["lockpick_suc", 250]]],
	[8, "The Unlucky", [civilian], "Fail lockpicking 500 times", true, (["lockpick_fail"] call life_fnc_getStatValue >= 500), [["lockpick_fail", 500]]],
	[9, "Caged", [civilian], "Serve 900 minutes in prison", true, (["prison_time"] call life_fnc_getStatValue >= 900), [["prison_time", 900]]],
	[10, "Enemy of the State", [civilian], "Serve 600 minutes in prison", true, (["prison_time"] call life_fnc_getStatValue >= 600), [["prison_time", 600]]],
	[11, "Convict", [civilian], "Serve 300 minutes in prison", true, (["prison_time"] call life_fnc_getStatValue >= 300), [["prison_time", 300]]],
	[12, "Dude, Where’s My Car?", [civilian], "Plant 50 speedbombs", true, (["speedbomb"] call life_fnc_getStatValue >= 50), [["speedbomb", 50]]],
	[13, "Rolling Thunder", [civilian], "Plant 25 speedbombs", true, (["speedbomb"] call life_fnc_getStatValue >= 25), [["speedbomb", 25]]],
	[14, "Parting Gift", [civilian], "Use a suicide vest 50 times", true, (["sui_vests"] call life_fnc_getStatValue >= 50), [["sui_vests", 50]]],
	[15, "Dead Man’s Switch", [civilian], "Use a suicide vest 25 times", true, (["sui_vests"] call life_fnc_getStatValue >= 25), [["sui_vests", 25]]],
	[16, "Vault Hunter", [civilian], "Drill 20 bank vaults", true, (["bank_drill"] call life_fnc_getStatValue >= 20), [["bank_drill", 20]]],
	[17, "Gold Digger", [civilian], "Sell 70 gold bars", true, (["goldbar_sold"] call life_fnc_getStatValue >= 70), [["goldbar_sold", 70]]],
	[18, "Fight or Flight", [civilian], "Administer 200 adrenaline shots", true, (["adrenaline"] call life_fnc_getStatValue >= 200), [["adrenaline", 200]]],
	[19, "Savior", [civilian], "Administer 100 adrenaline shots", true, (["adrenaline"] call life_fnc_getStatValue >= 100), [["adrenaline", 100]]],
	[20, "Caffeinated", [west], "Consume 500 coffee beverages", true, (["coffee"] call life_fnc_getStatValue >= 500), [["coffee", 500]]],
	[21, "Run Forest Run!", [civilian], "Consume 5,000 RedGulls", true, (["redgull"] call life_fnc_getStatValue >= 5000), [["redgull", 5000]]],
	[22, "Marathon Runner", [civilian], "Consume 2,500 RedGulls", true, (["redgull"] call life_fnc_getStatValue >= 2500), [["redgull", 2500]]],
	[23, "Gatekeeper", [civilian], "Boltcut 25 times", true, (["boltcut"] call life_fnc_getStatValue >= 25), [["boltcut", 25]]],
	[24, "Universal Donor", [civilian], "Use 100 bloodbags", true, (["bloodbag"] call life_fnc_getStatValue >= 100), [["bloodbag", 100]]],
	[25, "Forager", [civilian], "Pick 200 berries", true, (["berries"] call life_fnc_getStatValue >= 200), [["berries", 200]]],
	[26, "Skewered", [civilian], "Consume 120 kebabs", true, (["kebab"] call life_fnc_getStatValue >= 120), [["kebab", 120]]],
	[27, "Butcher", [civilian], "Cook 300 meats on an open fire", true, (["cooked"] call life_fnc_getStatValue >= 300), [["cooked", 300]]],
	[28, "Refueled", [civilian], "Use 60 fuel cans", true, (["fuelcans"] call life_fnc_getStatValue >= 60), [["fuelcans", 60]]],
	[29, "The Iron Throne", [civilian], "Sell 500 iron to the market", true, (["ironr_sold"] call life_fnc_getStatValue >= 500), [["ironr_sold", 500]]],
	[30, "Iron Man", [civilian], "Sell 200 iron to the market", true, (["ironr_sold"] call life_fnc_getStatValue >= 200), [["ironr_sold", 200]]],
	[31, "Gem Specialist", [civilian], "Sell 500 flawless diamonds to the market", true, (["diamondf_sold"] call life_fnc_getStatValue >= 500), [["diamondf_sold", 500]]],
	[88, "Bakers Dozen", [west], "Consume 13 donuts", true, (["donuts"] call life_fnc_getStatValue >= 13), [["donuts", 13]]],
	[89, "Only On Fridays!", [west], "Consume 50 donuts", true, (["donuts"] call life_fnc_getStatValue >= 50), [["donuts", 50]]],
	[90, "Donut Mess With Me!", [west], "Consume 100 donuts", true, (["donuts"] call life_fnc_getStatValue >= 50), [["donuts", 50]]],
	[32, "City Cop", [west], "Consume 250 donuts", true, (["donuts"] call life_fnc_getStatValue >= 250), [["donuts", 250]]],
	[91, "Donut Eater", [west], "Consume 500 donuts", true, (["donuts"] call life_fnc_getStatValue >= 500), [["donuts", 500]]],
	[92, "Have another Donut", [west], "Consume 1000 donuts", true, (["donuts"] call life_fnc_getStatValue >= 500), [["donuts", 500]]],
	[33, "Crank That", [civilian], "Sell 5,000 crank to the market", true, (["crankp_sold"] call life_fnc_getStatValue >= 5000), [["crankp_sold", 5000]]],
	[34, "Heisenberg", [civilian], "Sell 5,000 meth to the market", true, (["meth_sold"] call life_fnc_getStatValue >= 5000), [["meth_sold", 5000]]],
	[35, "Meth Head", [civilian], "Sell 1,000 meth to the market", true, (["meth_sold"] call life_fnc_getStatValue >= 1000), [["meth_sold", 1000]]],
	[36, "The Cook", [civilian], "Sell 500 meth to the market", true, (["meth_sold"] call life_fnc_getStatValue >= 500), [["meth_sold", 500]]],
	[37, "Opiate of the Masses", [civilian], "Sell 1,200 heroin to the market", true, (["heroinp_sold"] call life_fnc_getStatValue >= 1200), [["heroinp_sold", 1200]]],
	[38, "Real Sparrow", [civilian], "Find 10 treasure chests", true, (["treasure"] call life_fnc_getStatValue >= 10), [["treasure", 10]]],
	[39, "Joint Operations", [civilian], "Sell 2,000 marijuana to the market", true, (["marijuana_sold"] call life_fnc_getStatValue >= 2000), [["marijuana_sold", 2000]]],
	[40, "Stoner", [civilian], "Sell 1,000 marijuana to the market", true, (["marijuana_sold"] call life_fnc_getStatValue >= 1000), [["marijuana_sold", 1000]]],
	[41, "Serial Killer", [civilian], "Harvest 50 human organs", true, (["manflesh"] call life_fnc_getStatValue >= 50), [["manflesh", 50]]],
	[42, "The Cannibal", [civilian], "Harvest 25 human organs", true, (["manflesh"] call life_fnc_getStatValue >= 25), [["manflesh", 25]]],
	[43, "The Harvester", [civilian], "Harvest 10 human organs", true, (["manflesh"] call life_fnc_getStatValue >= 10), [["manflesh", 10]]],
	[44, "Bottomfeeder", [civilian], "Excavate 70 ship wrecks", true, (["wreckexcavate"] call life_fnc_getStatValue >= 70), [["wreckexcavate", 70]]],
	[45, "Speakeasy", [civilian], "Sell 200 moonshine to the market", true, (["moonshine_sold"] call life_fnc_getStatValue >= 200), [["moonshine_sold", 200]]],
	[46, "Bootlegger", [civilian], "Sell 4,000 scotch to the market", true, (["scotch_1_sold"] call life_fnc_getStatValue >= 4000), [["scotch_1_sold", 4000]]],
	[47, "Distiller", [civilian], "Sell 1,000 scotch to the market", true, (["scotch_1_sold"] call life_fnc_getStatValue >= 1000), [["scotch_1_sold", 1000]]],
	[48, "Homebrewer", [civilian], "Sell 250 scotch to the market", true, (["scotch_1_sold"] call life_fnc_getStatValue >= 250), [["scotch_1_sold", 250]]],
	[49, "Shiv", [civilian], "Use a shank 50 times", true, (["shank"] call life_fnc_getStatValue >= 50), [["shank", 50]]],
	[50, "Seasoned", [civilian], "Sell 500 salt to the market", true, (["salt_r_sold"] call life_fnc_getStatValue >= 500), [["salt_r_sold", 500]]],
	[51, "Rubber Ducky", [civilian], "Sell 350 rubber to the market", true, (["rubber_sold"] call life_fnc_getStatValue >= 350), [["rubber_sold", 350]]],
	[52, "Institutionalized", [civilian], "Press 500 plates in prison", true, (["platespressed"] call life_fnc_getStatValue >= 500), [["platespressed", 500]]],
	[53, "Repeat Offender", [civilian], "Press 250 plates in prison", true, (["platespressed"] call life_fnc_getStatValue >= 250), [["platespressed", 250]]],
	[54, "Busy Beaver", [civilian], "Sell 1,000 timber to the market", true, (["timber_sold"] call life_fnc_getStatValue >= 1000), [["timber_sold", 1000]]],
	[55, "Baited", [civilian], "Catch 200 fish in open waters", true, (["fishcaught"] call life_fnc_getStatValue >= 200), [["fishcaught", 200]]],
	[56, "Master Baiter", [civilian], "Catch 500 fish in open waters", true, (["fishcaught"] call life_fnc_getStatValue >= 500), [["fishcaught", 500]]],
	[57, "Endangered", [civilian], "Poach 150 turtles", true, (["turtlescaught"] call life_fnc_getStatValue >= 150), [["turtlescaught", 150]]],
	[58, "Poacher", [civilian], "Poach 100 turtles", true, (["turtlescaught"] call life_fnc_getStatValue >= 100), [["turtlescaught", 100]]],
	[59, "The Kidnapped", [civilian], "Ziptie 250 citizens", true, (["ziptied"] call life_fnc_getStatValue >= 250), [["ziptied", 250]]],
	[60, "The Captured", [civilian], "Ziptie 150 citizens", true, (["ziptied"] call life_fnc_getStatValue >= 150), [["ziptied", 150]]],
	[61, "Robin Hood", [civilian], "Break down $2,500,000 worth of bank notes", true, (["bankmoneyconv"] call life_fnc_getStatValue >= 2500000), [["bankmoneyconv", 2500000]]],
	//[62, "Gun Nut", [civilian], "Rob the evidence locker 25 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 25)],
	//[63, "Arms Dealer", [civilian], "Rob the evidence locker 10 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 10)],
	[64, "Suspicious Customer", [civilian], "Rob gas stations 30 times", true, (["gasrob"] call life_fnc_getStatValue >= 30), [["gasrob", 30]]],
	[65, "Never Fold", [civilian], "Lose $1,000,000 at the Casino", true, (["casinoloss"] call life_fnc_getStatValue >= 1000000), [["casinoloss", 1000000]]],
	[66, "No Mo Money", [civilian], "Lose $500,000 at the Casino", true, (["casinoloss"] call life_fnc_getStatValue >= 500000), [["casinoloss", 500000]]],
	[67, "Big Baller", [civilian], "Win $1,000,000 at the Casino", true, (["casinogain"] call life_fnc_getStatValue >= 1000000), [["casinogain", 1000000]]],
	[68, "High Roller", [civilian], "Win $500,000 at the Casino", true, (["casinogain"] call life_fnc_getStatValue >= 500000), [["casinogain", 500000]]],
	[69, "Lady Luck Hates Me", [civilian], "Spend $100,000 on lottery tickets", true, (["lottoloss"] call life_fnc_getStatValue >= 100000), [["lottoloss", 100000]]],
	[70, "Jackpot!", [civilian], "Win $3,000,000 playing the lottery", true, (["lottowin"] call life_fnc_getStatValue >= 3000000), [["lottowin", 3000000]]],
	[71, "Scavenger", [civilian], "Picked up $1,000,000", true, (["moneypickup"] call life_fnc_getStatValue >= 1000000), [["moneypickup", 1000000]]],
	[72, "The Vulture", [civilian], "Picked up $500,000", true, (["moneypickup"] call life_fnc_getStatValue >= 500000), [["moneypickup", 500000]]],
	[73, "Pocket Money", [civilian], "Picked up $250,000", true, (["moneypickup"] call life_fnc_getStatValue >= 250000), [["moneypickup", 250000]]],
	[74, "Scrapyard Rat", [civilian], "Chop 200 vehicles at the Chop Shop", true, (["vehchop"] call life_fnc_getStatValue >= 200), [["vehchop", 200]]],
	[75, "Street Sweeper", [civilian], "Arrest 1,000 fugitives", true, (["arrested_civ"] call life_fnc_getStatValue >= 1000), [["arrested_civ", 1000]]],
	[76, "Taxpayer", [civilian], "Pay 50 tickets given by Law Enforcement Officers", true, (["ticketspaidamount"] call life_fnc_getStatValue >= 50), [["ticketspaidamount", 50]]],
	[77, "No Big Deal", [civilian], "Pay a total of $1,000,000 in tickets given by Law Enforcement Officers", true, (["ticketspaid"] call life_fnc_getStatValue >= 1000000), [["ticketspaid", 1000000]]],
	[78, "Warden", [west], "Give civilians 1,000 tickets", true, (["ticketsgiven"] call life_fnc_getStatValue >= 1000), [["ticketsgiven", 1000]]],
	[93, "Pencil Pusher", [west], "Give civilians 750 tickets", true, (["ticketsgiven"] call life_fnc_getStatValue >= 750), [["ticketsgiven", 750]]],
	[79, "Ticketmaster", [west], "Give civilians 500 tickets", true, (["ticketsgiven"] call life_fnc_getStatValue >= 500), [["ticketsgiven", 500]]],
	[94, "Paperwork Expert", [west], "Give civilians 200 tickets", true, (["ticketsgiven"] call life_fnc_getStatValue >= 200), [["ticketsgiven", 200]]],
	[80, "Parking Attendant", [west], "Give civilians 50 tickets", true, (["ticketsgiven"] call life_fnc_getStatValue >= 50), [["ticketsgiven", 50]]],
	[81, "Robocop", [west], "Give out $1,000,000 in tickets to civilians", true, (["ticketsgivenamount"] call life_fnc_getStatValue >= 1000000), [["ticketsgivenamount", 1000000]]],
	[82, "Good Samaritan", [independent], "Reach 50 hours of medic playtime", true, (A_stats_medTime >= 3000), [["A_stats_medTime", 3000]]],
	[83, "Surgeon", [independent], "Reach 100 hours of medic playtime", true, (A_stats_medTime >= 6000), [["A_stats_medTime", 6000]]],
	[84, "Rookie", [west], "Reach 50 hours of cop playtime", true, (A_stats_copTime >= 3000), [["A_stats_copTime", 3000]]],
	[85, "True Officer", [west], "Reach 200 hours of cop playtime", true, (A_stats_copTime >= 12000), [["A_stats_copTime", 12000]]],
	[86, "No Life", [west], "Reach 500 hours of cop playtime", true, (A_stats_copTime >= 30000), [["A_stats_copTime", 30000]]],
	[87, "Career Cop", [west], "Reach 1,000 hours of cop playtime", true, (A_stats_copTime >= 60000), [["A_stats_copTime", 60000]]],
	// [95, "Samurai", [civilian], "Obtain 25 domination kills", true, (["xxxxxx"] call life_fnc_getStatValue >= 25)],
	// [96, "Spartan", [civilian], "Obtain 50 domination kills", true, (["xxxxxx"] call life_fnc_getStatValue >= 50)],
	// [97, "Hercules", [civilian], "Obtain 100 domination kills", true, (["xxxxxx"] call life_fnc_getStatValue >= 100)],
	// [98, "Grim Reaper", [civilian], "Obtain 250 domination kills", true, (["xxxxxx"] call life_fnc_getStatValue >= 250)],
	// [99, "Cannon Fodder", [civilian], "Obtain 100 domination deaths", true, (["xxxxxx"] call life_fnc_getStatValue >= 100)],
	// [100, "Conquistador", [civilian], "Capture 50 domination flags", true, (["xxxxxx"] call life_fnc_getStatValue >= 50)],
	// [101, "Knight of the Round Table", [civilian], "Capture 100 domination flags", true, (["xxxxxx"] call life_fnc_getStatValue >= 100)],
	// [102, "Hernan Cortes", [civilian], "Capture 150 domination flags", true, (["xxxxxx"] call life_fnc_getStatValue >= 150)],
	// [103, "Winner Winner Chicken Dinner", [civilian], "Win a domination", true, (["xxxxxx"] call life_fnc_getStatValue >= 1)],
	// [104, "Crusader Knight", [civilian], "Obtain 300 domination kills, 100 domination flag captures, and win 1 domination event", true, (["xxxxxx"] call life_fnc_getStatValue >= 300) && (["xxxxxx"] call life_fnc_getStatValue >= 100) && (["xxxxxx"] call life_fnc_getStatValue >= 1)],
	// [105, "Ares", [civilian], "Obtain 500 domination kills and win 5 domination events", true, ((["xxxxxx"] call life_fnc_getStatValue >= 500) && (["xxxxxx"] call life_fnc_getStatValue >= 5))],
	[106, "BluFor Exterminator", [civilian], "Kill 1,500 Cops", true, (_copKills >= 1000), [["cop_kills", 1000]]],
	[107, "12 Annihilator", [civilian], "Kill 3,000 Cops", true, (_copKills >= 3000), [["cop_kills", 3000]]],
	[108, "Robopig Tamer", [civilian], "Kill 3,500 Cops", true, (_copKills >= 3500), [["cop_kills", 3500]]],
	[110, "J. Robert Oppenheimer", [civilian], "Process 5,000 Uranium", true, (["uraniump_proc"] call life_fnc_getStatValue >= 5000), [["uraniump_proc", 5000]]],
	[111, "Chernobyl Physicist", [civilian], "Sold 7,500 Uranium", true, (["uraniump_sold"] call life_fnc_getStatValue >= 7500), [["uraniump_sold", 7500]]],
	[112, "Appalachian Moonshiner", [civilian], "Sold 2,000 Moonshine", true, (["moonshine_sold"] call life_fnc_getStatValue >= 2000), [["moonshine_sold", 2000]]],
	[113, "Popcorn Sutton", [civilian], "Sold 4,500 Moonshine", true, (["moonshine_sold"] call life_fnc_getStatValue >= 4500), [["moonshine_sold", 4500]]],
	[114, "Blue Label Scotch", [civilian], "Sold 7,500 25 Year Old Scotch", true, (["scotch_3_sold"] call life_fnc_getStatValue >= 7500), [["scotch_3_sold", 7500]]],
	// [115, "Jesse Pinkman", [civilian], "Make 7,500 Heisenberg Meth", true, (["xxxxxx"] call life_fnc_getStatValue >= 7500)],
	// [116, "Los Pollos Hermanos", [civilian], "Sold 15,000 Heisenberg Meth", true, (["xxxxxx"] call life_fnc_getStatValue >= 15000)],
	// [117, "Saul Goodman", [civilian], "Sold 12,500 Heisenberg Meth", true, (["xxxxxx"] call life_fnc_getStatValue >= 12500)],
	// [118, "Walter White", [civilian], "Sold 20,000 Heisenberg Meth", true, (["xxxxxx"] call life_fnc_getStatValue >= 20000)],
	[119, "Quest Seeker", [civilian], "Completed 10 lifetime quests and 50 normal quests", true, ((["seasquests_completed"] call life_fnc_getStatValue >= 10) && (["normquests_completed"] call life_fnc_getStatValue >= 50)), [["seasquests_completed", 10], ["normquests_completed", 50]]],
	//[120, "Colombian Entrepreneur", [civilian], "Process Coke into Coke Bricks 1,000 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 1000)],
	//[121, "Miami's Snow White", [civilian], "Process Coke into Coke Bricks 3,000 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 3000)],
	//[122, "Pablo Escobar", [civilian], "Process Coke into Coke Bricks 7,500 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 7500)],
	[123, "Predator Missile", [civilian], "Plant 200 speedbombs", true, (["speedbomb"] call life_fnc_getStatValue >= 200), [["speedbomb", 200]]],
	[124, "Mashallah Brother", [civilian], "Use a suicide vest 75 times", true, (["sui_vests"] call life_fnc_getStatValue >= 75), [["sui_vests", 75]]],
	[125, "APD Mald Maniac", [civilian], "Headshot 300 cops", true, (["civ_cops_headshots"] call life_fnc_getStatValue >= 300), [["civ_cops_headshots", 300]]],
	[126, "SWAT Reaper", [civilian], "Kill 75 Active Swat Officers", true, (["civ_cops_swatkilled"] call life_fnc_getStatValue >= 75), [["civ_cops_swatkilled", 75]]],
	[127, "Pack Watch", [civilian], "Kill 1,200 cops", true, (_copKills >= 1200), [["cop_kills", 1200]]],
	[128, "The Nader", [civilian], "Grenade 100 cops", true, (["civ_cops_grenaded"] call life_fnc_getStatValue >= 100), [["civ_cops_grenaded", 100]]],
	[129, "Corrupt Vigilante", [civilian], "Down 250 cops", true, (["civ_cops_downed"] call life_fnc_getStatValue >= 250), [["civ_cops_downed", 250]]],
	[130, "50 Cal Railer", [civilian], "Kill 300 people by armed offroad", true, (["killsbyarmedoffroad"] call life_fnc_getStatValue >= 300), [["killsbyarmedoffroad", 300]]],
	[131, "Walked A Thousand Miles", [civilian], "Walk 1600 KM", true, (["distancewalked"] call life_fnc_getStatValue >= 1600), [["distancewalked", 1600]]],
	[132, "Cessna Drug Trafficker", [civilian], "Complete 50 drug runner planes", true, (["drugrunnerplanes"] call life_fnc_getStatValue >= 50), [["drugrunnerplanes", 50]]],
	[133, "Submarine Drug Trafficer", [civilian], "Complete 50 drug runner boats", true, (["drugrunnerplanes"] call life_fnc_getStatValue >= 50), [["drugrunnerplanes", 50]]],
	[134, "Graveyard Keeper", [civilian], "Win a graveyard event", true, (["graveyardwon"] call life_fnc_getStatValue >= 1), [["graveyardwon", 1]]],
	[135, "Gun Game Champion", [civilian], "Win a gungame event", true, (["gungamewon"] call life_fnc_getStatValue >= 1), [["gungamewon", 1]]],
	[136, "Fortnite Royaler", [civilian], "Win a battle royale event", true, (["battleroyalewon"] call life_fnc_getStatValue >= 1), [["battleroyalewon", 1]]],
	[137, "Turf Rat", [civilian], "Capture 35 turfs", true, (["turfscaptured"] call life_fnc_getStatValue >= 35), [["turfscaptured", 35]]],
	[138, "Cartel Sweater", [civilian], "Capture 100 cartels", true, (["cartelscaptured"] call life_fnc_getStatValue >= 100), [["cartelscaptured", 100]]],
	[139, "Alcatraz Warden", [civilian], "Complete a prison break 25 times", true, (["prisonsdone"] call life_fnc_getStatValue >= 25), [["prisonsdone", 25]]],
	[140, "Impostor", [civilian], "Spend $2,500,000 bailing out of jail", true, (["moneyspentbail"] call life_fnc_getStatValue >= 2500000), [["moneyspentbail", 2500000]]],
	[141, "Iced Out", [civilian], "Spend $5,000,000 at any rebel outpost", true, (["moneyspentrebel"] call life_fnc_getStatValue >= 5000000), [["moneyspentrebel", 5000000]]],
	[142, "Deep Pockets", [civilian], "Spend $10,000,000 at any rebel outpost", true, (["moneyspentrebel"] call life_fnc_getStatValue >= 10000000), [["moneyspentrebel", 10000000]]],
	[143, "Anti-Robocop Deadshot", [civilian], "Headshot 750 cops", true, (["civ_cops_headshots"] call life_fnc_getStatValue >= 750), [["civ_cops_headshots", 750]]],
	// [144, "Blackjack Natural", [civilian], "Win 250 blackjacks", true, (["xxxxxx"] call life_fnc_getStatValue >= 250)],
	// [145, "Ace of Spades", [civilian], "Win 500 blackjacks", true, (["xxxxxx"] call life_fnc_getStatValue >= 500)],
	// [146, "Gambling Addiction", [civilian], "Lose 500 blackjacks", true, (["xxxxxx"] call life_fnc_getStatValue >= 500)],
	[147, "Headshot Hunter", [civilian], "Headshot 100 warkills", true, (["warkill_headshots"] call life_fnc_getStatValue >= 100), [["warkill_headshots", 100]]],
	[148, "RolePlayGrenader", [civilian], "RPG 35 vehicles", true, (["rpg_vehhits"] call life_fnc_getStatValue >= 35), [["rpg_vehhits", 35]]],
	[149, "Panzer Destroyer", [civilian], "RPG 55 vehicles", true, (["rpg_vehhits"] call life_fnc_getStatValue >= 55), [["rpg_vehhits", 55]]],
	[150, "Anti-Matter Rifler", [civilian], "RPG 100 vehicles", true, (["rpg_vehhits"] call life_fnc_getStatValue >= 100), [["rpg_vehhits", 100]]],
	[151, "Headshot Warlord", [civilian], "Headshot 250 warkills", true, (["warkill_headshots"] call life_fnc_getStatValue >= 250), [["warkill_headshots", 250]]],
	[152, "Goldbar Feiner", [civilian], "Open 100 Fed safes", true, (["fedsafeopened"] call life_fnc_getStatValue >= 100), [["fedsafeopened", 100]]],
	[153, "Federal Reserve Kingpin", [civilian], "Open 300 Fed safes", true, (["fedsafeopened"] call life_fnc_getStatValue >= 300), [["fedsafeopened", 300]]],
	[154, "Bank Marauder", [civilian], "Rob the bank 50 times", true, (["banksdone"] call life_fnc_getStatValue >= 50), [["banksdone", 50]]],
	[155, "Hedgefund Manager", [civilian], "Rob $25,000,000 worth of bankfunds", true, (["bankmoneystolen"] call life_fnc_getStatValue >= 25000000), [["bankmoneystolen", 25000000]]],
	// [156, "Altis Shipping Commander", [civilian], "Complete 50 convoys", true, (["xxxxxx"] call life_fnc_getStatValue >= 50)],
	// [157, "Convoy Baron", [civilian], "Earn $5,000,000 from convoys", true, (["xxxxxx"] call life_fnc_getStatValue >= 5000000)],
	[158, "Scotch Brewmaster", [civilian], "Gather 5,000 barley", true, (["barley"] call life_fnc_getStatValue >= 5000), [["barley", 5000]]],
	[159, "House Realtor", [civilian], "Buy $10,000,000 worth of houses", true, (["moneyspenthouses"] call life_fnc_getStatValue >= 10000000), [["moneyspenthouses", 10000000]]],
	[160, "Hot Fuzz", [west], "Earn $250,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 250000), [["moneyearnedcop", 250000]]],
	[161, "Keeper of the Peace", [west], "Earn $500,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 500000), [["moneyearnedcop", 500000]]],
	[162, "Drug Detective", [west], "Earn $1,000,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 1000000), [["moneyearnedcop", 1000000]]],
	[163, "Boys in Blue", [west], "Earn $2,000,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 2000000), [["moneyearnedcop", 2000000]]],
	[164, "Bad Boys", [west], "Earn $3,000,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 3000000), [["moneyearnedcop", 3000000]]],
	[165, "Packin Heat", [west], "Earn $4,000,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 4000000), [["moneyearnedcop", 4000000]]],
	[166, "All Law, No Order", [west], "Earn $5,000,000 on cop", true, (["moneyearnedcop"] call life_fnc_getStatValue >= 5000000), [["moneyearnedcop", 5000000]]],
	[167, "Revive Hog", [independent], "Earn $250,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 250000), [["moneyearnedmedic", 250000]]],
	[168, "Ravenous Reviver", [independent], "Earn $450,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 450000), [["moneyearnedmedic", 450000]]],
	[169, "Career Medic", [independent], "Earn $550,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 550000), [["moneyearnedmedic", 550000]]],
	[170, "Redeploy Maniac", [independent], "Earn $750,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 750000), [["moneyearnedmedic", 750000]]],
	[171, "Caffeine Crashers", [independent], "Earn $1,000,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 1000000), [["moneyearnedmedic", 1000000]]],
	[172, "ICU Bandit", [independent], "Earn $2,000,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 2000000), [["moneyearnedmedic", 2000000]]],
	[173, "Enema of the State", [independent], "Earn $3,000,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 3000000), [["moneyearnedmedic", 3000000]]],
	[174, "The I-V Leaguers", [independent], "Earn $4,000,000 on medic", true, (["moneyearnedmedic"] call life_fnc_getStatValue >= 4000000), [["moneyearnedmedic", 4000000]]],
	[175, "Moonshine Fanatic", [civilian], "Gather 7,500 Corn", true, (["corn"] call life_fnc_getStatValue >= 7500), [["corn", 7500]]],
	[176, "APD Most Wanted", [civilian], "Get 50 APB evades", true, (A_stats_apbEvades >= 50), [["A_stats_apbEvades", 50]]],
	[177, "Public Enemy #1", [civilian], "Get 30 APB evades", true, (A_stats_apbEvades >= 30), [["A_stats_apbEvades", 30]]],
	[178, "Deerstand Defender", [civilian], "Deerstand Defender Quest", true, (479 in life_completedLifetimeQuests), []],
	[179, "Dr. Manhattan", [civilian], "Obtain a Nuclear Medal", true, (37 in life_achievements), []],
	[180, "Darth Vader", [civilian], "Obtain 1,000 war kills", true, (A_stats_warKills >= 1000), [["A_stats_warKills", 1000]]],
	[181, "Hell Demon", [civilian], "Obtain 1,500 war kills", true, (A_stats_warKills >= 1500), [["A_stats_warKills", 1500]]],
	[182, "Horsemen of the Apocalypse", [civilian], "Obtain 4,000 war kills", true, (A_stats_warKills >= 4000), [["A_stats_warKills", 4000]]],
	[183, "Ghost Rider", [civilian], "Achieve a current war rating of 1,000", true, (A_stats_warRating >= 1000), [["A_stats_warRating", 1000]]],
	[184, "Underworld Prince", [civilian], "Achieve a current war rating of 2,500", true, (A_stats_warRating >= 2500), [["A_stats_warRating", 2500]]],
	[185, "Blade Runner", [civilian], "Achieve a current war rating of 5,000", true, (A_stats_warRating >= 5000), [["A_stats_warRating", 5000]]],
	[230, "Hell Taker", [civilian], "Achieve a current war rating of 7,500", true, (A_stats_warRating >= 7500), [["A_stats_warRating", 7500]]],
	[231, "Almighty", [civilian], "Achieve a current war rating of 10,000", true, (A_stats_warRating >= 10000), [["A_stats_warRating", 10000]]],
	[232, "Tormentor", [civilian], "Achieve a current war rating of 15,000", true, (A_stats_warRating >= 15000), [["A_stats_warRating", 15000]]],
	[233, "Tyrant", [civilian], "Achieve a current war rating of 20,000", true, (A_stats_warRating >= 20000), [["A_stats_warRating", 20000]]],
	[234, "Angel Of Death", [civilian], "Achieve a current war rating of 25,000", true, (A_stats_warRating >= 25000), [["A_stats_warRating", 25000]]],
	[186, "God of Death", [civilian], "Obtain 500 war kills", true, (A_stats_warKills >= 500), [["A_stats_warKills", 500]]],
	//[187, "Murkoff Corporation", [civilian], "Breach the Mental Asylum 25 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 25)],
	//[188, "Pyromaniac", [civilian], "Breach the Mental Asylum 50 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 50)],
	//[189, "Mental Asylum Patient", [civilian], "Breach the Mental Asylum 75 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 75)],
	//[190, "Miles Upshur", [civilian], "Breach the Mental Asylum 100 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 100)],
	//[191, "The Walrider", [civilian], "Breach the Mental Asylum 125 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 125)],
	//[192, "Leviathan", [civilian], "Feed the Kraken 50 vehicles", true, (["xxxxxx"] call life_fnc_getStatValue >= 50)],
	//[193, "Hungering Deep", [civilian], "Feed the Kraken 100 vehicles", true, (["xxxxxx"] call life_fnc_getStatValue >= 100)],
	[194, "Armageddon", [civilian], "Use 50 ignition bombs", true, (["ignitionbomb"] call life_fnc_getStatValue >= 50), [["ignitionbomb", 50]]],
	[195, "Haram Creator", [civilian], "Use 100 ignition bombs", true, (["ignitionbomb"] call life_fnc_getStatValue >= 100), [["ignitionbomb", 100]]],
	[196, "Pop Goes The Weasel", [civilian], "Executed by electric chair 10 times", true, (["executedelectricchair"] call life_fnc_getStatValue >= 10), [["executedelectricchair", 10]]],
	[197, "Mob Of The Dead", [civilian], "Executed by electric chair 20 times", true, (["executedelectricchair"] call life_fnc_getStatValue >= 20), [["executedelectricchair", 20]]],
	[198, "Alcatraz Demon", [civilian], "Executed by electric chair 50 times", true, (["executedelectricchair"] call life_fnc_getStatValue >= 50), [["executedelectricchair", 50]]],
	[199, "Lightning Rider", [civilian], "Executed by electric chair 75 times", true, (["executedelectricchair"] call life_fnc_getStatValue >= 75), [["executedelectricchair", 75]]],
	[201, "Menace To Society", [civilian], "Completed Massive Patient seasonal quest", true, (480 in life_completedLifetimeQuests), []],
	[202, "Fishers Champion", [civilian], "Champion of Asylum's Fisher Discord Bot", true, ((getPlayerUID player) in life_fisherWinners), []],
	//[203, "Technological Terror", [civilian], "Sold 5,000 crypto coins", true, (["xxxxxx"] call life_fnc_getStatValue >= 5000)],
	[205, "Insane In The Membrane", [civilian], "Detonated 50 remote explosives", true, (["remotecarexplosive"] call life_fnc_getStatValue >= 50), [["remotecarexplosive", 50]]],
	[206, "We Live In A Society", [civilian], "Detonated 75 remote explosives", true, (["remotecarexplosive"] call life_fnc_getStatValue >= 75), [["remotecarexplosive", 75]]],
	[207, "Fortified", [civilian], "Capped the gang fortres flag 25 times", true, (["gangfortresscapped"] call life_fnc_getStatValue >= 25), [["gangfortresscapped", 25]]],
	[208, "Donda", [civilian], "Capped the gang fortres flag 50 times", true, (["gangfortresscapped"] call life_fnc_getStatValue >= 50), [["gangfortresscapped", 50]]],
	[209, "Taliban", [civilian], "Detonated 100 remote explosives", true, (["remotecarexplosive"] call life_fnc_getStatValue >= 100), [["remotecarexplosive", 100]]],
	[210, "Jihadi", [civilian], "Detonated 125 remote explosives", true, (["remotecarexplosive"] call life_fnc_getStatValue >= 125), [["remotecarexplosive", 125]]],
	//[211, "Asylum Electic Power Co", [civilian], "Spend $3,000,000 on electric bills", true, (["xxxxxx"] call life_fnc_getStatValue >= 3000000)],
	//[212, "Robinhood's Downfall", [civilian], "Sold 10,000 crypto coins", true, (["xxxxxx"] call life_fnc_getStatValue >= 10000)],
	//[213, "Where TF is Mario Judah?", [civilian], "Completed 25 Jewelry Emporium heists", true, (["xxxxxx"] call life_fnc_getStatValue >= 25)],
	[214, "Spray N Pray", [civilian], "Kill 250 people with a quilin minigun", true, (["killsbyarmedquil"] call life_fnc_getStatValue >= 250), [["killsbyarmedquil", 250]]],
	//[215, "Bugstars Pest Control", [civilian], "Drill the Jewelry Emporium 50 times", true, (["xxxxxx"] call life_fnc_getStatValue >= 50)],
	[216, "Ghillie In The Mist", [civilian], "Ghillie in the mist", true, (483 in life_completedLifetimeQuests), []],
	[217, "Escape Artist", [civilian], "Complete 50 Prison Breaks", true, (["prisonsdone"] call life_fnc_getStatValue >= 50), [["prisonsdone", 50]]],
	[218, "Lucky Bastard", [civilian], "Win $2,500,000 in Asylum Giveaways", true, (["giveawaymoneywon"] call life_fnc_getStatValue >= 2500000), [["giveawaymoneywon", 2500000]]],
	[226, "Develop Some Skill", [civilian,west,independent], "Complete DevOPS Quest", true, (1000 in life_completedLifetimeQuests), []],
	[227, "Turf Terrorist", [civilian], "Complete Turf Terrorist Quest", true, (493 in life_completedLifetimeQuests), []],
	[228, "Touch Grass", [civilian,west,independent], "1000 SRT skills", true, (["srtdominationkills"] call life_fnc_getStatValue >= 1000), [["srtdominationkills", 1000]]],
	[229, "Shamu", [civilian], "Complete Free Shamu Quest", true, (495 in life_completedLifetimeQuests), []],
	[235, "Tax Man", [civilian], "Pay $500,000 In House Tax", true, (496 in life_completedLifetimeQuests), []],
	[236, "Rambo", [civilian], "Complete Rambo lifetime Quest", true, (486 in life_completedLifetimeQuests)]
	//[237, "Wiki Warlord", [civilian, west, independent], "Ifykyk", false, (getPlayerUID player in ["76561198990000002"])],
	//[238, "Microsoft Paint Fanatic", [civilian, west, independent], "Ifykyk", false, (getPlayerUID player in ["76561198990000003", "76561198990000004", "76561198990000005", "76561198990000006", "76561198990000007", "76561198990000008", "76561198990000009"])]
];
 //NEXT TITLE IS 239, 230-234 IS USED ABOVE
private "_return";
switch (_mode) do {
	// Return all titles for a side
	case 1: {
		_return = [];
		{
			if (playerSide in (_x select 2)) then {_return pushBack _x;};
		} forEach _titles;
	};

	// Get allowed title ids for playerside that player has unlocked
	case 2: {
		_return = [];
		{
			if (playerSide in (_x select 2)) then {
				if (_x select 5) then {_return pushBack (_x select 0);};
			};
		} forEach _titles;
	};

	// Get the index for a title
	case 3: {
		_return = -1;
		{
			if (_val isEqualTo (_x select 1)) exitWith {_return = _x select 0;};
		} forEach _titles;
	};

	// Get the title for an index w/ no verification per line 8
	case 4: {
		_return	= (_titles param [_titles findIf {(_x select 0) isEqualTo _val}, ""]) param [1, ""];
		//asyv_statTotals = [];
	};

	default {_titles};
};

_return
