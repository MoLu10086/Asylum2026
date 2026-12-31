// File: fn_paroleCfg.sqf
// Description: Tunables for the APD parole system, read by both the mission and life_server. The server is the authority; the client values only drive the scroll action and messages.

params [
	["_mode", "", [""]]
];

private _return = switch (_mode) do {
	// Minimum cop level allowed to offer parole. 3 = Corporal.
	case "minCopLevel": {3};

	// A civilian must be wanted for at least this much to be offered parole.
	case "minBounty": {50000};

	// How long parole lasts once accepted, in seconds.
	case "duration": {3600};

	// While on parole, a bounty above this amount is a violation.
	case "violationBounty": {10000};

	// How long an offer stays open for the civilian to accept, in seconds.
	case "offerTimeout": {60};

	// Seconds between tracking bracelet pings once parole has been violated.
	case "trackInterval": {120};

	// Hard cap on how long the bracelet keeps pinging after a violation, in seconds. 0 = no cap, it stops only once they settle up.
	case "trackDuration": {0};

	// Charge applied on violation. Value/jail time live in fn_wantedChargesConfig.
	case "violationCharge": {"parole_violation"};

	default {0};
};

_return;
