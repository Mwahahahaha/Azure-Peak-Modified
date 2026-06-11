GLOBAL_LIST_INIT(bum_quotes, world.file2list("strings/rt/bumlines.txt"))
GLOBAL_LIST_INIT(bum_aggro, world.file2list("strings/rt/bumaggrolines.txt"))

/mob/living/carbon/human/species/human/northern/bum
	ai_controller = /datum/ai_controller/human_npc
	d_intent = INTENT_PARRY
	faction = list(FACTION_BUMS, FACTION_STATION)
	ambushable = FALSE
	dodgetime = 30

/mob/living/carbon/human/species/human/northern/bum/ambush



/mob/living/carbon/human/species/human/northern/bum/Initialize()
	. = ..()
	if(prob(35))
		set_species(/datum/species/human/northern)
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

/mob/living/carbon/human/species/human/northern/bum/after_creation()
	..()
	AddComponent(/datum/component/ai_aggro_system)
	SEND_SIGNAL(src, COMSIG_MOB_MODIFY_AGGRO_LINES, GLOB.bum_aggro, TRUE)
	job = "Beggar"
	ADD_TRAIT(src, TRAIT_NOMOOD, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_NOHUNGER, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_LEECHIMMUNE, INNATE_TRAIT)
	ADD_TRAIT(src, TRAIT_BREADY, TRAIT_GENERIC)
	equipOutfit(new /datum/outfit/job/roguetown/vagabond)
	STACON = 4
	STAWIL = 4
	STAINT = 6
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
	set_hair_color(pick("4f4f4f", "61310f", "faf6b9"))
	set_facial_hair_color(get_hair_color())
	update_body()

