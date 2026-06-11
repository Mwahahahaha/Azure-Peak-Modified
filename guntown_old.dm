#define COMSIG_MOVABLE_PRE_MOVE "movable_pre_move"					//from base of atom/movable/Moved(): (/atom)
	#define COMPONENT_MOVABLE_BLOCK_PRE_MOVE 1
#define COMSIG_MOVABLE_MOVED "movable_moved"					//from base of atom/movable/Moved(): (/atom, dir)
#define COMSIG_MOVABLE_CROSS "movable_cross"					//from base of atom/movable/Cross(): (/atom/movable)
#define COMSIG_MOVABLE_CROSSED "movable_crossed"                //from base of atom/movable/Crossed(): (/atom/movable)
#define COMSIG_MOVABLE_UNCROSSED "movable_uncrossed"            //from base of atom/movable/Uncrossed(): (/atom/movable)
#define COMSIG_MOVABLE_BUMP "movable_bump"						//from base of atom/movable/Bump(): (/atom)
#define COMSIG_MOVABLE_IMPACT "movable_impact"					//from base of atom/movable/throw_impact(): (/atom/hit_atom, /datum/thrownthing/throwingdatum)
#define COMSIG_MOVABLE_IMPACT_ZONE "item_impact_zone"			//from base of mob/living/hitby(): (mob/living/target, hit_zone)
#define COMSIG_MOVABLE_PRE_THROW "movable_pre_throw"			//from base of atom/movable/throw_at(): (list/args)
	#define COMPONENT_CANCEL_THROW 1
#define COMSIG_MOVABLE_POST_THROW "movable_post_throw"			//from base of atom/movable/throw_at(): (datum/thrownthing, spin)
///from base of datum/thrownthing/finalize(): (obj/thrown_object, datum/thrownthing) used for when a throw is finished
#define COMSIG_MOVABLE_THROW_LANDED "movable_throw_landed"
#define COMSIG_MOVABLE_Z_CHANGED "movable_ztransit" 			//from base of atom/movable/onTransitZ(): (old_z, new_z)
#define COMSIG_MOVABLE_SECLUDED_LOCATION "movable_secluded" 	//called when the movable is placed in an unaccessible area, used for stationloving: ()
/// from base of atom/movable/Hear(): (proc args list(message, atom/movable/speaker, message_language, raw_message, radio_freq, list/spans, list/message_mods = list()))
#define COMSIG_MOVABLE_HEAR "movable_hear"
	#define HEARING_MESSAGE 1
	#define HEARING_SPEAKER 2
	#define HEARING_LANGUAGE 3
	#define HEARING_RAW_MESSAGE 4

#define COMSIG_MOVABLE_DISPOSING "movable_disposing"			//called when the movable is added to a disposal holder object for disposal movement: (obj/structure/disposalholder/holder, obj/machinery/disposal/source)
#define COMSIG_MOVABLE_UPDATE_GLIDE_SIZE "movable_glide_size"	//Called when the movable's glide size is updated: (new_glide_size)
/// Called when something is pushed by a living mob bumping it: (mob/living/pusher, push force)
#define COMSIG_MOVABLE_BUMP_PUSHED "movable_bump_pushed"
	/// Stop it from moving
	#define COMPONENT_NO_PUSH (1<<0)

///from base of atom/movable/setGrabState(): (newstate)
#define COMSIG_MOVABLE_SET_GRAB_STATE "living_set_grab_state"

//wdefense defines
#define TERRIBLE_PARRY -1
#define BAD_PARRY 0
#define MEDIOCRE_PARRY 1
#define AVERAGE_PARRY 2
#define GOOD_PARRY 3
#define GREAT_PARRY 4
#define ULTMATE_PARRY 5

#define POLEARM_THRUST		/datum/intent/polearm/thrust
#define SPEAR_THRUST		/datum/intent/polearm/thrust/spear
#define POLEARM_BASH		/datum/intent/polearm/bash
#define POLEARM_CHOP		/datum/intent/polearm/chop
#define SPEAR_CUT			/datum/intent/polearm/cut

#define MACE_THRUST			/datum/intent/mace/thrust
#define MACE_HVYSMASH		/datum/intent/mace/smash/heavy

#define COMSIG_PELLET_CLOUD_INIT "pellet_cloud_init"

#define COMSIG_GRENADE_DETONATE "grenade_prime"
//called from many places in grenade code (armed_by, nade, det_time, delayoverride)
#define COMSIG_MOB_GRENADE_ARMED "grenade_mob_armed"
///called in /obj/item/gun/process_fire (user, target, modifiers, zone_override)
#define COMSIG_GRENADE_ARMED "grenade_armed"

#define AP_AXE_CUT 5
#define AP_AXE_CHOP 10
#define AP_HEAVYAXE_CHOP 25
#define AP_HEAVYAXE_STAB 30
#define AP_FLAIL_STRIKE 5
#define AP_CLUB_STRIKE 25
#define AP_CLUB_HEAVY_STRIKE 35
#define AP_FLAIL_SMASH 60
#define AP_CLUB_SMASH 30
#define AP_HEAVY_SMASH 40
#define AP_SPEAR_THRUST 20
#define AP_POLEARM_THRUST 40
#define AP_POLEARM_BASH 10
#define AP_POLEARM_CHOP 15
#define AP_GREATAXE_CHOP 20
#define AP_SWORD_THRUST 20
#define AP_SWORD_CHOP 5

#define DAMAGE_KNIFE 10
#define DAMAGE_DAGGER 12

#define EVERYTHING_PROOF (LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF | INDESTRUCTIBLE | FREEZE_PROOF)

#define BULLET_DAMAGE		80
#define BULLET_PENETRATION	100

#define INTENT_USE			/datum/intent/use


/// The essential proc to call when an atom must receive damage of any kind.
/atom/proc/take_damage(damage_amount, damage_type = BRUTE, damage_flag = "", sound_effect = TRUE, attack_dir, armour_penetration = 0)
	if(!uses_integrity)
		CRASH("[src] had /atom/proc/take_damage() called on it without it being a type that has uses_integrity = TRUE!")
	if(QDELETED(src))
		CRASH("[src] taking damage after deletion")
	if(atom_integrity < 0)
		CRASH("[src] taking damage while having < 0 integrity")
	if(sound_effect)
		play_attack_sound(damage_amount, damage_type, damage_flag)
	if(resistance_flags & INDESTRUCTIBLE)
		return
	damage_amount = run_atom_armor(damage_amount, damage_type, damage_flag, attack_dir, armour_penetration)
	if(damage_amount < DAMAGE_PRECISION)
		return
	if(SEND_SIGNAL(src, COMSIG_ATOM_TAKE_DAMAGE, damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration) & COMPONENT_NO_TAKE_DAMAGE)
		return

	. = damage_amount

	var/old_integrity = atom_integrity
	update_integrity(atom_integrity - damage_amount, FALSE, damage_flag)

	//BREAKING FIRST
	if(integrity_failure && atom_integrity <= integrity_failure * max_integrity)
		var/silent = !(old_integrity > integrity_failure * max_integrity)
		atom_break(damage_flag, silent)

	//DESTROYING SECOND
	if(atom_integrity <= 0)
		atom_destruction(damage_flag)

/// Proc for recovering atom_integrity. Returns the amount repaired by
/atom/proc/repair_damage(amount)
	if(amount <= 0) // We only recover here
		return
	var/new_integrity = min(max_integrity, atom_integrity + amount)
	. = new_integrity - atom_integrity

	update_integrity(new_integrity, FALSE)

	if(integrity_failure && (atom_integrity > integrity_failure * max_integrity))
		atom_fix()

/// Handles the integrity of an atom changing. This must be called instead of changing integrity directly.
/atom/proc/update_integrity(new_value, update_atom = TRUE, damage_flag)
	if(!uses_integrity)
		CRASH("/atom/proc/update_integrity() was called on [src] when it doesn't use integrity!")
	var/old_value = atom_integrity
	new_value = max(0, new_value)
	if(atom_integrity == new_value)
		return
	atom_integrity = new_value

	if(update_atom)
		if(new_value > old_value)
			if(integrity_failure && (atom_integrity > integrity_failure * max_integrity))
				atom_fix()
		else
			//BREAKING FIRST
			if(integrity_failure && atom_integrity <= integrity_failure * max_integrity)
				var/silent = !(old_value > integrity_failure * max_integrity)
				atom_break(damage_flag, silent)

			//DESTROYING SECOND
			if(atom_integrity <= 0)
				atom_destruction(damage_flag)

	SEND_SIGNAL(src, COMSIG_ATOM_INTEGRITY_CHANGED, old_value, new_value)

/obj/item/update_integrity(new_value, update_atom = TRUE, damage_flag)
	if(!uses_integrity)
		CRASH("/atom/proc/update_integrity() was called on [src] when it doesn't use integrity!")
	var/old_value = atom_integrity
	new_value = max(0, new_value)
	if(atom_integrity == new_value)
		return
	atom_integrity = new_value

	if(update_atom)
		if(new_value > old_value)
			if(integrity_failure && (atom_integrity > integrity_failure * max_integrity))
				atom_fix()
		else
			//BREAKING FIRST
			if(integrity_failure && atom_integrity <= integrity_failure * max_integrity)
				var/silent = !(old_value > integrity_failure * max_integrity)
				atom_break(damage_flag, silent)

			//DESTROYING SECOND
			if(atom_integrity <= 0)
				if(item_flags & ITEM_ONLY_BREAK)
					atom_integrity = 1
					return
				atom_destruction(damage_flag)

	SEND_SIGNAL(src, COMSIG_ATOM_INTEGRITY_CHANGED, old_value, new_value)


/// This mostly exists to keep atom_integrity private. Might be useful in the future.
/atom/proc/get_integrity()
	SHOULD_BE_PURE(TRUE)
	return atom_integrity

/// Similar to get_integrity, but returns the percentage as [0-1] instead.
/atom/proc/get_integrity_percentage()
	SHOULD_BE_PURE(TRUE)
	return round(atom_integrity / max_integrity, 0.01)

///returns the damage value of the attack after processing the atom's various armor protections
/atom/proc/run_atom_armor(damage_amount, damage_type, damage_flag = 0, attack_dir, armour_penetration = 0, armour_ignorance = 0)
	if(!uses_integrity)
		CRASH("/atom/proc/run_atom_armor was called on [src] without being implemented as a type that uses integrity!")
	if((damage_flag in MELEE_TYPES) && damage_amount < damage_deflection)
		return 0
	if(damage_type != BRUTE && damage_type != BURN)
		return 0
	var/armor_protection = 0
	if(damage_flag)
		armor_protection = armor?.getRating(damage_flag)
	if(armor_protection) //Only apply weak-against-armor/hollowpoint effects if there actually IS armor.
		armor_protection = clamp(round((armor_protection * ((100 - armour_penetration) * 0.01)), 1) - armour_ignorance, min(armor_protection, 0), 100) //Armor penetration is now a percent reduction - I.E. 20 AP = armor is 20% *less* effective
	return round(damage_amount * (100 - armor_protection) * 0.01, DAMAGE_PRECISION)

///the sound played when the atom is damaged.
/atom/proc/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	if(!attacked_sound)
		return

	switch(damage_type)
		if(BRUTE)
			if(damage_amount)
				if(islist(attacked_sound))
					playsound(src, pick(attacked_sound), 100, FALSE, -1)
				else
					playsound(src, attacked_sound, 100, FALSE, -1)
			else
				playsound(src, "nodmg", 100, FALSE, -1)
		if(BURN)
			playsound(src, "burn", 100, FALSE, -1)

///Called to get the damage that hulks will deal to the atom.
/atom/proc/hulk_damage()
	return 150 //the damage hulks do on punches to this atom, is affected by melee armor

/atom/proc/attack_generic(mob/user, damage_amount = 0, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, armor_penetration = 0) //used by attack_alien, attack_animal, and attack_slime
	if(!uses_integrity)
		CRASH("unimplemented /atom/proc/attack_generic()!")
	user.do_attack_animation(src)
	user.changeNext_move(CLICK_CD_MELEE)
	return take_damage(damage_amount, damage_type, damage_flag, sound_effect, get_dir(src, user), armor_penetration)

