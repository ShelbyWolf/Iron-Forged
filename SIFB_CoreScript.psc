Scriptname SIFB_CoreScript extends Quest  

Int Property Test3 Auto

; Script References
SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_CoreMorphs Property CoreMorphs Auto
SIFB_MCMScript Property MCMScript Auto
SIFB_PlayerAlias Property PlayerScript Auto
SIFB_PlayerAttackScript Property AttackScript Auto
SIFB_FoodSystem Property FoodScript Auto
SIFB_SleepSystem Property SleepSystem Auto

; Base Forms
Book Property JournalBook Auto
Message Property UninstallMessage Auto

; Properties - Gain & Loss Rates
Float Property SprintingGain = 0.0001 Auto
Float Property UnarmedGain = 0.05 Auto
Float Property MeleeGain = 0.1 Auto
Float Property OverEncumberedGain = 0.0002 Auto
Float Property MuscleGainRate = 0.03 Auto
Float Property MuscleLossRate = 0.02 Auto
Float Property WeightLossRate = 0.03 Auto

; Properties - Tracking & Thresholds
Float Property DistanceRan Auto
Float Property TrainingScore Auto
Float Property RequiredAmountTS = 20.0 Auto
Int Property HostileAttacked Auto

; Properties - State Flags
Bool Property PendingUpdates = False Auto
Bool Property PendingLoss = False Auto

; Internal Script Variables
Actor Property Player Auto
Bool trainedOrGained = False
Float LossCycleCounter = 0.0
Int gainCooldownDays = 0

Event OnInit()
	CoreFunctions.NotifyScreen("Initializing!", True)
	
	CoreFunctions.CheckSpells()
	AttackScript.registerAttack()
	FoodScript.StartFoodSystem()
	SleepSystem.StartSleepSystem()
	
	If CoreFunctions.IsModFirstTimeRunning()
		CoreMorphs.RefreshMorphDataArrays(); IMPORTANT, If any of the Arrays of Morphs was changed in Creation Kit
		If !CoreFunctions.isPlayerBusy()
			CoreMorphs.RefreshGeneralBodyMorphs(true, true)
			CoreFunctions.NotifyScreen("Successfully Started!", True)
		Else
			PendingUpdates = True
		EndIf
	EndIf
	
	RegisterForSingleUpdate(1.0)
	RegisterForSingleUpdateGameTime(24.00)
EndEvent

Event OnUpdate()
	If CoreFunctions.IsPlayerInMovement()
		Float animationSpeed = Player.GetAnimationVariableFloat("Speed")
		If animationSpeed > 0.0

			DistanceRan += animationSpeed
			
			If Player.IsSprinting()
				TrainingScore += (animationSpeed * SprintingGain)
			EndIf
			
			If Player.IsOverEncumbered()
				TrainingScore += (animationSpeed * OverEncumberedGain)
			EndIf
		EndIf
	EndIf
	
	If PendingUpdates == True && MCMScript.SleepMode == False
		If !CoreFunctions.isPlayerBusy()
			CoreMorphs.IncreaseGeneralBodyMorphs(true, true)
			CoreFunctions.NotifyScreen(CoreFunctions.GetRandomBodyUpdateNotif(False), False)
			PendingUpdates = False
		EndIf
	EndIf
	
	If MCMScript.UseMuscleDecay && PendingLoss && !PendingUpdates
		If !CoreFunctions.isPlayerBusy()
			CoreMorphs.DecreaseGeneralBodyMorphs(true, true)
			CoreFunctions.NotifyScreen("$MuscleLossNotif", False)
			PendingLoss = False
		EndIf
	EndIf
	
	If MCMScript.UninstallToggle == True 
		int uninstallpopup = UninstallMessage.Show()
		
		If uninstallpopup == 0
			CoreFunctions.fCleanMod()
		EndIf
	EndIf
	
	If MCMScript.RestartToggle == true
		Utility.Wait(2.0)
		CoreFunctions.fRestartMod()
	EndIf
	
	RegisterForSingleUpdate(1.0)
EndEvent

Event OnUpdateGameTime()
	trainedOrGained = False
	
	If MCMScript.SleepMode == False
		If gainCooldownDays > 0
			gainCooldownDays -= 1
			trainedOrGained = True ; Recovery day after a recent gain counts as active (no decay)
		ElseIf TrainingScore >= RequiredAmountTS
			If !CoreFunctions.isPlayerBusy()
				CoreMorphs.IncreaseGeneralBodyMorphs(true, true)
				TrainingScore = 0.0 ; Or: TrainingScore -= requiredAmountToUpdate
				trainedOrGained = True
				gainCooldownDays = 1 ; Next gain check in 48 hours (2 days)
				CoreFunctions.NotifyScreen(CoreFunctions.GetRandomBodyUpdateNotif(False), False)
			Else
				PendingUpdates = True
				trainedOrGained = True ; Player is busy/in combat, don't penalize them
			EndIf
		EndIf
	EndIf

	If MCMScript.UseMuscleDecay
		If trainedOrGained
			lossCycleCounter = 0
		Else
			lossCycleCounter += 1
			If lossCycleCounter >= RequiredAmountTS
				If !CoreFunctions.isPlayerBusy()
					CoreMorphs.DecreaseGeneralBodyMorphs(true, true)
					PendingLoss = False
					Debug.Notification("$MuscleLossNotif")
				Else
					PendingLoss = True
				EndIf
				lossCycleCounter = 0
			EndIf
		EndIf
	EndIf
	
	RegisterForSingleUpdateGameTime(24.00)
EndEvent