Scriptname SIFB_CoreMorphs extends Quest  

; Imports
Import ShelbyExtendedActor
Import ShelbyExtendedMisc

; Script References
SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_CoreScript Property CoreScript Auto
SIFB_MorphDataScript Property MorphData Auto
SIFB_StatsUpgrade Property StatsUpgrade Auto

; Morph Keys
String Property MuscleKey = "SIFB_Mod" Auto ; for muscles

; Properties - Tracked Values
Float Property TrackedMuscle Auto
Float Property TrackedWeight Auto

; Properties - Body Morph Arrays (CBBE)
String[] Property CBBEMuscleNames Auto
Float[] Property CBBEMuscleMinLimits Auto
Float[] Property CBBEMuscleMaxLimits Auto

; Properties - Body Morph Arrays (HIMBO)
String[] Property HIMBOMuscleNames Auto
Float[] Property HIMBOMuscleMinLimits Auto
Float[] Property HIMBOMuscleMaxLimits Auto

; Properties - Body Morph Arrays (UBE)
String[] Property UBEMuscleNames Auto
Float[] Property UBEMuscleMinLimits Auto
Float[] Property UBEMuscleMaxLimits Auto

; Internal Script Variables
Actor Property Player Auto
ActorBase Property playerBase Auto

Function RefreshMorphDataArrays()
	If !Player
		Player = Game.GetPlayer()
	EndIf

	NiOverride.ClearBodyMorphKeys(Player, MuscleKey)

	MorphData.Start()
	Utility.Wait(0.1)

	SIFB_MorphDataScript freshData = MorphData as SIFB_MorphDataScript
	If freshData
		UBEMuscleNames     = freshData.UBEMuscleNames
		UBEMuscleMinLimits = freshData.UBEMuscleMinLimits
		UBEMuscleMaxLimits = freshData.UBEMuscleMaxLimits

		CBBEMuscleNames     = freshData.CBBEMuscleNames
		CBBEMuscleMinLimits = freshData.CBBEMuscleMinLimits
		CBBEMuscleMaxLimits = freshData.CBBEMuscleMaxLimits

		HIMBOMuscleNames     = freshData.HIMBOMuscleNames
		HIMBOMuscleMinLimits = freshData.HIMBOMuscleMinLimits
		HIMBOMuscleMaxLimits = freshData.HIMBOMuscleMaxLimits
	EndIf

	MorphData.Stop()

	UpdateMuscleMorphs(0)
	NiOverride.UpdateModelWeight(Player)
	CoreFunctions.DebugLog("Muscle morph arrays were checked and updated!")
EndFunction


Bool Function IsPlayerUsingUBE()
	If !Player
		Player = Game.GetPlayer()
	EndIf

	Race playerRace = Player.GetRace()
	If !playerRace
		Return False
	EndIf

	; Gets the exact plugin name that owns the Player's CURRENT race
	Int modIndex = Math.RightShift(playerRace.GetFormID(), 24)
	String raceOwnerMod = Game.GetModName(modIndex)

	If StringUtil.Find(raceOwnerMod, "UBE") >= 0
		CoreFunctions.DebugLog("UBE used " + true)
		Return True
	EndIf
	
	Return False
EndFunction

Function SetMorphWithClamp(Actor akActor, String morphName, Float current, Float min, Float max, Bool UseClamp = True)
	Float valueToApply = current

	If UseClamp
		If valueToApply > max
			valueToApply = max
		ElseIf valueToApply < min
			valueToApply = min
		EndIf
	EndIf

	NiOverride.SetBodyMorph(akActor, morphName, MuscleKey, valueToApply)
EndFunction

; States: 0 = Refresh, 1 = Increase (by TrainingScore), 2 = Decrease, 3 = Apply exact value, 4 = Add delta
Function UpdateMuscleMorphs(Int stateUpdate = 0, Float ValueToApply = 0.0)
	If !Player && !CoreFunctions.IsXPMSE(Player)
		Return
	EndIf
	
	Bool isFemale = IsActorFemale(Player)
	Bool useUBE   = isFemale && IsPlayerUsingUBE()
	Bool useCBBE  = isFemale && !useUBE
	Bool useHIMBO = !isFemale && CoreFunctions.IsModDependencyInstalled("HIMBO.esp")

	If !useCBBE && !useHIMBO && !useUBE
		Return
	EndIf

	Float MinLimit = 0.0
	Float MaxLimit = 1.0

	If stateUpdate == 1
		; Divide by 100.0 so MuscleGainRate = 0.02 gives +0.01 (1% muscle) at 100 TS instead of 1.0 (100%)
		Float effectiveGain = (CoreScript.MuscleGainRate / 100.0) * 0.5

		If CoreScript.TrainingScore > 0.0
			TrackedMuscle += (CoreScript.TrainingScore * effectiveGain)
		Else
			TrackedMuscle += effectiveGain
		EndIf
	ElseIf stateUpdate == 2
		TrackedMuscle -= CoreFunctions.GetRandomBetweenNumber(CoreScript.MuscleLossRate)
	ElseIf stateUpdate == 3
		TrackedMuscle = ValueToApply
	ElseIf stateUpdate == 4
		TrackedMuscle += ValueToApply
	EndIf

	If TrackedMuscle > MaxLimit
		TrackedMuscle = MaxLimit
	ElseIf TrackedMuscle < MinLimit
		TrackedMuscle = MinLimit
	EndIf

	If useCBBE
		ApplyMuscleSet(CBBEMuscleNames, CBBEMuscleMinLimits, CBBEMuscleMaxLimits, TrackedMuscle, MinLimit, MaxLimit)
	ElseIf useUBE
		ApplyMuscleSet(UBEMuscleNames, UBEMuscleMinLimits, UBEMuscleMaxLimits, TrackedMuscle, MinLimit, MaxLimit)
	ElseIf useHIMBO
		ApplyMuscleSet(HIMBOMuscleNames, HIMBOMuscleMinLimits, HIMBOMuscleMaxLimits, TrackedMuscle, MinLimit, MaxLimit)
	EndIf

	;Debug.Notification("Updated muscle read: " + TrackedMuscle)
	CoreFunctions.DebugLog("Muscles Morphs were updated onto the character with a value of " + TrackedMuscle)
	NiOverride.UpdateModelWeight(Player)
