// File: fn_prestigeCfg.sqf
// Description: Talent trees for every faction, and the lookups the prestige menus read them through.
// Author: Jesse "tkcjesse"

params [
    ["_mode", "", ["",0]],
    ["_type", "", [""]],
    "_toFind"
];
if (_mode isEqualTo "") exitWith {};

// IDX 0 - SCALAR - Unique Talent ID (can be re-used per faction side)
// IDX 1 - STRING - Tree type (gang, bounty hunter, cop etc)
// IDX 2 - ARRAY - Prerequisite talent id(s) required to unlock, -1 for none
// IDX 3 - Tree Depth - Depth to set the talent at for display purposes
// IDX 4 - STRING - Talent Title
// IDX 5 - STRING - Talent Description
// IDX 6 - SCALAR - Required infamy/prestige amount (gang talents excluded)

private _prestigeArr = [
    // Gang
    [1, "gang", -1, 0, "Gang Groupon", "All members of the gang receive a 10% reduction at rebel markets."],
    [2, "gang", 1, 1, "Hagglers", "All members of the gang receive a 5% reduction on rebel clothing and equipment."],
    [3, "gang", 2, 2, "Offer He Can't Refuse", "All members of the gang receive a 5% reduction on rebel weapons."],
    [4, "gang", -1, 0, "Fence", "All members of the gang receive a 5% increase in sales prices at Wong's and drug dealers."],
    [5, "gang", 4, 1, "Kingpin", "All members of the gang receive an additional 2% increase in sales prices at drug dealers."],
    [6, "gang", 5, 2, "Bootlegger", "All members of the gang receive an additional 2% increase in sales prices at Wong's."],
    [7, "gang", -1, 0, "Flyboys", "All members of the gang can now spawn air vehicles at owned turf regions."],
    [8, "gang", 7, 1, "Drug Pushers", "All members of the gang can now gather cocaine, heroin and cannabis more quickly."],
    [9, "gang", 8, 2, "Distributors", "All members of the gang can now gather ephedra more quickly."],

    // Cop
    [1, "cop", -1, 0, "Warrant Squad", "The warrant squad is tasked with tracking down fugitives on the Asylum servers. Each warrant squad member will be able to take a single warrant at a time and track down that fugitive to bring them to justice. Progression in the warrant squad skill line is broken into two (2) parts: accuracy and time.", 0],
    [2, "cop", 1, 1, "Novice Man Tracker", "One kilometer radius on fugitive location areas.", 500],
    [3, "cop", 2, 2, "Improved Man Tracker", "900 metre radius on fugitive location areas.", 2500],
    [4, "cop", 3, 3, "Corporal Master Tracker", "800 metre radius on fugitive location areas.", 5000],
    [5, "cop", 4, 4, "Sergeant Man Tracker", "500 metre radius on fugitive location areas.", 15000],
    [6, "cop", 5, 5, "Sergeant Master Tracker", "400 metre radius on fugitive location areas.", 20000],
    [7, "cop", 6, 6, "Lieutenant Manhunter", "300 metre radius on fugitive location areas.", 30000],
    [8, "cop", 7, 7, "Master Manhunter", "200 metre radius on fugitive location areas.", 40000],
    [43, "cop", 8, 8, "Master Warrant Hunter", "Request warrants from your phone instead of returning to the HQ.", 45000],
    [9, "cop", 1, 1, "Basic Sources", "Eight minute fugitive updates.", 2000],
    [10, "cop", 9, 2, "Improved Sources", "Six minute fugitive updates.", 15000],
    [11, "cop", 10, 3, "Cultivated Sources", "Three minute fugitive updates.", 30000],
    [12, "cop", 11, 4, "Master of Information", "Two minute fugitive updates.", 50000],
    [13, "cop", -1, 0, "Combat Medicine", "The combat medicine specialization will be the APD’s in the field triage unit. Having a combat medic with you when on patrol can be the difference between life and death, as well as the difference between capturing dangerous criminals and allowing them to continue roaming the countryside.", 0],
    [14, "cop", 13, 2, "I/V Beginner", "25% chance to not consume blood bags.", 10000],
    [15, "cop", 14, 3, "I/V Technician", "Using a blood bag is 15% faster.", 15000],
    [16, "cop", 15, 4, "I/V Expert", "Using a blood bag is 25% faster.", 25000],
    [17, "cop", 16, 5, "I/V Master", "Using a blood bag is 50% faster.", 40000],
    [18, "cop", 13, 1, "Triage Technician", "Using a defibrillator is 25% faster.", 20000],
    [19, "cop", 18, 2, "Triage Expert", "Defibrillator cooldown is reduced to 4 minutes.", 30000],
    [20, "cop", 19, 3, "Triage Master", "Personal revive cooldown is reduced to 2 minutes.", 40000],
    [21, "cop", 20, 4, "Master Medic", "Do not consume medical equipment upon use.", 60000],
    [22, "cop", 21, 5, "Master Combat Medic", "(SGT+) Bypass the revive cooldown of the person you are reviving.", 65000],
    [23, "cop", -1, 0, "Undercover", "Undercover officers of the APD will be those that investigate various crimes on our islands. They will be special due to their plain clothes and unmarked vehicles, as well as their hybrid skill tree nature. The undercover slots will have gear pre-assigned to them...", 0],
    [24, "cop", 23, 1, "Tracked Vehicles", "All cars come with built in trackers", 1000],
    [25, "cop", 24, 2, "Improved Vehicles", "Access to unmarked Offroads and Jeeps.", 15000],
    [26, "cop", 25, 3, "Advanced Vehicles", "Access to unmarked SUVs, Hatchback (Sport), Vans, and Tractors.", 20000],
    [27, "cop", 26, 4, "Vehicle Master", "Access to civilian trucks and Prowlers for advanced sting operations.", 50000],
    [28, "cop", 23, 1, "Basic Air", "Access to unmarked MH9/M900.", 10000],
    [29, "cop", 28, 2, "Improved Air", "Access to unmarked Hellcat and Orca.", 35000],
    [30, "cop", 29, 3, "Advanced Air", "Access to unmarked Mohawk.", 50000],
    [31, "cop", 23, 1, "Novice I/V Technician", "Using a blood bag on others is 25% faster.", 10000],
    [32, "cop", 31, 2, "Novice Medical Technician", "25% chance to not consume medical equipment upon use.", 25000],
    [33, "cop", 32, 3, "Novice Triage Technician", "Using a defibrillator is 25% faster.", 40000],
    // [34, "cop", -1, 0, "", "This is used already higherup in the hierarchy.", 0],
    [35, "cop", -1, 0, "Mobile HQ", "The ability to buy a mobile HQ (SGT+).", 10000],
    [36, "cop", 35, 1, "Air Technician", "Ability to pull helicopters at your mobile HQ.", 15000],
    [37, "cop", 36, 2, "Increased Defence", "Secure entrances, Enhanced walls.", 20000],
    [38, "cop", 37, 3, "Advanced Defence", "Fortified HQ with towers.", 25000],
    [39, "cop", -1, 0, "Leadership", "This tree gives global perks to be used on any cop slot", 0],
    [40, "cop", 39, 1, "Tacticool", "Tac-ping faster", 5000],
    [41, "cop", 40, 2, "Allied Armory (SGT+)", "Spawn with an MX instead of a Spar", 10000],
    [42, "cop", 41, 3, "Armory Anarchy (LT+)", "Spawn with an MXM instead of an MX", 15000],



    // Bountyhunter
    [1, "bh", -1, 0, "Crusader", "The crusader will use his skills to track down bounties for the good of the people of Asylum. Access to the illegal MX series rifle and carbine with stun rounds.", 500],
    [2, "bh", 1, 1, "Novice Bail Agent", "250 metre radius on fugitive location areas, and get bounties up to $100,000.", 2000],
    [3, "bh", 2, 2, "Improved Bail Agent", "210 metre radius on fugitive location areas, and get bounties up to $300,000.", 10000],
    [4, "bh", 3, 3, "Master Bail Agent", "175 metre radius on fugitive location areas, and get bounties up to $5,000,000.", 25000],
    [5, "bh", 1, 1, "Basic Snitches", "2.5 minute fugitive updates.", 2000],
    [6, "bh", 5, 2, "Improved Snitches", "2 minute fugitive updates.", 10000],
    [7, "bh", 6, 3, "Master of Information", "Ability to track 2 individual targets in a 2 minute period.", 25000],
    [8, "bh", 1, 1, "Fair Share", "5% of the bounty amount of your group mate’s arrest is paid to you.", 2000],
    [9, "bh", 8, 2, "Taste of the Action", "10% of the bounty amount of your group mate’s arrest is paid to you.", 10000],
    [10, "bh", 9, 3, "Claim Your Prize", "15% of the bounty amount of your group mate’s arrest is paid to you.", 25000],
    [11, "bh", 10, 4, "Master Crusader", "Access to prisoner intake. 30% Arrest bonus at prisoner Intake (Max $50,000). Auto set in-game waypoint to center of most recently tracked target.", 50000],
    
    [12, "bh", -1, 0, "Predator", "The predator seeks to benefit himself, and follows no laws of governments. Access to the illegal MX series rifle and carbine with stun rounds.", 500],
    [13, "bh", 12, 1, "Slim Jim", "Lockpicking vehicles is 15% faster.", 2000],
    [14, "bh", 13, 3, "Hotwire apprentice", "Lockpicking vehicles is 30% faster.", 10000],
    [15, "bh", 14, 4, "Lockpick and a Dream", "Increased chance of succeeding with vehicle lockpicking.", 25000],
    [16, "bh", 12, 1, "Pickpocket", "Able to rob money off of your restrained bounty target.", 2000],
    [17, "bh", 16, 2, "Improved Pickpocket", "Robbing your bounty gives you a chance to take high value items from restrained bounty target’s inventory.", 10000],
    [18, "bh", 17, 2, "Disarming", "Removes the holstered secondary weapon and any grenades from your restrained bounty target.", 25000],
    [19, "bh", 12, 2, "Novice Eluder", "10% chance that crimes committed against your bounty target will not register.", 2000],
    [20, "bh", 19, 3, "Improved Eluder", "20% chance that crimes committed against your bounty target will not register.", 10000],
    [21, "bh", 20, 4, "Master of Elusion", "30% chance that crimes committed against your bounty target will not register.", 25000],
    [22, "bh", 12, 1, "Apex Predator", "Will allow all gear to be stripped from the captured player at the enhanced interrogation facility. Allows pickpocketing and disarming to be used against anyone.", 50000],
    [23, "bh", 22, 2, "Lethal Predator", "Lethal MX/Spar-16 Mags.", 15000],
    
    [24, "bh", -1, 0, "Efficient Loader I", "7% faster ammo repacking", 500],
    [25, "bh", 24, 1, "Efficient Loader II", "15% faster ammo repacking", 1500],
    [26, "bh", 25, 2, "Efficient Loader III", "23% faster ammo repacking", 2500],
    [27, "bh", 26, 3, "Gas and Ammo", "Gas stations allow refilling magazines", 3000],

    [43, "bh", -1, 0, "Pocket Vehicles I", "Unlock Hatchback purchasing in phone menu", 8000],
    [44, "bh", 43, 1, "Pocket Vehicles II", "Unlock Hatchback Sport purchasing in phone menu", 10000],
    [45, "bh", 43, 1, "Pocket Vehicles III", "Unlock Offroad purchasing in phone menu", 8000],
    [46, "bh", 44, 2, "Pocket Vehicles IV", "Unlock Box Truck purchasing in phone menu", 12000],
    [47, "bh", 45, 2, "Pocket Vehicles V", "Unlock Qilin purchasing in phone menu", 15000],
    [50, "bh", 47, 3, "Pocket Vehicles VII", "Unlock Ifrit purchasing in phone menu", 25000],
    [48, "bh", -1, 0, "Pocket Helicopter I", "Unlock Hummingbird purchasing in phone menu", 15000],
    [49, "bh", 48, 1, "Pocket Helicopter II", "Unlock Orca purchasing in phone menu", 20000],
    
    // Rebel
    [1, "rebel", -1, 0, "Skilled Fingers", "5% faster at using lockpicks", 1500],
    [2, "rebel", 1, 1, "Swift Tumbler", "10% faster at using lockpicks", 3000],
    [3, "rebel", 2, 2, "Agile Cracker", "15% faster at using lockpicks", 6000],
    [4, "rebel", 3, 3, "Nimble Fingers", "20% faster at using lockpicks", 10000],
    [5, "rebel", 4, 4, "Phantom Hands", "25% faster at using lockpicks", 15000],
    [6, "rebel", -1, 0, "Precision Picker I", "5% higher chance of successfully using lockpicks", 2000],
    [7, "rebel", 6, 1, "Precision Picker II", "10% higher chance of successfully using lockpicks", 5000],

    [8, "rebel", -1, 0, "Shady Dealer I", "3% discount on vehicles at rebel shops", 2000],
    [9, "rebel", 8, 1, "Shady Dealer II", "5% discount on vehicles at rebel shops", 5000],
    [10, "rebel", 9, 2, "Shady Dealer III", "8% discount on vehicles at rebel shops", 10000],

    [11, "rebel", -1, 0, "Black Market Buyer I", "4% discount on weapons at rebel shops", 2500],
    [12, "rebel", 11, 1, "Black Market Buyer II", "7% discount on weapons at rebel shops", 6000],
    [13, "rebel", 12, 2, "Black Market Buyer III", "10% discount on weapons at rebel shops", 12000],

    [14, "rebel", -1, 0, "Smoke’s Grace", "Ifrits spawn with an additional smoke", 5000],

    [15, "rebel", -1, 0, "Efficient Loader I", "7% faster ammo repacking", 1500],
    [16, "rebel", 15, 1, "Efficient Loader II", "15% faster ammo repacking", 3000],
    [17, "rebel", 16, 2, "Efficient Loader III", "23% faster ammo repacking", 5000],
    [34, "rebel", 17, 3, "Gas and Bullets", "Gas stations allow refilling magazines", 7000],

    [18, "rebel", -1, 0, "Quick Resuscitator I", "7% faster defibrillator usage", 3000],
    [19, "rebel", 18, 1, "Quick Resuscitator II", "12% faster defibrillator usage", 6000],
    [42, "rebel", 19, 2, "Quick Resuscitator III", "You can use defibrillator sooner", 10000],

    [22, "rebel", -1, 0, "Swift Medkit I", "6% faster use of bloodbags/FAKs", 2500],
    [23, "rebel", 22, 1, "Swift Medkit II", "10% faster use of bloodbags/FAKs", 5000],
    [24, "rebel", 23, 2, "Swift Medkit III", "14% faster use of bloodbags/FAKs", 8000],
    [35, "rebel", 24, 3, "Efficent at FAKing", "Chance not to consume virtual FAK on use", 12000],
    [36, "rebel", 24, 3, "Efficent Transfusion", "Chance not to consume Blood Bag on use", 12000],
    [40, "rebel", 24, 3, "Personal Medic I", "Cooldown on personal revive time reduced by 8%", 10000],
    [41, "rebel", 40, 4, "Personal Medic II", "Cooldown on personal revive time reduced by 15%", 15000],

    [25, "rebel", -1, 0, "Sly Refiner I", "5% faster illegal item processing", 5000],
    [26, "rebel", 25, 1, "Sly Refiner II", "10% faster illegal item processing", 12000],
    //[27, "rebel", 26, 2, "Sly Refiner III", "9% faster illegal item processing", 7250],

    [28, "rebel", -1, 0, "Scrap Artisan I", "5% increased pay from selling vehicles to chop shop", 2000],
    [29, "rebel", 28, 1, "Scrap Artisan II", "9% increased pay from selling vehicles to chop shop", 5000],

    [30, "rebel", -1, 0, "Claim Jumper I", "5% decreased cost when claiming vehicles at chop shop", 2500],
    [31, "rebel", 30, 1, "Claim Jumper II", "9% decreased cost when claiming vehicles chop shop", 6000],

    [32, "rebel", -1, 0, "Plate Presser I", "Plates reduce prison time by 5%", 1500],
    [33, "rebel", 32, 1, "Plate Presser II", "Plates reduce prison time by 10%", 4000],

    [37, "rebel", -1, 0, "Ready to Roll I", "You respawn with a Defib, 3 Redgulls, and 2 FAKs", 15000],
    [38, "rebel", 37, 1, "Ready to Roll II", "Respawn with rook and 3 mags - purchase of tier III will remove this benefit", 30000],
    [39, "rebel", 38, 2, "Ready to Roll III", "Respawn with PDW and 3 mags - purchase of this tier will replace tier II", 50000],

    [43, "rebel", -1, 0, "Pocket Vehicles I", "Unlock Hatchback spawning in phone menu", 2000],
    [44, "rebel", 43, 1, "Pocket Vehicles II", "Unlock Hatchback Sport spawning in phone menu", 5000],
    [45, "rebel", 43, 1, "Pocket Vehicles III", "Unlock Offroad spawning in phone menu", 8000],
    [46, "rebel", 44, 2, "Pocket Vehicles IV", "Unlock Box Truck spawning in phone menu", 12000],
    [47, "rebel", 45, 2, "Pocket Vehicles V", "Unlock Qilin spawning in phone menu", 15000],
    [50, "rebel", 47, 3, "Pocket Vehicles VI", "Unlock Ifrit purchasing in phone menu", 25000],
    [48, "rebel", -1, 0, "Pocket Helicopter I", "Unlock Hummingbird purchasing in phone menu", 15000],
    [49, "rebel", 48, 1, "Pocket Helicopter II", "Unlock Orca purchasing in phone menu", 20000]

    // Medic - wait for now with this
    //[1, "medic", -1, 0, "Medic", "The rebel blaba.", 500],
    //[2, "medic", 1, 1, "Cool Medic", "Sure, why not.", 2000],
    //[3, "medic", 2, 2, "Improved Medic", "better cool", 10000]
];

private _talentVar = switch (_type) do {
  case "gang": {life_gang_talents};
  case "bh": {life_honor_talents};
  case "cop": {life_cop_talents};
  case "rebel": {life_infamy_talents};
  case "medic": {life_medic_talents};
};

private "_return";
switch (_mode) do {
    case "getSpecialitys": {
        _return = [];
        {
            if (_type isEqualTo (_x select 1)) then {_return pushBack _x};
        } forEach _prestigeArr;
    };

  case "getRowByID": {
    _return = [];
    {
      if (_type isEqualTo (_x select 1) && _toFind isEqualTo (_x select 0)) exitWith {_return = _x};
    } forEach _prestigeArr;
  };

  case "getChild": {
        _return = [];
        {
            if (_type isEqualTo (_x select 1) && _toFind isEqualTo (_x select 2) && (_x select 0) in _talentVar) exitWith { _return = _x; };
        } forEach _prestigeArr;
    };
};

_return;
