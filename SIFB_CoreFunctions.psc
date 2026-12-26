Scriptname SIFB_CoreFunctions extends Quest  

; Imports
Import ShelbyExtendedActor
Import ShelbyExtendedMisc

; References 
SIFB_MCMScript Property MCMScript Auto
SIFB_CoreScript Property CoreScript Auto
SIFB_CoreMorphs Property CoreMorphs Auto
SIFB_PotionLeveled Property PotionLeveled Auto
SIFB_StatsUpgrade Property StatsUpgrade Auto
SIFB_PlayerAlias Property PlayerScript Auto
SIFB_FoodSystem Property FoodScript Auto

; Base Forms & Quests
Quest Property SIFB_Quest Auto
Message Property UpdateReset Auto
GlobalVariable Property ModVersion Auto
GlobalVariable Property PushUp Auto

; Spells
Spell Property StaminaSpell Auto
Spell Property CarrySpell Auto
Spell Property PushUpSpell Auto

; Notification Arrays
String[] Property FemaleWakeUpNotif Auto
String[] Property MaleWakeUpNotif Auto
String[] Property FemaleStandingNotif Auto
String[] Property MaleStandingNotif Auto

; Properties - Player Coordinates & Tracking
Float Property PlayerLastX Auto
Float Property PlayerLastY Auto
Float Property PlayerLastZ Auto
Float Property TrackedWeight Auto

; Properties - State & Debug Flags
Bool Property DevMode = False Auto
Bool Property FirstTimeModRan = True Auto

; Internal Script Variables
Actor Property Player Auto
Int LastSavedVersion = 0

;Use this to only debug.Trace with DevMode activated in MCM
Function DebugLog(String asText)
	If !MCMScript.DebugMode
		return
	EndIf
	
	String formattedMsg = "[SIFB DebugMode] " + asText
	Debug.Trace(formattedMsg)
EndFunction

; Use this to send a Debug.Notification with prefix and force log it with Debug.Trace
Function NotifyScreen(String asText, Bool abShowPrefix, Bool abForceLog = False)
	String prefixNotifOnly = ""
	
	If abShowPrefix
		prefixNotifOnly = "[SIFB] "
	EndIf
	
	Debug.Notification(prefixNotifOnly + asText)
	
	If abForceLog
		String prefixLogOnly = "[SIFB Log] " 
		String formattedMsg = prefixLogOnly + asText
		Debug.Trace(formattedMsg)
	EndIf
EndFunction

;Use this to get the raw version number of the mod: e.x 400 which equals 0.4.0 in formatted (see function below)
Int Function GetModVersion()
	If !ModVersion
		   ModVersion = Game.GetFormFromFile(0x00511FD, "SIFB.esp") as GlobalVariable
	EndIf
	
	If ModVersion
        Return ModVersion.GetValueInt()
    EndIf
	
	return 0
EndFunction

;Use this to get the build version of the mod (which is often just used as a dev build)
Int Function GetBuildNumber()
	Return GetModVersion() % 100
EndFunction

;Use this to get the formatted version of the mod: e.x (0.4.5) which equals to 450
String Function GetFormattedVersion()
    Int ver = GetModVersion()
    Int major = ver / 10000
    Int minor = (ver % 10000) / 1000
    Int patch = (ver % 1000) / 100
	String format = major + "." + minor + "." + patch
	DebugLog("Current Installed Version: " + format)
    Return format
EndFunction

;Use this to check if the mod version is different from the current one the user has (In short if Updated lol)
Bool Function WasModUpdated()
	Int CurrentVersion = GetModVersion()
	if CurrentVersion != LastSavedVersion
		LastSavedVersion = CurrentVersion
		DebugLog("New version detected " + GetFormattedVersion())
		Return True
	EndIf
	
	Return False
EndFunction

Int Function ShowUpdatePrompt()
	Int ver = GetModVersion()
    Float major = (ver / 10000) as Float
    Float minor = ((ver % 10000) / 1000) as Float
    Float patch = ((ver % 1000) / 100) as Float

    Return UpdateReset.Show(major, minor, patch)
EndFunction

; Use this to show a Message Box with Yes and No.
Bool Function AskUserInput(Int MessageValue)
	If MessageValue == 0
		DebugLog("Received positive input (Yes) from user via MessageBox.")
		Return True
	EndIf
	DebugLog("Received input (No) from user via MessageBox.")
	Return False
