; Approved M3d-1 layout. This file is exclusive to storage_test.asm.
MACRO storage_image
\1::
\1Header:: ds $20
\1Options:: ds 7
\1Game:: ds 2934
\1Random:: ds 4
\1Palettes:: ds 354
\1Cursors:: ds 20
\1Stash:: ds 261
\1Directory:: ds 528
\1Mail:: ds 769
\1Factory:: ds 868
\1Tower:: ds 20
\1Hall:: ds 220
\1Link:: ds 96
\1Crystal:: ds 9
\1RTC:: ds 6
\1Parity:: ds 94
\1End::
assert \1Game - \1 == $27
assert \1Directory - \1 == $e1c
assert \1Factory - \1 == $132d
assert \1Tower - \1 == $1691
assert \1Parity - \1 == $17f0
assert \1End - \1 == $184e
ENDM

IF !DEF(STORAGE_PRODUCTION)
SECTION "Storage Graphics Scratch", SRAM[$a000], BANK[0]
sStorageGraphics:: ds $600
ENDC
SECTION "Storage Image B", SRAM[$a600], BANK[0]
	storage_image sImageB
SECTION "Storage Working Team", SRAM[$be4e], BANK[0]
sStorageTeam::
sBattleFactoryTeam:: ds BATTLE_FACTORY_PARTY_DATA_LENGTH
assert @ == $bffa

SECTION "Storage Image A", SRAM[$a000], BANK[1]
	storage_image sImageA
SECTION "Storage Working Data", SRAM[$b84e], BANK[1]
; Working directory: sixteen boxes of 20 entry numbers, bank bits, name, theme.
sStorageDirectory::
for n, 1, NUM_BOXES + 1
sNewBox{d:n}:: newbox sNewBox{d:n}
endr
assert @ - sStorageDirectory == 528
; Working mail: six party messages, the mailbox count, then ten mailbox
; messages. Each SRAM message is the 47-byte struct plus the species high byte.
sStorageMail::
sPartyMail::
for n, 1, PARTY_LENGTH + 1
sPartyMon{d:n}Mail:: mailmsg_sram sPartyMon{d:n}Mail
endr
sMailboxCount:: db
sMailboxes::
for n, 1, MAILBOX_CAPACITY + 1
sMailbox{d:n}:: mailmsg_sram sMailbox{d:n}
endr
assert @ - sStorageMail == 769
sStorageOffers::
sBattleFactoryOffers:: ds BATTLE_FACTORY_PARTY_DATA_LENGTH
sStorageFactoryControls::
sBattleFactoryCheck:: db
sFactoryPhase:: db
sFactoryCursor:: db
sFactoryOutCount:: db
sFactoryInCount:: db
sFactoryOutSlots:: ds BATTLE_FACTORY_MAX_EXCHANGES
sFactoryInSlots:: ds BATTLE_FACTORY_MAX_EXCHANGES
sFactoryOfferKind:: db ; 0: fresh entry offers; 1: defeated opponent
sFactoryMessage:: db
sFactoryMoveSlot:: db ; zero-based rental to move; -1 when not rearranging
assert @ - sStorageFactoryControls == 12
; Tower controls are bytes; the six remembered opponents are stable words.
sStorageTower::
sBattleTowerChallengeState:: db ; 0: normal, 2: battle tower
sNrOfBeatenBattleTowerTrainers:: db
sBTChoiceOfLevelGroup:: db
sBTTrainers:: ds BATTLETOWER_STREAK_LENGTH
sBattleTowerSaveFileFlags:: db
sBattleTowerReward:: db
sBTMonOfTrainers::
for n, 1, BATTLETOWER_PARTY_LENGTH + 1
sBTMonPrevTrainer{d:n}:: dw
endr
for n, 1, BATTLETOWER_PARTY_LENGTH + 1
sBTMonPrevPrevTrainer{d:n}:: dw
endr
assert @ - sStorageTower == 20
sStorageLink::
sLinkBattleStats::
sLinkBattleWins::   dw
sLinkBattleLosses:: dw
sLinkBattleDraws::  dw
sLinkBattleRecord::
for n, 1, NUM_LINK_BATTLE_RECORDS + 1
sLinkBattleRecord{d:n}:: link_battle_record sLinkBattleRecord{d:n}
endr
sLinkBattleStatsEnd::
assert @ - sStorageLink == 96
sStorageCrystal::
sGSBallFlag:: db
sCrystalData:: ds wCrystalDataEnd - wCrystalData
sGSBallFlagBackup:: db
assert @ - sStorageCrystal == 9
sStorageRTC::
sRTCStatusFlags:: db
sFakeRTC:: ds 5 ; hRTCDayHi-hRTCSeconds, kept while "Real Time Clock" is Off
assert @ - sStorageRTC == 6
sStorageStack::
sStackTop:: dw
assert @ == $bf9c

SECTION "Storage Pool 2", SRAM[$a000], BANK[2]
sStoragePool2:: ds 174 * 47
assert @ == $bff2
SECTION "Storage Pool 3", SRAM[$a000], BANK[3]
sStoragePool3:: ds 174 * 47
assert @ == $bff2
assert 8186 + 8092 + 8178 * 2 == 32634
