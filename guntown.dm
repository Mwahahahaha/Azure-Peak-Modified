/*********
* SKILLS *
*********/
/datum/skill/combat/firearms
	name = "Firearms"
	desc = "Represents your character's ability to fight with firearms. The higher your skill in Firearms, the more accurate you'll be with firearms."
	dreams = list(
		"...one shot... you smell the sulfur... you spit the dirt out of your mouth, and blink the blood away... now... you know... you love to reload during a battle..."
	)
	expert_name = "Marksman"


/**********
* INTENTS *
**********/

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
	if(mastermob && chargetime)
		var/newtime = chargetime
		//skill block
		newtime = newtime + 28
		newtime = newtime - (mastermob.get_skill_level(/datum/skill/combat/firearms) * 7.5)
		//per block
		newtime = newtime + 20
		newtime = newtime - mastermob.STAPER
		if(newtime > 0)
			return newtime
		else
			return 0.1
	return chargetime

/datum/intent/shoot/puffer/get_chargetime()
	if(mastermob && chargetime)
		var/newtime = chargetime
		//skill block
		newtime = newtime + 28
		newtime = newtime - (mastermob.get_skill_level(/datum/skill/combat/firearms) * 7)
		//per block
		newtime = newtime + 10
		newtime = newtime - mastermob.STAPER
		if(newtime > 0)
			return newtime
		else
			return 0.1
	return chargetime

/*********
* POWDER *
*********/

/datum/reagent/blastpowder
	name = "Blastpowder"
	description = "."
	reagent_state = SOLID
	color = "#6b0000"
	taste_description = "spicy"
	self_consuming = TRUE

/obj/item/reagent_containers/powder/blastpowder
	name = "blastpowder"
	desc = "Explosive powder said to be produced by the dwarves, though historians have argued that it's originated in lands far to the east. These days, all sorts of realms have taken to producing it, with various formulae and compositions throughout the world. It's used in many explosives."
	icon = 'icons/guntown.dmi'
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

/obj/item/reagent_containers/glass/bottle/aflask
	name = "alchemical flask"
	desc = "A small metal flask used for the secure storing of alchemical powders."
	icon = 'icons/guntown.dmi'
	icon_state = "aflask"
	list_reagents = list(/datum/reagent/blastpowder = 30)

/obj/item/reagent_containers/glass/bottle/aflask/big
	name = "big alchemical flask"
	desc = "A metal flask used for the secure storing of alchemical powders."
	volume = 100
	list_reagents = list(/datum/reagent/blastpowder = 100)

/obj/item/reagent_containers/glass/bottle/aflask/Initialize()
	. = ..()
	icon_state = "aflask"

/// I would rather let powder interact with every container, but containers are fucked so
/obj/item/reagent_containers/glass/bottle/aflask/attackby(obj/item/attacking_item, mob/living/user, list/modifiers)
	. = ..()
	if(istype(attacking_item, /obj/item/reagent_containers/powder/blastpowder))
		if(reagents.holder_full())
			balloon_alert(user, "full!")
			return

		var/obj/item/reagent_containers/powder/blasting = attacking_item
		blasting.transfer_powder(src, blasting.reagents.total_volume, user = user)
		to_chat(user, span_notice("I refill [src] with blastpowder."))

/obj/item/reagent_containers/powder/proc/transfer_powder(atom/transferring_to, amount, mob/living/user, method = NONE)
	if(!transferring_to || !amount)
		return

	if(!transferring_to.reagents)
		return FALSE

	if(transferring_to.reagents.holder_full())
		return FALSE

	reagents.trans_to(transferring_to, amount, transfered_by = user, method = method)

	if(!reagents.total_volume)
		qdel(src)

	return TRUE

/**************
* PROJECTILES *
**************/

/*
/obj/proc/get_integrity_percentage()
	SHOULD_BE_PURE(TRUE)
	return round(atom_integrity / max_integrity, 0.01)

/obj/item/gun/ballistic/revolver/grenadelauncher/proc/modify_projectile(mob/living/user, atom/target, obj/projectile/modified)
	SHOULD_CALL_PARENT(TRUE)

	if(!modified)
		return

	var/integrity_mult = 0.5 + get_integrity_percentage() * 0.5
	if(integrity_mult >= 0.95) //Guns that are only mildly smudged don't debuff projectiles.
		integrity_mult = 1

	modified.damage *= damfactor * integrity_mult
	modified.speed /= accfactor * integrity_mult
*/

/obj/projectile/bullet/reusable/bullet
	name = "lead ball"
	desc = "A round lead shot, simple and spherical."
	damage = 80
	damage_type = BRUTE
	icon = 'icons/guntown.dmi'
	icon_state = "musketball_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bullet
	range = 15
	jitter = 5
	eyeblur = 3
	hitsound = 'sound/combat/hits/hi_bolt (2).ogg'
	embedchance = 100
	woundclass = BCLASS_PIERCE
	impact_effect_type = /obj/effect/temp_visual/impact_effect
	flag = "piercing"
	armor_penetration = PEN_BSTEEL
	speed = 0.3
	accuracy = 80 //Lower accuracy than an arrow.
	dismemberment = 0 //Can't dismember
	npc_simple_damage_mult = 5

