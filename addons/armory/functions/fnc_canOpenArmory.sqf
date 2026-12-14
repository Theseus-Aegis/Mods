#include "..\script_component.hpp"
/*
 * Author: Jonpas
 * Checks if armory can be opened (this server has an Armory, and it is not in use by someone else).
 *
 * Arguments:
 * 0: Object <OBJECT>
 *
 * Return Value:
 * Can Open Armory <BOOL>
 *
 * Example:
 * [object] call tac_armory_fnc_canOpenArmory
 *
 * Public: No
 */

params ["_object"];

missionNamespace getVariable [QEGVAR(apollo,armory), true]
&& {isNil {_object getVariable QGVAR(inUse)}}
