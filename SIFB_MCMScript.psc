Scriptname SIFB_MCMScript extends MCM_ConfigBase    

; Imports
Import ShelbyExtendedActor
Import ShelbyExtendedMisc

; Script References
SIFB_CoreScript Property CoreScript Auto
SIFB_CoreFunctions Property CoreFunctions Auto
SIFB_CoreMorphs Property CoreMorphs Auto
SIFB_StatsUpgrade Property StatsUpgrade Auto

;Spells
Spell Property StaminaSpell Auto
Spell Property CarrySpell Auto

; Properties - Feature Toggles
Bool Property SleepMode = True Auto
Bool Property UseStaminaToggle = True Auto
Bool Property UseCarryToggle = True Auto
Bool Property UseMuscleDecay = True Auto

; Properties - System, Debug & Pending Flags
Bool Property UninstallToggle = False Auto
Bool Property RestartToggle = False Auto
Bool Property MCMFreeze = False Auto
Bool Property DebugMode = False Auto
Bool Property PendingMuscleUpdateMCM = False Auto
Bool Property PendingWeightUpdateMCM = False Auto

; Properties - Mod Version & Dependency Status
String Property Mod_Version Auto
String Property MCMHelper_InstallStatus Auto
String Property DynamicBooks_InstallStatus Auto
String Property XPMSE_InstalledStatus Auto 
String Property RaceMenu_InstalledStatus Auto
String Property CBBE_InstalledStatus Auto
String Property HIMBO_InstalledStatus Auto
String Property UBE_InstalledStatus Auto
String Property Nemesis_InstalledStatus Auto
String Property HasCompatibleMuscleModInstalled Auto ; Used to show muscular level in MCM with CBBE or HIMBO

; Properties - MCM Display Strings
String Property StringDistanceKM Auto
String Property StringDistanceMiles Auto
String Property StringWeight Auto
String Property StringTS Auto
String Property StringPGW Auto
String Property StringMuscleMorph Auto ; Needs RaceMenu and a body mod like CBBE or HIMBO
String Property StringAttackedEnemy Auto

;Internal Script Variables
Actor Player
ActorBase playerBase

Function UpdateMCM()
	Player = Game.GetPlayer()
	playerBase = Player.GetActorBase()
	
	;Check If MCMHelper is installed
	MCMHelper_InstallStatus = CoreFunctions.SetModRequirementMCMText("MCMHelper.esp")
	;Checks If DynamicBooks is installed
	DynamicBooks_InstallStatus = CoreFunctions.SetModRequirementMCMText("DynamicBooks.esp")
	;Checks if player has XPMSE Skeleton installed
	XPMSE_InstalledStatus = CoreFunctions.SetModRequirementMCMText("XPMSE.esp")
	;Checks If RaceMenu is installed
	RaceMenu_InstalledStatus = CoreFunctions.SetModRequirementMCMText("RaceMenu.esp")
	;Checks If HIMBO is installed
	HIMBO_InstalledStatus = CoreFunctions.SetModRequirementMCMText("HIMBO.esp")
	;Checks If CBBE is installed
	CBBE_InstalledStatus = CoreFunctions.SetModRequirementMCMText("CBBE.esp")
	; Cheks If UBE is Installed 
	UBE_InstalledStatus = CoreFunctions.SetModRequirementMCMText("UBE_RaceMenuMorphs.esp")
	Nemesis_InstalledStatus = "$PrerequisiteNotInstalled"
	
	; Checks If Nemesis (or Pandora) is installed
	; Note: Pandora needs to be properly tested (Can be shipped as-is I guess)
	if DoesFileExistWithExtension("Data/Nemesis_Engine", "ini", "nemesis")
		Nemesis_InstalledStatus = "$PrerequisiteInstalled"
	EndIf
	If DoesFileExistWithExtension("Data/Pandora_Engine/mod/pandora", "xml", "info")
		Nemesis_InstalledStatus = "$PrerequisiteInstalled"
	EndIf

	StringWeight = CoreFunctions.ConvertFloatToString(5, playerBase.GetWeight(), "" , "")
	
	Bool isFemale = IsActorFemale(Game.GetPlayer())
	HasCompatibleMuscleModInstalled = (isFemale && (CoreMorphs.IsPlayerUsingUBE() || CoreFunctions.IsModDependencyInstalled("CBBE.esp"))) || (!isFemale && CoreFunctions.IsModDependencyInstalled("HIMBO.esp"))

	If HasCompatibleMuscleModInstalled 
		StringMuscleMorph = CoreFunctions.ConvertFloatToString(3, CoreMorphs.TrackedMuscle * 100.0, "", "%")
	EndIf
	
	If CoreScript.TrainingScore >= 0
		; Updates the potential weight on opening MCM
		StringPGW = CoreFunctions.ConvertFloatToString(4, CoreFunctions.GetPotentialWeightGain(), "" , "")
		
		; Updates the player's current Training Score on opening MCM
		StringTS = CoreFunctions.ConvertFloatToString(4, CoreScript.TrainingScore, "" , "")
	EndIf
	
	; Updates the player's distance ran, in km and miles
	; For now this purely serve as a roleplay information
	If Player != None && CoreScript.DistanceRan >= 0
		StringDistanceKM = CoreFunctions.GetKilometerUnitInString(CoreScript.DistanceRan, 5)    ; Yields exact Kilometers
		StringDistanceMiles = CoreFunctions.GetMilesUnitInString(CoreScript.DistanceRan, 5)  ; Yields exact Miles
	EndIf
	
	StringAttackedEnemy = CoreScript.HostileAttacked
	Mod_Version = CoreFunctions.GetFormattedVersion() + " (Build: " + CoreFunctions.GetBuildNumber() + ")"