/obj/projectile/bullet/reusable/bullet/on_hit(atom/target)
	. = ..()
	if(!ismob(target) || !firer)
		return

	var/mob/living/target_mob = target

	var/atom/throw_target = get_edge_target_turf(firer, get_dir(firer, target_mob))
	target_mob.safe_throw_at(throw_target, 1, 4)
	target_mob.Knockdown(SHOVE_KNOCKDOWN_SOLID)

	if(get_dist(firer, target_mob) > 3)
		return

	if(!iscarbon(target_mob))
		return

	// Bullets always inflict a fracture
	var/mob/living/carbon/C = target_mob
	var/obj/item/bodypart/bodypart = C.get_bodypart(def_zone)
	if(bodypart)
		var/fracture_type = /datum/wound/fracture
		switch(bodypart.body_zone)
			if(BODY_ZONE_HEAD)
				fracture_type = /datum/wound/fracture/head
			if(BODY_ZONE_CHEST)
				fracture_type = /datum/wound/fracture/chest
		bodypart.add_wound(fracture_type)

	var/mob/living/L = firer
	if(!L || !L.mind)
		return
	var/skill_multiplier = 1
	if(isliving(target)) // If the target theyre shooting at is a mob/living
		var/mob/living/T = target
		if(T.stat != DEAD) // If theyre alive
			skill_multiplier = 4
	if(skill_multiplier && can_train_combat_skill(L, /datum/skill/combat/firearms, SKILL_LEVEL_EXPERT))
		L.mind.add_sleep_experience(/datum/skill/combat/firearms, L.STAINT * skill_multiplier)

/**********
* BULLETS *
**********/

/obj/item/storage/belt/rogue/pouch/bullets
	populate_contents = list(
		/obj/item/ammo_casing/caseless/rogue/bullet,
		/obj/item/ammo_casing/caseless/rogue/bullet,
		/obj/item/ammo_casing/caseless/rogue/bullet,
		/obj/item/ammo_casing/caseless/rogue/bullet,
	)

/obj/item/quiver/bullet
	name = "bullet pouch"
	icon_state = "dartpouch0"
	item_state = "dartpouch"
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_NECK
	max_storage = 20
	allowed_ammo_type = list(/obj/item/ammo_casing/caseless/rogue/bullet)

/obj/item/quiver/bullet/update_icon()
	icon_state = "boltpouch0"

/obj/item/quiver/bullet/filled

/obj/item/quiver/bullet/filled/Initialize()
	..()
	for(var/i in 1 to max_storage)
		var/obj/item/ammo_casing/caseless/rogue/bullet/A = new()
		arrows += A
	update_icon()

/obj/item/ammo_casing/caseless/rogue/bullet
	name = "lead ball"
	desc = "A round lead shot, simple and spherical."
	projectile_type = /obj/projectile/bullet/reusable/bullet
	caliber = "musketball"
	icon = 'icons/guntown.dmi'
	icon_state = "musketball"
	dropshrink = 0.5
	possible_item_intents = list(/datum/intent/use)
	force = 3

/obj/item/ammo_box/magazine/internal/barrel
	name = "barrel"
	max_ammo = 1
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bullet
	caliber = "musketball"
	start_empty = TRUE

/obj/item/ammo_box/magazine/internal/barrel/full
	start_empty = FALSE

/*******
* GUNS *
*******/

/**
 * A file for muzzle loading powder gun parents
 *
 * This would include:
 * * Matchlocks
 * * Flintlocks
 * * Wheellocks
 *
 * Operation
 *
 * Flint-lock
 * Powder -> Ball -> Ramrod -> Cock -> Fire
 *
 * Wheel-lock
 * Uncock -> Wind -> Powder -> Ball -> Ramrod -> Cock -> Fire
 */

/// A powder, muzzle loaded firearm that requires cocking and ramming. Essentially a flintlock in operation.
/obj/item/gun/ballistic/revolver/grenadelauncher/powder
	abstract_type = /obj/item/gun/ballistic/revolver/grenadelauncher/powder
	name = "muzzle loader"
	flags_ai_inventory = AI_ITEM_GUN
	icon = 'icons/guntown.dmi'
	load_sound = 'sound/foley/nockarrow.ogg'
	fire_sound = 'sound/combat/Ranged/muskshoot.ogg'
	equip_sound = 'sound/foley/gun_equip.ogg'
	pickup_sound = 'sound/foley/gun_equip.ogg'
	drop_sound = 'sound/foley/gun_drop.ogg'
	bolt_type = BOLT_TYPE_NO_BOLT
	internal_magazine = TRUE
	trigger_guard = TRIGGER_GUARD_ALLOW_ALL
	cartridge_wording = "ball"
	mag_type = /obj/item/ammo_box/magazine/internal/barrel
//	spawn_magazine_type = /obj/item/ammo_box/magazine/internal/barrel/empty
	empty_indicator = FALSE
	associated_skill = /datum/skill/combat/firearms
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/steel
	resistance_flags = FIRE_PROOF
	obj_flags = UNIQUE_RENAME
	has_item_quality = TRUE
	penfactor = 2

	// Muzzle loaders require a ramrod to function
	/// Type of ramrod to insert on init
	var/ramrod_type = /obj/item/rogueweapon/ramrod
	/// The ramrod if it's currently attached to the gun
	var/obj/item/rogueweapon/ramrod/ramrod = null
	/// Base time to ram down the bullet
	var/ram_time = 5.5 SECONDS
	/// Whether the ball has been rammed in
	var/bullet_rammed = FALSE
	/// Amount of blast powder required for a basic shot
	/// Ideally a mulitple of 5 so you can actually hit it with containers
	var/powder_required = 5
	/// Delay before firing after pulling trigger (Find a way to move this up and not sleep)
	var/trigger_delay = 0.5 SECONDS
	// Currently there is no "matchlock" or similar weapons, change this var if that happens
	/// If the striker is cocked into the firing position
	var/cocked = FALSE
	var/base_icon_state

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/Initialize(mapload)
	if(ramrod_type)
		ramrod = new ramrod_type(src)
	create_reagents(20)
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/Destroy(force)
	if(!QDELETED(ramrod))
		QDEL_NULL(ramrod)
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/Exited(atom/movable/exited, atom/newLoc)
	. = ..()
	if(exited == ramrod)
		ramrod = null