EndFunction

;Use this to check if it is the first time the user is loading the mod
Bool Function IsModFirstTimeRunning()
	If FirstTimeModRan == True
		FirstTimeModRan = False
		DebugLog("First-time mod initialization started.")
		Return True
	EndIf
	
	Return False
EndFunction

Float Function GetRandomBetweenNumber(Float afValue)
	if afValue <= 0.0
		return 0.0
	EndIf
	
	Float fLow = afValue * 0.5      ; (e.g., 0.05 -> 0.025) +50% to roll
    Float fHigh = afValue * 1.5     ; (e.g., 0.05 -> 0.075) -50% to roll
    return Utility.RandomFloat(fLow, fHigh)
EndFunction

;//
	Int Char: How many character to display the text. Value is 10000 and you want 3 characters, It'll equals to 1.00
	Float rawValue: This is the float value that originate from the desired value to convert
	
	Note: Translations might be impossible here due to multiple one string objects
//;
String Function ConvertFloatToString(Int Char, Float rawValue, String Prefix = "", String Suffix = "")
    If Char <= 0
        Return Prefix + Suffix
    EndIf

    String oldValueAsFloat = rawValue as String
    Int fullLen = StringUtil.GetLength(oldValueAsFloat)

    If fullLen > 0
        Int cutLen = Char
        If cutLen > fullLen
            cutLen = fullLen
        EndIf

        String newValueAsString = StringUtil.SubString(oldValueAsFloat, 0, cutLen)

        ; Strip trailing decimal point if cutLen lands right on "." (e.g., "10." -> "10")
        If StringUtil.GetNthChar(newValueAsString, cutLen - 1) == "."
            newValueAsString = StringUtil.SubString(newValueAsString, 0, cutLen - 1)
        EndIf

        Return Prefix + newValueAsString + Suffix
    EndIf

    Return "Error!"
EndFunction

;// Converts a Float into a readable Kilometer amount
	e.g: 
	Float rawValue = 1000
	String converted = GetKilometerUnitInString(rawValue, ) -- LenghtChar means if for example you want to display 3 chars (Including dots)
	
	Debug.Notification(converted) is equal to 1.00km
//;
String Function GetKilometerUnitInString(Float RawValue, Int LenghtChar)
	return Self.ConvertFloatToString(LenghtChar, RawValue / 70000.0,  "" , " km")
EndFunction

String Function GetMilesUnitInString(Float RawValue, Int LenghtChar)
	return Self.ConvertFloatToString(LenghtChar, RawValue / 112654.0 ,  "" , " miles")
EndFunction

String Function GetRandomBodyUpdateNotif(Bool abWakingUp = False)
	Bool isFemale = IsActorFemale(Player)
	
	;Debug.Notification("DEBUG: isFemale=" + isFemale + " abWakingUp=" + abWakingUp)
	
	String[] selectedTable = None
	
	If abWakingUp
		if isFemale 
			selectedTable = FemaleWakeUpNotif
		Elseif !isFemale
			selectedTable = MaleWakeUpNotif
		EndIf
	Elseif !abWakingUp
		If isFemale
			selectedTable = FemaleStandingNotif
		Elseif !isFemale
			selectedTable = MaleStandingNotif
		EndIf
	EndIf
	
	;Debug.Notification("DEBUG: selectedTable length=" + selectedTable.Length)
	
	If !selectedTable || selectedTable.Length == 0
		Return ""
	EndIf
	
	Return selectedTable[Utility.RandomInt(0, selectedTable.Length - 1)]
EndFunction

; (RaceMenu only with body mods)
String Function GetMuscleTierName()
	
	String[] MaleLevels = new String[5]
		MaleLevels[0] = "Lean"
		MaleLevels[1] = "Conditioned" ;"Toned"
		MaleLevels[2] = "Tempered" ;"Athletic"
		MaleLevels[3] = "Chiseled" ;"Muscular"
		MaleLevels[4] = "Heroic" ;"Herculean"

	String[] FemaleLevels = new String[5]
		FemaleLevels[0] = "Lithe"
		FemaleLevels[1] = "Toned"
		FemaleLevels[2] = "Tempered" ;"Athletic"
		FemaleLevels[3] = "Sculpted"
		FemaleLevels[4] = "Valkyrie" ;"Amazonian"

	Int tierIndex = (CoreMorphs.TrackedMuscle * 5.0) as Int

	If tierIndex > 4
		tierIndex = 4
	ElseIf tierIndex < 0
		tierIndex = 0
	EndIf

	If IsActorFemale(Player)
		Return FemaleLevels[tierIndex]
	Else
		Return MaleLevels[tierIndex]
	EndIf
