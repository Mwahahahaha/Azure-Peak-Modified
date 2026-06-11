GLOBAL_LIST_INIT(tank_aggro, list(
	"You cannot break me.",
	"Hit harder. I dare you.",
	"Is that all?",
	"I am a wall.",
	"Your blows mean nothing.",
	"Come. Shatter yourself upon me.",
	"I have endured worse.",
	"You will tire before I fall.",
))

/mob/living/carbon/human/species/human/northern/outlaw_tank
	ai_controller = /datum/ai_controller/human_npc
	faction = list(FACTION_DUNDEAD)
	ambushable = FALSE
	dodgetime = 40
	d_intent = INTENT_PARRY
	threat_point = THREAT_ELITE

/mob/living/carbon/human/species/human/northern/outlaw_tank/Initialize()
	. = ..()
	if(prob(90))
		set_species(pick(/datum/species/human/northern, /datum/species/halforc))
	else
		var/species = list(
			/datum/species/human/northern,
			/datum/species/dwarf/mountain,
			/datum/species/elf/dark,
			/datum/species/elf/wood,
			/datum/species/goblinp,
			/datum/species/aasimar,
			/datum/species/human/halfelf,
			/datum/species/halforc,
			/datum/species/dwarf/gnome,
			/datum/species/elf/sun,
			/datum/species/gnoll,
			/datum/species/ooze,
			/datum/species/orc,
			/datum/species/lizardfolk,
			/datum/species/kobold,
			/datum/species/tieberian
		)
		set_species(pick(species))
	gender = pick(MALE, FEMALE)
	addtimer(CALLBACK(src, PROC_REF(after_creation)), 1 SECONDS)

/mob/living/carbon/human/species/human/northern/outlaw_tank/after_creation()
	..()
	AddComponent(/datum/component/ai_aggro_system)
	SEND_SIGNAL(src, COMSIG_MOB_MODIFY_AGGRO_LINES, GLOB.tank_aggro, TRUE)
	name += pick(" the Bulwark", " the Immovable", " the Shieldwall", " the Ironclad", " the Unbreakable")
	real_name = name
	job = "Outlaw"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_HEAVYARMOR, TRAIT_GENERIC)
	equipOutfit(new /datum/outfit/job/roguetown/npc/mini_boss/tank)
	for(var/obj/item/equipped_item in get_equipped_items() + held_items)
		equipped_item.AddComponent(/datum/component/item_on_drop/dust)
	for(var/obj/item/held_item in held_items)
		ADD_TRAIT(held_item, TRAIT_NODROP, TRAIT_GENERIC)
	if(gender == MALE)
		var/obj/item/organ/penis/penis = new /obj/item/organ/penis
		var/obj/item/organ/testicles/testicles = new /obj/item/organ/testicles
		var/datum/sprite_accessory/penis/penis_type = SPRITE_ACCESSORY(penis.accessory_type)
		var/datum/sprite_accessory/testicles/testicles_type = SPRITE_ACCESSORY(testicles.accessory_type)
		penis.penis_size = pick(1,3)
		testicles.ball_size = pick(1,3)
		penis.accessory_colors = penis_type.get_default_colors(color_key_source_list_from_carbon(src))
		testicles.accessory_colors = testicles_type.get_default_colors(color_key_source_list_from_carbon(src))
		penis.Insert(src)
		testicles.Insert(src)
	else
		var/obj/item/organ/vagina/vagina = new /obj/item/organ/vagina
		var/obj/item/organ/breasts/breasts = new /obj/item/organ/breasts
		var/datum/sprite_accessory/breasts/breasts_type = SPRITE_ACCESSORY(breasts.accessory_type)
		breasts.breast_size = pick(0,5)
		breasts.accessory_colors = breasts_type.get_default_colors(color_key_source_list_from_carbon(src))
		vagina.Insert(src)
		breasts.Insert(src)
	var/obj/item/organ/eyes/organ_eyes = getorgan(/obj/item/organ/eyes)
	if(organ_eyes)
		organ_eyes.eye_color = pick("#336699", "#27becc", "#35cc27", "#000000")
		organ_eyes.accessory_colors = organ_eyes.eye_color + organ_eyes.eye_color
	update_hair()
	update_body()
	def_intent_change(INTENT_PARRY)
	AddComponent(/datum/component/npc_death_line)

/mob/living/carbon/human/species/human/northern/outlaw_tank/death(gibbed, nocutscene = FALSE)
	. = ..()
	if(!gibbed)
		dust(FALSE, FALSE, TRUE)

/datum/outfit/job/roguetown/npc/mini_boss/tank/pre_equip(mob/living/carbon/human/H)
	..()
	H.STASTR = 15
	H.STASPD = 10
	H.STACON = 15
	H.STAWIL = 14
	H.STAPER = 12
	H.STAINT = 12
	H.STALUC = 10
	shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/iron
	armor = /obj/item/clothing/suit/roguetown/armor/plate/cuirass/iron
	pants = /obj/item/clothing/under/roguetown/chainlegs/iron
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor/iron
	gloves = /obj/item/clothing/gloves/roguetown/chain/iron
	head = /obj/item/clothing/head/roguetown/helmet/heavy/knight/iron
	neck = /obj/item/clothing/neck/roguetown/bevor/iron
	wrists = /obj/item/clothing/wrists/roguetown/bracers/iron
	mask = /obj/item/clothing/mask/rogue/facemask/steel
	r_hand = /obj/item/rogueweapon/mace/steel
	l_hand = /obj/item/rogueweapon/shield/tower
	H.adjust_skillrank(/datum/skill/combat/maces, 4, TRUE)
	H.adjust_skillrank(/datum/skill/combat/shields, 5, TRUE)
	H.adjust_skillrank(/datum/skill/combat/wrestling, 3, TRUE)
	H.adjust_skillrank(/datum/skill/combat/unarmed, 3, TRUE)