/*
/obj/item/gun/proc/after_firing(atom/target, mob/living/user)
	return FALSE


/obj/item/gun/ballistic/revolver/grenadelauncher/powder/after_firing(atom/target, mob/living/user)
	bullet_rammed = FALSE
	return ..()
*/

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/process_fire(atom/target, mob/living/user, message = TRUE , params = null, zone_override = "", bonus_spread = 0)
	if(!cocked)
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
		BB.damage = BB.damage * damfactor // 80 * 1.5 = 130 of damage.
		BB.bonus_accuracy += (user.get_skill_level(/datum/skill/combat/firearms, TRUE) * 3) //+3 accuracy per level in firearms
		BB.armor_penetration = max(PEN_NONE, BB.armor_penetration + penfactor)

		if(!bullet_rammed)
			BB.range = 5
			BB.damage *= 0.3
			BB.speed *= 2
			BB.embedchance -= rand(2,10)

		var/powder = reagents.get_reagent_amount(/datum/reagent/blastpowder)
		var/filled_percent = powder / powder_required
		if(filled_percent > 1) // Over
			BB.damage *= 1 + (filled_percent / (1 + filled_percent))
			BB.speed /= min(2, filled_percent)
			BB.armor_penetration += 1
			BB.accuracy += 20
		else if(filled_percent < 1) // Under
			BB.damage /= max(0.3, filled_percent)
			BB.speed *= max(0.5, filled_percent)
			BB.embedchance -= rand(5,15)
			BB.accuracy -= 15

	playsound(src, 'sound/combat/Ranged/muskclick.ogg', 100, FALSE)
	update_icon()
	..()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/examine(mob/user)
	. = ..()

	if(!isnull(ramrod))
		. += span_info("The ramrod is seated.")

	if(cocked)
		. += span_warning("The striker is in firing position.")

	if(item_flags & IN_STORAGE)
		return

	if(item_flags & IN_INVENTORY && !user.is_holding(src))
		return
	else if(get_dist(user, src) > 1)
		return

	if(chambered)
		var/rammed_message = bullet_rammed ? "rammed down" : "loose in the barrel and can be removed"
		. += span_info("\The [chambered] is [rammed_message].")
		. += span_info("If there is powder in the barrel, \the [chambered] is covering it.")
		return

	if(!reagents?.total_volume)
		return

	var/powder_amount = reagents.get_reagent_amount(/datum/reagent/blastpowder)
	if(!powder_amount)
		. += span_warning("Whatever is in the barrel, it's not powder.")
		return

	var/extra_string = ""
	if(powder_amount > powder_required)
		extra_string += span_boldwarning("over-")
	else if (powder_amount < powder_required)
		extra_string += span_warning("under-")

	. += span_notice("The barrel is [extra_string]loaded with powder.")

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/update_icon()
	. = ..()
	icon_state = "[base_icon_state][cocked ? "_cocked" : ""][!isnull(ramrod) ? "_ramrod" : ""]"

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/attackby(obj/item/attacking_item, mob/living/user, list/modifiers)
	. = ..()
	if(istype(attacking_item, /obj/item/rogueweapon/ramrod))
		do_ram(user)
		if(can_train_combat_skill(user, /datum/skill/combat/firearms, SKILL_LEVEL_EXPERT))
			user.mind.add_sleep_experience(/datum/skill/combat/firearms, L.STAINT * 0.7)
		return

	if(isreagentcontainer(attacking_item))
		if(reagents.holder_full())
			balloon_alert(user, "full!")
			return
		var/obj/item/reagent_containers/container = attacking_item
		if(!container.reagents?.total_volume)
			balloon_alert(user, "empty!")
			return
		//var/transfer_amount = container.amount_per_transfer_from_this
		var/transfer_amount = 5
		// The unskilled can fill it but will over/under fill
		if(user.get_skill_level(/datum/skill/combat/firearms) < SKILL_LEVEL_NOVICE)
			transfer_amount += rand(-2, 5)
		playsound(src, 'sound/foley/gunpowder_fill.ogg', 80)
		container.reagents.trans_to(src, transfer_amount)
		if(can_train_combat_skill(user, /datum/skill/combat/firearms, SKILL_LEVEL_EXPERT))
			user.mind.add_sleep_experience(/datum/skill/combat/firearms, L.STAINT * 0.7)

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/proc/do_ram(mob/living/user)
	if(!chambered)
		balloon_alert(user, "nothing to ram!")
		return

	if(!reagents.get_reagent_amount(/datum/reagent/blastpowder))
		balloon_alert(user, "no powder!")
		return

	if(bullet_rammed)
		return

	var/real_ram_time = ram_time - ((user.get_skill_level(/datum/skill/combat/firearms) / 2) * (0.75 * ram_time))
	if(!do_after(user, real_ram_time, src))
		return

	balloon_alert(user, "rammed!")
	playsound(src, 'sound/foley/nockarrow.ogg', 100, FALSE)
	bullet_rammed = TRUE

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/attack_right(mob/living/user, list/modifiers)
	. = ..()
	var/obj/ramrod_check = user.get_active_held_item()

	if(!istype(ramrod_check, /obj/item/rogueweapon/ramrod))
		return

	if(!isnull(ramrod))
		return

	if(user.transferItemToLoc(ramrod_check, src))
		ramrod = ramrod_check
		update_icon()

	return

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/attack_self(mob/living/user, list/modifiers)
	if(bullet_rammed) // If you rammed it down you have to fire
		balloon_alert(user, "it's stuck!")
		return

	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/rmb_self(mob/user, list/modifiers)
	. = ..()

	if(!user.is_holding(src))
		balloon_alert(user, "must hold!")
		return

	if(cocked)
		balloon_alert(user, "uncocked")
	else
		balloon_alert(user, "cocked!")

	cocked = !cocked
	update_icon()
	return

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/MiddleClick(mob/living/user, list/modifiers)
	. = ..()
	if(!istype(user) || !Adjacent(user))
		return

	if(isnull(ramrod))
		return

	if(!user.put_in_hands(ramrod))
		balloon_alert(user, "can't remove!")
		return

	ramrod = null
	update_icon()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/can_shoot(mob/living/user)
	return (..() && cocked)

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/shoot_with_empty_chamber(mob/living/user)
	if(cocked)
		playsound(src, 'sound/combat/Ranged/flint_click.ogg', 50)

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/before_firing(atom/target, mob/user)
	. = ..()
	if(trigger_delay) // Sleeps process_fire which is ehhhh
		playsound(src, 'sound/combat/Ranged/flint_click.ogg', 50)
		sleep(trigger_delay)

