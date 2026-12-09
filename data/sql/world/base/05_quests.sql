-- mod-human-ud-hunters: the Hunter's Path, Taming the Beast, Training the Beast,
-- and the two readable class letters. Quest text uses $N for the player name and
-- $B$B for paragraph breaks.

DELETE FROM `creature_queststarter` WHERE `quest` BETWEEN 900000 AND 900011;
DELETE FROM `creature_questender`  WHERE `quest` BETWEEN 900000 AND 900011;
DELETE FROM `quest_offer_reward`   WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_request_items`  WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_details`        WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_template_addon` WHERE `ID` BETWEEN 900000 AND 900011;
DELETE FROM `quest_template`       WHERE `ID` BETWEEN 900000 AND 900011;

INSERT INTO `quest_template`
    (`ID`, `QuestType`, `QuestLevel`, `MinLevel`, `QuestSortID`, `QuestInfoID`, `SuggestedGroupNum`,
     `RewardNextQuest`, `RewardXPDifficulty`, `RewardMoney`, `RewardDisplaySpell`, `RewardSpell`,
     `StartItem`, `Flags`, `AllowableRaces`, `LogTitle`, `LogDescription`, `QuestDescription`,
     `QuestCompletionLog`, `RequiredItemId1`, `RequiredItemCount1`, `VerifiedBuild`)
VALUES
    -- Etched Letter (Human)
    (900000, 2, 1, 1, -261, 0, 0, 0, 3, 0, 0, 0, 900010, 0, 1,
     'Etched Letter',
     'Seek out Fealora Featherwind near Northshire Abbey.',
     'I was asked to bring this to your attention as soon as you returned from the kobold camps, $N. It appears to be a letter sealed with the insignia of Fealora Featherwind, our local huntsman..erm...woman. I wouldn''t hesitate to read it before you go about any other business here in the Abbey.',
     'Seek out Fealora Featherwind near Northshire Abbey.',
     0, 0, 0),
    -- Etched Scroll (Undead)
    (900001, 2, 1, 1, -261, 0, 0, 0, 3, 0, 0, 0, 900011, 0, 16,
     'Etched Scroll',
     'Find Albert Camus in Deathknell.',
     'Ah, while you were off dealing with the mindless Scourge, this scroll arrived for you. Albert Camus has spent a considerable amount of time with the Dark Lady''s rangers. Take some time to read it and seek him out.',
     'Find Albert Camus in Deathknell.',
     0, 0, 0),
    -- The Hunter's Path (Human)
    (900002, 2, -1, 10, -261, 0, 0, 900004, 1, 0, 0, 0, 0, 8, 1,
     'The Hunter''s Path',
     'Seek out Robert Rarrford at the Goldshire Inn.',
     'When it comes to the Defias Brotherhood shoot first, ask later - that''s what I always say.$B$BIf you''re going to track them down, you''ll need a trusty companion. No one knows like a good nose, that''s what I always say.$B$BWait I already said what I always say. If I always say one thing, I can''t always say another, right? Or can I? This is why I always hunt with Robert. He frequents the Goldshire Inn. Don''t ask why. That''s what I always say.',
     'Speak with Robert Rarrford at the Goldshire Inn.',
     0, 0, 0),
    -- The Hunter's Path (Undead)
    (900003, 2, -1, 10, -261, 0, 0, 900007, 1, 0, 0, 0, 0, 8, 16,
     'The Hunter''s Path',
     'Seek out Ariel Gamblor in Brill.',
     'The Dark Ranger''s path is often a lone one, the notch of our black arrows is often enough to land terror into our opponents. Someday you may join our ranks, but I also sense another path ahead of you.$B$BI was there that day, when Sylvanas raised Nathanos. A pitiful decaying corpse that became a terrifying force for our people. With blighthounds at his side, Nathanos''s hunt drove some of the most dangerous Scourge abominations back to their plagued lands - including his murderer.$B$B<Dark Ranger Clea narrows her eyes>$B$BAlbert Camus often joins us on our scouts. I sometimes think he is mad, the way he talks about vengeance and hunting. He spoke highly of a beast trainer in Brill. Seek her out.',
     'Speak with Ariel Gamblor in Brill.',
     0, 0, 0),
    -- Taming the Beast: Human 1 (Stonetusk Boar)
    (900004, 2, -1, 10, -261, 0, 0, 900005, 5, 0, 0, 0, 900000, 2, 1,
     'Taming the Beast',
     'Tame a stonetusk boar with the taming rod.',
     'Good, you found me. Sida''s note said you were ready to learn what it means to be a hunter.$B$BBefore you can call yourself one of us, you need a companion. The stonetusk boars in Elwynn are stubborn, strong, and too stupid to know when to run. That makes them excellent first pets.$B$BTake this taming rod. Find a stonetusk boar in the woods around Goldshire, use the rod on it, and return to me when the beast follows you.',
     'Return to Robert Rarrford at the Goldshire Inn.',
     900000, 1, 0),
    -- Taming the Beast: Human 2 (Mangy Wolf)
    (900005, 2, -1, 10, -261, 0, 0, 900006, 5, 0, 0, 0, 900001, 2, 1,
     'Taming the Beast',
     'Tame a mangy wolf with the taming rod.',
     'The mangy wolves of Elwynn are quick, cunning, and always hungry.$B$BThey run in the woods south of Goldshire. Take this rod and tame one. If you can earn a wolf''s respect, you''ll be a fearsome hunter indeed.',
     'Return to Robert Rarrford at the Goldshire Inn.',
     900001, 1, 0),
    -- Taming the Beast: Human 3 (Young Forest Bear)
    (900006, 2, -1, 10, -261, 0, 0, 0, 5, 0, 23356, 1579, 900002, 2, 1,
     'Taming the Beast',
     'Tame a young forest bear with the taming rod.',
     'The young forest bear is the last creature you must tame. They are not as quick as a wolf, but they are stubborn, powerful, and fierce.$B$BYou''ll find them in the woods around Elwynn. Take this rod and tame one. When you return, I''ll teach you the true bond between hunter and pet.',
     'Return to Robert Rarrford at the Goldshire Inn.',
     900002, 1, 0),
    -- Taming the Beast: Undead 1 (Decrepit Darkhound)
    (900007, 2, -1, 10, -261, 0, 0, 900008, 5, 0, 0, 0, 900003, 2, 16,
     'Taming the Beast',
     'Tame a decrepit darkhound with the taming rod.',
     'The Dark Rangers love going it alone, but I think you''ll need a beast with a nose for blood if you''re going to survive out here.$B$BThe decrepit darkhounds skulk in these glades. They''re mangy, half-starved things, but they know how to hunt.$B$BTake this rod and tame one.',
     'Return to Ariel Gamblor in Brill.',
     900003, 1, 0),
    -- Taming the Beast: Undead 2 (Cursed Darkhound)
    (900008, 2, -1, 10, -261, 0, 0, 900009, 5, 0, 0, 0, 900004, 2, 16,
     'Taming the Beast',
     'Tame a cursed darkhound with the taming rod.',
     'I know what you''re thinking.$B$BAnother darkhound? Well these cursed ones have, oh what''s the phrase... "that dog in them." If Nathanos trusted the hounds, so can you!',
     'Return to Ariel Gamblor in Brill.',
     900004, 1, 0),
    -- Taming the Beast: Undead 3 (Diseased Black Bear)
    (900009, 2, -1, 10, -261, 0, 0, 0, 5, 0, 23356, 1579, 900005, 2, 16,
     'Taming the Beast',
     'Tame a diseased black bear with the taming rod.',
     'The diseased black bears are not native to Tirisfal. Two of them have wandered down from the Western Plaguelands, drawn by the stench of the plague.$B$BThey are big, sick, and mean. Tame one. If you can earn its loyalty, nothing will stand against you.',
     'Return to Ariel Gamblor in Brill.',
     900005, 1, 0),
    -- Training the Beast (Human)
    (900010, 2, -1, 10, -261, 0, 0, 0, 3, 0, 23357, 5300, 0, 8, 1,
     'Training the Beast',
     'Speak with Karrina Mekenda in Stormwind.',
     'You now have the power to tame a pet, but you must also gain the skills to train it.$B$BUp the road is the magestic city of Stormwind. There you must speak to one of our dwarven allies, Karrina Mekenda. She''s the friendly sort and will give you the ability to train your new pet.$B$BTreat your companion well $N, few things compare to the loyalty of pets.',
     'Speak with Karrina Mekenda in Stormwind.',
     0, 0, 0),
    -- Training the Beast (Undead)
    (900011, 2, -1, 10, -261, 0, 0, 0, 3, 0, 23357, 5300, 0, 8, 16,
     'Training the Beast',
     'Speak with William Zagort in the Undercity.',
     'You''ve certainly got knack for taming the most wild of wildkin. I have no doubt that you will be train and raise a monsterous companion.$B$B<Ariel smirks>$B$BGo see William Zagort in the Undercity. He''ll teach you how to train your drago -- pet.',
     'Speak with William Zagort in the Undercity.',
     0, 0, 0);

INSERT INTO `quest_template_addon`
    (`ID`, `MaxLevel`, `AllowableClasses`, `SourceSpellID`, `PrevQuestID`, `NextQuestID`, `ExclusiveGroup`,
     `BreadcrumbForQuestId`, `RewardMailTemplateID`, `RewardMailDelay`, `RequiredSkillID`, `RequiredSkillPoints`,
     `RequiredMinRepFaction`, `RequiredMaxRepFaction`, `RequiredMinRepValue`, `RequiredMaxRepValue`,
     `ProvidedItemCount`, `SpecialFlags`)
VALUES
    (900000, 0, 4, 0, 7,   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 4),
    (900001, 0, 4, 0, 364, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 4),
    (900002, 0, 4, 0, 0,   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900003, 0, 4, 0, 0,   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900004, 0, 4, 0, 0,   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2),
    (900005, 0, 4, 0, 900004, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2),
    (900006, 0, 4, 0, 900005, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2),
    (900007, 0, 4, 0, 0,   0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2),
    (900008, 0, 4, 0, 900007, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2),
    (900009, 0, 4, 0, 900008, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 2),
    (900010, 0, 4, 0, 900006, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900011, 0, 4, 0, 900009, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

INSERT INTO `quest_offer_reward` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `RewardText`, `VerifiedBuild`) VALUES
    (900000, 0, 0, 0, 0, 0, 0, 0, 0,
     'I knew you would find your way to me. There is a certain determination in those who choose the path of the hunter. The roads beyond our cities are growing ever more dangerous.$B$BThese are troubled times for the people of Stormwind, and not every threat can be answered by a soldier''s blade or a guard''s shield. We need those who know the wilds, who can protect the innocent, and who have the courage to venture where others fear to tread.$B$BThere is much work to be done, hunter. Let us begin.', 0),
    (900001, 0, 0, 0, 0, 0, 0, 0, 0,
     'You must return to me if you are to hunt those who would oppose use. It may not look like it but these lands offer much to our benefit. Traverse them well, learn the terrain and its resources and perhaps even befriend some of its wildlife. Return to me when you''ve grown more powerful.$B$BAnd remember, $N - aim small, miss small.', 0),
    (900002, 0, 0, 0, 0, 0, 0, 0, 0,
     '"No one knows like a good nose?" That''s a new one. I''m not one to judge on vices, but I think Sida has spent a little too much time drinking with the dwarves.', 0),
    (900003, 0, 0, 0, 0, 0, 0, 0, 0,
     'Dark Ranger Clea? Never heard of her. She sounds cheerful.', 0),
    (900004, 0, 0, 0, 0, 0, 0, 0, 0,
     'Ha! Look at that. The boar has taken to you already.$B$BNow, let''s see if you can handle something with a little more bite.', 0),
    (900005, 0, 0, 0, 0, 0, 0, 0, 0,
     'Now that''s a hunter''s companion. A wolf knows when to strike and when to wait.$B$BBut can you handle something bigger?', 0),
    (900006, 0, 0, 0, 0, 0, 0, 0, 0,
     'You''ve done it. The bear has accepted you, and you''ve learned what it takes to earn a beast''s trust.$B$BFrom this day on, you can tame a pet of your own. Treat it well, and it will ride with you until the end.', 0),
    (900007, 0, 0, 0, 0, 0, 0, 0, 0,
     'Not bad. The hound follows you, and it hasn''t tried to eat you yet. That''s a start.$B$BA darkhound is a simple beast. Let''s see how you can handle something with a curse in its blood.', 0),
    (900008, 0, 0, 0, 0, 0, 0, 0, 0,
     'The beast has chosen you. Perhaps you do have what it takes.$B$BOne final test.', 0),
    (900009, 0, 0, 0, 0, 0, 0, 0, 0,
     'The bear is yours. You''ve done well.$B$BFrom now on, you can tame a pet of your own. A hunter without a companion is just a wanderer. But perhaps don''t tell the Dark Ranger that.', 0),
    (900010, 0, 0, 0, 0, 0, 0, 0, 0,
     'Well, you''ve tamed a beast. That''s the easy part.$B$BNow you need to learn how to train it. Feed it, heal it, and teach it to fight beside you. A pet is a partner and their loyalty is true treasure.', 0),
    (900011, 0, 0, 0, 0, 0, 0, 0, 0,
     'Ariel sent you didn''t she? She tends to send the sort who want to tame any and everything. As if this world is filled with cute little monsters to pocket. Take it from me kid, this world is dangerous. Train a companion who rides and dies with you.$B$B<William smiles wryly>$B$BHere''s some skills to teach you pet. Train it well and perhaps you''ll learn something from them.', 0);

INSERT INTO `quest_request_items` (`ID`, `EmoteOnComplete`, `EmoteOnIncomplete`, `CompletionText`, `VerifiedBuild`) VALUES
    (900000, 0, 0, NULL, 0),
    (900001, 0, 0, NULL, 0),
    (900002, 0, 0, NULL, 0),
    (900003, 0, 0, NULL, 0),
    (900004, 0, 0, 'The stonetusk boars root around the forest east of Goldshire. Use the taming rod on one and keep your nerve.', 0),
    (900005, 0, 0, 'The mangy wolves prowl the woods south of Goldshire. They''re fast, so don''t let one get behind you.', 0),
    (900006, 0, 0, 'The young forest bears keep to the woods in the east. Use the rod, and don''t let its size fool you.', 0),
    (900007, 0, 0, 'The decrepit darkhounds are never far from the graves. Find one and use the rod.', 0),
    (900008, 0, 0, 'The cursed darkhounds are quick to anger. Use the rod before it tears your throat out.', 0),
    (900009, 0, 0, 'The diseased bears have been spotted to the west. Use the rod, and keep your distance until it submits.', 0),
    (900010, 0, 0, NULL, 0),
    (900011, 0, 0, NULL, 0);

INSERT INTO `quest_details` (`ID`, `Emote1`, `Emote2`, `Emote3`, `Emote4`, `EmoteDelay1`, `EmoteDelay2`, `EmoteDelay3`, `EmoteDelay4`, `VerifiedBuild`) VALUES
    (900000, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900001, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900002, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900003, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900004, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900005, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900006, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900007, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900008, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900009, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900010, 0, 0, 0, 0, 0, 0, 0, 0, 0),
    (900011, 0, 0, 0, 0, 0, 0, 0, 0, 0);

INSERT INTO `creature_queststarter` (`id`, `quest`) VALUES
    (197,   900000),
    (1569,  900001),
    (900002, 900002),
    (36224, 900003),
    (900001, 900004),
    (900001, 900005),
    (900001, 900006),
    (900001, 900010),
    (900004, 900007),
    (900004, 900008),
    (900004, 900009),
    (900004, 900011);

INSERT INTO `creature_questender` (`id`, `quest`) VALUES
    (900000, 900000),
    (900003, 900001),
    (900001, 900002),
    (900004, 900003),
    (900001, 900004),
    (900001, 900005),
    (900001, 900006),
    (900004, 900007),
    (900004, 900008),
    (900004, 900009),
    (2879,   900010),
    (900005, 900011);

DELETE FROM `spell_script_names`
WHERE `ScriptName` IN ('spell_hun_taming_rod_quest', 'spell_hun_taming_rod_aura');
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
    (900100, 'spell_hun_taming_rod_aura'),
    (900101, 'spell_hun_taming_rod_aura'),
    (900102, 'spell_hun_taming_rod_aura'),
    (900103, 'spell_hun_taming_rod_aura'),
    (900104, 'spell_hun_taming_rod_aura'),
    (900105, 'spell_hun_taming_rod_aura');

DELETE FROM `spell_script_names` WHERE `spell_id` BETWEEN 900200 AND 900205;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`) VALUES
    (900200, 'spell_hun_taming_the_beast'),
    (900201, 'spell_hun_taming_the_beast'),
    (900202, 'spell_hun_taming_the_beast'),
    (900203, 'spell_hun_taming_the_beast'),
    (900204, 'spell_hun_taming_the_beast'),
    (900205, 'spell_hun_taming_the_beast');