/// Called after the atom takes damage and integrity is below integrity_failure level
/atom/proc/atom_break(damage_flag, silent)
	SHOULD_CALL_PARENT(TRUE)

	if(!silent)
		if(break_sound)
			playsound(src, break_sound, 100, TRUE)
		if(break_message)
			visible_message(break_message)
	SEND_SIGNAL(src, COMSIG_ATOM_BREAK, damage_flag)

/// Called when integrity is repaired above the breaking point having been broken before
/atom/proc/atom_fix()
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_ATOM_FIX)

///what happens when the atom's integrity reaches zero.
/atom/proc/atom_destruction(damage_flag)
	SHOULD_CALL_PARENT(TRUE)
	SEND_SIGNAL(src, COMSIG_ATOM_DESTRUCTION, damage_flag)

///changes max_integrity while retaining current health percentage, returns TRUE if the atom got broken.
/atom/proc/modify_max_integrity(new_max, can_break = TRUE, damage_type = BRUTE)
	if(!uses_integrity)
		CRASH("/atom/proc/modify_max_integrity() was called on [src] when it doesn't use integrity!")
	var/current_integrity = atom_integrity
	var/current_max = max_integrity

	if(current_integrity != 0 && current_max != 0)
		var/percentage = current_integrity / current_max
		current_integrity = max(1, round(percentage * new_max)) //don't destroy it as a result
		atom_integrity = current_integrity

	max_integrity = new_max

	if(can_break && integrity_failure && current_integrity <= integrity_failure * max_integrity)
		atom_break(damage_type)
		return TRUE
	return FALSE


/datum/intent/proc/get_master_mob()
	var/mob/master = mastermob?.resolve()
	if(!master)
		return
	return master

/datum/proc/plural_s(pluralize)
	switch(copytext_char(pluralize, -2))
		if ("ss")
			. = "es"
		if ("sh")
			. = "es"
		if ("ch")
			. = "es"
		else
			switch(copytext_char(pluralize, -1))
				if("s", "x", "z")
					. = "es"
				else
					. = "s"

// the following defines are used for [/datum/component/pellet_cloud/var/list/wound_info_by_part] to store the damage, wound_bonus, and bw_bonus for each bodypart hit
#define CLOUD_POSITION_DAMAGE 1
#define CLOUD_POSITION_W_BONUS 2
#define CLOUD_POSITION_BW_BONUS 3

/*
	* This component is used when you want to create a bunch of shrapnel or projectiles (say, shrapnel from a fragmentation grenade, or buckshot from a shotgun) from a central point,
	* without necessarily printing a separate message for every single impact. This component should be instantiated right when you need it (like the moment of firing), then activated
	* by signal.
	*
	* Pellet cloud currently works on two classes of sources: directed (ammo casings), and circular (grenades, landmines).
	* -Directed: This means you're shooting multiple pellets, like buckshot. If an ammo casing is defined as having multiple pellets, it will automatically create a pellet cloud
	* and call COMSIG_PELLET_CLOUD_INIT (see [/obj/item/ammo_casing/proc/fire_casing]). Thus, the only projectiles fired will be the ones fired here.
	* The magnitude var controls how many pellets are created.
	* -Circular: This results in a big spray of shrapnel flying all around the detonation point when the grenade fires COMSIG_GRENADE_DETONATE or landmine triggers COMSIG_MINE_TRIGGERED.
	* The magnitude var controls how big the detonation radius is (the bigger the magnitude, the more shrapnel is created). Grenades can be covered with bodies to reduce shrapnel output.
	*
	* Once all of the fired projectiles either hit a target or disappear due to ranging out/whatever else, we resolve the list of all the things we hit and print aggregate messages so we get
	* one "You're hit by 6 buckshot pellets" vs 6x "You're hit by the buckshot blah blah" messages.
	*
	* Note that this is how all guns handle shooting ammo casings with multiple pellets, in case such a thing comes up.
*/

/datum/component/pellet_cloud
	/// What's the projectile path of the shrapnel we're shooting?
	var/projectile_type

	/// How many shrapnel projectiles are we responsible for tracking? May be reduced for grenades if someone dives on top of it. Defined by ammo casing for casings, derived from magnitude otherwise
	var/num_pellets
	/// For grenades/landmines, how big is the radius of turfs we're targeting? Note this does not effect the projectiles range, only how many we generate
	var/radius = 4

	/// The list of pellets we're responsible for tracking, once these are all accounted for, we finalize.
	var/list/pellets = list()
	/// An associated list with the atom hit as the key and how many pellets they've eaten for the value, for printing aggregate messages
	var/list/targets_hit = list()
	/// Another associated list for hit bodyparts on carbons so we can track how much wounding potential we have for each bodypart
	var/list/wound_info_by_part = list()
	/// For grenades, any /mob/living's the grenade is moved onto, see [/datum/component/pellet_cloud/proc/handle_martyrs]
	var/list/bodies
	/// For grenades, tracking people who die covering a grenade for achievement purposes, see [/datum/component/pellet_cloud/proc/handle_martyrs]
	var/list/purple_hearts

	/// For grenades, tracking how many pellets are removed due to martyrs and how many pellets are added due to the last person to touch it being on top of it
	var/pellet_delta = 0
	/// how many pellets ranged out without hitting anything
	var/terminated
	/// how many pellets impacted something
	var/hits
	/// If the parent tried deleting and we're not done yet, we send it to nullspace then delete it after
	var/queued_delete = FALSE

	/// for if we're an ammo casing being fired
	var/mob/living/shooter


/datum/component/pellet_cloud/Initialize(projectile_type=/obj/projectile/bullet/glass, magnitude=5)
	if(!istype(parent, /obj/item/explosive))
		return COMPONENT_INCOMPATIBLE

	if(magnitude < 1)
		stack_trace("Invalid magnitude [magnitude] < 1 on pellet_cloud, parent: [parent]")
		magnitude = 1

	src.projectile_type = projectile_type

	radius = magnitude

/datum/component/pellet_cloud/Destroy(force)
	purple_hearts = null
	pellets = null
	targets_hit = null
	wound_info_by_part = null
	bodies = null
	return ..()

/datum/component/pellet_cloud/RegisterWithParent()
	RegisterSignal(parent, COMSIG_PARENT_PREQDELETED, PROC_REF(nullspace_parent))
	RegisterSignal(parent, COMSIG_GRENADE_ARMED, PROC_REF(grenade_armed))
	RegisterSignal(parent, COMSIG_GRENADE_DETONATE, PROC_REF(create_blast_pellets))


/datum/component/pellet_cloud/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_PARENT_PREQDELETED, COMSIG_PELLET_CLOUD_INIT, COMSIG_GRENADE_DETONATE, COMSIG_GRENADE_ARMED))

/**
 * create_blast_pellets() is for when we have a central point we want to shred the surroundings of with a ring of shrapnel, namely frag grenades and landmines.
 *
 * Note that grenades have extra handling for someone throwing themselves/being thrown on top of it, see [/datum/component/pellet_cloud/proc/handle_martyrs]
 * Landmines just have a small check for [/obj/effect/mine/shrapnel/var/shred_triggerer], and spawn extra shrapnel for them if so
 *
 * Arguments:
 * * O- Our parent, the thing making the shrapnel obviously (grenade or landmine)
 * * punishable_triggerer- For grenade lances or people who step on the landmines (if we shred the triggerer), we spawn extra shrapnel for them in addition to the normal spread
 */
/datum/component/pellet_cloud/proc/create_blast_pellets(obj/O, mob/living/triggerer)
	SIGNAL_HANDLER

	var/atom/A = parent

	INVOKE_ASYNC(src, PROC_REF(handle_martyrs), triggerer) // note that we can modify radius in this proc

	if(radius < 1)
		return

	var/list/all_the_turfs_were_gonna_lacerate = RANGE_TURFS(radius, A) - RANGE_TURFS(radius-1, A)
	num_pellets = all_the_turfs_were_gonna_lacerate.len + pellet_delta

	for(var/turf/shootat_turf as anything in all_the_turfs_were_gonna_lacerate)
		INVOKE_ASYNC(src, PROC_REF(pew), shootat_turf)

/**
 * handle_martyrs() is used for grenades that shoot shrapnel to check if anyone threw themselves/were thrown on top of the grenade, thus absorbing a good chunk of the shrapnel
 *
 * Between the time the grenade is armed and the actual detonation, we set var/list/bodies to the list of mobs currently on the new tile, as if the grenade landed on top of them, tracking if any of them move off the tile and removing them from the "under" list
 * Once the grenade detonates, handle_martyrs() is called and gets all the new mobs on the tile, and add the ones not in var/list/bodies to var/list/martyrs
 * We then iterate through the martyrs and reduce the shrapnel magnitude for each mob on top of it, shredding each of them with some of the shrapnel they helped absorb. This can snuff out all of the shrapnel if there's enough bodies
 *
 * Note we track anyone who's alive and client'd when they get shredded in var/list/purple_hearts, for achievement checking later
 */
/datum/component/pellet_cloud/proc/handle_martyrs(mob/living/punishable_triggerer)
	var/magnitude_absorbed
	var/list/martyrs = list()

	var/self_harm_radius_mult = 3

	if(punishable_triggerer && prob(60))
		to_chat(punishable_triggerer, span_userdanger("Your plan to whack someone with a grenade on a stick backfires on you, literally!"))
		self_harm_radius_mult = 1 // we'll still give the guy who got hit some extra shredding, but not 3*radius
		pellet_delta += radius
		for(var/i in 1 to radius)
			pew(punishable_triggerer) // thought you could be tricky and lance someone with no ill effects!!

	for(var/mob/living/body in get_turf(parent))
		if(body == shooter)
			pellet_delta += radius * self_harm_radius_mult
			for(var/i in 1 to radius * self_harm_radius_mult)
				pew(body) // free shrapnel if it goes off in your hand, and it doesn't even count towards the absorbed. fun!
		else if(!(body in bodies))
			martyrs += body // promoted from a corpse to a hero

	for(var/mob/living/martyr as anything in martyrs)
		if(radius > 4)
			martyr.visible_message("<b>[span_danger("[martyr] heroically covers \the [parent] with [martyr.p_their()] body, absorbing a load of the shrapnel!")]</b>", span_userdanger("You heroically cover \the [parent] with your body, absorbing a load of the shrapnel!"))
			magnitude_absorbed += round(radius * 0.5)
		else if(radius >= 2)
			martyr.visible_message("<b>[span_danger("[martyr] heroically covers \the [parent] with [martyr.p_their()] body, absorbing some of the shrapnel!")]</b>", span_userdanger("You heroically cover \the [parent] with your body, absorbing some of the shrapnel!"))
			magnitude_absorbed += 2
		else
			martyr.visible_message("<b>[span_danger("[martyr] heroically covers \the [parent] with [martyr.p_their()] body, snuffing out the shrapnel!")]</b>", span_userdanger("You heroically cover \the [parent] with your body, snuffing out the shrapnel!"))
			magnitude_absorbed = radius

		var/pellets_absorbed = (radius ** 2) - ((radius - magnitude_absorbed - 1) ** 2)
		radius -= magnitude_absorbed
		pellet_delta -= round(pellets_absorbed * 0.5)

		if(martyr.stat != DEAD && martyr.client)
			LAZYADD(purple_hearts, martyr)
			RegisterSignal(martyr, COMSIG_PARENT_QDELETING, PROC_REF(on_target_qdel), override=TRUE)

		for(var/i in 1 to round(pellets_absorbed * 0.5))
			pew(martyr)

		if(radius < 1)
			break