/*
/obj/item/gun/ballistic/revolver/grenadelauncher/powder/modify_projectile(mob/living/user, atom/target, obj/projectile/modified)
	. = ..()

	if(user.client?.chargedprog >= 100)
		modified.accuracy += 15 //better accuracy for fully aiming

	var/perception = user.STAPER
	if(perception > 8)
		modified.accuracy += (perception - 8) * 4 //each point of perception above 8 increases standard accuracy by 4.
		modified.bonus_accuracy += (perception - 8) //Also, increases bonus accuracy by 1, which cannot fall off due to distance.

	modified.bonus_accuracy += (user.get_skill_level(/datum/skill/combat/firearms) * 3) //+3 accuracy per level in firearms

	if(!bullet_rammed)
		modified.range = 5
		modified.damage *= 0.3
		modified.speed *= 2
		return

	var/powder = reagents.get_reagent_amount(/datum/reagent/blastpowder)
	var/filled_percent = powder / powder_required
	if(filled_percent > 1) // Over
		take_damage(15 * filled_percent)
		modified.damage *= 1 + (filled_percent / (1 + filled_percent))
		modified.speed /= min(2, filled_percent)
	else if(filled_percent < 1) // Under
		modified.damage /= max(0.3, filled_percent)
		modified.speed *= max(0.5, filled_percent)
*/

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/shoot_live_shot(mob/living/user, pointblank, mob/pbtarget, message)
	. = ..()

	for(var/mob/living/living in get_hearers_in_range(3, src))
		living.playsound_local(get_turf(user), 'sound/foley/tinnitus.ogg', 60, FALSE) // muh realism or something

	new /obj/effect/particle_effect/smoke(get_step(user, user.dir))

	for(var/mob/M as anything in GLOB.player_list)
		if(get_dist(M, user) > world.view)
			continue

		if(!is_in_zweb(M.z, z))
			continue

		var/turf/M_turf = get_turf(M)
		if(M_turf)
			M.playsound_local(M_turf, fire_sound, 100, 1, get_rand_frequency())

	reagents.remove_all(reagents.total_volume)
	bullet_rammed = FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/postfire_empty_checks(last_shot_succeeded)
	. = ..()
	if(last_shot_succeeded)
		reagents.remove_all(reagents.total_volume)
		bullet_rammed = FALSE
	cocked = FALSE
	update_icon()

/obj/item/rogueweapon/ramrod
	name = "ramrod"
	desc = "A rod designed to ram things down gun barrels."
	icon = 'icons/guntown.dmi'
	icon_state = "ramrod"
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/use)
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/steel
	resistance_flags = FIRE_PROOF

/// A wheel-lock gun that requires winding, cocking and ramming
/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock
	abstract_type = /obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock
	name = "wheelock gun"

	/// Base winding time
	var/winding_time = 3.5 SECONDS
	/// The wheel-lock is wound up and ready to fire
	var/wound = FALSE

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock/examine(mob/user)
	. = ..()
	if(wound)
		. += span_info("The wheel is wound.")

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock/attack_right(mob/user, list/modifiers)
	var/obj/item_check = user.get_active_held_item()
	if(isnull(item_check))
		if(!user.is_holding(src))
			balloon_alert(user, "must hold!")
			return

		if(cocked)
			balloon_alert(user, "uncock first!")
			return

		if(wound)
			balloon_alert(user, "unwound.")
		else
			var/true_winding_time = winding_time - ((user.get_skill_level(/datum/skill/combat/firearms) / 2) * (0.75 * winding_time)) // Up to 75% Decrease
			if(!do_after(user, true_winding_time, src))
				return
			playsound(src, 'sound/foley/winding.ogg', 80)
			balloon_alert(user, "wound!")
			if(can_train_combat_skill(user, /datum/skill/combat/firearms, SKILL_LEVEL_EXPERT))
				user.mind.add_sleep_experience(/datum/skill/combat/firearms, L.STAINT * 0.8)

		wound = !wound
		update_icon()
		return
	else
		return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock/can_shoot(mob/living/user)
	return (..() && wound)

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock/postfire_empty_checks(last_shot_succeeded)
	wound = FALSE
	return ..()

/*************
* GUN PIECES *
*************/

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket
	name = "musket"
	desc = "The current peak of Grenzelholfian firearms. It uses a much less complex firing mechanism than previous weapons."
	icon = 'icons/guntown64.dmi'
	icon_state = "musket"
	base_icon_state = "musket"
	experimental_inhand = TRUE
	experimental_onback = TRUE
	bigboy = TRUE
	base_pixel_x = -16
	base_pixel_y = -16
//	SET_BASE_PIXEL(-16, -16)
	inhand_x_dimension = 64
	inhand_y_dimension = 64
	slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 100
	sellprice = 400

	possible_item_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, /datum/intent/buttstroke)
	gripped_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, /datum/intent/buttstroke)
	force = 10
	can_parry = TRUE
	wdefense = 2
	wlength = WLENGTH_LONG

