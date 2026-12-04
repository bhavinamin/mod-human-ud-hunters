-- mod-human-ud-hunters: uninstall.
-- Removes every row added by this module and restores the repurposed NPC.

DELETE FROM `spell_script_names` WHERE `ScriptName` = 'spell_hun_taming_rod_quest';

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
DELETE FROM `creature` WHERE `guid` BETWEEN 9000000 AND 9000010;
DELETE FROM `creature_template` WHERE `entry` BETWEEN 900000 AND 900008;

UPDATE `creature_template` SET `npcflag` = 0 WHERE `entry` = 36224;
UPDATE `creature_template` SET `npcflag` = 49 WHERE `entry` = 2879;

DELETE FROM `item_template` WHERE `entry` BETWEEN 900000 AND 900011;
DELETE FROM `page_text` WHERE `ID` IN (900000, 900001);
DELETE FROM `item_dbc` WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `skillraceclassinfo_dbc` WHERE `ID` BETWEEN 900000 AND 900002;

DELETE FROM `playercreateinfo_item` WHERE (`race`, `class`) IN ((1, 3), (5, 3));
DELETE FROM `playercreateinfo_skills`
WHERE `classMask` = 4
  AND `skill` IN (45, 46, 173, 226)
  AND `raceMask` IN (1, 16, 17);
DELETE FROM `playercreateinfo_action` WHERE (`race`, `class`) IN ((1, 3), (5, 3));
DELETE FROM `playercreateinfo` WHERE (`race`, `class`) IN ((1, 3), (5, 3));
