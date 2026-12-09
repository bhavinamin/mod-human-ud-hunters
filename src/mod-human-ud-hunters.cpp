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

// The Diseased Black Bear uses a custom, spell-less pet family so that family
// level-up data cannot grant Claw/Swipe at low level. Growl is taught explicitly
// and the family scale is fixed at 1.0 in the client/server DBC data.
constexpr uint32 DISEASED_BEAR_ENTRY = 900006;
constexpr uint32 DISEASED_BEAR_GROWL = 2649;

class pet_diseased_bear : public PetScript
{
public:
    pet_diseased_bear() : PetScript("pet_diseased_bear") { }

    void OnPetAddToWorld(Pet* pet) override
    {
        if (!pet || pet->getPetType() != HUNTER_PET || pet->GetEntry() != DISEASED_BEAR_ENTRY)
            return;

        pet->unlearnSpell(16828, false, true); // Claw (Rank 2)
        pet->unlearnSpell(50256, false, true); // Swipe (Rank 1)

        if (pet->m_spells.find(DISEASED_BEAR_GROWL) == pet->m_spells.end())
        {
            pet->learnSpell(DISEASED_BEAR_GROWL);
            if (Player* owner = pet->GetOwner())
                owner->PetSpellInitialize();
        }
    }
};
}
void AddSC_mod_human_ud_hunters()
{
    RegisterSpellScript(spell_hun_taming_rod_aura);
    new pet_diseased_bear();
}
