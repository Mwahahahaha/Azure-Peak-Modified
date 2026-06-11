// randomise_appearance_prefs() and randomize_human_appearance() proc flags
#define RANDOMIZE_GENDER (1<<0)
#define RANDOMIZE_SPECIES (1<<1)
#define RANDOMIZE_VOICETYPE (1<<2)
#define RANDOMIZE_NAME (1<<3)
#define RANDOMIZE_AGE (1<<4)
#define RANDOMIZE_UNDERWEAR (1<<5)
#define RANDOMIZE_HAIRSTYLE (1<<6)
#define RANDOMIZE_FACIAL_HAIRSTYLE (1<<7)
#define RANDOMIZE_HAIR_COLOR (1<<8)
#define RANDOMIZE_FACIAL_HAIR_COLOR (1<<9)
#define RANDOMIZE_SKIN_TONE (1<<10)
#define RANDOMIZE_EYE_COLOR (1<<11)
#define RANDOMIZE_FEATURES (1<<12)

#define RANDOMIZE_HAIR_FEATURES (RANDOMIZE_HAIRSTYLE | RANDOMIZE_FACIAL_HAIRSTYLE)
#define RANDOMIZE_HAIR_COLORS (RANDOMIZE_HAIR_COLOR | RANDOMIZE_HAIR_COLORS)
#define RANDOMIZE_HAIR_ALL (RANDOMIZE_HAIR_FEATURES | RANDOMIZE_HAIR_COLORS)

/mob/living/carbon/human/proc/randomize_human_appearance(randomise_flags = ALL, include_donator = TRUE)
	if(!dna)
		return

	if(randomise_flags & RANDOMIZE_SPECIES)
		var/rando_race = GLOB.species_list[pick(GLOB.roundstart_species)]
		set_species(rando_race, FALSE)

	var/datum/species/species = dna.species

	if(NOEYESPRITES in species?.species_traits)
		randomise_flags &= ~RANDOMIZE_EYE_COLOR

	if(randomise_flags & RANDOMIZE_GENDER)
		gender = species.sexes ? pick(MALE, FEMALE) : PLURAL

	if(randomise_flags & RANDOMIZE_AGE)
		age = pick(species.possible_ages)

	if(randomise_flags & RANDOMIZE_NAME)
		real_name = species.random_name(gender, TRUE)

	if(randomise_flags & RANDOMIZE_UNDERWEAR)
		underwear = species.random_underwear(gender)

	if(randomise_flags & RANDOMIZE_SKIN_TONE)
		var/list/skin_list = species.get_skin_list()
		skin_tone = pick_assoc(skin_list)

	if(randomise_flags & RANDOMIZE_EYE_COLOR)
		set_eye_color(random_eye_color(TRUE))