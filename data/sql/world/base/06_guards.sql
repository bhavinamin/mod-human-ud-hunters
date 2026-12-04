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
    (2848, 1, 0, 'Hunter', 0, 1, 1, 0, 9000, 0, 0, NULL, 0, 0);