///One of our pellets hit something, record what it was and check if we're done (terminated == num_pellets)
/datum/component/pellet_cloud/proc/pellet_hit(obj/projectile/P, atom/movable/firer, atom/target, Angle, hit_zone)
	SIGNAL_HANDLER

	pellets -= P
	terminated++
	hits++
	var/obj/item/bodypart/hit_part
	var/damage = TRUE
	if(iscarbon(target) && hit_zone)
		var/mob/living/carbon/hit_carbon = target
		hit_part = hit_carbon.get_bodypart(hit_zone)
		if(hit_part)
			target = hit_part
	else if(isobj(target))
		var/obj/hit_object = target
		if(hit_object.damage_deflection > P.damage || !P.damage)
			damage = FALSE

	LAZYADDASSOC(targets_hit[target], "hits", 1)
	LAZYSET(targets_hit[target], "damage", damage)
	if(targets_hit[target]["hits"] == 1)
		RegisterSignal(target, COMSIG_PARENT_QDELETING, PROC_REF(on_target_qdel), override=TRUE)
	UnregisterSignal(P, list(COMSIG_PARENT_QDELETING, COMSIG_PROJECTILE_SELF_ON_HIT))
	if(terminated == num_pellets)
		finalize()

///One of our pellets disappeared due to hitting their max range (or just somehow got qdel'd), remove it from our list and check if we're done (terminated == num_pellets)
/datum/component/pellet_cloud/proc/pellet_range(obj/projectile/P)
	SIGNAL_HANDLER
	pellets -= P
	terminated++
	UnregisterSignal(P, list(COMSIG_PARENT_QDELETING, COMSIG_PROJECTILE_SELF_ON_HIT))
	if(terminated == num_pellets)
		finalize()

/// Minor convenience function for creating each shrapnel piece with circle explosions, mostly stolen from the MIRV component
/datum/component/pellet_cloud/proc/pew(atom/target, landmine_victim)
	var/obj/projectile/P = new projectile_type(get_turf(parent))

	//Shooting Code:
	P.spread = 0
	P.original = target
	P.fired_from = parent
	P.firer = parent // don't hit ourself that would be really annoying
	P.impacted = list(parent = TRUE) // don't hit the target we hit already with the flak
	P.suppressed = TRUE // set the projectiles to make no message so we can do our own aggregate message
	P.preparePixelProjectile(target, parent)
	RegisterSignal(P, COMSIG_PROJECTILE_SELF_ON_HIT, PROC_REF(pellet_hit))
	RegisterSignal(P, list(COMSIG_PARENT_QDELETING), PROC_REF(pellet_range))
	pellets += P
	P.fire()
	if(landmine_victim)
		P.process_hit(get_turf(target), target)

///All of our pellets are accounted for, time to go target by target and tell them how many things they got hit by.
/datum/component/pellet_cloud/proc/finalize()
	var/obj/projectile/P = projectile_type
	var/proj_name = initial(P.name)

	for(var/atom/target in targets_hit)
		var/num_hits = targets_hit[target]["hits"]
		var/damage = targets_hit[target]["damage"]
		UnregisterSignal(target, COMSIG_PARENT_QDELETING)
		var/obj/item/bodypart/hit_part
		if(isbodypart(target))
			hit_part = target
			if(!hit_part.owner) //only bother doing the thing if it was a limb just laying on the ground lol.
				hit_part = null //so the visible_message later on doesn't generate extra text.
			else
				target = hit_part.owner
		var/limb_hit_text = ""
		if(hit_part)
			limb_hit_text = " in the [hit_part.name]"

		if(num_hits > 1)
			target.visible_message(span_danger("[target] is hit by [num_hits] [proj_name][plural_s(proj_name)][limb_hit_text][damage ? "" : ", without leaving a mark"]!"), null, null, COMBAT_MESSAGE_RANGE, target)
			to_chat(target, span_userdanger("You're hit by [num_hits] [proj_name]s[limb_hit_text]!"))
		else
			target.visible_message(span_danger("[target] is hit by a [proj_name][limb_hit_text][damage ? "" : ", without leaving a mark"]!"), null, null, COMBAT_MESSAGE_RANGE, target)
			to_chat(target, span_userdanger("You're hit by a [proj_name][limb_hit_text]!"))


	UnregisterSignal(parent, COMSIG_PARENT_PREQDELETED)
	if(queued_delete)
		qdel(parent)
	qdel(src)

/// Look alive, we're armed! Now we start watching to see if anyone's covering us
/datum/component/pellet_cloud/proc/grenade_armed(obj/item/nade)
	SIGNAL_HANDLER

	if(ismob(nade.loc))
		shooter = nade.loc
	LAZYINITLIST(bodies)
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(grenade_dropped))
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(grenade_moved))
	var/static/list/loc_connections = list(
		COMSIG_ATOM_EXITED = PROC_REF(grenade_uncrossed),
	)
	AddComponent(/datum/component/connect_loc_behalf, parent, loc_connections)

/// Someone dropped the grenade, so set them to the shooter in case they're on top of it when it goes off
/datum/component/pellet_cloud/proc/grenade_dropped(obj/item/nade, mob/living/slick_willy)
	SIGNAL_HANDLER

	shooter = slick_willy
	grenade_moved()

/// Our grenade has moved, reset var/list/bodies so we're "on top" of any mobs currently on the tile
/datum/component/pellet_cloud/proc/grenade_moved()
	SIGNAL_HANDLER

	LAZYCLEARLIST(bodies)
	for(var/mob/living/L in get_turf(parent))
		RegisterSignal(L, COMSIG_PARENT_QDELETING, PROC_REF(on_target_qdel), override=TRUE)
		bodies += L

/// Someone who was originally "under" the grenade has moved off the tile and is now eligible for being a martyr and "covering" it
/datum/component/pellet_cloud/proc/grenade_uncrossed(datum/source, atom/movable/gone, direction)
	SIGNAL_HANDLER

	bodies -= gone

/// Our grenade or landmine or caseless shell or whatever tried deleting itself, so we intervene and nullspace it until we're done here
/datum/component/pellet_cloud/proc/nullspace_parent()
	SIGNAL_HANDLER

	var/atom/movable/AM = parent
	AM.moveToNullspace()
	queued_delete = TRUE
	return TRUE

/// Someone who was originally "under" the grenade has moved off the tile and is now eligible for being a martyr and "covering" it
/datum/component/pellet_cloud/proc/on_target_qdel(atom/target)
	SIGNAL_HANDLER

	UnregisterSignal(target, COMSIG_PARENT_QDELETING)
	targets_hit -= target
	LAZYREMOVE(bodies, target)
	LAZYREMOVE(purple_hearts, target)


#undef CLOUD_POSITION_DAMAGE
#undef CLOUD_POSITION_W_BONUS
#undef CLOUD_POSITION_BW_BONUS

/// Called when a /datum/component/leash must forcibly teleport the parent to the owner.
/// Fired on the object with the leash component.
#define COMSIG_LEASH_FORCE_TELEPORT "leash_force_teleport"

/// Called when a /datum/component/leash plans on pathfinding to the target, if out of range.
/// Fired on the object with the leash component.
#define COMSIG_LEASH_PATH_STARTED "leash_path_started"

/// Called when a /datum/component/leash finishes its pathfinding to the target.
/// Fired on the object with the leash component.
#define COMSIG_LEASH_PATH_COMPLETE "leash_path_complete"

/// Keeps the parent within the distance of its owner as naturally as possible,
/// but teleporting if necessary.
/datum/component/leash
	/// The owner of the leash. If this is qdeleted, the leash is as well.
	var/atom/movable/owner

	/// The maximum distance you can move from your owner
	var/distance

	/// The object type to create on the old turf when forcibly teleporting out
	var/force_teleport_out_effect

	/// The object type to create on the new turf when forcibly teleporting out
	var/force_teleport_in_effect

	var/beam_icon_state
	var/beam_icon
	var/force_teleports
	var/datum/callback/break_callback
	var/duration

	var/list/beams = list()

	VAR_PRIVATE
		// Pathfinding can yield, so only move us closer if this is the best one
		current_path_tick = 0
		last_completed_path_tick = 0

		performing_path_move = FALSE

/datum/component/leash/Initialize(
	atom/movable/owner,
	distance = 3,
	force_teleport_out_effect,
	force_teleport_in_effect,
	beam_icon_state,
	beam_icon,
	force_teleports = TRUE,
	break_callback,
	duration,
)
	. = ..()

	if (!ismovable(parent))
		stack_trace("Parent must be a movable")
		return COMPONENT_INCOMPATIBLE

	if (!ismovable(owner))
		stack_trace("[owner] (owner) is not a movable")
		return COMPONENT_INCOMPATIBLE

	if (!isnum(distance))
		stack_trace("[distance] (distance) must be a number")
		return COMPONENT_INCOMPATIBLE

	if (!isnull(force_teleport_out_effect) && !ispath(force_teleport_out_effect))
		stack_trace("force_teleport_out_effect must be null or a path, not [force_teleport_out_effect]")
		return COMPONENT_INCOMPATIBLE

	if (!isnull(force_teleport_in_effect) && !ispath(force_teleport_in_effect))
		stack_trace("force_teleport_in_effect must be null or a path, not [force_teleport_in_effect]")
		return COMPONENT_INCOMPATIBLE

	src.owner = owner
	src.distance = distance
	src.force_teleport_out_effect = force_teleport_out_effect
	src.force_teleport_in_effect = force_teleport_in_effect
	src.beam_icon_state = beam_icon_state
	src.beam_icon = beam_icon
	src.force_teleports = force_teleports
	src.break_callback = break_callback
	src.duration = duration

	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(remove_leash))

	var/static/list/container_connections = list(
		COMSIG_MOVABLE_MOVED = PROC_REF(on_moved),
	)

	AddComponent(/datum/component/connect_containers, owner, container_connections)
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(parent, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(on_parent_pre_move))

	if(isnum(duration) && duration > 0)
		addtimer(CALLBACK(src, PROC_REF(remove_leash)), duration)

	check_distance()

/datum/component/leash/UnregisterFromParent()
	. = ..()
	UnregisterSignal(parent, COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_PRE_MOVE)
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)

/datum/component/leash/Destroy()
	owner = null
	break_callback = null
	QDEL_LIST(beams)
	return ..()

/datum/component/leash/proc/set_distance(distance)
	ASSERT(isnum(distance))
	src.distance = distance
	check_distance()

/datum/component/leash/proc/remove_leash()
	SIGNAL_HANDLER
	PRIVATE_PROC(TRUE)

	if(break_callback)
		break_callback.Invoke()

	qdel(src)

/datum/component/leash/proc/on_moved(atom/movable/source)
	SIGNAL_HANDLER
	PRIVATE_PROC(TRUE)

	check_distance()

/datum/component/leash/proc/on_parent_pre_move(atom/movable/source, atom/new_location)
	SIGNAL_HANDLER
	PRIVATE_PROC(TRUE)

	if (performing_path_move)
		return NONE

	var/turf/new_location_turf = get_turf(new_location)
	if (get_dist(new_location_turf, owner) <= distance)
		return NONE

	if(ismob(source))
		to_chat(source, span_warning("Too far!"))

	return COMPONENT_MOVABLE_BLOCK_PRE_MOVE

/datum/component/leash/proc/check_distance()
	set waitfor = FALSE
	PRIVATE_PROC(TRUE)

	if (QDELETED(src))
		return

	if (beam_icon && beam_icon_state)
		var/list/true_path = get_path_to(parent, get_turf(owner), TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), 33, 250, 1)
		true_path |= list(get_turf(owner))
		redraw_beams(true_path)

	if (get_dist(parent, owner) <= distance)
		return

	var/atom/movable/atom_parent = parent
	if (isnull(owner.loc))
		atom_parent.moveToNullspace() // If our parent is in nullspace I guess we gotta go there too
		return
	if (isnull(atom_parent.loc))
		force_teleport_back("in nullspace") // If we're in nullspace, get outta there
		return

	SEND_SIGNAL(parent, COMSIG_LEASH_PATH_STARTED)

	current_path_tick += 1
	var/our_path_tick = current_path_tick

	var/list/path = get_path_to(parent, get_turf(owner), TYPE_PROC_REF(/turf, Heuristic_cardinal_3d), mintargetdist = distance)

	if (last_completed_path_tick > our_path_tick)
		return

	last_completed_path_tick = our_path_tick

	commit_path(path)

