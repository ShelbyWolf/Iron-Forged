Scriptname SIFB_PlayerAlias extends ReferenceAlias  

Import ShelbyExtendedMisc
Import ShelbyExtendedActor

SIFB_CoreScript Property CoreScript Auto
SIFB_CoreMorphs Property CoreMorphs Auto
SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_MCMScript Property MCMScript Auto
SIFB_PlayerAttackScript Property AttackScript Auto
SIFB_AnimationLoader Property AnimLoader Auto
SIFB_StatsUpgrade Property StatsUpgrade Auto
SIFB_FoodSystem Property FoodScript Auto
SIFB_SleepSystem Property SleepSystem Auto

GlobalVariable Property PushUp Auto
GlobalVariable Property CheatTS Auto

Book Property TrainingNotes Auto

Bool Property PendingReset Auto

Int resetUpdate
Actor Player

Function RegisterMenuEvents()
	UnregisterForMenu("Console")
	UnregisterForMenu("Journal Menu")
	UnregisterForMenu("RaceSex Menu")
	Utility.Wait(0.1)
	RegisterForMenu("Console")
	RegisterForMenu("Journal Menu")
	RegisterForMenu("RaceSex Menu")
EndFunction

Function ApplyTrainingScoreCheat()
	If !CheatTS || !MCMScript.DebugMode
		Return
	EndIf

	Float cheatAmount = CheatTS.GetValue()
	If cheatAmount == 0.0
		Return
	EndIf

	CheatTS.SetValue(0.0)
	If cheatAmount < 0.0
		cheatAmount = 0.0
	EndIf

	CoreScript.TrainingScore = cheatAmount
	CoreFunctions.DebugLog("Console cheat applied: " + cheatAmount + " | New TrainingScore: " + CoreScript.TrainingScore)
EndFunction

Event OnGetUp(ObjectReference akFurniture)
	SleepSystem.PlaySleepSystem(akFurniture)
EndEvent

Event OnPlayerLoadGame()
	Player = Game.GetPlayer()
	If !Player
		Player = Game.GetPlayer()
	EndIf
	
	FoodScript.StartFoodSystem()
	SleepSystem.StartSleepSystem()
	
	RegisterMenuEvents()
	
	If MCMScript.DebugMode && !CoreFunctions.WasModUpdated()
		CoreMorphs.RefreshMorphDataArrays(); IMPORTANT, If any of the Arrays of Morphs was changed in Creation Kit
	EndIf 
	
	If CoreFunctions.WasModUpdated()
		resetUpdate = CoreFunctions.ShowUpdatePrompt()
		if CoreFunctions.AskUserInput(resetUpdate)
			if !CoreFunctions.isPlayerBusy()
				CoreFunctions.fResetMod()
				CoreMorphs.RefreshMorphDataArrays(); IMPORTANT, If any of the Arrays of Morphs was changed in Creation Kit
				CoreFunctions.NotifyScreen("Successfully Updated to " + CoreFunctions.GetFormattedVersion(), True)
			Else
				RegisterForUpdate(1.0)
				PendingReset = True
			EndIf
		EndIf
	Else
		;AnimLoader.ResetAnimationState(Player, 0.05)
		;PushUp.SetValue(0.0)
		AttackScript.registerAttack()
		CoreFunctions.CheckSpells()
		StatsUpgrade.UpdatePlayerStatByWeight("Stamina")
		StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
	EndIf
EndEvent

Event OnUpdate()
	if PendingReset == True
		If !CoreFunctions.isPlayerBusy()
			CoreFunctions.fResetMod()
			CoreScript.PendingUpdates = False
			CoreFunctions.NotifyScreen("Successfully Updated to " + CoreFunctions.GetFormattedVersion(), True)
			UnregisterForUpdate()
		EndIf
	EndIf
EndEvent

Event OnMenuClose(String menuName)
	Player = Game.GetPlayer()
	If menuName == "Console" && !CoreFunctions.isPlayerBusy()
		CoreMorphs.ApplyGeneralBodyMorphs(CoreMorphs.TrackedWeight, CoreMorphs.TrackedMuscle)
		ApplyTrainingScoreCheat()
	ElseIf menuName == "RaceSex Menu"
		CoreMorphs.ApplyGeneralBodyMorphs(CoreMorphs.TrackedWeight, CoreMorphs.TrackedMuscle)
	ElseIf menuName == "Journal Menu"
		CoreMorphs.ApplyGeneralBodyMorphs(CoreMorphs.TrackedWeight, CoreMorphs.TrackedMuscle)
	EndIf
EndEvent
