#include "..\script_component.hpp"
/*
 * Author: Mike
 * Will provide relevant ammo types and delays for artillery.
 * Delay is the default time it takes to fire 1 round, with an extra bit of delay added on to ensure all rounds are actually fired. Usually some rounds are missed because the setup time is too long.
 *
 * Call on the server.
 *
 * Arguments:
 * 0: Artillery <OBJECT>
 * 1: Ammo Type <NUMBER>
 *
 * Return Value:
 * 0: Delay <NUMBER>
 * 1: Ammo <STRING>
 * 2: Supported <BOOL>
 * 3: Is Mortar <BOOL>
 *
 * Examples:
 * [Mortar_1, 0] call MFUNC(artilleryInfo)
 * [Rocket_Artillery, 0] call MFUNC(artilleryInfo)
 */

params ["_artillery", "_ammoType"];

private _artilleryType = typeOf _artillery;
private _delay = 0;
private _ammo = "";
private _unsupported = false;
private _isMortar = false;

switch true do {
    case (_artilleryType isKindOf "Mortar_01_base_F"): {
        private _ammoTypes = ["8Rnd_82mm_Mo_shells", "8Rnd_82mm_Mo_Smoke_white", "8Rnd_82mm_Mo_Flare_white"];
        _ammo = _ammoTypes select _ammoType;
        _delay = 2.5;
        _isMortar = true;
    };
    case (_artilleryType isKindOf "CUP_D30_base"): {
        private _ammoTypes = ["CUP_30Rnd_122mmHE_D30_M", "CUP_30Rnd_122mmSMOKE_D30_M", "CUP_30Rnd_122mmILLUM_D30_M"];
        _ammo = _ammoTypes select _ammoType;
        _delay = 13; // 10 for prep time.
    };
    case (_artilleryType isKindOf "MBT_01_mlrs_base_F"): {
        _ammo = "12Rnd_230mm_rockets";
        _delay = 13; // 11 for prep time.
    };
    case (_artilleryType isKindOf "MBT_01_arty_base_F"): {
        private _ammoTypes = ["32Rnd_155mm_Mo_shells", "6Rnd_155mm_Mo_smoke", "2Rnd_155mm_Mo_Cluster"];
        _ammo = _ammoTypes select _ammoType;
        _delay = 14; // 12 for prep time.
    };
    case (_artilleryType isKindOf "MBT_02_arty_base_F"): {
        private _ammoTypes = ["32Rnd_155mm_Mo_shells_O", "6Rnd_155mm_Mo_smoke_O", "2Rnd_155mm_Mo_Cluster_O"];
        _ammo = _ammoTypes select _ammoType;
        _delay = 14; // 12 for prep time.
    };
    case (_artilleryType isKindOf "Truck_02_MRL_base_F"): {
        _ammo = "12Rnd_230mm_rockets";
        _delay = 7; // 5 for prep time.
    };
    default { _unsupported = true };
};

[_delay, _ammo, _unsupported, _isMortar]