/datum/component/leash/proc/commit_path(list/turf/path)
	PRIVATE_PROC(TRUE)

	performing_path_move = TRUE

	var/atom/movable/movable_parent = parent

	for (var/turf/to_move as anything in path)
		// Could be an older path, don't make us teleport back
		if (!to_move.Adjacent(parent))
			continue

		if (!movable_parent.Move(to_move))
			force_teleport_back("bad path step")
			performing_path_move = FALSE
			return

	if (get_dist(parent, owner) > distance)
		force_teleport_back("incomplete path")

	performing_path_move = FALSE
	SEND_SIGNAL(parent, COMSIG_LEASH_PATH_COMPLETE)

/datum/component/leash/proc/force_teleport_back(reason)
	PRIVATE_PROC(TRUE)

	if(!force_teleports)
		if(break_callback)
			break_callback.Invoke()
		qdel(src)
		return

	var/atom/movable/movable_parent = parent

	SSblackbox.record_feedback("tally", "leash_force_teleport_back", 1, reason)

	if (force_teleport_out_effect)
		new force_teleport_out_effect(movable_parent.loc)

	movable_parent.forceMove(get_turf(owner))

	if (force_teleport_in_effect)
		new force_teleport_in_effect(movable_parent.loc)

	SEND_SIGNAL(parent, COMSIG_LEASH_FORCE_TELEPORT)

/datum/component/leash/proc/redraw_beams(list/path)
	for(var/datum/beam/beam as anything in beams)
		beams -= beam
		qdel(beam)

	var/atom/movable/movable_parent = parent
	if(!length(path))
		return
	var/turf/first_turf = path[1]
	var/atom/new_host = movable_parent

	var/normal_direction = get_dir(movable_parent, first_turf) // we want to follow 1 dir until it turns and follow that way
	var/dist = length(path)
	for(var/turf/to_move as anything in path)
		dist--
		if(dist == 0)
			beams += new_host.Beam(to_move, beam_icon_state, beam_icon, time = INFINITY)
			normal_direction = get_dir(new_host, to_move)
			new_host = to_move

		else if((get_dir(new_host, to_move) == normal_direction))
			continue

		beams += new_host.Beam(to_move, beam_icon_state, beam_icon, time = INFINITY)
		normal_direction = get_dir(new_host, to_move)
		new_host = to_move

/*
/// A debug spawner that will create a corgi leashed to a bike horn, plus a beam
/obj/effect/spawner/debug_leash

/obj/effect/spawner/debug_leash/Initialize(mapload)
	. = ..()

	var/obj/item/weapon/whip/whip = new(loc)
	var/mob/living/simple_animal/hostile/retaliate/trufflepig/pig = new(loc)

	pig.AddComponent(/datum/component/leash, whip, 5, null, null, "chain", 'icons/effects/beam.dmi', FALSE)

	pig.Beam(whip)
*/

// POLEARM THRUST INTENTS //
/datum/intent/polearm/thrust
	name = "thrust"
	blade_class = BCLASS_STAB
	attack_verb = list("stabs")
	animname = "stab"
	icon_state = "instab"
	reach = 2
	warnie = "mobwarning"
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = AP_POLEARM_THRUST
	swingdelay = 1
	clickcd = 14
	misscost = 8
//	acc_bonus = 12
	item_d_type = "stab"

/datum/intent/polearm/thrust/spear
	penfactor = AP_SPEAR_THRUST

//POLEARM BASH INTENTS //
/datum/intent/polearm/bash
	name = "bash"
	blade_class = BCLASS_BLUNT
	icon_state = "inbash"
	attack_verb = list("bashes", "strikes")
	hitsound = list('sound/combat/hits/blunt/woodblunt (1).ogg', 'sound/combat/hits/blunt/woodblunt (2).ogg')
	penfactor = AP_POLEARM_BASH
	damfactor = 0.9
	swingdelay = 1
	misscost = 5
	item_d_type = "blunt"

// POLEARM CUT INTENTS //
/datum/intent/polearm/cut
	name = "cut"
	blade_class = BCLASS_CUT
	attack_verb = list("cuts", "slashes")
	icon_state = "incut"
	animname = "cut"
	damfactor = 0.8
	hitsound = list('sound/combat/hits/bladed/genslash (1).ogg', 'sound/combat/hits/bladed/genslash (2).ogg', 'sound/combat/hits/bladed/genslash (3).ogg')
	reach = 2
	swingdelay = 1
	misscost = 10
	item_d_type = "slash"

/datum/intent/polearm/cut/naginata
	damfactor = 1.2

// POLEARM CHOP INTENTS //
/datum/intent/polearm/chop
	name = "chop"
	icon_state = "inchop"
	attack_verb = list("chops", "hacks")
	animname = "chop"
	blade_class = BCLASS_CHOP
	hitsound = list('sound/combat/hits/bladed/genchop (1).ogg', 'sound/combat/hits/bladed/genchop (2).ogg', 'sound/combat/hits/bladed/genchop (3).ogg')
	reach = 2
	penfactor = AP_POLEARM_CHOP
	clickcd = 18
	damfactor = 1.1
	swingdelay = 2
	misscost = 12
	warnie = "mobwarning"
	item_d_type = "slash"
//	acc_bonus = 10

// POLEARM REND INTENTS //
/datum/intent/rend
	name = "rend"
	icon_state = "inrend"
	attack_verb = list("rends")
	animname = "cut"
	blade_class = BCLASS_CHOP
	damfactor = 1.2
	clickcd = 16
	hitsound = list('sound/combat/hits/bladed/genslash (1).ogg', 'sound/combat/hits/bladed/genslash (2).ogg', 'sound/combat/hits/bladed/genslash (3).ogg')
	item_d_type = "slash"
	misscost = 8

/datum/intent/rend/reach
	name = "long rend"
	penfactor = AP_POLEARM_CHOP - 5
	misscost = 10
	reach = 2
	clickcd = 18

/datum/intent/mace/smash/heavy
	penfactor = AP_HEAVY_SMASH
	damfactor = 1.2
	clickcd = 16
	swingdelay = 3
	misscost = 22
	warnie = "mobwarning"

/datum/intent/mace/thrust
	name = "thrust"
	blade_class = BCLASS_STAB
	attack_verb = list("stabs")
	animname = "stab"
	icon_state = "instab"
	reach = 2
	clickcd = 16
	warnie = "mobwarning"
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = 40
	swingdelay = 1
	misscost = 15
	item_d_type = "stab"
//	acc_bonus = 12

/*
Gunpowder stuff
*/

/datum/reagent/blastpowder
	name = "Blastpowder"
	description = "Bombino."
	color = "#6b0000"
	taste_description = "spicy"

/obj/item/reagent_containers/powder/blastpowder
	name = "blastpowder"
	desc = "Explosive powder known to be produced by the dwarves. It's used in many explosives."
	icon = 'icons/roguetown/items/produce.dmi'
	icon_state = "blastpowder"
	list_reagents = list(/datum/reagent/blastpowder = 15)
	sellprice = 15
	var/primed = FALSE

/obj/item/reagent_containers/powder/blastpowder/spark_act()
	fire_act()

/obj/item/reagent_containers/powder/blastpowder/fire_act(added, maxstacks)
	if(primed)
		return
	primed = TRUE
	playsound(src, 'sound/items/fuse.ogg', 100)
	addtimer(CALLBACK(src, PROC_REF(boom)), 5 SECONDS)
	..()

/obj/item/reagent_containers/powder/blastpowder/proc/boom()
	var/turf/target_turf = get_turf(src)
	var/exp_devi = 0
	var/exp_heavy = 1
	var/exp_light = 1
	var/exp_flash = 3
	var/explode_sound = 'sound/misc/explode/bomb.ogg'
	explosion(target_turf, exp_devi, exp_heavy, exp_light, exp_flash, soundin = explode_sound)

	if(!isturf(loc))
		return

	if(!istype(loc, /turf/open/floor/rogue/naturalstone) && !istype(loc, /turf/open/floor/rogue/blocks) && !istype(loc, /turf/open/floor/rogue/grass) && !istype(loc, /turf/open/floor/rogue/dirt))
		return

	var/turf/closed/below = GET_TURF_BELOW(target_turf)
	if(istype(below))
		below.ScrapeAway()

	target_turf.ScrapeAway()

	qdel(src)

/datum/skill/combat/firearms
	name = "Firearms"
	desc = "Represents your character's ability to fight with firearms. The higher your skill in Firearms, the more accurate you'll be with firearms."
	dreams = list(
		"...one shot... you smell the sulfur... you spit the dirt out of your mouth, and blink the blood away... now... you know... you love to reload during a battle..."
	)
	expert_name = "Marksman"

/datum/intent/shoot/puffer
	chargedrain = 0 //no drain to aim a gun
	charging_slowdown = 1
	warnoffset = 20
	chargetime = 1

/datum/intent/shoot/puffer/arc
	name = "arc"
	icon_state = "inarc"
	charging_slowdown = 2
	warnoffset = 20

/datum/intent/shoot/puffer/arc/arc_check()
	return TRUE

/datum/intent/shoot/musket
	chargedrain = 0 //no drain to aim a gun
	charging_slowdown = 4
	warnoffset = 20
	chargetime = 10

/datum/intent/shoot/musket/arc
	name = "arc"
	icon_state = "inarc"
	charging_slowdown = 3
	warnoffset = 20

/datum/intent/shoot/musket/arc/arc_check()
	return TRUE

/datum/intent/shoot/musket/get_chargetime()
	var/mob/living/master = get_master_mob()
	if(master && chargetime)
		var/newtime = chargetime
		//skill block
		newtime = newtime + 28
		newtime = newtime - (master.get_skill_level(/datum/skill/combat/firearms, TRUE) * 7.5)
		//per block
		newtime = newtime + 20
		newtime = newtime - (master.STAPER)
		if(newtime > 0)
			return newtime
		else
			return 0.1
	return chargetime

