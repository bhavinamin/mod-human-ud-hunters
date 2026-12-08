-- mod-human-ud-hunters: readable letters and the six Taming Rod items.

DELETE FROM `item_template` WHERE `entry` BETWEEN 900000 AND 900011;
INSERT INTO `item_template`
    (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`,
     `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`,
     `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `maxcount`, `stackable`,
     `bonding`, `description`, `PageText`, `startquest`, `Material`, `sheath`,
     `RandomProperty`, `RandomSuffix`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`,
     `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `VerifiedBuild`)
VALUES
    (900000, 12, 0, -1, 'Taming Rod', 26595, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 0, 0, -1, 0, 0, 0, 900100, 0, 3, 0, -1, 0, -1, 0),
    (900001, 12, 0, -1, 'Taming Rod', 26595, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 0, 0, -1, 0, 0, 0, 900101, 0, 3, 0, -1, 0, -1, 0),
    (900002, 12, 0, -1, 'Taming Rod', 26595, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 0, 0, -1, 0, 0, 0, 900102, 0, 3, 0, -1, 0, -1, 0),
    (900003, 12, 0, -1, 'Taming Rod', 26595, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 0, 0, -1, 0, 0, 0, 900103, 0, 3, 0, -1, 0, -1, 0),
    (900004, 12, 0, -1, 'Taming Rod', 26595, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 0, 0, -1, 0, 0, 0, 900104, 0, 3, 0, -1, 0, -1, 0),
    (900005, 12, 0, -1, 'Taming Rod', 26595, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 0, 0, -1, 0, 0, 0, 900105, 0, 3, 0, -1, 0, -1, 0),
    (900010, 12, 0, -1, 'Etched Letter', 3093, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 900000, 0, -1, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0),
    (900011, 12, 0, -1, 'Etched Scroll', 7798, 1, 0, 0, 1, 0, 0, 0, -1, -1, 1, 1, 0, 1, 0, '', 900001, 0, -1, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0);

DELETE FROM `page_text` WHERE `ID` IN (900000, 900001);
INSERT INTO `page_text` (`ID`, `Text`, `NextPageID`, `VerifiedBuild`) VALUES
    (900000,
     'Greetings Hunter, $B$BThe roads of Elwynn are not as safe as they once were. Bandits haunt the woods, their numbers ever-growing and the beasts of the forest have emboldened of late.$B$BYou are one of our hunters. You must learn to read the land as well as any scout, to track your quarry as surely as any bounty hunter, and to defend those who cannot defend themselves. A good hunter knows when to draw their gun and let companions of the forest reveal the way.$B$BThere is much to learn, and the people of Stormwind have need of those who can walk beyond its walls without fear. Seek me out I shall see that you are prepared for the road ahead.$B$B- Marshal McBride',
     0, 0),
    (900001,
     'Greetings Hunter, $B$BWe have yet to find a home in this world, $N. We shelter among these glades and our Undercity thanks to Sylvanas but it is not safe. Our border posts suffer nightly attacks from the Scourge. The Scarlet Crusade marches on seeking to eradicate our kin. Their ruthless zealotry blinds them to who we once were and who we are now. And our emissaries to this "Alliance" have never returned.$B$BIn time, you will bolster the ranks of our Dark Lady''s rangers and perhaps one day our predators shall become our prey.$B$BSeek me out in Deathknell. We have work to do.$B$B- Shadow Priest Sarvis',
     0, 0);
