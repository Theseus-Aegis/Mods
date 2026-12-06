#include "..\script_component.hpp"
/*
 * Author: Mike, Jonpas
 * Orders any artillery to fire on a given target, each round will be fired on a different point on a random marker provided.
 * If the amount is 0 it will choose randomly between 1-8.
 * Ammo Types are HE (0), Smoke (1) and Illumination OR Cluster (3), Illumination is only available to D30 and Mortars. Cluster munitions are available to cannon based artillery.
 * Supersedes the old mortarStrike function.
 *
 * Call on the server.
 *
 * Arguments:
 * 0: Artillery <OBJECT>
 * 1: Marker Array <ARRAY>
 * 2: Rounds to fire <NUMBER>
 * 3: Ammo Type <NUMBER>
 * 4: Only impact perimeter <BOOL>
 *
 * Return Value:
 * 0: ETA (seconds) <NUMBER>
 * 1: Amount <NUMBER>
 *
 * Examples:
 * [Mortar, ["My_Marker", "My_Marker_1"], 5, 0] call MFUNC(artillery)
 * [Rocket_Artillery, GVAR(markerArray)] call MFUNC(artillery)
 */

params ["_artillery", "_markersArray", ["_amount", 0], ["_ammoType", 0], ["_onlyImpactPerimeter", true]];

if (!isServer) exitWith {};

// All supported artillery types handle the ammo and delays in a different function.
[_artillery, _ammoType] call FUNC(artilleryInfo) params ["_delay", "_ammo", "_unsupported", "_isMortar"];

if (is3DENPreview) then {
    // Unsupported Artillery Type
    if (_unsupported) exitWith {
        ERROR_MSG_1("Artillery: %1 is not supported by this function.",_artillery);
    };

    // Disable relevant ace setting if used by mortars.
    if (_isMortar && ace_mk6mortar_useAmmoHandling) exitWith {
        WARNING("ACE Ammo Handling setting is enabled.");
    };

    // Error on marker being incorrect type
    private _invalidMarker = _markersArray findIf {!(markerShape _x in ["RECTANGLE", "ELLIPSE"])};
    if (_invalidMarker != -1) exitWith {
        private _failedMarker = _markersArray select _invalidMarker;
        ERROR_MSG_1("Marker: %1 is not an area marker (rectangle or ellipse)",_failedMarker);
    };

    // Warn on first out of range marker found
    private _outOfRange = _markersArray findIf {!((getMarkerPos _x) inRangeOfArtillery [[_artillery], _ammo])};
    if (_outOfRange != -1) exitWith {
        WARNING_1("Marker Index: %1 is out of range of Artillery",_outOfRange);
    };
};

private _gunner = gunner _artillery;
private _eta = 0;

// Randomised amount
if (_amount == 0) then {
    _amount = floor (random 8 + 1);
};

for "_i" from 0 to _amount - 1 do {
    private _position = [selectRandom _markersArray, _onlyImpactPerimeter] call CBA_fnc_randPosArea;
    _eta = round (_artillery getArtilleryETA [_position, _ammo]);
    [{
        params ["_artillery", "_position", "_ammo", "_gunner"];
        [QGVAR(doArtilleryFire), [_gunner, [_position, _ammo, 1]], _gunner] call CBA_fnc_targetEvent;
        [QGVAR(setVehicleAmmo), [_artillery, 1], _artillery] call CBA_fnc_targetEvent;
    }, [_artillery, _position, _ammo, _gunner], _i * _delay] call CBA_fnc_waitAndExecute;
};


[_eta, _amount]
