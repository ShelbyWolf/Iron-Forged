Scriptname SIFB_FoodSystem extends Quest  

Import ShelbyExtendedQuests

SIFB_CoreScript Property CoreScript  Auto  
SIFB_CoreMorphs Property CoreMorphs  Auto  
SIFB_CoreFunctions Property CoreFunctions Auto

Keyword Property IsFood Auto
Keyword Property IsRawFood Auto

Int Property FoodAmountEaten Auto

GlobalVariable SurvivalEnabled
GlobalVariable SurvivalHunger

Bool hasNotifiedFull = False

Function InitSurvivalSupport()
	If Game.GetModByName("ccQDRSSE001-SurvivalMode.esl") != 255
		SurvivalEnabled = Game.GetFormFromFile(0x00000826, "ccQDRSSE001-SurvivalMode.esl") as GlobalVariable
		SurvivalHunger  = Game.GetFormFromFile(0x0000081A, "ccQDRSSE001-SurvivalMode.esl") as GlobalVariable
	EndIf
EndFunction

Function StartFoodSystem()
	InitSurvivalSupport()
	UnregisterFoodConsumed(Self)
	Utility.Wait(0.05)
	RegisterFoodConsumed(Self)
EndFunction

Function StopFoodSystem()
	UnregisterFoodConsumed(Self)
	UnregisterForUpdateGameTime()
	hasNotifiedFull = False
	FoodAmountEaten = 0
EndFunction

;Returns: 0 = Well Fed (or Survival OFF), 1 = Satisfied, 2 = Peckish, 3 = Hungry, 4 = Famished, 5 = Starving
Int Function GetSurvivalHungerStage()
	If !SurvivalEnabled || !SurvivalHunger || SurvivalEnabled.GetValue() != 1.0
		Return 0
	EndIf

	Float hunger = SurvivalHunger.GetValue()
	If hunger >= 770.0
		Return 5 ; Starving
	ElseIf hunger >= 520.0
		Return 4 ; Famished
	ElseIf hunger >= 340.0
		Return 3 ; Hungry
	ElseIf hunger >= 160.0
		Return 2 ; Peckish
	ElseIf hunger >= 80.0
		Return 1 ; Satisfied
	EndIf

	Return 0 ; Well Fed
EndFunction

Event OnPlayerFoodConsumed(Form akFood)
	If !akFood || !CoreScript
		Return
	EndIf

	; Validate it is actual food BEFORE checking fullness or resetting timers
	If !akFood.HasKeyword(IsFood) && !akFood.HasKeyword(IsRawFood)
		Return
	EndIf

	Float foodWeight = akFood.GetWeight()
	If foodWeight <= 0.0
		Return
	EndIf

	Int hungerStage = GetSurvivalHungerStage()

	; Only block with "You feel weirdly full." if Well Fed (stage 0) or Survival Mode is OFF
	If FoodAmountEaten >= 11 && hungerStage == 0
		If !hasNotifiedFull
			hasNotifiedFull = True
			Debug.Notification("You feel full and gain no further nourishment today.")
		EndIf
		Return
	EndIf

	If FoodAmountEaten == 0
		RegisterForSingleUpdateGameTime(24.0)
	EndIf

	Float gainedTS = 0.0
	If akFood.HasKeyword(IsRawFood)
		gainedTS = foodWeight / 75.0
	ElseIf akFood.HasKeyword(IsFood)
		gainedTS = foodWeight / 30.0
	EndIf

	; Scales smoothly from 1.0x (Well Fed) up to 1.5x (Starving) in 10% steps per stage
	If hungerStage > 0
		gainedTS *= (1.0 + (hungerStage * 0.10))
	EndIf

	CoreScript.TrainingScore += gainedTS
	FoodAmountEaten += 1

	If CoreFunctions
		CoreFunctions.DebugLog("User ate " + akFood.GetName() + " (+" + gainedTS + " TS | Total: " + CoreScript.TrainingScore + ")")
	EndIf
EndEvent

Event OnUpdateGameTime()
	FoodAmountEaten = 0

	If !SurvivalEnabled || SurvivalEnabled.GetValue() != 1.0
		CoreFunctions.NotifyScreen("Your stomach feels ready for a meal again.", False)
	EndIf

	If CoreFunctions
		CoreFunctions.DebugLog("24 hours passed: Daily food intake counter reset to 0.")
	EndIf
EndEvent