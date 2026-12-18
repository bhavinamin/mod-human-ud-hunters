-- mod-human-ud-hunters: uninstall.
-- Removes every row added by this module and restores the repurposed NPC.

DELETE FROM `spell_script_names` WHERE `ScriptName` IN ('spell_hun_taming_rod_quest', 'spell_hun_taming_rod_aura');

DELETE FROM `creature_queststarter` WHERE `quest` BETWEEN 900000 AND 900011;
DELETE FROM `creature_questender`  WHERE `quest` BETWEEN 900000 AND 900011;
DELETE FROM `quest_offer_reward`   WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_request_items`  WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_details`        WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_template_addon` WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_template`       WHERE `ID` BETWEEN 900000 AND 900011;

DELETE FROM `creature_default_trainer` WHERE `CreatureId` BETWEEN 900000 AND 900005 OR `CreatureId` = 36224;
DELETE FROM `creature_equip_template` WHERE `CreatureID` BETWEEN 900000 AND 900005;
DELETE FROM `creature_template_model` WHERE `CreatureID` BETWEEN 900000 AND 900008;
DELETE FROM `creature` WHERE `guid` BETWEEN 9000000 AND 9000010 OR `guid` = 9000016;
DELETE FROM `creature_template` WHERE `entry` BETWEEN 900000 AND 900008;

UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 36224;
UPDATE `creature_template` SET `type` = 3, `family` = 0, `type_flags` = 0 WHERE `entry` IN (1547, 1548);
UPDATE `creature_template` SET `npcflag` = 49 WHERE `entry` = 2879;

DELETE FROM `item_template` WHERE `entry` BETWEEN 900000 AND 900011;
DELETE FROM `page_text` WHERE `ID` IN (900000, 900001);
DELETE FROM `item_dbc` WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `skillraceclassinfo_dbc` WHERE `ID` BETWEEN 900000 AND 900004;
DELETE FROM `spell_dbc` WHERE `ID` BETWEEN 900100 AND 900105 OR `ID` BETWEEN 900200 AND 900205;
DELETE FROM `creaturefamily_dbc` WHERE `ID` = 100;

DELETE FROM `playercreateinfo_item`
WHERE (`raceMask`, `classMask`) IN ((1, 4), (16, 4))
   OR ((`raceMask`, `classMask`) IN ((1, 3), (5, 3)) AND `Note` = 'mod-human-ud-hunters');
DELETE FROM `playercreateinfo_skills`
WHERE `classMask` = 4
  AND `skill` IN (45, 46, 55, 173, 226)
  AND `raceMask` IN (1, 16, 17);
DELETE FROM `playercreateinfo_action`
WHERE (`raceMask`, `classMask`) IN ((1, 4), (16, 4))
   OR ((`raceMask`, `classMask`) IN ((1, 3), (5, 3))
       AND `button` IN (0, 1, 2, 3)
       AND `action` IN (6603, 2973, 75, 59752, 20577));
DELETE FROM `playercreateinfo`
WHERE (`raceMask`, `classMask`) IN ((1, 4), (16, 4))
   OR ((`raceMask`, `classMask`) = (1, 3) AND `map` = 0 AND `zone` = 12)
   OR ((`raceMask`, `classMask`) = (5, 3) AND `map` = 0 AND `zone` = 85);

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 2848 AND `OptionID` = 1;
DELETE FROM `points_of_interest` WHERE `ID` = 9000;
DELETE FROM `npc_text` WHERE `ID` IN (900001, 900002, 900003);
DELETE FROM `gossip_menu` WHERE `MenuID` IN (900001, 900002, 900003);
UPDATE `gossip_menu` SET `TextID` = 905 WHERE `MenuID` = 408;
UPDATE `gossip_menu` SET `TextID` = 4266 WHERE `MenuID` = 3512;
UPDATE `points_of_interest`
SET `PositionX` = -8430.0, `PositionY` = 559.87, `Name` = 'Hunter Lodge'
WHERE `ID` = 33;
UPDATE `gossip_menu_option`
SET `ActionPoiID` = 0
WHERE `MenuID` = 3519 AND `OptionID` = 1;