EndFunction

Event OnSettingChange(string a_id)
	Player = Game.GetPlayer()
	playerBase = Player.GetActorBase()
	
	If MCMFreeze == True || Player.IsDead()
		Return
	EndIf
	
	If a_id == "uninstallmodid"
		If UninstallToggle == False 
			Return
		EndIf
		UninstallToggle = True
		Debug.MessageBox("Close the MCM!")
		MCMFreeze = True
	EndIf
	
	If a_id == "restartmodid"
		If RestartToggle == False 
			Return
		EndIf
		
		RestartToggle = True
		Debug.MessageBox("Close the MCM!")
		MCMFreeze = True
	EndIf
	
	if a_id == "usestaminaid"
		UseStaminaToggle != UseStaminaToggle
		If UseStaminaToggle == True
			Player.AddSpell(StaminaSpell)
			StatsUpgrade.UpdatePlayerStatByWeight("Stamina")
		Elseif UseStaminaToggle == False
			Player.RemoveSpell(StaminaSpell)
			;StaminaScript.ClearStaminaBonus() ;-- Seems to cause issues if used here!
		EndIf
	EndIf
	
	if a_id == "usecarryid"
		UseCarryToggle != UseCarryToggle
		If UseCarryToggle == True
			Player.AddSpell(CarrySpell)
			StatsUpgrade.UpdatePlayerStatByWeight("CarryWeight")
		Elseif UseCarryToggle == False
			Player.RemoveSpell(CarrySpell)
			;CarryScript.ClearCarryBonus() ;-- Seems to cause issues if used here!
		EndIf
	EndIf
	
	If a_id == "musclemorph_slider"
		;CoreFunctions.UpdateMuscleMorphs(3, CoreFunctions.TrackedMuscle)
		PendingMuscleUpdateMCM = True
	EndIf
	
	If a_id == "playerweight_slider"
		;CoreFunctions.UpdateVanillaBody(2, CoreFunctions.TrackedWeight)
		PendingWeightUpdateMCM = True
	EndIf
	
	if a_id == "PassiveLossDecay_MCM"
		UseMuscleDecay != UseMuscleDecay
	EndIf
EndEvent

Event OnPageSelect(string page)
	Self.UpdateMCM()
EndEvent

Event OnConfigOpen()
	Self.UpdateMCM()
EndEvent

Event OnConfigClose()
	If PendingMuscleUpdateMCM == True
		CoreMorphs.ApplyGeneralBodyMorphs(CoreMorphs.TrackedWeight, CoreMorphs.TrackedMuscle)
		PendingMuscleUpdateMCM = False
		Debug.Notification("Apply muscle to " + CoreMorphs.TrackedMuscle)
	EndIf
	If PendingWeightUpdateMCM == True
		CoreMorphs.ApplyGeneralBodyMorphs(CoreMorphs.TrackedWeight, CoreMorphs.TrackedMuscle)
		PendingWeightUpdateMCM = False
		Debug.Notification("Apply Weight to " + CoreFunctions.TrackedWeight)
	EndIf
	Utility.Wait(1.0)
	Self.UpdateMCM()
EndEvent

Event OnConfigInit()
	Self.UpdateMCM()
EndEvent