EndFunction

Function ApplyMuscleSet(String[] asNames, Float[] afMinLimits, Float[] afMaxLimits, Float afMuscleValue, Float afGlobalMin, Float afGlobalMax)
	Int count = asNames.Length
	Int i = 0

	While i < count
		If asNames[i] != ""
			Float localMin = afGlobalMin
			Float localMax = afGlobalMax
			Float valueToApply = afMuscleValue

			If i < afMinLimits.Length
				localMin = afMinLimits[i]
			EndIf

			If i < afMaxLimits.Length
				; Only override global max if a non-zero max was specified, OR if localMin is negative
				If afMaxLimits[i] != 0.0 || localMin < 0.0
					localMax = afMaxLimits[i]
				EndIf
			EndIf

			; If this morph operates in the negative range (e.g., Min = -0.5, Max = 0.0),
			; invert the positive TrackedMuscle value so it scales smoothly from 0.0 down to localMin
			If localMin < 0.0 && localMax <= 0.0
				valueToApply = -afMuscleValue
			EndIf


			SetMorphWithClamp(Player, asNames[i], afMuscleValue, localMin, localMax, True)
		EndIf

		i += 1
	EndWhile
EndFunction

; States: 0 = Refresh, 1 = Increase (based on Training Score), 2 = Apply value, 3 = Weight loss
Function UpdateVanillaBody(Int stateUpdate = 0, Float ValueToApply = 0.0)
	If !Player || Player.IsDead()
		Return
	EndIf
	
	playerBase = Player.GetLeveledActorBase()
	Float divisor = 200.0
	Float MaxLimit = 100.0
	Float MinLimit = 0.0

	Float oldWeight = playerBase.GetWeight()
	TrackedWeight = oldWeight

	If stateUpdate == 3
		TrackedWeight -= CoreFunctions.GetRandomBetweenNumber(CoreScript.WeightLossRate)
	ElseIf stateUpdate == 2
		TrackedWeight = ValueToApply
	ElseIf stateUpdate == 1
		TrackedWeight += (CoreScript.TrainingScore / divisor)
	EndIf

	If TrackedWeight > MaxLimit
		TrackedWeight = MaxLimit
	ElseIf TrackedWeight < MinLimit
		TrackedWeight = MinLimit
	EndIf

	If CoreScript.PendingUpdates
		CoreScript.PendingUpdates = False
	EndIf

	Float weightDiff = TrackedWeight - oldWeight
	If stateUpdate != 0 && weightDiff == 0.0
		Return
	EndIf

	Float neckDelta = (oldWeight / 100.0) - (TrackedWeight / 100.0)

	CoreFunctions.DebugLog("Character's vanilla weight was updated with a value of " + TrackedWeight)
	playerBase.SetWeight(TrackedWeight)
	Player.UpdateWeight(neckDelta)
	Player.QueueNiNodeUpdate()

	; Re-apply NiOverride morphs after QueueNiNodeUpdate so they aren't wiped
	;If IsXPMSE(Player)
		;NiOverride.UpdateModelWeight(Player)
	;EndIf
EndFunction

Function ApplyGeneralBodyMorphs(Float bodyWeight = 0.0, Float MuscleMass = 0.0)
	UpdateVanillaBody(2, bodyWeight)
	UpdateMuscleMorphs(3, muscleMass)
	StatsUpgrade.UpdatePlayerStatByWeight("Stamina")
	StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
	CoreFunctions.FlushBodyDataUpdate(false, false, false)
EndFunction

Function RefreshGeneralBodyMorphs(Bool rBodyWeight = True, Bool rMuscleMass = True)
	If rBodyWeight
		UpdateVanillaBody(0)
	EndIf
	If rMuscleMass
		UpdateMuscleMorphs(0)
	EndIf
	StatsUpgrade.UpdatePlayerStatByWeight("Stamina")
	StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
	CoreFunctions.FlushBodyDataUpdate(false, false, false)
EndFunction

Function IncreaseGeneralBodyMorphs(Bool iBodyWeight = False, Bool iMuscleMass = False)
	If iBodyWeight
		UpdateVanillaBody(1)
	EndIf
	If iMuscleMass
		UpdateMuscleMorphs(1)
	EndIf
	StatsUpgrade.UpdatePlayerStatByWeight("Stamina")
	StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
	CoreFunctions.FlushBodyDataUpdate(true, false, false)
EndFunction

Function DecreaseGeneralBodyMorphs(Bool dBodyWeight = False, Bool dMuscleMass = False)
	If dBodyWeight
		UpdateVanillaBody(3)
	EndIf
	if dMuscleMass
		UpdateMuscleMorphs(2)
	EndIf
	StatsUpgrade.UpdatePlayerStatByWeight("Stamina")
	StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
	CoreFunctions.FlushBodyDataUpdate(false, false, false)
EndFunction 