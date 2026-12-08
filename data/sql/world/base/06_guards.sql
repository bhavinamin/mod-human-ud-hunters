-- mod-human-ud-hunters: city guard class-trainer directions.
-- Apply after mod-individual-progression, which rewrites Undercity menus 2847-2849.

-- Stormwind's class-trainer menu already has a Hunter entry; point it at Sida's
-- new Dwarven District location.
UPDATE `points_of_interest`
SET `PositionX` = -8425.586,
    `PositionY` = 574.8405,
    `Name` = 'Stormwind Hunter Trainers'
WHERE `ID` = 33;

UPDATE `gossip_menu_option`
SET `ActionPoiID` = 33
WHERE `MenuID` = 3519 AND `OptionID` = 1;

-- Add the guard's spoken reply after the Hunter selection. Clone an existing
-- npc_text row so all required non-null columns are populated.
DELETE FROM `npc_text` WHERE `ID` IN (900001, 900002, 900003);
DROP TEMPORARY TABLE IF EXISTS `tmp_hunter_guard_text`;
CREATE TEMPORARY TABLE `tmp_hunter_guard_text` AS
    SELECT * FROM `npc_text` WHERE `ID` = 12158;

UPDATE `tmp_hunter_guard_text`
SET `ID` = 900001,
    `text0_0` = 'Ah yes. You can find Sida Woolfred who can train you further. I have marked their location on your map.',
    `text0_1` = 'Ah yes. You can find Sida Woolfred who can train you further. I have marked their location on your map.',
    `BroadcastTextID0` = 0,
    `lang0` = 0,
    `Probability0` = 1.0;
INSERT INTO `npc_text` SELECT * FROM `tmp_hunter_guard_text`;

UPDATE `tmp_hunter_guard_text`
SET `ID` = 900002,
    `text0_0` = 'Ah yes. You can find Sida Woolfred who can train you further. I have marked their location on your map.',
    `text0_1` = 'Ah yes. You can find Sida Woolfred who can train you further. I have marked their location on your map.',
    `BroadcastTextID0` = 0,
    `lang0` = 0,
    `Probability0` = 1.0;
INSERT INTO `npc_text` SELECT * FROM `tmp_hunter_guard_text`;

UPDATE `tmp_hunter_guard_text`
SET `ID` = 900003,
    `text0_0` = 'Ah yes. You can find Dark Ranger Clea who can train you further. I have marked their location on your map.',
    `text0_1` = 'Ah yes. You can find Dark Ranger Clea who can train you further. I have marked their location on your map.',
    `BroadcastTextID0` = 0,
    `lang0` = 0,
    `Probability0` = 1.0;
INSERT INTO `npc_text` SELECT * FROM `tmp_hunter_guard_text`;

DROP TEMPORARY TABLE `tmp_hunter_guard_text`;

DELETE FROM `gossip_menu` WHERE `MenuID` IN (900001, 900002, 900003);
INSERT INTO `gossip_menu` (`MenuID`, `TextID`) VALUES
    (900001, 900001),
    (900002, 900002),
    (900003, 900003);

UPDATE `gossip_menu` SET `TextID` = 900001 WHERE `MenuID` = 408;
UPDATE `gossip_menu` SET `TextID` = 900002 WHERE `MenuID` = 3512;

-- Undercity's class-trainer menu has no Hunter option. Add one pointing at
-- Clea's Undercity spawn.
DELETE FROM `points_of_interest` WHERE `ID` = 9000;
INSERT INTO `points_of_interest` (`ID`, `PositionX`, `PositionY`, `Icon`, `Flags`, `Importance`, `Name`)
VALUES
    (9000, 1394.6428, 97.827545, 7, 99, 0, 'Undercity Hunter Trainers');

DELETE FROM `gossip_menu_option` WHERE `MenuID` = 2848 AND `OptionID` = 1;
INSERT INTO `gossip_menu_option`
    (`MenuID`, `OptionID`, `OptionIcon`, `OptionText`, `OptionBroadcastTextID`,
     `OptionType`, `OptionNpcFlag`, `ActionMenuID`, `ActionPoiID`, `BoxCoded`,
     `BoxMoney`, `BoxText`, `BoxBroadcastTextID`, `VerifiedBuild`)
VALUES
    (2848, 1, 0, 'Hunter', 0, 1, 1, 900003, 9000, 0, 0, NULL, 0, 0);
