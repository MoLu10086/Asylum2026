/*
	CfgBlueprints

	Blueprints are 0 weight virtual items that players find while doing activities.
	They are consumed by crafting - see fn_recipeDetail.sqf for which recipes want them.

	Everything a designer needs to tune lives in this file:
		- what blueprints exist
		- where each one can be found
		- the % chance it drops on a successful action tick at that source

	Read through life_fnc_blueprintCfg, never by poking at the config directly.

	Adding a blueprint:
		1. Add a class under Blueprints with a sources[] entry per activity it drops at.
		2. Add the recipes that consume it to fn_recipeDetail.sqf as ["life_inv_<class>", n].
	The virtual item itself is generated from this config, so there is nothing to
	register in fn_virtItemCfg.sqf.
*/

class CfgBlueprints {
	// Scales every drop chance in this file. Bump for events, set to 0 to switch
	// blueprint drops off server wide without touching any of the source entries.
	dropChanceMultiplier = 0;

	// Seconds a player must wait between blueprint drops, regardless of source.
	// Stops a single long gathering session from raining blueprints.
	dropCooldown = 90;

	/*
		Sources - one per activity that can drop a blueprint.

		The name of the class is the source id passed to life_fnc_blueprintRoll.
		enabled    - 0 disables every blueprint drop at this source
		multiplier - scales the chances the blueprints declare for this source,
					 so a whole activity can be tuned from one place
	*/
	class Sources {
		class gather_mine        { displayName = "Mining";            enabled = 1; multiplier = 1; };
		class gather_rock        { displayName = "Rock Quarry";       enabled = 1; multiplier = 1; };
		class gather_oil         { displayName = "Oil Field";         enabled = 1; multiplier = 1; };
		class gather_salt        { displayName = "Salt Flat";         enabled = 1; multiplier = 1; };
		class gather_oyster      { displayName = "Oyster Bed";        enabled = 1; multiplier = 1; };
		class gather_orchard     { displayName = "Orchard";           enabled = 1; multiplier = 1; };
		class gather_drugs       { displayName = "Drug Field";        enabled = 1; multiplier = 1; };
		class gather_tobacco     { displayName = "Tobacco Field";     enabled = 1; multiplier = 1; };
		class searchwreck        { displayName = "Shipwreck Search";  enabled = 1; multiplier = 1.5; };
	};

	/*
		Blueprints

		displayName - shown in the factory UI, inventory and the drop message
		icon        - inventory icon, relative to the mission root
		              Fragments: icons\bpFrag<Azure|Emerald|Amber|Violet><1-3>.paa
		              Completed: icons\bpFull<Azure|Emerald|Amber|Violet>.paa, or the one-offs
		                         icons\bpFull<Turret|Armor|Charge|Mast>.paa
		buyPrice    - OPTIONAL. Set it and a CfgVirtualShops shop can stock this blueprint.
		              Omitted means unbuyable. Blueprints never have a sell price.
		rarity      - flavour only for now, drives the colour of the drop message
		weight      - OPTIONAL, defaults to 1. Blueprints count against carry weight and
		              the item count monitor exactly like any other virtual item.
		maxHeld     - a player stops receiving drops of this blueprint at this many.
					  A second bound on top of carry weight, so no one hoards the set.
		sources[]   - {source id, % chance on a successful action tick at that source}
					  A blueprint that lists no sources can never be found.
	*/
	class Blueprints {
		// Three distinct pieces of the same sheet -- one of each combines into bp_huronC.
		// Equal rates, so no single piece is the bottleneck. Sources are illegal gathering only;
		// the workshop vault, the UFO and the drug container award a random piece server side.
		class bp_huronF1 {
			displayName = "Huron Blueprint Fragment 1";
			icon = "icons\bpFragAzure1.paa";
			// The only piece the workshop sells -- 2 and 3 still have to be found.
			buyPrice = 500000;
			rarity = "rare";
			maxHeld = 8;
			sources[] = {
				{"gather_drugs", 0.35}
			};
		};
		class bp_huronF2 {
			displayName = "Huron Blueprint Fragment 2";
			icon = "icons\bpFragAzure2.paa";
			rarity = "rare";
			maxHeld = 8;
			sources[] = {
				{"gather_drugs", 0.35}
			};
		};
		class bp_huronF3 {
			displayName = "Huron Blueprint Fragment 3";
			icon = "icons\bpFragAzure3.paa";
			rarity = "rare";
			maxHeld = 8;
			sources[] = {
				{"gather_drugs", 0.35}
			};
		};

		// No sources, so it can only ever come from combining fragments at the workshop NPC.
		class bp_huronC {
			displayName = "Huron Blueprint";
			icon = "icons\bpFullAzure.paa";
			rarity = "rare";
			maxHeld = 4;
			sources[] = {};
		};

		// The seven shipped blueprints are commented out as a template -- add your own above.
		// Uncomment a class here and its matching line in fn_recipeDetail.sqf to bring it back.
		/*
		class bp_armorPlating {
			displayName = "Blueprint: Composite Armour Plating";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "rare";
			maxHeld = 8;
			sources[] = {
				{"gather_mine", 0.10},
				{"gather_prisonmetal", 0.20},
				{"searchwreck", 0.15}
			};
		};

		class bp_rotorAssembly {
			displayName = "Blueprint: Rotor Assembly";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "rare";
			maxHeld = 8;
			sources[] = {
				{"gather_mine", 0.10},
				{"gather_oil", 0.15},
				{"searchwreck", 0.15}
			};
		};

		class bp_precisionBarrel {
			displayName = "Blueprint: Precision Barrel";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "uncommon";
			maxHeld = 12;
			sources[] = {
				{"gather_mine", 0.25},
				{"gather_drugs", 0.20},
				{"gather_prisonmetal", 0.30}
			};
		};

		class bp_machinedReceiver {
			displayName = "Blueprint: Machined Receiver";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "uncommon";
			maxHeld = 12;
			sources[] = {
				{"gather_mine", 0.25},
				{"gather_rock", 0.20},
				{"gather_prisonmetal", 0.30}
			};
		};

		class bp_ballisticWeave {
			displayName = "Blueprint: Reinforced Ballistic Weave";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "rare";
			maxHeld = 8;
			sources[] = {
				{"gather_drugs", 0.15},
				{"gather_oyster", 0.10},
				{"searchwreck", 0.20}
			};
		};

		class bp_guidanceModule {
			displayName = "Blueprint: Guidance Module";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "rare";
			maxHeld = 6;
			sources[] = {
				{"gather_oil", 0.10},
				{"gather_salt", 0.10},
				{"searchwreck", 0.15}
			};
		};

		class bp_refinedComponents {
			displayName = "Blueprint: Refined Components";
			icon = "icons\treasuremap.paa"; // PLACEHOLDER - awaiting blueprint art
			rarity = "common";
			maxHeld = 20;
			sources[] = {
				{"gather_mine", 0.50},
				{"gather_rock", 0.50},
				{"gather_oil", 0.40},
				{"gather_salt", 0.40},
				{"gather_orchard", 0.30},
				{"gather_oyster", 0.30},
				{"gather_drugs", 0.40},
				{"gather_tobacco", 0.30},
				{"gather_prisonmetal", 0.50},
				{"searchwreck", 0.40}
			};
		};
		*/
	};
};