//	weapon_weight = WEAPON_HEAVY
	recoil = 10
	randomspread = 2
	spread = 2
	damfactor = 3.5

	ramrod_type = /obj/item/rogueweapon/ramrod/musket
	powder_required = 10
	/// The bayonet if affixed
	var/obj/item/rogueweapon/huntingknife/idagger/bayonet/bayonet = null

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/Initialize(mapload)
	bayonet = new(src)
	possible_item_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, SPEAR_THRUST_1H)
	gripped_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, SPEAR_THRUST)
	. = ..()
//	AddElement(/datum/element/gun_launches_little_guys, throwing_force = 1, throwing_range = 1)

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/Destroy(force)
	if(!QDELETED(bayonet))
		QDEL_NULL(bayonet)
	return ..()

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/Exited(atom/movable/exited, atom/newLoc)
	. = ..()
	if(exited == bayonet)
		bayonet = null

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/update_icon()
	. = ..()
	icon_state = "[base_icon_state][cocked ? "_cocked" : ""][ramrod ? "_ramrod" : ""][bayonet ? "_bayonet" : ""]" // God weeps

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/attackby(obj/item/attacking_item, mob/living/user, list/modifiers)
	. = ..()
	if(!bayonet && istype(attacking_item, /obj/item/rogueweapon/huntingknife/idagger/bayonet))
		balloon_alert(user, "attached!")
		user.transferItemToLoc(attacking_item, src)
		bayonet = attacking_item
		possible_item_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, SPEAR_THRUST_1H)
		gripped_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, SPEAR_THRUST)
		user.update_a_intents()
		update_icon()