/datum/intent/shoot/puffer/get_chargetime()
	var/mob/living/master = get_master_mob()
	if(master && chargetime)
		var/newtime = chargetime
		//skill block
		newtime = newtime + 28
		newtime = newtime - (master.get_skill_level(/datum/skill/combat/firearms, TRUE) * 7)
		//per block
		newtime = newtime + 10
		newtime = newtime - (master.STAPER)
		if(newtime > 0)
			return newtime
		else
			return 0.1
	return chargetime

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol
	name = "puffer"
	desc = "The current zenith of Dwarven and Humen cooperation on the Eastern continent. It uses alchemical blastpowder to propel metal balls for devastating effect."
	icon = 'icons/guntown.dmi'
	lefthand_file = 'icons/guns_lefthand.dmi'
	righthand_file = 'icons/guns_righthand.dmi'
	icon_state = "puffer_uncocked_ramrod"
	item_state = "puffer"
	bigboy = FALSE
	recoil = 8
	randomspread = 2
	spread = 3
	force = 10
	experimental_inhand = FALSE
	experimental_onback = FALSE
	var/click_delay = 0.5
	var/damage_mult = 1.625
	var/obj/item/rogueweapon/ramrod/rod
	cartridge_wording = "ball"
	var/rammed = FALSE
	load_sound = 'sound/foley/nockarrow.ogg'
	fire_sound = null // handled in shoot_live_shot()
	equip_sound = 'sound/foley/gun_equip.ogg'
	pickup_sound = 'sound/foley/gun_equip.ogg'
	drop_sound = 'sound/foley/gun_drop.ogg'
	dropshrink = 0.7
	associated_skill = /datum/skill/combat/firearms
	possible_item_intents = list(/datum/intent/shoot/puffer, /datum/intent/shoot/puffer/arc, INTENT_GENERIC)
	mag_type = /obj/item/ammo_box/magazine/internal/shot/musk
	gripped_intents = null
	slot_flags = ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_SMALL
	sellprice = 200 // This kind of equipment is very hard to come by in Rockhill.
	grid_height = 32
	grid_width = 96
	var/wheellock = TRUE
	var/cocked = FALSE
	var/ramrod_inserted = TRUE
	var/powdered = FALSE
	var/wound = FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/update_icon_state()
	. = ..()
	icon_state = "puffer_[cocked ? "cocked" : "uncocked"][ramrod_inserted ? "_ramrod" : ""]"

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/shoot_live_shot(mob/living/user, pointblank, mob/pbtarget, message)
	..()
	user.playsound_local(get_turf(user), 'sound/foley/tinnitus.ogg', 60, FALSE) // muh realism or something
	new /obj/effect/particle_effect/smoke(get_turf(user))

	// for(var/mob/M as anything in GLOB.player_list)
	// 	if(!is_in_zweb(M.z, src.z))
	// 		continue
	// 	var/turf/M_turf = get_turf(M)
	// 	var/shot_sound = sound('sound/combat/Ranged/muskshoot.ogg')
	// 	if(M_turf)
	// 		M.playsound_local(M_turf, null, 100, 1, get_rand_frequency(), S = shot_sound)

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/shoot_with_empty_chamber(mob/living/user)
	if(!cocked)
		return
	if(wheellock && !wound)
		return
	playsound(src, 'sound/combat/Ranged/muskclick.ogg', 100, FALSE)
	cocked = FALSE
	wound = FALSE
	update_icon()

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(!user.is_holding(src))
		to_chat(user, "<span class='warning'>I need to hold \the [src] to cock it!</span>")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(cocked)
		cocked = FALSE
		to_chat(user, "<span class='warning'>I carefully de-cock \the [src].</span>")
		playsound(src, 'sound/combat/Ranged/muskclick.ogg', 100, FALSE)
	else
		playsound(src, 'sound/combat/Ranged/muskclick.ogg', 100, FALSE)
		to_chat(user, "<span class='info'>I cock \the [src].</span>")
		cocked = TRUE
	update_icon()

	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/attack_self_secondary(mob/user, list/modifiers)
	. = ..()
	if(!wheellock)
		return
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(user.get_skill_level(/datum/skill/combat/firearms) <= 0)
		to_chat(user, "<span class='warning'>I don't know how to do this!</span>")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(wound)
		to_chat(user, "<span class='info'>\The [src]'s mechanism is already wound!</span>")
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	var/windtime = 3.5
	windtime = windtime - (user.get_skill_level(/datum/skill/combat/firearms, TRUE) / 2)
	if(do_after(user, windtime SECONDS, src) && !wound)
		to_chat(user, "<span class='info'>I wind \the [src]'s mechanism.</span>")
		playsound(src, 'sound/foley/winding.ogg', 100, FALSE)
		wound = TRUE
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/MiddleClick(mob/user, list/modifiers)
	. = ..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(rod)
			H.put_in_hands(rod)
			rod = null
			ramrod_inserted = FALSE
			to_chat(user, "<span class='info'>I remove the ramrod from \the [src].</span>")
			playsound(src, 'sound/foley/struggle.ogg', 100, FALSE, -1)
		else if(istype(H.get_active_held_item(), /obj/item/rogueweapon/ramrod))
			var/obj/item/rogueweapon/ramrod/rrod = H.get_active_held_item()
			rrod.forceMove(src)
			rod = rrod
			ramrod_inserted = TRUE
			to_chat(user, "<span class='info'>I put \the [rrod] into \the [src].</span>")
			playsound(src, 'sound/foley/struggle.ogg', 100, FALSE, -1)
		update_icon()

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/process_fire(atom/target, mob/living/user, message = TRUE, list/modifiers, zone_override, bonus_spread = 0)
	if(!cocked)
		return
	if(!rammed)
		return
	if(!powdered)
		return
	if(wheellock && !wound)
		return
	if(user.client)
		if(user.client.chargedprog >= 100)
			spread = 0
		else
			spread = 150 - (150 * (user.client.chargedprog / 100))
	else
		spread = 0
	for(var/obj/item/ammo_casing/CB in get_ammo_list(FALSE, TRUE))
		var/obj/projectile/BB = CB.BB
		if(user.client)
			if(user.client.chargedprog >= 100)
				BB.accuracy += 15 //better accuracy for fully aiming
		if(user.STAPER > 8)
			BB.accuracy += (user.STAPER - 8) * 4 //each point of perception above 8 increases standard accuracy by 4.
			BB.bonus_accuracy += (user.STAPER - 8) //Also, increases bonus accuracy by 1, which cannot fall off due to distance.
		BB.damage = BB.damage * damage_mult // 80 * 1.5 = 130 of damage.
		BB.bonus_accuracy += (user.get_skill_level(/datum/skill/combat/firearms, TRUE) * 3) //+3 accuracy per level in firearms
	playsound(src, 'sound/combat/Ranged/muskclick.ogg', 100, FALSE)
	cocked = FALSE
	rammed = FALSE
	powdered = FALSE
	wound = FALSE
	sleep(click_delay)
	update_icon()
	..()

/obj/item/rogueweapon/ramrod
	name = "ram rod"
	desc = ""
	icon = 'icons/guntown.dmi'
	icon_state = "ramrod"

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/Initialize()
	. = ..()
	var/obj/item/rogueweapon/ramrod/rrod = new(src)
	rod = rrod

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/attackby(obj/item/I, mob/user, list/modifiers)
	var/ramtime = 5.5
	ramtime = ramtime - (user.get_skill_level(/datum/skill/combat/firearms, TRUE) / 2)

	// Check if the item used is a ramrod
	if(istype(I, /obj/item/rogueweapon/ramrod))
		if(user.get_skill_level(/datum/skill/combat/firearms) <= 0)
			to_chat(user, "<span class='warning'>I don't know how to do this!</span>")
			return
		if(!user.is_holding(src))
			to_chat(user, "<span class='warning'>I need to hold \the [src] to ram it!</span>")
			return
		if(chambered)
			if(!powdered)
				to_chat(user, "<span class='warning'>I need to powder the [src] before I can ram it.</span>")
				return
			if(!rammed)
				if(do_after(user, ramtime SECONDS, src))
					to_chat(user, "<span class='info'>I ram \the [src].</span>")
					playsound(src, 'sound/foley/nockarrow.ogg', 100, FALSE)
					rammed = TRUE
	else
		// Check if the item used is a reagent container
		if(istype(I, /obj/item/reagent_containers))
			if(user.get_skill_level(/datum/skill/combat/firearms) <= 0)
				to_chat(user, "<span class='warning'>I don't know how to do this!</span>")
				return
			if(powdered)
				to_chat(user, "<span class='warning'>\The [src] is already powdered!</span>")
				return
			// Check if the reagent container contains at least 5u of blastpowder
			if(I.reagents.get_reagent_amount(/datum/reagent/blastpowder) >= 5)
				// Subtract 5u of blastpowder from the reagent container
				I.reagents.remove_reagent(/datum/reagent/blastpowder, 5)
				// Set the 'powdered' flag on the pistol
				powdered = TRUE
				to_chat(user, "<span class='info'>I add blastpowder to \the [src], making it ready for a powerful shot.</span>")
				playsound(src, 'sound/foley/gunpowder_fill.ogg', 100, FALSE)
				return 1
			else
				to_chat(user, "<span class='warning'>Not enough blastpowder in [I] to powder the [src].</span>")
				return 0

	return ..()

/obj/item/ammo_box/magazine/internal/shot/musk
	ammo_type = /obj/item/ammo_casing/caseless/bullet
	caliber = "musketball"
	max_ammo = 1
	start_empty = TRUE

/obj/item/ammo_box/magazine/internal/shot/musk/loaded
	ammo_type = /obj/item/ammo_casing/caseless/bullet
	caliber = "musketball"
	max_ammo = 1
	start_empty = FALSE

/obj/item/reagent_containers/glass/bottle/aflask
	name = "alchemical flask"
	desc = "A small metal flask used for the secure storing of alchemical powders."
	icon = 'icons/guntown.dmi'
	list_reagents = list(/datum/reagent/blastpowder = 30)
	icon_state = "aflask"

/obj/item/reagent_containers/glass/bottle/aflask/Initialize()
	. = ..()
	icon_state = "aflask"

/obj/item/reagent_containers/glass/bottle/aflask/big
	name = "big alchemical flask"
	desc = "A metal flask used for the secure storing of alchemical powders."
	volume = 100
	list_reagents = list(/datum/reagent/blastpowder = 100)
	icon_state = "aflask"

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/conjured
	sellprice = 0 //Yeah, Let's not sell this.
	mag_type = /obj/item/ammo_box/magazine/internal/shot/musk/loaded

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/conjured/Initialize()
	. = ..()
	cocked = TRUE
	rammed = TRUE
	powdered = TRUE
	wound = TRUE

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/conjured/afterattack(atom/target, mob/living/user, proximity_flag, list/modifiers)
	. = ..()
	atom_integrity = 0
	atom_break()

	QDEL_IN(src, rand(2 SECONDS, 5 SECONDS)) //Apparently, a puffer being broken can still be shot, because that make sense. so we're qdel'ing it right after.
	visible_message(span_warning("The puffer begins to crumble, the enchantment falls!"))

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket
	name = "musket"
	icon = 'icons/guntown64.dmi'
	icon_state = "musket_uncocked_ramrod"
	item_state = "musket"
	bigboy = TRUE
	recoil = 10
	randomspread = 2
	spread = 2
	force = 10
	experimental_inhand = TRUE
	experimental_onback = TRUE
	damage_mult = 3.5
	dropshrink = 0.7
	possible_item_intents = list(INTENT_GENERIC)
	gripped_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, POLEARM_BASH)
	associated_skill = /datum/skill/combat/polearms
	slot_flags = ITEM_SLOT_BACK
	wlength = WLENGTH_LONG
	w_class = WEIGHT_CLASS_BULKY
	wdefense = GOOD_PARRY
	blade_dulling = DULLING_BASHCHOP
	max_blade_int = 100
	sellprice = 400
	wheellock = FALSE
	var/bayonet_affixed = FALSE
	rod = /obj/item/rogueweapon/ramrod/musket
	var/obj/item/rogueweapon/huntingknife/idagger/bayonet/bayonet
	can_parry = TRUE
	max_integrity = 100

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/Initialize()
	. = ..()
	var/obj/item/rogueweapon/ramrod/musket/rrod = new(src)
	rod = rrod

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/attack_self(mob/living/user, params)
	if(SEND_SIGNAL(src, COMSIG_ITEM_ATTACK_SELF, user) & COMPONENT_CANCEL_ATTACK_CHAIN)
		return TRUE
	interact(user)

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/update_icon_state()
	. = ..()
	icon_state = "musket_[cocked ? "cocked" : "uncocked"][ramrod_inserted ? "_ramrod" : ""][bayonet_affixed ? "_bayonet" : ""]"

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen") return list(
				"shrink" = 0.5,
				"sx" = -2,
				"sy" = 0,
				"nx" = 11,
				"ny" = 0,
				"wx" = -4,
				"wy" = -4,
				"ex" = 2,
				"ey" = 0,
				"nturn" = 0,
				"sturn" = 0,
				"wturn" = 0,
				"eturn" = 0,
				"nflip" = 0,
				"sflip" = 0,
				"wflip" = 5,
				"eflip" = 0,
				"northabove" = 0,
				"southabove" = 1,
				"eastabove" = 1,
				"westabove" = 0
				)
			if("wielded") return list(
				"shrink" = 0.5,
				"sx" = 0,
				"sy" = -3,
				"nx" = 0,
				"ny" = -2,
				"wx" = -4,
				"wy" = -3,
				"ex" = 4,
				"ey" = -3,
				"nturn" = -45,
				"sturn" = 45,
				"wturn" = 45,
				"eturn" = 45,
				"nflip" = 4,
				"sflip" = 0,
				"wflip" = 5,
				"eflip" = 0,
				"northabove" = 0,
				"southabove" = 1,
				"eastabove" = 1,
				"westabove" = 0
				)
			if("onback")
				return list(
					"shrink" = 0.5,
					"sx" = 1,
					"sy" = -1,
					"nx" = 1,
					"ny" = -1,
					"wx" = -1,
					"wy" = 0,
					"ex" = 1,
					"ey" = -1,
					"nturn" = 0,
					"sturn" = 0,
					"wturn" = 0,
					"eturn" = 0,
					"nflip" = 5,
					"sflip" = 5,
					"wflip" = 5,
					"eflip" = 5,
					"northabove" = 1,
					"southabove" = 0,
					"eastabove" = 0,
					"westabove" = 0)

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/attack_self_secondary(mob/user, list/modifiers)
	if(bayonet)
		if(do_after(user, 2 SECONDS, src))
			user.put_in_hands(bayonet)
			bayonet_affixed = FALSE
			possible_item_intents -= SPEAR_THRUST
			gripped_intents -= POLEARM_THRUST
			sharpness = IS_SHARP
			bayonet.max_blade_int = max_blade_int
			bayonet.blade_int = blade_int
			max_blade_int = 0
			blade_int = 0
			armor_penetration = 0
			spread -= bayonet.spread
			force -= bayonet.force
			bayonet = null
			to_chat(user, span_info("I remove the bayonet from \the [src]."))
			playsound(src, 'sound/foley/struggle.ogg', 100, FALSE, -1)
		update_icon()
	..()

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/attackby(obj/item/I, mob/user, list/modifiers)
	var/ramtime = 5.5
	ramtime = ramtime - (user.get_skill_level(/datum/skill/combat/firearms, TRUE) / 2)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(istype(H.get_active_held_item(), /obj/item/rogueweapon/huntingknife/idagger/bayonet))
			if(!H.is_holding(src))
				to_chat(user, span_warning("I need to hold \the [src] to affix a bayonet to it!"))
				return
			if(do_after(user, ramtime SECONDS, src))
				var/obj/item/rogueweapon/huntingknife/idagger/bayonet/attached_bayonet = H.get_active_held_item()
				attached_bayonet.forceMove(src)
				bayonet = attached_bayonet
				bayonet_affixed = TRUE
				possible_item_intents += SPEAR_THRUST
				gripped_intents += POLEARM_THRUST
				sharpness = IS_SHARP
				max_blade_int = attached_bayonet.max_blade_int
				blade_int = attached_bayonet.blade_int
				armor_penetration = 5
				spread += bayonet.spread
				force += bayonet.force
				to_chat(user, span_info("I affix the bayonet to \the [src]."))
				playsound(src, 'sound/foley/struggle.ogg', 100, FALSE, -1)
			update_icon()
	..()

