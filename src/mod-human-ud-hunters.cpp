/*
 * Copyright (C) 2016+ AzerothCore <www.azerothcore.org>, released under GNU AGPL v3 license:
 * https://github.com/azerothcore/azerothcore-wotlk/blob/master/LICENSE-AGPL3
 */

#include "Pet.h"
#include "PetPackets.h"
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

// The Diseased Black Bear is a level-9 quest tame whose template is a copy of a
// much higher-level bear. Its original model scale is 1.0; the normal pet
// family scale would shrink it. It also inherits family abilities that are not
// valid at level 9 (Claw Rank 2 and Swipe). Suppress those notifications while
// the level-up spell list is applied, then keep only Growl on the finished pet.
constexpr uint32 DISEASED_BEAR_ENTRY = 900006;
constexpr uint32 DISEASED_BEAR_GROWL = 2649;
constexpr uint32 DISEASED_BEAR_CLAW = 16828;
constexpr uint32 DISEASED_BEAR_SWIPE = 50256;

void PrepareDiseasedBear(Pet* pet)
{
    if (!pet || pet->getPetType() != HUNTER_PET || pet->GetEntry() != DISEASED_BEAR_ENTRY)
        return;

    if (pet->GetLevel() <= 9)
        pet->SetLoading(true); // suppress per-spell learned packets during init

    pet->SetObjectScale(1.0f);
}

void FinishDiseasedBear(Pet* pet)
{
    if (!pet || pet->getPetType() != HUNTER_PET || pet->GetEntry() != DISEASED_BEAR_ENTRY)
        return;

    pet->SetObjectScale(1.0f);

    if (pet->GetLevel() <= 9)
    {
        pet->unlearnSpell(DISEASED_BEAR_CLAW, false, true);
        pet->unlearnSpell(DISEASED_BEAR_SWIPE, false, true);
        pet->SetLoading(false);

        if (Player* owner = pet->GetOwner())
        {
            if (pet->m_spells.find(DISEASED_BEAR_GROWL) != pet->m_spells.end())
            {
                WorldPackets::Pet::PetLearnedSpell packet;
                packet.SpellID = DISEASED_BEAR_GROWL;
                owner->SendDirectMessage(packet.Write());
            }
            owner->PetSpellInitialize();
        }
    }
}

class pet_diseased_bear : public PetScript
{
public:
    pet_diseased_bear() : PetScript("pet_diseased_bear") { }

    void OnPetAddToWorld(Pet* pet) override
    {
        FinishDiseasedBear(pet);
    }
};

class player_diseased_bear : public PlayerScript
{
public:
    player_diseased_bear() : PlayerScript("player_diseased_bear") { }

    void OnPlayerAfterGuardianInitStatsForLevel(Player* /*player*/, Guardian* guardian) override
    {
        PrepareDiseasedBear(guardian ? guardian->ToPet() : nullptr);
    }
};
}

void AddSC_mod_human_ud_hunters()
{
    RegisterSpellScript(spell_hun_taming_rod_aura);
    new player_diseased_bear();
    new pet_diseased_bear();
}
