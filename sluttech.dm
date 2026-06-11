/obj/item/clothing/suit/roguetown/shirt/robe/shepherdvest
	name = "shepherd vest"
	desc = "A vest of basic cloth, it's chest bared open to expose what lay underneath."
	icon_state = "shepherdvest"
	item_state = "shepherdvest"
	icon = 'icons/roguetown/clothing/armor.dmi'
	mob_overlay_icon = 'icons/roguetown/clothing/onmob/armor.dmi'
	color = CLOTHING_WHITE
	flags_inv = null
	body_parts_covered = CHEST

/obj/item/clothing/suit/roguetown/shirt/robe/shepherdvest/cropped
	name = "cropped shepherd vest"
	desc = "A vest of basic cloth, it's chest bared open to expose what lay underneath. This one has been cut down."
	icon_state = "croppedshepherdvest"
	item_state = "croppedshepherdvest"

/obj/item/clothing/suit/roguetown/shirt/undershirt/clothvest
	name = "cloth vest"
	desc = "A plain cloth vest, versatile and fashionable."
	icon_state = "clothvest"
	item_state = "clothvest"
	slot_flags = ITEM_SLOT_SHIRT|ITEM_SLOT_ARMOR|ITEM_SLOT_CLOAK

/obj/item/clothing/under/roguetown/trou/leather/beltwrap
	name = "beltwrap"
	desc = "A form-fitting wrap with laces acting as a micro-skirt."
	icon_state = "beltwrap"
	item_state = "beltwrap"
	naledicolor = TRUE
	salvage_result = /obj/item/natural/hide/cured
	flags_inv = null

/obj/item/clothing/suit/roguetown/shirt/desertbra/sexybra
	name = "bra"
	desc = "An exquisite bra crafted from durable cloth. It leaves very little to the imagination."
	icon_state = "bra"
	item_state = "bra"

/datum/loadout_item/desertbra/sexybra
	name = "Bra"
	path = /obj/item/clothing/suit/roguetown/shirt/desertbra/sexybra
	sort_category = "Shirts"

/datum/loadout_item/shepherdvest
	name = "Shepherd Vest"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/shepherdvest
	sort_category = "Shirts"

/datum/loadout_item/shepherdvest/cropped
	name = "Shepherd Vest, Cropped"
	path = /obj/item/clothing/suit/roguetown/shirt/robe/shepherdvest/cropped
	sort_category = "Shirts"

/datum/loadout_item/clothvest
	name = "Cloth Vest"
	path = /obj/item/clothing/suit/roguetown/shirt/undershirt/clothvest
	sort_category = "Shirts"

/datum/loadout_item/beltwrap
	name = "Beltwrap"
	path = /obj/item/clothing/under/roguetown/trou/leather/beltwrap
	sort_category = "Pants"

/datum/loadout_item/suspenders
	name = "Suspenders"
	path = /obj/item/storage/belt/rogue/leather/suspenders
	sort_category = "Accessories"

/datum/loadout_item/grenzelboots
	name = "Grenzelhoft Leather Boots"
	path = /obj/item/clothing/shoes/roguetown/grenzelhoft
	sort_category = "Shoes"

/datum/sprite_accessory/underwear/bra_set
	name = "Bra and Panties"
	icon_state = "bra_set_f"
	underwear_type = /obj/item/undies/bra_set

/datum/sprite_accessory/underwear/bra_set/get_icon_state(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	if(owner.getorganslot(ORGAN_SLOT_BREASTS))
		var/obj/item/organ/breasts/breasts = owner.getorganslot(ORGAN_SLOT_BREASTS)
		var/tag = "bra_set_f"
		if(breasts.breast_size == 0)
			tag = tag + "_0"
		if(breasts.breast_size == 1)
			tag = tag + "_1"
		if(breasts.breast_size == 2)
			tag = tag + "_2"
		if(breasts.breast_size == 3)
			tag = tag + "_3"
		if(breasts.breast_size == 4)
			tag = tag + "_4"
		if(breasts.breast_size == 5)
			tag = tag + "_5"
		return tag
	else
		return "bra_set_f_0"

/datum/sprite_accessory/underwear/thong
	name = "Thong"
	icon_state = "thong"
	underwear_type = /obj/item/undies/thong

/obj/item/undies/bra_set
	name = "bra and panties"
	icon_state = "bikini"
//	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/bra_set

/obj/item/undies/thong
	name = "thong"
	icon_state = "panties"
	sprite_acc = /datum/sprite_accessory/underwear/thong

/datum/supply_pack/rogue/apparel/suspenders
	name = "Suspenders"
	cost = 30
	contains = list(/obj/item/storage/belt/rogue/leather/suspenders)

/datum/supply_pack/rogue/apparel/grenzelhoftboots
	name = "Grenzelhoft Leather Boots"
	cost = 100
	contains = list(/obj/item/clothing/shoes/roguetown/grenzelhoft)

/datum/supply_pack/rogue/apparel/shepherdvest
	name = "Cloth Vest"
	cost = 12
	contains = list(/obj/item/clothing/suit/roguetown/shirt/undershirt/clothvest)

/datum/supply_pack/rogue/apparel/shepherdvest
	name = "Shepherd Vest"
	cost = 20
	contains = list(/obj/item/clothing/suit/roguetown/shirt/robe/shepherdvest)

/datum/supply_pack/rogue/apparel/croppedshepherdvest
	name = "Cropped Shepherd Vest"
	cost = 20
	contains = list(/obj/item/clothing/suit/roguetown/shirt/robe/shepherdvest/cropped)

/datum/supply_pack/rogue/apparel/sexybeltwrap
	name = "Beltwrap"
	cost = 10
	contains = list(/obj/item/clothing/under/roguetown/trou/leather/beltwrap)

/datum/supply_pack/rogue/apparel/sexybra
	name = "Simple Bra"
	cost = 20
	contains = list(/obj/item/clothing/suit/roguetown/shirt/desertbra/sexybra)

/datum/supply_pack/rogue/apparel/desertbra
	name = "Desert Bra"
	cost = 20
	contains = list(/obj/item/clothing/suit/roguetown/shirt/desertbra)

/datum/supply_pack/rogue/drugs/trippyzig
	name = "Trippy Zig"
	cost = 10
	contains = list(/obj/item/clothing/mask/cigarette/rollie/trippy)