/obj/item/rogueweapon/huntingknife/idagger/bayonet
	name = "bayonet"
	force = 10
	max_blade_int = 150
	var/spread = 2

/obj/item/rogueweapon/ramrod/musket
	name = "musket ram rod"
	desc = ""
	icon = 'icons/guntown.dmi'
	icon_state = "ramrod_musket"

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/musket/get_dismemberment_chance(obj/item/bodypart/affecting, mob/user) //this is probably shitcode but I'm tired and I'm not repathing the guns to be /weapons, it's better than the musket being a delimbinator 9000
	if(!get_sharpness() || !affecting.can_dismember(src))
		return 0

	var/total_dam = affecting.get_damage()
	var/nuforce = get_complex_damage(src, user)
	var/pristine_blade = TRUE
	if(max_blade_int && dismember_blade_int)
		var/blade_int_modifier = (blade_int / dismember_blade_int)
		//blade is about as sharp as a brick it won't dismember shit
		if(blade_int_modifier <= 0.15)
			return 0
		nuforce *= blade_int_modifier
		pristine_blade = (blade_int >= (dismember_blade_int * 0.95))

	if(user)
		if(istype(user.rmb_intent, /datum/rmb_intent/weak))
			nuforce = 0
		else if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			nuforce *= 1.1

		if(user.used_intent.blade_class == BCLASS_CHOP) //chopping attacks always attempt dismembering
			nuforce *= 1.1
		else if(user.used_intent.blade_class == BCLASS_CUT)
			if(!pristine_blade && (total_dam < affecting.max_damage * 0.8))
				return 0
		else
			return 0

	if(nuforce < 23) //End force needs to be at least this high, after accounting for strong intent and chop. An iron messer should be able to do it, but not a dagger.
		return 0

	var/probability = (nuforce * (total_dam / affecting.max_damage) - 5) //More weight given to total damage accumulated on the limb
	if(affecting.body_zone == BODY_ZONE_HEAD) //Decapitations are harder to pull off in general
		probability *= 0.5
	var/hard_dismember = HAS_TRAIT(affecting, TRAIT_HARDDISMEMBER)
	var/easy_dismember = affecting.rotted || affecting.skeletonized || HAS_TRAIT(affecting, TRAIT_EASYDISMEMBER)
	if(affecting.owner)
		if(!hard_dismember)
			hard_dismember = HAS_TRAIT(affecting.owner, TRAIT_HARDDISMEMBER)
		if(!easy_dismember)
			easy_dismember = HAS_TRAIT(affecting.owner, TRAIT_EASYDISMEMBER)
	if(hard_dismember)
		return min(probability, 5)
	else if(easy_dismember)
		return probability * 1.5
	return probability

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/flintlock
	name = "flintlock pistol"
	desc = "Dwarves? Zhong? Who needs them? All you need is some bona metal and a touch of blastpowder, and without the complications."
	icon_state = "pistol"
	item_state = "pistol"
	sellprice = 100
	wheellock = FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/flintlock/multiple
	name = "superposed flintlock pistol"
	desc = "A humen innovation, this pistol has several touch-holes and an automated mechanism for moving the lock to each from starting from the front."
	icon_state = "pistol2"
	item_state = "pistol2"
	sellprice = 250

/obj/item/gun/ballistic/revolver/grenadelauncher/pistol/flintlock/rifled
	name = "marksman flintlock pistol"
	desc = "A doglock with a rifled barrel and fixed sights."
	icon_state = "pistol3"
	item_state = "pistol3"
	sellprice = 300

/*--------\
| Bullets |
\--------*/

//................ Lead Ball ............... //
/obj/projectile/bullet/reusable/bullet
	name = "lead ball"
	desc = "A round lead shot, simple and spherical."
	damage = BULLET_DAMAGE
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"
	ammo_type = /obj/item/ammo_casing/caseless/bullet
	range = 15
	jitter = 5
	eyeblur = 3
	hitsound = 'sound/combat/hits/hi_bolt (2).ogg'
	embedchance = 100
//	woundclass = BCLASS_SHOT
	woundclass = BCLASS_PIERCE
	impact_effect_type = /obj/effect/temp_visual/impact_effect
	flag =  "piercing"
	armor_penetration = BULLET_PENETRATION
	speed = 0.3
	accuracy = 50 //Lower accuracy than an arrow.
	dismemberment = 0 //Can't dismember

/obj/projectile/bullet/reusable/bullet/on_hit(atom/target)
	var/atom/throw_target = get_edge_target_turf(firer, get_dir(firer, target))
	if(ismob(target))
		var/mob/living/carbon/target_mob = target
		target_mob.safe_throw_at(throw_target, 1, 4)
		target_mob.Knockdown(SHOVE_KNOCKDOWN_SOLID)

	if(get_dist(get_turf(firer), get_turf(target)) <= 3)
		var/mob/living/carbon/C = target
		var/obj/item/bodypart/BP = C.get_bodypart(def_zone)
		if(BP)
			var/fracture_type = /datum/wound/fracture
			switch(BP.body_zone)
				if(BODY_ZONE_HEAD)
					fracture_type = /datum/wound/fracture/head
				if(BODY_ZONE_CHEST)
					fracture_type = /datum/wound/fracture/chest
			BP.add_wound(fracture_type)
	..()

/obj/projectile/bullet/fragment
	name = "smaller lead ball"
	desc = "Haha. You're not able to see this!"
	damage = 25
	damage_type = BRUTE
//	woundclass = BCLASS_SHOT
	woundclass = BCLASS_PIERCE
	range = 30
	jitter = 5
	eyeblur = 3
	stun = 1
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"
	ammo_type = /obj/item/ammo_casing/caseless/cball/grapeshot
	impact_effect_type = /obj/effect/temp_visual/impact_effect
	flag =  "piercing"
	armor_penetration = BULLET_PENETRATION
	speed = 0.5

/obj/item/ammo_casing/caseless/bullet
	name = "lead ball"
	desc = "A round lead shot, simple and spherical."
	projectile_type = /obj/projectile/bullet/reusable/bullet
	caliber = "musketball"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball"
	dropshrink = 0.5
	possible_item_intents = list(INTENT_USE)
	force = DAMAGE_KNIFE - 7

//................ Cannon Ball ............... //
/obj/projectile/bullet/reusable/cannonball
	name = "large lead ball"
	desc = "A round lead ball. Complex and still spherical."
	damage = 9999
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "cannonball"
	ammo_type = /obj/item/ammo_casing/caseless/cball
	range = 50
	jitter = 5
	stun = 1
	hitsound = 'sound/combat/hits/hi_bolt (2).ogg'
	embedchance = 0
	dismemberment = 500
	spread = 0
	woundclass = BCLASS_SMASH
	impact_effect_type = /obj/effect/temp_visual/impact_effect
	flag =  "piercing"
	hitscan = FALSE
	armor_penetration = BULLET_PENETRATION
	speed = 2
	resistance_flags = EVERYTHING_PROOF

/obj/projectile/bullet/reusable/cannonball/on_hit(atom/target, blocked = FALSE)
	var/turf/explosion_place = get_turf(target)
	if(isindestructiblewall(target))
		explosion_place = get_step(target, get_dir(target, fired_from))
	. = ..()
	if(iscarbon(target))
		var/mob/living/carbon/M = target
		M.gib()
	explosion(explosion_place, devastation_range = 2, heavy_impact_range = 4, light_impact_range = 12, flame_range = 7, smoke = TRUE, soundin = pick('sound/misc/explode/bottlebomb (1).ogg','sound/misc/explode/bottlebomb (2).ogg'))

//................ Grapeshot ............... //
/obj/item/ammo_casing/caseless/cball
	name = "large cannonball"
	desc = "A round lead ball. Complex and still spherical."
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "cannonball"
	projectile_type = /obj/projectile/bullet/reusable/cannonball
	caliber = "cannoball"
	possible_item_intents = list(INTENT_USE)
	max_integrity = 1
	randomspread = 0
	variance = 0
	force = DAMAGE_KNIFE
//	item_weight = 70
	grid_width = 96
	grid_height = 96
	w_class = WEIGHT_CLASS_HUGE
	resistance_flags = EVERYTHING_PROOF
	throw_range = 1

/obj/item/ammo_casing/caseless/cball/grapeshot
	name = "berryshot"
	desc = "A large pouch of smaller lead balls. Not as complex and not as spherical."
	icon_state = "grapeshot" // NEEDS SPRITE
	dropshrink = 0.5
	projectile_type = /obj/projectile/bullet/fragment

