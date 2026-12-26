Scriptname SIFB_PlayerAttackScript extends Quest  

Import ShelbyExtendedQuests
Import ShelbyExtendedActor
Import ShelbyExtendedMisc

SIFB_MCMScript Property MCMScript Auto
SIFB_CoreScript Property CoreScript Auto
SIFB_CoreFunctions Property CoreFunctions Auto

String[] Property ValidEquippedWeapons Auto
Bool Property IsAttackRegistered Auto

Function PowerAttackCheck(Actor akActor, Float tempScore, Float HitScore, Float MultHit)
	If IsActorPowerAttacking(akActor)
		tempScore = HitScore * MultHit
	Else
		tempScore = HitScore
	EndIf
EndFunction

Function registerAttack()
	If !IsAttackRegistered
		IsAttackRegistered = True
		UnregisterAttackEvent(Self)
		Utility.Wait(0.5)
		RegisterAttackEvent(Self)
		If CoreFunctions
			CoreFunctions.DebugLog("Attack event registered.")
		EndIf
	EndIf
EndFunction

Function unregisterAttack()
	UnregisterAttackEvent(Self)
	IsAttackRegistered = False
	If CoreFunctions
		CoreFunctions.DebugLog("Attack event unregistered.")
	EndIf
EndFunction

Event OnPlayerAttack(Actor akVictim)
	If !akVictim || !CoreScript
		Return
	EndIf
	
	Actor Player = Game.GetPlayer()
	
	If !Player
		Player = Game.GetPlayer()
	EndIf

	; Only grant TrainingScore when fighting actual hostile enemies (prevents follower/corpse farming)
	If !akVictim.IsHostileToActor(Player) || akVictim.IsDead()
		Return
	EndIf

	Int currentWeaponType = GetActorEquippedWeaponType(Player)
	CoreScript.HostileAttacked += 1

	; Scale combat gains to 20% per swing so a 10-hit fight equals ~2x base score instead of 10x
	Float baseHitScore = CoreScript.MeleeGain * 0.20
	Float gainedTS = 0.0
	
	CoreFunctions.NotifyScreen("Current wep: " + currentWeaponType as String, True)
		
	If currentWeaponType == 0
		PowerAttackCheck(Player, gainedTS, baseHitScore, 1.15)
	ElseIf ValidEquippedWeapons.Find(currentWeaponType) != -1
		PowerAttackCheck(Player, gainedTS, baseHitScore, 1.25)
	EndIf
	
	If gainedTS > 0.0
		CoreScript.TrainingScore += gainedTS
		If CoreFunctions
			CoreFunctions.DebugLog("Hit hostile " + akVictim.GetName() + " (+" + gainedTS + " TS | Total: " + CoreScript.TrainingScore + ")")
		EndIf
	EndIf
EndEvent

Event OnPlayerWerewolfAttack(Actor akVictim)
	Actor Player = Game.GetPlayer()
	If !akVictim || !CoreScript
		Return
	EndIf

	If !Player
		Player = Game.GetPlayer()
	EndIf

	; Prevent corpse/friendly farming while transformed
	If !akVictim.IsHostileToActor(Player) || akVictim.IsDead()
		Return
	EndIf

	CoreScript.HostileAttacked += 1

	; Uses the same 0.20 base scaling, keeping Werewolf 50%-60% stronger than normal hits
	Float baseHitScore = CoreScript.MeleeGain * 0.20
	Float gainedTS = 0.0

	PowerAttackCheck(Player, gainedTS, baseHitScore * 1.5, 1.6)

	CoreScript.TrainingScore += gainedTS

	If CoreFunctions
		CoreFunctions.DebugLog("Werewolf hit hostile " + akVictim.GetName() + " (+" + gainedTS + " TS | Total: " + CoreScript.TrainingScore + ")")
	EndIf
EndEvent