// We're going to sacrifice unloading the musket so you can wield it. Sorry
/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/attack_self(mob/living/user, list/modifiers)
	altgrip(user)
	return

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/attack_right(mob/user, list/modifiers)
	. = ..()

	if(!bayonet)
		return

	var/obj/ramrod_check = user.get_active_held_item()
	if(istype(ramrod_check, /obj/item/rogueweapon/ramrod))
		return

	balloon_alert(user, "removed!")
	user.put_in_hands(bayonet)
	possible_item_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, /datum/intent/buttstroke)
	gripped_intents = list(/datum/intent/shoot/musket, /datum/intent/shoot/musket/arc, /datum/intent/buttstroke)
	user.update_a_intents()
	update_icon()

	return

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/pre_attack(atom/target, mob/living/user, list/modifiers)
	. = ..()
	if(bayonet && user.cmode) // Bayonet acts as a proxy attacker if present
		INVOKE_ASYNC(bayonet, TYPE_PROC_REF(/obj/item, melee_attack_chain), user, target, modifiers - RIGHT_CLICK)
		return TRUE

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list(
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
			if("wielded")
				return list(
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
					"westabove" = 0
				)

/obj/item/rogueweapon/huntingknife/idagger/bayonet
	name = "bayonet"
	force = 12
	wdefense = 3
	wlength = WLENGTH_LONG
	blade_dulling = DULLING_BASHCHOP
	max_blade_int = 100

/obj/item/rogueweapon/ramrod/musket
	name = "musket ramrod"
	icon_state = "ramrod_musket"

/// Specifically a wheel-lock pistol requiring both cocking and winding
/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock/puffer
	name = "puffer"
	desc = "A result of Dwarven and Humen cooperation on the Eastern continent. It uses alchemical blastpowder to propel metal balls for devastating effect."
	icon = 'icons/guntown.dmi'
	lefthand_file = 'icons/guns_lefthand.dmi'
	righthand_file = 'icons/guns_righthand.dmi'
	icon_state = "puffer"
	base_icon_state = "puffer"
	item_state = "puffer"
	grid_height = 32
	grid_width = 64
	dropshrink = 0.7
	sellprice = 200
	w_class = WEIGHT_CLASS_SMALL

	possible_item_intents = list(/datum/intent/shoot/puffer, /datum/intent/shoot/puffer/arc, INTENT_GENERIC)
	force = 10

	damfactor = 1.625
	recoil = 8
	randomspread = 2
	spread = 3

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/flintlock
	name = "flintlock pistol"
	desc = "Dwarves? Zhong? Who needs them? All you need is some bona metal and a touch of blastpowder, and without the complications."
	icon = 'icons/guntown.dmi'
	lefthand_file = 'icons/guns_lefthand.dmi'
	righthand_file = 'icons/guns_righthand.dmi'
	icon_state = "pistol"
	base_icon_state = "pistol"
	item_state = "pistol"
	grid_height = 32
	grid_width = 32
	sellprice = 100
	randomspread = 3
	damfactor = 1.625
	recoil = 8
	randomspread = 2
	spread = 3
	possible_item_intents = list(/datum/intent/shoot/puffer, /datum/intent/shoot/puffer/arc, INTENT_GENERIC)
	w_class = WEIGHT_CLASS_SMALL

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/flintlock/multiple
	name = "refined flintlock pistol"
	desc = "A humen innovation, this pistol has had its barrel lengthened for a greater amount of gas to accelerate the bullet."
	icon_state = "pistol2"
	base_icon_state = "pistol2"
	item_state = "pistol2"
	sellprice = 250
	grid_width = 64
	randomspread = 1
	damfactor = 1.650

/obj/item/gun/ballistic/revolver/grenadelauncher/powder/flintlock/rifled
	name = "marksman flintlock pistol"
	desc = "A doglock with a rifled barrel and fixed sights."
	icon_state = "pistol3"
	base_icon_state = "pistol3"
	item_state = "pistol3"
	sellprice = 300
	grid_width = 64
	randomspread = 0
	spread = 2
	damfactor = 1.675

/*********
* SUPPLY *
*********/

/datum/supply_pack/rogue/merc_weapons/powder
	name = "Blast Powder"
	cost = 150
	contains = list(
					/obj/item/reagent_containers/powder/blastpowder,
					/obj/item/reagent_containers/powder/blastpowder,
					/obj/item/reagent_containers/powder/blastpowder
				)

/datum/supply_pack/rogue/merc_weapons/flask
	name = "Gunpowder Flask"
	cost = 100
	contains = list(/obj/item/reagent_containers/glass/bottle/aflask)

/datum/supply_pack/rogue/merc_weapons/flask_big
	name = "Big Gunpowder Flask"
	cost = 140
	contains = list(/obj/item/reagent_containers/glass/bottle/aflask/big)

/datum/supply_pack/rogue/merc_weapons/bullets
	name = "Pouch of Lead Bullets"
	cost = 100
	contains = list(
					/obj/item/storage/belt/rogue/pouch/bullets,
					/obj/item/storage/belt/rogue/pouch/bullets,
					/obj/item/storage/belt/rogue/pouch/bullets
				)

/datum/supply_pack/rogue/apparel/bullet_pouch
	name = "Empty Bullet Holder Pouch"
	cost = 50
	contains = list(/obj/item/quiver/bullet)

/datum/supply_pack/rogue/apparel/bullet_pouch_filled
	name = "Filled Bullet Holder Pouch"
	cost = 150
	contains = list(/obj/item/quiver/bullet/filled)

/datum/supply_pack/rogue/merc_weapons/puffer
	name = "Smuggled Püffer"
	cost = 500
	contains = list(/obj/item/gun/ballistic/revolver/grenadelauncher/powder/wheellock/puffer)

/datum/supply_pack/rogue/merc_weapons/flintlockpistol1
	name = "Smuggled Flintlock Pistol"
	cost = 400
	contains = list(/obj/item/gun/ballistic/revolver/grenadelauncher/powder/flintlock)

/datum/supply_pack/rogue/merc_weapons/flintlockpistol2
	name = "Smuggled Refined Pistol"
	cost = 450
	contains = list(/obj/item/gun/ballistic/revolver/grenadelauncher/powder/flintlock/multiple)

/datum/supply_pack/rogue/merc_weapons/flintlockpistol3
	name = "Smuggled Rifled Pistol"
	cost = 510
	contains = list(/obj/item/gun/ballistic/revolver/grenadelauncher/powder/flintlock/rifled)

/datum/supply_pack/rogue/merc_weapons/musket
	name = "Smuggled Musket"
	cost = 750 //needs balancing
	contains = list(/obj/item/gun/ballistic/revolver/grenadelauncher/powder/musket)

/***********
* CRAFTING *
***********/

/*
/datum/repeatable_crafting_recipe/bomb/gunpowder
	name = "blastpowder"
	requirements = list(
		/obj/item/reagent_containers/food/snacks/badrecipe = 1,
		/obj/item/alch/coaldust = 1,
		/obj/item/alch/firedust = 1,
	)
	tool_usage = list(
		/obj/item/pestle = list(span_notice("starts to grind together"), span_notice("start to grind together"), 'sound/foley/mortarpestle.ogg'),
	)

	attacked_atom = /obj/item/reagent_containers/glass/mortar
	starting_atom = /obj/item/pestle
	output = /obj/item/reagent_containers/powder/blastpowder
	output_amount = 3
	craft_time = 5 SECONDS

/datum/anvil_recipe/weapons/tin/lead_bullet //guys how are you making LEAD bullets out of TIN?
	name = "Lead Bullets"
	created_item = /obj/item/ammo_casing/caseless/rogue/bullet
	craftdiff = 1
	output_amount = 4

/datum/artificer_recipe/ammo/lead_bullet
	name = "Lead Bullets 4x"
	hammers_per_item = 4
	created_item = /obj/item/ammo_casing/caseless/rogue/bullet
	required_item = /obj/item/ingot/tin
	craftdiff = 2
	created_amount = 4

/*********
* CANNON *
*********/

#define SOUND_EXTRA_RANGE_CANNON 30

/obj/structure/cannon
	name = "cannon"
	icon = 'icons/roguetown/misc/cannon.dmi'
	icon_state = "cannon"

	density = TRUE
	max_integrity = 1200
	anchored = FALSE
	climbable = TRUE
	climb_offset = 16

	resistance_flags = FIRE_PROOF
	drag_slowdown = 3

	SET_BASE_PIXEL(-16, -16)

	var/obj/item/fuse/inserted_fuse

/obj/structure/cannon/Initialize()
	. = ..()
	reagents = new()
	reagents.flags = TRANSPARENT
	AddComponent(/datum/component/storage/concrete/grid/cannon)

/obj/structure/cannon/after_being_moved_by_pull(atom/movable/puller)
	setDir(REVERSE_DIR(puller.dir))

/obj/structure/cannon/fire_act(added, maxstacks)
	. = ..()
	try_light_fuse()

/obj/structure/cannon/proc/try_light_fuse(mob/user)
	inserted_fuse?.attempt_to_be_lit()

/obj/structure/cannon/can_be_pulled(user, grab_state, force)
	. = ..()
	if(get_dir(user, src) != dir)
		return FALSE

/obj/structure/cannon/proc/fire()

	var/blastpowder_amount = reagents.get_reagent_amount(/datum/reagent/blastpowder)
	reagents.clear_reagents()
	if(!blastpowder_amount)
		balloon_alert_to_viewers("Sizzles out!")
		return FALSE

	var/blast_range = round(blastpowder_amount / 1.5)

	var/turf/turf_in_front = get_step(src, dir)
	var/turf/turf_to_shoot_from = turf_in_front

	if(!isopenturf(turf_to_shoot_from))
		turf_to_shoot_from = get_turf(src)

	playsound(src, 'sound/foley/tinnitus.ogg', 60, FALSE, -6)
	playsound(src, 'sound/combat/Ranged/muskshoot.ogg', 60, FALSE, SOUND_EXTRA_RANGE_CANNON)
	new /obj/effect/particle_effect/smoke/chem/transparent(get_turf(src))
	var/datum/component/storage/STR = GetComponent(/datum/component/storage) // don't @ me

	for(var/mob/living/seer in view(7, src))
		shake_camera(seer, max(1, round(blastpowder_amount / 20), max(1, round(blastpowder_amount / 10))))
		seer.adjust_eye_blur_up_to((blastpowder_amount / 1.5) SECONDS, 10 SECONDS)
	for(var/mob/living/seer in view(1, src))
		seer.apply_effect(15, EFFECT_KNOCKDOWN)
		var/target_turf = get_turf(seer)
		if(get_turf(seer) == get_turf(src))
			for(var/i in 1 to rand(3, 7))
				target_turf = get_step(target_turf, pick(ALL_CARDINALS))
		else
			for(var/i in 1 to pick(1, 2))
				target_turf = get_step(target_turf, pick(ALL_CARDINALS))

		seer.throw_at(target_turf)

	for(var/atom/movable/loaded_thing as anything in contents)
		STR.remove_from_storage(loaded_thing, turf_to_shoot_from)
		var/target = get_ranged_target_turf(src, dir, blast_range)
		if(isammo(loaded_thing))
			if(blastpowder_amount < 15)
				continue
			var/obj/item/ammo_casing/loaded_ammo = loaded_thing
			loaded_ammo.fire_casing(target, fired_from = turf_to_shoot_from)
			qdel(loaded_ammo) // I think this is a bug (?) but I don't want to deal with it rn
		else
			if(ismobholder(loaded_thing))
				var/obj/item/mob_holder/curler = loaded_thing
				loaded_thing = curler.held_mob
				qdel(curler)
			loaded_thing.throw_at(target, blast_range, 3, force = MOVE_FORCE_OVERPOWERING)
			if(isliving(loaded_thing))
				var/mob/living/loaded_living = loaded_thing
				loaded_living.remove_offsets("structure_climb")

	throw_at(get_step(src, REVERSE_DIR(dir)), 1, 3, spin = FALSE)

/obj/structure/cannon/attackby(obj/item/I, mob/user, list/modifiers)
	if(isreagentcontainer(I))
		var/obj/item/reagent_containers/reagent_container = I
		if(do_after(user, 1 SECONDS, src))
			if(reagent_container.reagents.trans_to(reagents, 10, transfered_by = user))
				user.visible_message(span_notice("[user] fills the [src] with \the [I]"), span_notice("I fill the [src] with \the [I]"))
				playsound(src, 'sound/foley/gunpowder_fill.ogg', 100, FALSE)
				balloon_alert(user, "Added!")
			else
				balloon_alert(user, "None Left!")
		return TRUE

	if(isfuse(I))
		var/obj/item/fuse/fuse = I
		if(fuse.add_to_cannon(src, user))
			user.visible_message(span_notice("[user] adds \the [fuse] to \the [src]"), span_notice("I add \the [fuse] to \the [src]"))
			balloon_alert_to_viewers("Attached!")
		return TRUE

	. = ..()

/obj/effect/fuse
	icon = 'icons/roguetown/misc/cannon_fuse.dmi'
	var/obj/structure/cannon/cannon
	var/obj/item/fuse/fuse
	mouse_opacity = MOUSE_OPACITY_OPAQUE
	glide_size = 4

/obj/effect/fuse/Initialize(mapload, obj/structure/cannon/passed_cannon, obj/item/fuse/passed_fuse)
	. = ..()
	cannon = passed_cannon
	fuse = passed_fuse
	if(!cannon || !fuse)
		stack_trace("[src] wasn't given a fuse or cannon")
		return INITIALIZE_HINT_QDEL

	sync_with_fuse()
	calculate_offsets()
	RegisterSignal(cannon, COMSIG_QDELETING, PROC_REF(on_deletion))
	RegisterSignal(cannon, COMSIG_ATOM_DIR_CHANGE, PROC_REF(calculate_offsets))
	RegisterSignal(fuse, COMSIG_QDELETING, PROC_REF(on_deletion))
	RegisterSignal(fuse, COMSIG_FUSE_LIT, PROC_REF(on_status_change))
	RegisterSignal(fuse, COMSIG_FUSE_EXTINGUISHED, PROC_REF(on_status_change))
	AddElement(/datum/element/no_mouse_drop)

/obj/effect/fuse/Destroy(force)
	. = ..()
	cannon = null
	fuse = null
	UnregisterSignal(cannon, COMSIG_QDELETING)
	UnregisterSignal(cannon, COMSIG_ATOM_DIR_CHANGE)
	UnregisterSignal(fuse, COMSIG_QDELETING)
	UnregisterSignal(fuse, COMSIG_FUSE_LIT)
	UnregisterSignal(fuse, COMSIG_FUSE_EXTINGUISHED)

/obj/effect/fuse/proc/on_deletion()
	qdel(src)

/obj/effect/fuse/proc/be_cut()
	fuse?.remove_from_cannon(cannon)
	qdel(src)

/obj/effect/fuse/attackby(obj/item/I, mob/living/user, list/modifiers)
	. = ..()
	if(I.sharpness == IS_SHARP)
		balloon_alert_to_viewers("Cut!")
		be_cut()

/obj/effect/fuse/fire_act(added, maxstacks)
	if(added)
		fuse.attempt_to_be_lit()

/obj/effect/fuse/proc/on_status_change()
	sync_with_fuse()
	calculate_offsets()

/obj/effect/fuse/proc/sync_with_fuse()
	if(QDELETED(fuse))
		return
	appearance = fuse.appearance
	add_filter("fuse_outline", 1, outline_filter(color = "#FFFF00"))
	transform = matrix()

/obj/effect/fuse/proc/calculate_offsets(datum/parent, current_dir, new_dir)
	SIGNAL_HANDLER
	if(QDELETED(cannon))
		return

	if(loc != cannon.loc)
		forceMove(get_turf(cannon))

	var/turf/center = src.loc
	var/turf/cannon_barrel = get_step(cannon, (new_dir || cannon.dir))

	var/matrix/new_matrix = matrix()
	transform = new_matrix
	transform = transform.Turn(180 - dir2angle(get_dir(center, cannon_barrel)))

	var/cannon_barrel_x = cannon_barrel.x
	var/center_x = center.x
	var/cannon_barrel_y = cannon_barrel.y
	var/center_y = center.y

	var/new_pixel_w = (center_x - cannon_barrel_x) * 20
	var/new_pixel_z = (center_y - cannon_barrel_y) * 20

	pixel_w = new_pixel_w
	pixel_z = new_pixel_z


/obj/item/fuse
	name = "fuse"
	abstract_type = /obj/item/fuse
	icon = 'icons/roguetown/misc/cannon_fuse.dmi'
	mouse_opacity = MOUSE_OPACITY_ICON
	layer = LOW_ITEM_LAYER
	glide_size = 4
	var/failure_chance = 50
	var/lit = FALSE
	var/obj/structure/cannon/cannon
	grid_width = 32
	grid_height = 32

/obj/item/fuse/proc/add_to_cannon(obj/structure/cannon/cannon, mob/living/user)
	if(cannon.inserted_fuse)
		return FALSE

	if(!user.dropItemToGround(src))
		return FALSE

	src.cannon = cannon
	RegisterSignal(cannon, COMSIG_PREQDELETED, PROC_REF(remove_from_cannon))
	loc = null
	new /obj/effect/fuse (get_turf(cannon), cannon, src)
	return TRUE

/obj/item/fuse/proc/remove_from_cannon()
	UnregisterSignal(cannon, COMSIG_PREQDELETED)
	loc = get_turf(cannon)
	cannon?.inserted_fuse = null
	cannon = null

/obj/item/fuse/Destroy()
	remove_from_cannon()
	. = ..()

/obj/item/fuse/proc/attempt_to_be_lit()
	if(lit)
		return
	if(prob(failure_chance))
		cannon.visible_message(span_danger("The fuse fails to light!"))
		return
	lit()

/obj/item/fuse/proc/lit()
	icon_state = icon_state + "_lit"
	lit = TRUE
	cannon?.balloon_alert_to_viewers("Lit!")
	addtimer(CALLBACK(src, PROC_REF(reached_end)), 5 SECONDS)
	playsound(cannon, 'sound/items/fuse.ogg', 100)
	SEND_SIGNAL(src, COMSIG_FUSE_LIT)

/obj/item/fuse/proc/extinguished()
	lit = FALSE
	icon_state = initial(icon_state)
	SEND_SIGNAL(src, COMSIG_FUSE_EXTINGUISHED)

/obj/item/fuse/proc/reached_end()
	if(!lit)
		extinguished()
		return

	cannon.fire()

	qdel(src)

/obj/item/fuse/fiber
	name = "fiber fuse"
	icon_state = "fiber_fuse"

/obj/item/fuse/parchment
	name = "parchment fuse"
	icon_state = "parchment_fuse"
	failure_chance = 10

/atom/proc/debug_turn()
	var/enter = input(usr, "How much", "Meow", 180)
	transform = transform.Turn(enter)

#undef SOUND_EXTRA_RANGE_CANNON


/obj/projectile/bullet/reusable/cannonball
	name = "large lead ball"
	desc = "A round lead ball. Complex and still spherical."
	icon = 'icons/guntown.dmi'
	icon_state = "cannonball"
	damage = 9999
	damage_type = BRUTE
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
	armor_penetration = PEN_BSTEEL
	speed = 2

/obj/projectile/bullet/reusable/cannonball/on_hit(atom/target, blocked = FALSE)
	var/turf/explosion_place = get_turf(target)
	if(isindestructiblewall(target))
		explosion_place = get_step(target, get_dir(target, fired_from))
	. = ..()
	if(iscarbon(target))
		var/mob/living/carbon/M = target
		M.gib()
	explosion(explosion_place, devastation_range = 2, heavy_impact_range = 4, light_impact_range = 12, flame_range = 7, smoke = TRUE, soundin = pick('sound/misc/explode/bottlebomb (1).ogg','sound/misc/explode/bottlebomb (2).ogg'))

/obj/item/ammo_casing/caseless/cball
	name = "large cannonball"
	desc = "A round lead ball. Complex and still spherical."
	icon = 'icons/guntown.dmi'
	icon_state = "cannonball"
	projectile_type = /obj/projectile/bullet/reusable/cannonball
	caliber = "cannoball"
	possible_item_intents = list(/datum/intent/use)
	max_integrity = 1
	randomspread = 0
	variance = 0
	force = 10
	grid_width = 96
	grid_height = 96
	w_class = WEIGHT_CLASS_HUGE
	resistance_flags = EXPLOSION_MOVE_PROOF
	throw_range = 1

/obj/item/ammo_casing/caseless/cball/grapeshot
	name = "berryshot"
	desc = "A large pouch of smaller lead balls. Not as complex and not as spherical."
	icon_state = "grapeshot" // NEEDS SPRITE
	dropshrink = 0.5
	projectile_type = /obj/projectile/bullet/fragment


/obj/projectile/bullet/fragment
	name = "smaller lead ball"
	desc = "Haha. You're not able to see this!"
	damage = 25
	damage_type = BRUTE
	woundclass = BCLASS_PIERCE
	range = 30
	jitter = 5
	eyeblur = 3
	stun = 1
	icon = 'icons/guntown.dmi'
	icon_state = "musketball_proj"
	ammo_type = /obj/item/ammo_casing/caseless/cball/grapeshot
	impact_effect_type = /obj/effect/temp_visual/impact_effect
	flag =  "piercing"
	armor_penetration = PEN_BSTEEL
	speed = 0.5
*/