/*
Airgun
Harpoon Gun
*/
/*
/datum/looping_sound/harpoon
	mid_sounds = list('sound/zipline_mid.ogg' = 1) // place holder
	volume = 5

/// Fire a projectile from this atom at another atom
/atom/proc/fire_projectile(projectile_type, atom/target, sound, firer)
	if (!isnull(sound))
		playsound(src, sound, vol = 100, vary = TRUE)

	var/turf/startloc = get_turf(src)
	var/obj/projectile/bullet = new projectile_type(startloc)
	bullet.starting = startloc
	bullet.firer = firer || src
	bullet.fired_from = src
	bullet.yo = target.y - startloc.y
	bullet.xo = target.x - startloc.x
	bullet.original = target
	bullet.preparePixelProjectile(target, src)
	bullet.fire()
	return bullet

/obj/item/rogueweapon/harpoon_gun
	name = "harpoon gun"
	desc = "Steam powered harpoon gun, lets you fly around, and subdue outlaws."
	icon = 'icons/guntown64.dmi'
	icon_state = "harpoon"

	gripped_intents = list(/datum/intent/mace/smash/heavy, /datum/intent/mace/thrust) //its practically a mace at this size
	possible_item_intents = list(/datum/intent/mace/strike)
//	SET_BASE_PIXEL(-16, -16)
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	bigboy = TRUE
	wlength = WLENGTH_LONG
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_HIP

	///is the hook retracted
	var/retracted_hook = TRUE

	///the beam we draw
	var/datum/beam/zipline
	///our user currently ziplining
	var/datum/weakref/harpooner
	///ziplining sound
	var/datum/looping_sound/harpoon/harpoon_sound
	///our stored_launch
	var/atom/stored_launch
	///are we leashed (hit a mob)
	var/leashed = FALSE
	var/datum/component/leash/leash
	var/mob/living/leash_target

/obj/item/rogueweapon/harpoon_gun/Initialize(mapload)
	. = ..()
	harpoon_sound = new(src)
	update_icon()

/obj/item/rogueweapon/harpoon_gun/apply_components()
	AddComponent(/datum/component/steam_storage, 300, 0, "harpoon_gun")
	AddComponent(/datum/component/two_handed, require_twohands=TRUE)

/obj/item/rogueweapon/harpoon_gun/Destroy()
	leash_target = null
	if(leash)
		QDEL_NULL(leash)
	if(harpoon_sound)
		QDEL_NULL(harpoon_sound)
	if(zipline)
		QDEL_NULL(zipline)
	return ..()

/obj/item/rogueweapon/harpoon_gun/afterattack(atom/target, mob/living/user, proximity, list/modifiers)
	. = ..()

	if(isgroundlessturf(target))
		return

	if(target == user || !retracted_hook)
		return

	if(get_dist(user, target) > 9)
		return

	var/turf/attacked_atom = get_turf(target)
	if(isnull(attacked_atom))
		return

	var/list/turf_list = (getline(user, attacked_atom) - get_turf(src))
	for(var/turf/singular_turf as anything in turf_list)
		if(!is_blocked_turf(singular_turf))
			continue
		attacked_atom = singular_turf
		break

	if(user.CanReach(attacked_atom))
		return

	if(!SEND_SIGNAL(src, COMSIG_ATOM_STEAM_USE, 50, "harpoon_gun"))
		return
	. |= TRUE

	var/atom/bullet = fire_projectile(/obj/projectile/grapple_hook, attacked_atom, 'sound/zipline_fire.ogg')
	zipline = user.Beam(bullet, icon_state = "chain", max_distance = 9, time = INFINITY)
	retracted_hook = FALSE
	RegisterSignal(bullet, COMSIG_PROJECTILE_SELF_ON_HIT, PROC_REF(on_grapple_hit))
	RegisterSignal(bullet, COMSIG_PARENT_PREQDELETED, PROC_REF(on_grapple_fail))
	harpooner = WEAKREF(user)
	update_icon()



/obj/item/rogueweapon/harpoon_gun/proc/setup_leash(mob/living/target, mob/firer)
	leash = target.AddComponent(/datum/component/leash, src, 5, null, null, "chain", 'icons/effects/beam.dmi', FALSE, CALLBACK(src, PROC_REF(break_callback)))
	leashed = TRUE
	leash_target = target

	RegisterSignal(target, COMSIG_PARENT_EXAMINE, PROC_REF(leashed_examine))
	if(istype(firer))
		target.apply_damage(15, BRUTE, firer.zone_selected)
	else
		target.apply_damage(15, BRUTE, BODY_ZONE_CHEST)

/obj/item/rogueweapon/harpoon_gun/proc/leashed_examine(datum/source, mob/user, list/examine_list)
	examine_list += "<a href='byond://?src=[REF(src)];pull_harpoon=1'>embedded harpoon</a>"

/obj/item/rogueweapon/harpoon_gun/Topic(href, href_list)
	. = ..()
	if(href_list["pull_harpoon"])
		if(leash_target != usr)
			return
		leash_target.visible_message(span_danger("[leash_target] starts to remove the harpoon embedded in them!"), span_danger("You start to remove the harpoon embedded in you!"))
		if(!do_after(leash_target, 5 SECONDS, src))
			return
		QDEL_NULL(leash)
		leashed = FALSE
		UnregisterSignal(leash_target, COMSIG_PARENT_EXAMINE)
		leash_target = null
		retracted_hook = TRUE

/obj/item/rogueweapon/harpoon_gun/proc/reel()
	leash.set_distance(max(1, leash.distance - 1))
	if(leash.distance == 1)
		QDEL_NULL(leash)
		leashed = FALSE
		UnregisterSignal(leash_target, COMSIG_PARENT_EXAMINE)
		leash_target = null
		return

/obj/item/rogueweapon/harpoon_gun/proc/break_callback()
	QDEL_NULL(leash)
	leashed = FALSE
	UnregisterSignal(leash_target, COMSIG_PARENT_EXAMINE)
	leash_target = null

/obj/item/rogueweapon/harpoon_gun/proc/on_grapple_hit(datum/source, atom/movable/firer, atom/target, Angle)
	SIGNAL_HANDLER
	UnregisterSignal(source, list(COMSIG_PROJECTILE_SELF_ON_HIT, COMSIG_PARENT_PREQDELETED))
	QDEL_NULL(zipline)
	var/mob/living/user = harpooner?.resolve()
	if(isnull(user) || isnull(target))
		cancel_hook()
		return

	if(ismob(target))
		setup_leash(target, firer)
		return

	zipline = user.Beam(target, icon_state = "chain", max_distance = 9, time = INFINITY)
	RegisterSignal(zipline, COMSIG_PARENT_PREQDELETED, PROC_REF(on_zipline_break))
	RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(determine_distance))
	RegisterSignal(user, COMSIG_MOVABLE_PRE_THROW, PROC_REF(apply_throw_traits))
	stored_launch = target

/obj/item/rogueweapon/harpoon_gun/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(leashed)
		user.visible_message(span_danger("[user] starts to retract [src]."), span_danger("You start to retract [src]."))
		if(!do_after(user, 2.5 SECONDS, src))
			return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
		QDEL_NULL(leash)
		leashed = FALSE
		leash_target = null
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/rogueweapon/harpoon_gun/attack_self(mob/user, list/modifiers)
	. = ..()
	if(leashed)
		user.visible_message(span_danger("[user] starts to reel in [src]."), span_danger("You start to reel in [src]."))
		if(!do_after(user, 2.5 SECONDS, src))
			return
		reel()

	else
		launch_user(stored_launch)
		stored_launch = null

/obj/item/rogueweapon/harpoon_gun/proc/on_grapple_fail(datum/source)
	SIGNAL_HANDLER
	cancel_hook()

/obj/item/rogueweapon/harpoon_gun/proc/on_zipline_break(datum/source)
	SIGNAL_HANDLER
	zipline = null
	cancel_hook()


/obj/item/rogueweapon/harpoon_gun/proc/determine_distance(atom/movable/source)
	SIGNAL_HANDLER

	if(isnull(zipline))
		return
	var/atom/target = zipline.target
	if(isnull(target))
		return
	if(get_dist(source, target) > zipline.max_distance)
		cancel_hook()

/obj/item/rogueweapon/harpoon_gun/proc/apply_throw_traits(mob/living/source, list/arguements)
	SIGNAL_HANDLER
	var/atom/target_atom = arguements[1]
	if(isnull(target_atom))
		return
	var/dir_to_turn = get_angle(source, target_atom)
	if(dir_to_turn > 175 && dir_to_turn < 190)
		dir_to_turn = 0

/obj/item/rogueweapon/harpoon_gun/proc/launch_user(atom/target_atom)
	var/mob/living/my_user = harpooner?.resolve()
	if(isnull(my_user) || isnull(target_atom) || my_user.buckled)
		cancel_hook()
		return
	harpoon_sound.start()
	RegisterSignal(my_user, COMSIG_MOVABLE_IMPACT, PROC_REF(strike_target))
	my_user.throw_at(target = target_atom, range = 9, speed = 0.5, spin = FALSE, callback = CALLBACK(src, PROC_REF(post_land)))

/obj/item/rogueweapon/harpoon_gun/proc/strike_target(mob/living/source, mob/living/victim, datum/thrownthing/throwingdatum)
	SIGNAL_HANDLER

	if(!istype(victim))
		return

	victim.apply_damage(20)
	var/turf/target_turf = get_ranged_target_turf(victim, source.dir, 3)
	if(isnull(target_turf))
		return
	victim.throw_at(target = target_turf, speed = 1, spin = TRUE, range = 3)


/obj/item/rogueweapon/harpoon_gun/proc/post_land()
	cancel_hook()

/obj/item/rogueweapon/harpoon_gun/proc/cancel_hook()
	var/atom/my_zipliner = harpooner?.resolve()
	if(!isnull(my_zipliner))
		UnregisterSignal(my_zipliner, list(COMSIG_MOVABLE_IMPACT, COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_PRE_THROW))
	QDEL_NULL(zipline)
	harpooner = null
	retracted_hook = TRUE
	harpoon_sound.stop()
	update_icon()

/obj/item/rogueweapon/harpoon_gun/update_icon_state()
	. = ..()
	if(retracted_hook)
		icon_state = "[initial(icon_state)]_extended"
	else
		icon_state = initial(icon_state)

/obj/projectile/grapple_hook
	name = "grapple hook"
	icon = 'icons/guntown64.dmi'
	icon_state = "grapple_gun_hook"
	damage = 0
	range = 9
	speed = 0.7
	hitsound = 'sound/zipline_hit.ogg'

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun
	name = "airgun"
	desc = "A complex masterwork of engineering that propells projectiles via pressurized steam. \
	There are countless pipes, cogs, and other confusing gizmos, all combined with a body of brass, steel and leather."
	icon = 'icons/guntown64.dmi'
	icon_state = "airgun"
	force = DAMAGE_MACE-5
	can_parry = TRUE
	wdefense = BAD_PARRY
	wbalance = EASY_TO_DODGE
	wlength = WLENGTH_LONG
	possible_item_intents = list(MACE_SMASH)
	gripped_intents = list(/datum/intent/shoot/airgun, /datum/intent/arc/airgun)
	mag_type = /obj/item/ammo_box/magazine/internal/shot/airgun

	slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_HUGE
	bigboy = TRUE
	sellprice = 250
//	SET_BASE_PIXEL(-16, -16)
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	cartridge_wording = "bullet"
	fire_sound = 'sound/foley/industrial/pneumaticpop.ogg'
	load_sound = 'sound/foley/industrial/loadin.ogg'
	equip_sound = 'sound/foley/gun_equip.ogg'
	pickup_sound = 'sound/foley/gun_equip.ogg'
	drop_sound = 'sound/foley/gun_drop.ogg'
	dropshrink = 0.7
	var/pressure_to_use = 1
	var/maximum_pressure = 3 //the max pressure we can set the gun to
	var/cranked = FALSE
	var/steam_lever = FALSE
	var/loading_chamber = FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/apply_components()
	AddComponent(/datum/component/steam_storage, 800, 0, "airgun")
	AddComponent(/datum/component/two_handed, force_unwielded = force, force_wielded = force_wielded, wield_callback = CALLBACK(src, PROC_REF(on_wield)), unwield_callback = CALLBACK(src, PROC_REF(on_unwield)))

/obj/item/ammo_box/magazine/internal/shot/airgun
	ammo_type = /obj/item/ammo_casing/caseless/bullet
	caliber = "musketball"
	max_ammo = 1
	start_empty = TRUE

/datum/intent/shoot/airgun
	chargedrain = 0 //no drain to aim

/datum/intent/shoot/airgun/get_chargetime()
	var/mob/living/master = get_master_mob()
	if(master && chargetime)
		var/newtime = chargetime
		//skill block
		newtime = newtime + 18
		newtime = newtime - (master.get_skill_level(/datum/skill/craft/engineering, TRUE) * 3)
		//per block
		newtime = newtime + 20
		newtime = newtime - (master.STAPER)
		if(newtime > 0)
			return newtime
		else
			return 0.1
	return chargetime

/datum/intent/arc/airgun
	chargetime = 1
	chargedrain = 0 //no drain to aim

/datum/intent/arc/airgun/get_chargetime()
	var/mob/living/master = get_master_mob()
	if(master && chargetime)
		var/newtime = chargetime
		//skill block
		newtime = newtime + 18
		newtime = newtime - (master.get_skill_level(/datum/skill/craft/engineering, TRUE) * 3)
		//per block
		newtime = newtime + 20
		newtime = newtime - (master.STAPER)
		if(newtime > 0)
			return newtime
		else
			return 1
	return chargetime

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/examine(mob/user)
	. = ..()
	desc = initial(desc)
	desc += "\n" + ("The steam lever is [steam_lever ? "raised, enabling" : "lowered, disabling"] the flow of steam.")
	desc += "\n" + ("The spring is [cranked ? "under tension" : "relaxed"].")
	desc += "\n" + ("The loading chamber is [loading_chamber ? "open" : "closed"].")
	switch(pressure_to_use)
		if(1)
			desc += "\n" + ("The pressure gauge arrow is positioned to the far left.")
		if(2)
			desc += "\n" + ("The pressure gauge arrow is positioned in the middle.")
		if(3)
			desc += "\n" + ("The pressure gauge arrow is positioned to the far right.")
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/shoot_with_empty_chamber(mob/user)
		to_chat(user, span_warning("[src] has nothing to fire!"))

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/attackby(obj/item/A, mob/user, list/modifiers)
	if((istype(A, /obj/item/ammo_box) || istype(A, /obj/item/ammo_casing)))
		if(!(user.is_holding(src)))
			to_chat(user, span_warning("I need to hold \the [src] to load it!"))
			return
		if(!(loading_chamber))
			to_chat(user, span_warning("The loading chamber isn't open!"))
			return
		if(steam_lever)
			to_chat(user, span_warning("I almost scald myself with the boiling hot steam!"))
			return
	. = ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/attack_self(mob/living/user, list/modifiers)
	if(SEND_SIGNAL(src, COMSIG_ITEM_ATTACK_SELF, user) & COMPONENT_CANCEL_ATTACK_CHAIN)
		return TRUE

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/attack_hand(mob/user)
	if(user.is_holding(src))
		if(!(loading_chamber))
			to_chat(user, span_warning("The chamber isn't open to unload [src]!"))
			return
		if(steam_lever)
			to_chat(user, span_warning("I almost scald myself with the boiling hot steam!"))
			return
		var/num_unloaded = 0
		for(var/obj/item/ammo_casing/CB in get_ammo_list(FALSE, TRUE))
			CB.forceMove(drop_location())
			CB.bounce_away(FALSE, NONE)
			num_unloaded++
		if(num_unloaded)
			to_chat(user, span_notice("I remove [(num_unloaded == 1) ? "the" : "[num_unloaded]"] [cartridge_wording]\s from [src]."))
			playsound(src, 'sound/foley/industrial/loadout.ogg', 100, FALSE)
			update_icon()
		else
			to_chat(user, span_warning("[src] is empty!"))
		return
	. = ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(!user.is_holding(src))
		to_chat(user, span_warning("I need to hold [src] to access the controls!"))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	if(user.get_skill_level(/datum/skill/craft/engineering) <= 1)//requires average engineering
		to_chat(user, span_warning("I can't make a sense of all these knobs and levers!"))
		return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN
	var/choice = browser_input_list(user, "An incomprehensible mass of knobs and levers", "[src]", list("Increase Pressure", "Decrease Pressure", "Loading Chamber", "Hand Crank", "Steam Lever", "Cancel"), "Cancel")
	if(!choice || choice == "cancel")
		return
	var/use_time = 4 //how much time the player needs to crank a knob, pull a lever, etc. in seconds
	use_time = use_time - (user.get_skill_level(/datum/skill/craft/engineering, TRUE) / 2)
	switch(choice)
		if("Increase Pressure")
			if(pressure_to_use < maximum_pressure)
				to_chat(user, span_info("I begin to turn the knob clockwise..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I turn the knob clockwise, increasing the pressure for the airgun to use."))
					pressure_to_use++
					playsound(src, 'sound/foley/industrial/pneumaticpress.ogg', 100, FALSE)
			else
				to_chat(user, span_warning("I try to turn the knob clockwise, but that's as far as it will go."))
		if("Decrease Pressure")
			if(pressure_to_use > 1)
				to_chat(user, span_info("I begin to turn the knob counter-clockwise..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I turn the knob counter-clockwise, decreasing the pressure for the airgun to use."))
					pressure_to_use--
					playsound(src, 'sound/foley/industrial/pneumaticpress.ogg', 100, FALSE)
			else
				to_chat(user, span_warning("I try to turn the knob counter-clockwise, but that's as far as it will go."))
		if("Loading Chamber")
			if(loading_chamber)
				to_chat(user, span_info("I begin to close the loading chamber..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I close the loading chamber."))
					playsound(src, 'sound/foley/industrial/toggle.ogg', 100, FALSE)
					loading_chamber = FALSE
			else
				to_chat(user, span_info("I begin to open the loading chamber..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I open the loading chamber."))
					playsound(src, 'sound/foley/industrial/toggle.ogg', 100, FALSE)
					loading_chamber = TRUE
		if("Hand Crank")
			if(cranked)
				to_chat(user, span_info("I begin to turn the crank counter-clockwise..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I turn the crank counter-clockwise, decompressing the spring."))
					playsound(src, 'sound/foley/winding.ogg', 100, FALSE)
					cranked = FALSE
			else
				to_chat(user, span_info("I begin to turn the crank clockwise..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I turn the crank clockwise, compressing the spring."))
					playsound(src, 'sound/foley/winding.ogg', 100, FALSE)
					cranked = TRUE
		if("Steam Lever")
			if(steam_lever)
				to_chat(user, span_info("I begin to pull the steam lever down..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I pull the steam lever down, disabling the flow of steam."))
					playsound(src, 'sound/foley/lock.ogg', 100, FALSE)
					steam_lever = FALSE
			else
				to_chat(user, span_info("I begin to pull the steam lever up..."))
				if(do_after(user, use_time SECONDS, src))
					to_chat(user, span_info("I pull the steam lever up, enabling the flow of steam."))
					playsound(src, 'sound/foley/lock.ogg', 100, FALSE)
					steam_lever = TRUE
	update_icon()
	return SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0)
	if(!SEND_SIGNAL(user, COMSIG_ATOM_PROXY_STEAM_USE, src, pressure_to_use * 100, "airgun", FALSE, TRUE))
		to_chat(user, span_warning("Fires a sad gust of air."))
		return FALSE
	if(user.client)
		if(user.client.chargedprog >= 100)
			spread = 0
		else
			spread = 150 - (150 * (user.client.chargedprog / 100))
	else
		spread = 0
	if(!(cranked) || !(steam_lever) || (loading_chamber))
		to_chat(user, span_warning("[src] refuses to fire!"))
		playsound(src, 'sound/foley/industrial/pneumatichiss.ogg', 100, FALSE)
		return FALSE
	for(var/obj/item/ammo_casing/CB in get_ammo_list(FALSE, TRUE))
		var/obj/projectile/BB = CB.BB
		if(user.client.chargedprog >= 100)
			BB.accuracy += 15 //better accuracy for fully aiming
		if(user.STAPER > 8)
			BB.accuracy += (user.STAPER - 8) * 4 //each point of perception above 8 increases standard accuracy by 4.
			BB.bonus_accuracy += (user.STAPER - 8) //Also, increases bonus accuracy by 1, which cannot fall off due to distance.

		//fixed boost is intended
		if(user.STAPER > 10)
			BB.damage *= 1.1

		BB.damage *= ((1 + pressure_to_use) / 3) //2/3rds damage at pressure 1, normal at pressure 2, 4/3rds at pressure 3

		if(user.STAPER > 10)
			BB.accuracy += (user.STAPER - 10) * 2 //each point of perception above 10 increases standard accuracy by 2.
			BB.bonus_accuracy += (user.STAPER - 10) //Also, increases bonus accuracy by 1, which cannot fall off due to distance.
		BB.bonus_accuracy += (user.get_skill_level(/datum/skill/craft/engineering, TRUE) * 4) //+4 accuracy per level. Bonus accuracy will not drop-off.
	SEND_SIGNAL(src, COMSIG_ATOM_STEAM_USE, pressure_to_use * 100, "airgun")
	. = ..()
	cranked = FALSE
	var/modifier = 1.25/(spread+1)
	var/boon = user.get_learning_boon(/datum/skill/craft/engineering)
	var/amt2raise = user.STAINT/2
	user.adjust_experience(/datum/skill/craft/engineering, amt2raise * boon * modifier, FALSE)

/obj/item/gun/ballistic/revolver/grenadelauncher/airgun/prefilled/Initialize()
	. = ..()
	SEND_SIGNAL(src, COMSIG_ATOM_STEAM_INCREASE, 800, "airgun")

/datum/crafting_recipe/roguetown/engineering/harpoon_gun
	name = "harpoon gun"
	category = "Weapons"
	result = /obj/item/rogueweapon/harpoon_gun
	reqs = list(
		/obj/item/rope/chain = 1,
		/obj/item/ingot/steel = 3,
		/obj/item/ingot/bronze = 2
	)
	structurecraft = /obj/machinery/artificer_table
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 4

/datum/crafting_recipe/roguetown/engineering/airgun
	name = "airgun"
	category = "Weapons"
	result = /obj/item/gun/ballistic/revolver/grenadelauncher/airgun
	reqs = list(
		/obj/item/ingot/steel = 5,
		/obj/item/natural/hide/cured = 2,
		/obj/item/ingot/bronze = 3
	)
	craftdiff = 5

/*
Steam Storage Datum
*/
///think of this as like an extra tank of storage an atom has, so say you have a backtank, and your drill needs steam
///it can pull from the backtank