EndFunction

;//When using this it shows in MCM whenever the mod is "Installed" or "Not Installed"
	e.g:
	String plugin_status = CoreFunctions.SetModRequirementMCMText("ModName.esp") -- return "Installed" or "Not Installed" based on true or false
//;
String Function SetModRequirementMCMText(String PluginName)
	String InstalledState = "$PrerequisiteInstalled"
	String NotInstalledState = "$PrerequisiteNotInstalled"
	
	If IsModDependencyInstalled(PluginName)
		return InstalledState
	Else 
		return NotInstalledState
	EndIf
	
	return NotInstalledState
EndFunction

;//Int Function GetBodyNotificationLevel()
	If CoreScript.TrainingScore <= 0.0 
		Return 0
	EndIf
	
	If CoreScript.TrainingScore > 0.0 && CoreScript.TrainingScore <= 20
		Return 1
	Elseif CoreScript.TrainingScore > 20 && CoreScript.TrainingScore <= 50
		Return 2
	ElseIf CoreScript.TrainingScore > 50.0
		Return 3
	EndIf
EndFunction //;

; Calculates how much body weight will actually be gained the next time an update occurs,
; based on current TrainingScore, clamped so it never exceeds the 100 weight cap
Float Function GetPotentialWeightGain()
	Float rawGain = CoreScript.TrainingScore * 0.005
	Float currentWeight = Player.GetLeveledActorBase().GetWeight()
	Float maxPossibleGain = 100.0 - currentWeight

	If maxPossibleGain < 0.0
		maxPossibleGain = 0.0
	EndIf

	If rawGain > maxPossibleGain
		Return maxPossibleGain
	EndIf

	Return rawGain
EndFunction

;Check if the player has moved or is moving
Bool Function IsPlayerInMovement()
	If Player.IsSprinting() || Player.IsRunning()
		Float CurrentX = Player.GetPositionX()
		Float CurrentY = Player.GetPositionY()
		Float CurrentZ = Player.GetPositionZ()

		Bool moved = False

		If PlayerLastX != 0.0 || PlayerLastY != 0.0
			Float deltaX = CurrentX - PlayerLastX
			Float deltaY = CurrentY - PlayerLastY
			Float deltaZ = CurrentZ - PlayerLastZ

			Float distanceMoved = Math.Sqrt((deltaX * deltaX) + (deltaY * deltaY) + (deltaZ * deltaZ))

			If distanceMoved > 0.05 && distanceMoved < 2000.0
				moved = True
			EndIf
		EndIf

		PlayerLastX = CurrentX
		PlayerLastY = CurrentY
		PlayerLastZ = CurrentZ

		Return moved
	Else
		PlayerLastX = 0.0
		PlayerLastY = 0.0
		PlayerLastZ = 0.0
		return False
	EndIf
EndFunction

;/Check if a specific mod is installed (e.g: "MCMHelper.esp") (IMPORTANT: You need/should to specify the .esp at the end of the name)
	String espName: Name of the mod + .esp
/;
Bool Function IsModDependencyInstalled(String espName)
	if Game.GetModByName(espName) != 255
		DebugLog(espName + " was detected as installed.")
		return true
	EndIf
	return false
EndFunction

