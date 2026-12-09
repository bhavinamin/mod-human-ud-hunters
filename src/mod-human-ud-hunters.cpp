/*
 * Copyright (C) 2016+ AzerothCore <www.azerothcore.org>, released under GNU AGPL v3 license:
 * https://github.com/azerothcore/azerothcore-wotlk/blob/master/LICENSE-AGPL3
 */

#include "Pet.h"
#include "Player.h"
#include "QuestDef.h"
#include "ScriptMgr.h"
#include "SpellScript.h"
#include "SpellScriptLoader.h"

namespace
{
struct TamingRodQuest
{
    uint32 AuraSpell;
    uint32 QuestId;
    uint32 FinalSpell;
    uint32 CreatureEntry;
};

// Each custom rod spell is a copy of the classic Taming Rod aura. The aura is
// removed after the tame channel completes; the matching final spell completes
// the module quest. Existing core-race taming rods are not touched.
constexpr TamingRodQuest TamingRodQuests[] =
{
    { 900100, 900004, 900200, 113   }, // Stonetusk Boar
    { 900101, 900005, 900201, 525   }, // Mangy Wolf
    { 900102, 900006, 900202, 822   }, // Young Forest Bear
    { 900103, 900007, 900203, 1547  }, // Decrepit Darkhound
    { 900104, 900008, 900204, 1548  }, // Cursed Darkhound
    { 900105, 900009, 900205, 900006 }  // Diseased Black Bear
};

class spell_hun_taming_rod_aura : public AuraScript
{
    PrepareAuraScript(spell_hun_taming_rod_aura);

    void HandleAfterRemove(AuraEffect const* /*aurEff*/, AuraEffectHandleModes /*mode*/)
    {
        Player* player = GetCaster() ? GetCaster()->ToPlayer() : nullptr;
        Unit* target = GetTarget();
        if (!player || !target)
            return;

        AuraApplication const* application = GetTargetApplication();
        if (application && application->GetRemoveMode() == AURA_REMOVE_BY_CANCEL)
            return;

        uint32 const spellId = GetId();
        for (TamingRodQuest const& rod : TamingRodQuests)
        {
            if (rod.AuraSpell != spellId || rod.CreatureEntry != target->GetEntry())
                continue;

            if (player->GetQuestStatus(rod.QuestId) != QUEST_STATUS_INCOMPLETE)
                return;

            player->CastSpell(target, rod.FinalSpell, true);
            player->SendSystemMessage("You have tamed " + target->GetName() + ".");
            player->SendSystemMessage("The Taming the Beast objective is complete. Return to your trainer.");
            if (player->GetQuestStatus(rod.QuestId) == QUEST_STATUS_INCOMPLETE)
                player->CompleteQuest(rod.QuestId);
            return;
        }
    }

    void Register() override
    {
        AfterEffectRemove += AuraEffectRemoveFn(
            spell_hun_taming_rod_aura::HandleAfterRemove,
            EFFECT_1, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};

void ApplyDiseasedBearScale(Pet* pet)
{
    if (!pet || pet->getPetType() != HUNTER_PET || pet->GetEntry() != 900006)
        return;

    // The Diseased Black Bear is a level-9 quest tame. Bear-family pets use
    // a level-scaled model; without this floor the level-9 scale is tiny.
    // 0.8034 is the Bear-family (4) model scale at level 30.
    constexpr float levelThirtyScale = 0.8034f;
    if (pet->GetNativeObjectScale() < levelThirtyScale)
        pet->SetObjectScale(levelThirtyScale);
}

class pet_diseased_bear_scale : public PetScript
{
public:
    pet_diseased_bear_scale() : PetScript("pet_diseased_bear_scale") { }

    void OnPetAddToWorld(Pet* pet) override
    {
        ApplyDiseasedBearScale(pet);
    }
};

class player_diseased_bear_scale : public PlayerScript
{
public:
    player_diseased_bear_scale() : PlayerScript("player_diseased_bear_scale") { }

    void OnPlayerAfterGuardianInitStatsForLevel(Player* /*player*/, Guardian* guardian) override
    {
        ApplyDiseasedBearScale(guardian ? guardian->ToPet() : nullptr);
    }
};
}

void AddSC_mod_human_ud_hunters()
{
    RegisterSpellScript(spell_hun_taming_rod_aura);
    new player_diseased_bear_scale();
    new pet_diseased_bear_scale();
}