/datum/component/steam_storage
	var/current_steam = 0
	var/maximum_steam = 1000
	var/steam_decay = 0
	///if something has an id it basically prevents you from using it on things that don't have the same id, say you have a steam tank on your steam armor and its dedicated to that this prevents your drill from using it.
	var/tank_id

/datum/component/steam_storage/Initialize(steam_capacity, decay, id, charged = FALSE)
	if(!isatom(parent))
		return COMPONENT_INCOMPATIBLE
	if(!steam_capacity)
		return COMPONENT_INCOMPATIBLE

	maximum_steam = steam_capacity
	if(charged)
		current_steam = maximum_steam

	tank_id = id
	if(decay)
		steam_decay = decay
		START_PROCESSING(SSobj, src)

	RegisterSignal(parent, COMSIG_ATOM_STEAM_USE, PROC_REF(try_use_steam))
	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(register_usage))
	RegisterSignal(parent, COMSIG_ATOM_STEAM_INCREASE, PROC_REF(try_increase_steam))
	RegisterSignal(parent, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/steam_storage/proc/on_examine(datum/source, mob/user, list/examine_list)
	examine_list += "The steam gauge reads around [(current_steam / maximum_steam) * 100]% filled."

/datum/component/steam_storage/proc/try_use_steam(atom/source, amount_used, id)
	if((!id && tank_id) && source != parent)
		return FALSE

	if(amount_used > current_steam)
		return FALSE

	current_steam -= amount_used
	return TRUE

/datum/component/steam_storage/proc/try_proxy_use_steam(mob/proxy, atom/source, amount_used, id, emptying = FALSE, var/check_only = FALSE)
	if(tank_id && id != tank_id)
		return FALSE

	if((amount_used > current_steam) && !emptying)
		return FALSE

	if(check_only)
		return TRUE

	if(!emptying)
		current_steam -= amount_used
	else
		current_steam = 0
	return TRUE

/datum/component/steam_storage/proc/try_increase_steam(atom/source, amount_increased)
	if(current_steam >= maximum_steam)
		return FALSE

	current_steam = min(maximum_steam, current_steam + amount_increased)
	return TRUE

/datum/component/steam_storage/proc/register_usage(atom/source, mob/living/equipped)
	RegisterSignal(equipped, COMSIG_ATOM_PROXY_STEAM_USE, PROC_REF(try_proxy_use_steam), override = TRUE)
	RegisterSignal(parent, COMSIG_ITEM_DROPPED, PROC_REF(unregister_usage), override = TRUE)

/datum/component/steam_storage/proc/unregister_usage(atom/source, mob/living/dropper)
	UnregisterSignal(parent, COMSIG_ITEM_DROPPED)
	UnregisterSignal(dropper, COMSIG_ATOM_PROXY_STEAM_USE)

*/