; Checks if XPMSE Skeleton is valid on targeted Actor
Bool Function IsXPMSE(Actor akActor)
   ;// If (IsModDependencyInstalled("RaceMenu.esp") && IsModDependencyInstalled("RaceMenuPlugin.esp"))
		;debug.Notification("TIA: RaceMenu is not installed, Using Vanilla")
		Return False
	EndIf//;
	
	Bool IsFemale = IsActorFemale(Player)
	
	If !IsModDependencyInstalled("XPMSE.esp")
		Return False
	EndIf
	
	; 1. If Female: Check for the CBBE physics node
	If (IsFemale && !NetImmerse.HasNode(akActor, "NPC L Breast", false))
		;Debug.Notification("TIA: Female body is Vanilla, skipping XPMSE!")
		Return False 
		
	; 2. If Male: Check for the HIMBO physics node
	ElseIf (!IsFemale && !NetImmerse.HasNode(akActor, "NPC L Butt", false))
		;Debug.Notification("TIA: Male body is Vanilla, skipping XPMSE!")
		Return False
	EndIf
	
	Return True
EndFunction

;For uninstalling the mod
Function fCleanMod()
	StatsUpgrade.ClearAllModdedStats()
	PotionLeveled.CleanRemovePotionsLeveled()
	ClearMuscleMorphs() ; Only RaceMenu CBBE/HIMBO 
	FoodScript.StopFoodSystem()
	MCMScript.MCMFreeze = False
	MCMScript.RestartToggle = False
	Utility.Wait(0.25)
	Debug.MessageBox("Iron-Forged Bodies: was uninstalled!")
	DebugLog("User requested mod uninstallation.")
	SIFB_Quest.Stop()
EndFunction

;//Use this to clean slate the mod (mostly when updating the mod from an old version)
	The use-case for this is a preventive mesure for any issues that can arise from updating the mod (End-user)
//;
Function fResetMod()
	FlushBodyDataUpdate(True, True, True)
	CheckSpells()
	CoreMorphs.ApplyGeneralBodyMorphs(0.0, 0.0)
	PotionLeveled.EnsurePotionsInjected()
	ClearMuscleMorphs()
	If PlayerScript.PendingReset == true
		PlayerScript.PendingReset = false
	EndIf
	DebugLog("User requested mod reset.")
EndFunction

Function fRestartMod()
	CoreMorphs.ApplyGeneralBodyMorphs(0.0, 0.0)
	StatsUpgrade.ClearAllModdedStats()
	MCMScript.MCMFreeze = False
	MCMScript.RestartToggle = False
	Utility.Wait(0.25)
	DebugLog("has been restarted!")
EndFunction

Function CheckSpells()
	If !Player.HasSpell(StaminaSpell) && MCMScript.UseStaminaToggle
		Player.AddSpell(StaminaSpell, False)
	EndIf
	If !Player.HasSpell(CarrySpell) && MCMScript.UseCarryToggle
		Player.AddSpell(CarrySpell, False)
	EndIf
	If !Player.HasSpell(PushUpSpell)
		Player.AddSpell(PushUpSpell, False)
	EndIf
EndFunction

; Flush data about the player (TS & Distance ran) used in the caculation of gains to player weight and muscle
Function FlushBodyDataUpdate(Bool flushTrainingScore = false, Bool TrackedWeight = false, Bool flushTrackedMuscle = false, Bool flushPlayerDistance = false)
	if flushTrainingScore
		CoreScript.TrainingScore = 0.0
	EndIf
	if flushTrackedMuscle
		CoreMorphs.TrackedMuscle = 0.0
	EndIf
	if flushPlayerDistance
		CoreScript.DistanceRan = 0.0
	EndIf
	DebugLog("Data flush was done: Training Score " + flushTrackedMuscle + " / Muscle " + flushTrackedMuscle + " / Player Distance " + flushPlayerDistance + "")
EndFunction

;Clears any RaceMenu morphs out of the current Player
; NEEDED before uninstalling so the player can keep current bodyslide preset values
Function ClearMuscleMorphs()
	If !IsModDependencyInstalled("RaceMenu.esp") || !Player
		return
	EndIf
	
	NiOverride.ClearBodyMorphKeys(Player, CoreMorphs.MuscleKey)
	Player.QueueNiNodeUpdate()
	NiOverride.UpdateModelWeight(Player)
	DebugLog("Morphs clearing was requested")
EndFunction

Bool Function IsPlayerBusy()
	If !Player
		Player = Game.GetPlayer()
	EndIf

	If Player.IsOnMount() || IsActorUsingFurniture(Player) || Player.IsInCombat() || Player.IsWeaponDrawn() || PushUp.GetValue() == 1.0
		DebugLog("Character is currently busy.")
		Return True
	EndIf

	Return False
EndFunction