
MSBTOptions = {}

local L = MikSBT.translations



L.MSBT_MSBT = "Mik's Scrolling Battle Text"
L.TABS = {}
L.CHECKBOXES = {}
L.DROPDOWNS = {}
L.BUTTONS = {}
L.EDITBOXES = {}
L.SLIDERS = {}
L.EVENT_CATEGORIES = {}
L.EVENT_CODES = {}
L.INCOMING_PLAYER_EVENTS = {}
L.INCOMING_PET_EVENTS = {}
L.OUTGOING_PLAYER_EVENTS = {}
L.OUTGOING_PET_EVENTS = {}
L.NOTIFICATION_EVENTS = {}
L.OUTLINES = {}
L.TEXT_ALIGNS = {}
L.ANIMATION_STYLE_DATA = {}




L.MSG_NEW_PROFILE					= "New Profile"
L.MSG_PROFILE_ALREADY_EXISTS		= "Profile already exists."
L.MSG_INVALID_PROFILE_NAME			= "Invalid profile name."
L.MSG_NEW_SCROLL_AREA				= "New Scroll Area"
L.MSG_SCROLL_AREA_ALREADY_EXISTS	= "Scroll area name already exists."
L.MSG_INVALID_SCROLL_AREA_NAME		= "Invalid scroll area name."
L.MSG_ACKNOWLEDGE_TEXT				= "Are you sure you wish to perform this action?"
L.POPUP_CONFIRM_TITLE = "Confirm Action"
L.DAMAGE_COLOR_BLEED = "Bleed"
L.LANGUAGE_CURRENT = "Current game locale: %s (%s)"
L.LANGUAGE_INFO = "MSBT uses your game language. To use another language, " ..
	"change the game language in the Battle.net app, then restart WoW."
L.RESET_BLIZZARD_INFO = "Restore Blizzard's text for damage, periodic damage, " ..
	"and pet damage. This enables Blizzard damage and turns off MSBT. " ..
	"You can change either option in General."
L.MSG_BLIZZARD_TEXT_RESTORED = "Blizzard scrolling combat text restored."
L.AURA_TRACKING_TITLE = "Custom auras appear above. Uncheck to hide."
L.AURA_TRACKING_INPUT = "Aura spell ID or name"
L.AURA_TRACKING_ADD = "Add aura"
L.AURA_TRACKING_HELP = "Add the exact displayed spell name to hide gained and faded notifications for all its ranks, or a spell ID to hide only that ID. Check name spelling. Name exclusions also hide secret aura text and icons when supported; sounds are muted for all secret auras checked this way. ID exclusions require a readable spell ID. Tick the checkbox to show the aura again."
L.AURA_TRACKING_ALL_RANKS = "all ranks"
L.AURA_TRACKING_CHECKBOX = "Show this aura's gained and faded notifications."
L.AURA_TRACKING_REMOVE = "Remove this custom rule and track the aura normally."
L.AURA_TRACKING_UNKNOWN = "Unknown aura"
L.AURA_TRACKING_INVALID = "Enter a valid spell ID or the exact displayed spell name."
L.MSG_NORMAL_PREVIEW_TEXT			= "Normal"
L.MSG_DISPLAY_QUALITY				= "Display alerts for items of this quality."
L.MSG_ITEM_QUALITIES				= "Item qualities"
L.MSG_ITEMS							= "Items"
L.MSG_ITEM_ALREADY_EXISTS			= "Item name already exists."
L.MSG_INVALID_ITEM_NAME				= "Invalid item name."
L.MSG_CLASSIC_DESIGN				= "Classic"
L.MSG_FOREVER_DESIGN				= "Forever"
L.MSG_DESIGN_ASK_RELOAD				= "The game's settings window shows the new design after the interface is reloaded. Reload now?"

L.WINDOW = {
	subtitle = "Options \194\183 %s",
	groupDisplay = "Display", groupEvents = "Events", groupMore = "More",
	incoming = "Incoming", incomingHint = "What others do to you: damage, healing, misses.",
	outgoing = "Outgoing", outgoingHint = "What you do to others: damage, healing, misses.",
	pet = "Pet", petHint = "What your pet does and what is done to it.",
	notifications = "Notifications", notificationsHint = "Buffs, debuffs, power, procs and other notices.",
	changes = "Changes", changesHint = "Every setting changed since login. Undo one or all of them.",
	changesCount = "Changes since login: %d",
	noChanges = "No changes since login.",
	unset = "-",
	cancel = "Cancel", cancelTooltip = "Restore the settings from when the window was opened or last applied, then close.",
	apply = "Apply", applyTooltip = "Keep the changes. Cancel returns to this point from now on.",
	undo = "Undo", undoTooltip = "Restore this setting to its value at login.",
	undoSelectedProfileTooltip = "Select the login profile and restore it if it was deleted.",
	designSwitchPending = "Apply or discard your pending changes before switching options designs.",
	applyAndSwitch = "Apply and switch", discardAndSwitch = "Discard and switch",
	undoAll = "Undo all", undoAllTooltip = "Restore every setting to its value at login.",
	allOn = "All on", allOnTooltip = "Turn on every event on this page.",
	allOff = "All off", allOffTooltip = "Turn off every event on this page.",
	columnOn = "On", columnEvent = "Event", columnPreview = "Preview", columnArea = "Area", columnSound = "Sound",
	color = "Color", sampleName = "Someone", sampleSkill = "Ability",
	sampleItem = "Potion", sampleMoney = "1 Gold 23 Silver",
	headerMelee = "Melee", headerRanged = "Ranged", headerSpells = "Spells", headerHealing = "Healing",
	headerOther = "Other",
	resources = "Resources", resourcesTooltip = "Choose which resources Resource Gains shows.",
	font = "Font", fontTooltip = "Back to the font of this event.",
	scrollAreasHint = "Where the text appears and how it moves. Drag an area on the sketch to move it.",
	onScreen = "Configure on screen", onScreenTooltip = "Hide this window and move the scroll areas on the game screen.",
	resizeTooltip = "Drag to resize the window. Right-click resets the size.",
}

obj = L.WINDOW
obj.fontsColors = "Fonts & Colors"
obj.fontsColorsHint = "Fonts, partial effects and colors that events and scroll areas inherit."
obj.search = "Event search"
obj.searchTooltip = "Type part of an event name to list matching events of every category."
obj.searchHint = "Events of every category whose name contains the search text."
obj.edit = "Edit"
obj.add = "Add"
obj.currentProfile = "Current profile: %s"
obj.noSounds = "No custom sounds yet."
obj.remove = "Remove"
obj.removeTooltip = "Remove this sound from your saved sounds. Until the next reload it can still be chosen and played, here and in other addons, and adding it again replaces it in MSBT."
obj.resetProfile = "Reset Profile"
obj.blizzardOnMe = "Text above me"
obj.blizzardOnTarget = "Text on target"
obj.blizzardIncomingTooltip = "Blizzard's text for what others do to you: damage, healing, misses."
obj.blizzardNotificationsTooltip = "Everything else Blizzard's text shows at your character, such as auras, combat state and gains."
obj.blizzardNumbers = "Numbers"
obj.blizzardNumbersTooltip = "Blizzard's damage and healing numbers over your targets."

L.CUSTOM_FONTS = {
	add = "Add custom font",
	help = "Register an installed font for use in MSBT's font menus.",
	name = "Font name:",
	nameHelp = "The name to display in the font menus. Example: My Font",
	path = "Font path:",
	pathHelp = "Install the font file first. Enter its full game-relative path, " ..
		"such as Interface\\AddOns\\MyFonts\\MyFont.ttf. For files in " ..
		"MikScrollingBattleText\\Fonts, enter only the filename. " ..
		"Newly installed files may require restarting WoW.",
	invalidName = "Enter a font name.",
	duplicateName = "That font name already exists.",
	invalidPath = "Unable to load this font. Check the installed file and path.",
}

L.PROFILE_TRANSFER = {
	exportTitle = "Export Profile", importTitle = "Import Profile",
	export = "Export", import = "Import", close = "Close",
	selectAll = "Select All", name = "2. Name your new profile",
	copy = "Copy (Ctrl+C)",
	exportLabel = "Profile string", importLabel = "1. Paste profile string",
	importAction = "Import Profile",
	pasteHint = "Click here and press Ctrl+V to paste your profile string.",
	exportHelp = "Press Ctrl+C to copy the selected profile string.",
	importHelp = "Paste a profile string, then give it a new name.\n" ..
		"Importing creates and selects the new profile.",
	mediaNote = "Custom font and sound files must be installed separately. " ..
		"Settings and spells may differ between game versions or languages.",
	imported = "Profile imported: %s",
	compatibility = "This profile came from a different game version or " ..
		"language. Check spell settings, triggers, fonts, and sounds.",
	errors = {
		INVALID_NAME = "Enter a profile name (1-64 characters).",
		PROFILE_EXISTS = "That profile already exists. Choose a new name.",
		INVALID_TEXT = "Invalid or damaged profile string. Copy the full export.",
		INVALID_DATA = "The profile contains invalid or unsupported settings.",
		TOO_LARGE = "The profile exceeds the supported transfer size.",
		IN_COMBAT = "Wait until combat ends before importing a profile.",
	},
}



obj = L.TABS
obj["profile"]		= { label="Profile", tooltip="Display options for profile management and profile switching."}
obj["general"]		= { label="General", tooltip="Display general options."}
obj["scrollAreas"]	= { label="Scroll Areas", tooltip="Display options for creating, deleting, and configuring scroll areas.\n\nMouse over the icon buttons for more information."}
obj["events"]		= { label="Events", tooltip="Display options for incoming, outgoing, and notification events.\n\nMouse over the icon buttons for more information."}
obj["sounds"] = {
	label = "Sounds",
	tooltip = "Enable event sounds and add custom sound files.",
}
obj["lootAlerts"]	= { label="Loot Alerts", tooltip="Display options for loot related notifications."}
obj["language"]		= { label="Language", tooltip="Shows the current game locale and how language selection works for MSBT."}
obj["resetBlizzardSCT"] = { label="Reset Blizzard SCT", tooltip="Enable Blizzard damage and turn off MSBT."}



obj = L.CHECKBOXES
obj["enableMSBT"] = {
	label = "Enable Mik's Scrolling Battle Text",
	tooltip = "Enable MSBT and turn off all Blizzard combat text.",
}
obj["enableBlizzardDamage"] = {
	label = "Enable Blizzard Text",
	tooltip = "Enable Blizzard combat text with the category choices below.",
}
obj["disableOutgoing"] = {
	label = "Disable outgoing",
	tooltip = "Hide outgoing damage and healing text for this system.",
}
obj["disableNotifications"] = {
	label = "Disable notifications",
	tooltip = "Hide buffs, combat notices, and other notifications for this system.",
}
obj["disableIncoming"] = {
	label = "Disable incoming",
	tooltip = "Hide incoming damage and healing text for this system.",
}
obj["stickyCrits"]				= { label="Sticky Crits", tooltip="Display crits using the sticky style."}
obj["colorPartialEffects"]		= { label="Color Partial Effects", tooltip="Apply specified colors to partial effects."}
obj["disableDamageSchoolColors"]	= { label="Disable All School Colors", tooltip="Use the configured event colors for damage numbers."}
obj["crushing"]					= { label="Crushing Blows", tooltip="Display the crushing blows trailer."}
obj["glancing"]					= { label="Glancing Hits", tooltip="Display the glancing hits trailer."}
obj["absorb"]					= { label="Partial Absorbs", tooltip="Display partial absorb amounts."}
obj["block"]					= { label="Partial Blocks", tooltip="Display partial block amounts."}
obj["resist"]					= { label="Partial Resists", tooltip="Display partial resist amounts."}
obj["vulnerability"]			= { label="Vulnerability Bonuses", tooltip="Display vulnerabliity bonus amounts."}
obj["overheal"]					= { label="Overheals", tooltip="Display overhealing amounts."}
obj["overkill"]					= { label="Overkills", tooltip="Display overkill amounts."}
obj["colorUnitNames"]			= { label="Color Unit Names", tooltip="Apply specified class colors to unit names."}
obj["colorClassEntry"]			= { tooltip="Enable coloring for this class."}
obj["enableScrollArea"]			= { tooltip="Enable the scroll area."}
obj["mergePetScrollArea"]		= { label="Merge into %s", shortLabel="Merge", tooltip="Show this pet area's events in %s when the pet area is disabled."}
obj["inheritField"]				= { label="Inherit", tooltip="Inherit the field's value. Uncheck to override."}
obj["hideSkillIcons"]			= { label="Hide Icons", tooltip="Do not show icons in this scroll area."}
obj["stickyEvent"]				= { label="Always Sticky", tooltip="Always display the event using the sticky style."}
obj["enableTrigger"]			= { tooltip="Enable the trigger."}
obj["allPowerGains"]			= { label="ALL Power Gains", tooltip="Display all power gains including those that are not reported to the combat log.\n\nWARNING: This option is very spammy and will ignore the power threshold and throttling mechanics.\n\nNOT RECOMMENDED."}
obj["abbreviateSkills"]			= { label="Abbreviate Skills", tooltip="Abbreviates skill names (English only).\n\nThis can be overriden by each event with the %sl event code."}
obj["mergeSwings"]				= { label="Merge Swings", tooltip="Merge regular melee swings that hit within a short time span."}
obj["shortenNumbers"]			= { label="Shorten Numbers", tooltip="Display numbers in an abbreviated format (example: 32765 -> 33k)."}
obj["stackSimilarHits"]			= { label="Stack Similar Hits", tooltip="For repeated hits from the same ability in a short window, append hit/crit counts (example: 3 hits, 1 crit). Single hits stay as amount only."}
obj["groupNumbers"]				= { label="Group By Thousands", tooltip="Display numbers grouped by thousands (example: 32765 -> 32,765)."}
obj["hideSkills"]				= { label="Hide Skills", tooltip="Don't display skill names for incoming and outgoing events.\n\nYou will give up some customization capability at the event level if you choose to use this option since it causes the %s event code to be ignored."}
obj["hideNames"]				= { label="Hide Names", tooltip="Don't display unit names for incoming and outgoing events.\n\nYou will give up some customization capability at the event level if you choose to use this option since it causes the %n event code to be ignored."}
obj["hideFullOverheals"]		= { label="Hide Full Overheals", tooltip="Don't display non periodic heals that have an effective heal amount of zero."}
obj["hideMergeTrailer"]			= { label="Hide Merge Trailer", tooltip="Don't display the trailer that specifies the number of hits and crits at the end of merged events."}
obj["lootedItems"]				= { label="Looted Items", tooltip="Display notifications when items are looted."}
obj["moneyGains"]				= { label="Money Gains", tooltip="Enable money you gain."}
obj["currencyGains"]			= { label="Currency Gains", tooltip="Display notifications for gained currency."}
obj["alwaysShowQuestItems"]		= { label="Always show quest items", tooltip="Always show quest items regardless of quality selections."}
obj["enableIcons"]				= { label="Enable Skill Icons", tooltip="Displays icons for events that have a skill when possible."}
obj["enableNames"]				= { label="Enable Skill Names", tooltip="Display skill names for incoming and outgoing events."}



obj = L.DROPDOWNS
obj["profile"]				= { label="Current Profile:", tooltip="Sets the current profile."}
obj["normalFont"]			= { label="Normal Font:", tooltip="Sets the font that will be used for non-crits."}
obj["critFont"]				= { label="Crit Font:", tooltip="Sets the font that will be used for crits."}
obj["normalOutline"]		= { label="Normal Outline:", tooltip="Sets the outline style that will be used for non-crits."}
obj["critOutline"]			= { label="Crit Outline:", tooltip="Sets the outline style that will be used for crits."}
obj["scrollArea"]			= { label="Scroll Area:", tooltip="Selects the scroll area to configure."}
obj["animationStyle"]		= { label="Animation Style:", tooltip="The animation style for non-sticky animations in the scroll area."}
obj["stickyAnimationStyle"]	= { label="Sticky Style:", tooltip="The animation style for sticky animations in the scroll area."}
obj["direction"]			= { label="Direction:", tooltip="The direction of the animation."}
obj["behavior"]				= { label="Behavior:", tooltip="The behavior of the animation."}
obj["textAlign"]			= { label="Text Align:", tooltip="The alignment of the text for the animation."}
obj["iconAlign"]			= { label="Icon Align:", tooltip="The alignment of skill icons relative to the text."}
obj["eventCategory"]		= { label="Event Category:", tooltip="The category of events to configure."}
obj["outputScrollArea"]		= { label="Output Scroll Area:", tooltip="Selects the scroll area to use for output."}
obj["optionsDesign"]		= { label="Options Design:", tooltip="Selects the options window that /msbt opens."}



obj = L.BUTTONS
obj["copyProfile"]				= { label="Copy Profile", tooltip="Copies the profile to a new profile with the name you specify."}
obj["resetProfile"]				= { label="Reset Profile", tooltip="Resets the profile to the default settings."}
obj["deleteProfile"]			= { label="Delete Profile", tooltip="Deletes the profile."}
obj["resetBlizzardSCT"]		= { label="Reset Blizzard SCT", tooltip="Restore Blizzard scrolling combat text settings and stop MSBT from overriding them."}
obj["reloadDesign"]		= { label="Reload", tooltip="The game's settings window shows the chosen design after the interface is reloaded."}
obj["masterFont"]				= { label="Master Fonts", tooltip="Allows you to setup the master font settings which will be inherited by all scroll areas and events within them, unless overridden."}
obj["partialEffects"]			= { label="Partial Effects", tooltip="Allows you to setup which partial effects will be shown, if they are color coded, and in what color."}
obj["damageColors"]				= { label="Damage Colors", tooltip="Choose colors for damage schools and bleed ticks."}
obj["classColors"]				= { label="Class Colors", tooltip="Allows you to setup whether or not unit names are color coded by their class and what colors to use for each class." }
obj["inputOkay"]				= { label=OKAY, tooltip="Accepts the input."}
obj["inputCancel"]				= { label=CANCEL, tooltip="Cancels the input."}
obj["genericSave"]				= { label=SAVE, tooltip="Saves the changes."}
obj["genericCancel"]			= { label=CANCEL, tooltip="Cancels the changes."}
obj["addScrollArea"]			= { label="Add Scroll Area", tooltip="Add a new scroll area the events and triggers can be assigned to."}
obj["configScrollAreas"]		= { label="Configure Scroll Areas", tooltip="Configure the normal and sticky animation styles, text alignment, scroll width/height, and location of the scroll areas."}
obj["editScrollAreaName"]		= { tooltip="Click to edit the name of the scroll area."}
obj["scrollAreaFontSettings"]	= { tooltip="Click to edit the font settings for the scroll area which will be inherited by all events shown in the scroll area, unless overriden."}
obj["deleteScrollArea"]			= { tooltip="Click to delete the scroll area."}
obj["scrollAreasPreview"]		= { label="Preview", tooltip="Previews the changes."}
obj["toggleAll"]				= { label="Toggle All", tooltip="Toggle the enable state of all events in the selected category."}
obj["moveAll"]					= { label="Move All", tooltip="Moves all of the events in the selected category to the specified scroll area."}
obj["eventFontSettings"]		= { tooltip="Click to edit the font settings for the event."}
obj["eventSettings"]			= { tooltip="Click to edit the event settings such as the output scroll area, output message, sound, etc."}
obj["itemsAllowed"]				= { label="Items Allowed", tooltip="Always show specified items regardless of item quality."}
obj["itemExclusions"]			= { label="Item Exclusions", tooltip="Prevent specified items from being displayed."}
obj["addItem"]					= { label="Add Item", tooltip="Add a new item to the list."}
obj["deleteItem"]				= { tooltip="Click to delete the item."}



obj = L.EDITBOXES
obj["copyProfile"]		= { label="New profile name:", tooltip="Name of the new profile to copy the currently selected one to."}
obj["partialEffect"]	= { tooltip="The trailer that will be appended when the partial effect occurs."}
obj["scrollAreaName"]	= { label="New scroll area name:", tooltip="New name for the scroll area."}
obj["xOffset"]			= { label="X Offset:", tooltip="The X offset of the selected scroll area."}
obj["yOffset"]			= { label="Y Offset:", tooltip="The Y offset of the selected scroll area."}
obj["eventMessage"]		= { label="Output message:", tooltip="The message that will be displayed when the event occurs."}
obj["iconSkill"]		= { label="Icon Skill:", tooltip="The name or spell ID of a skill whose icon will be displayed when the event occurs.\n\nMSBT will automatically try to figure out an appropriate icon if one is not specified.\n\nNOTE: A spell ID must be used in place of a name if the skill is not in the spellbook for the class that is playing when the event occurs. Most online databases such as wowhead can be used to discover it."}
obj["itemName"]			= { label="Item name:", tooltip="The name of the item to add."}



obj = L.SLIDERS
obj.lowHealthThreshold = {
	label = "Low Health Threshold (%)",
	tooltip = "Show the low health alert when health drops below this percentage.",
}
obj.lowManaThreshold = {
	label = "Low Mana Threshold (%)",
	tooltip = "Show the low mana alert when mana drops below this percentage.",
}
obj["animationSpeed"]		= { label="Animation Speed", tooltip="Sets the master animation speed.\n\nEach scroll area may also be configured to have its own independent speed."}
obj["normalFontSize"]		= { label="Normal Size", tooltip="Sets the font size for non-crits."}
obj["normalFontOpacity"]	= { label="Normal Opacity", tooltip="Sets the font opacity for non-crits."}
obj["critFontSize"]			= { label="Crit Font Size", tooltip="Sets the font size for crits."}
obj["critFontOpacity"]		= { label="Crit Opacity", tooltip="Sets the font opacity for crits."}
obj["scrollHeight"]			= { label="Scroll Height", tooltip="The height of the scroll area."}
obj["scrollWidth"]			= { label="Scroll Width", tooltip="The width of the scroll area."}
obj["scrollAnimationSpeed"]	= { label="Animation Speed", tooltip="Sets the animation speed for the scroll area."}
obj["dotThrottleTime"]		= { label="DoT Throttle Time", tooltip="The number of seconds to throttle DoTs."}
obj["hotThrottleTime"]		= { label="HoT Throttle Time", tooltip="The number of seconds to throttle HoTs."}
obj["powerThrottleTime"]	= { label="Power Throttle Time", tooltip="The number of seconds to throttle power changes."}


obj = L.EVENT_CATEGORIES
obj[1] = "Incoming Player"
obj[2] = "Incoming Pet"
obj[3] = "Outgoing Player"
obj[4] = "Outgoing Pet"
obj[5] = "Notification"



obj = L.EVENT_CODES
obj["DAMAGE_TAKEN"]			= "%a - Amount of damage taken.\n"
obj["HEALING_TAKEN"]		= "%a - Amount of healing taken.\n"
obj["DAMAGE_DONE"]			= "%a - Amount of damage done.\n"
obj["HEALING_DONE"]			= "%a - Amount of healing done.\n"
obj["ABSORBED_AMOUNT"]		= "%a - Amount of damage absorbed.\n"
obj["AURA_AMOUNT"]			= "%a - Amount of stacks for the aura.\n"
obj["SHADOW_ORBS_AMOUNT"]	= "%a - Amount of shadow orbs you have.\n"
obj["HONOR_AMOUNT"]			= "%a - Amount of honor.\n"
obj["RESOURCE_AMOUNT"] = "%a - Amount of resource gained.\n"
obj["RESOURCE_NAME"] = "%p - Resource name.\n"
obj["REP_AMOUNT"]			= "%a - Amount of reputation.\n"
obj["ITEM_AMOUNT"]			= "%a - Amount of the item looted.\n"
obj["SKILL_AMOUNT"]			= "%a - Amount of points you have in the skill.\n"
obj["EXPERIENCE_AMOUNT"]	= "%a - Amount of experience you gained.\n"
obj["PARTIAL_AMOUNT"]		= "%a - Amount of the partial effect.\n"
obj["ATTACKER_NAME"]		= "%n - Name of the attacker.\n"
obj["HEALER_NAME"]			= "%n - Name of the healer.\n"
obj["ATTACKED_NAME"]		= "%n - Name of the attacked unit.\n"
obj["HEALED_NAME"]			= "%n - Name of the healed unit.\n"
obj["BUFFED_NAME"]			= "%n - Name of the buffed unit.\n"
obj["UNIT_KILLED"]			= "%n - Name of the unit killed.\n"
obj["SKILL_NAME"]			= "%s - Name of the skill.\n"
obj["SPELL_NAME"]			= "%s - Name of the spell.\n"
obj["DEBUFF_NAME"]			= "%s - Name of the debuff.\n"
obj["BUFF_NAME"]			= "%s - Name of the buff.\n"
obj["ITEM_BUFF_NAME"]		= "%s - Name of the item buff.\n"
obj["ITEM_COOLDOWN_NAME"] = "%e - Name of the item whose cooldown is ready.\n"
obj["EXTRA_ATTACKS"]		= "%s - Name of skill granting the extra attacks.\n"
obj["SKILL_LONG"]			= "%sl - Long form of %s. Used to override abbreviation for the event.\n"
obj["DAMAGE_TYPE_TAKEN"]	= "%t - Type of damage taken.\n"
obj["DAMAGE_TYPE_DONE"]		= "%t - Type of damage done.\n"
obj["ENVIRONMENTAL_DAMAGE"]	= "%e - Name of the source of the damage (falling, drowning, lava, etc...)\n"
obj["FACTION_NAME"]			= "%e - Name of the faction.\n"
obj["EMOTE_TEXT"]			= "%e - The text of the emote.\n"
obj["MONEY_TEXT"]			= "%e - The money gained text.\n"
obj["ITEM_NAME"]			= "%e - The name of the looted item.\n"
obj["TOTAL_ITEMS"]			= "%t - Total number of the looted item in inventory."



obj = L.INCOMING_PLAYER_EVENTS
obj["INCOMING_DAMAGE"]						= { label="Melee Hits", tooltip="Enable incoming melee hits."}
obj["INCOMING_DAMAGE_CRIT"]					= { label="Melee Crits", tooltip="Enable incoming melee crits."}
obj["INCOMING_MISS"]						= { label="Melee Misses", tooltip="Enable incoming melee misses."}
obj["INCOMING_DODGE"]						= { label="Melee Dodges", tooltip="Enable incoming melee dodges."}
obj["INCOMING_PARRY"]						= { label="Melee Parries", tooltip="Enable incoming melee parries."}
obj["INCOMING_BLOCK"]						= { label="Melee Blocks", tooltip="Enable incoming melee blocks."}
obj["INCOMING_DEFLECT"]						= { label="Melee Deflects", tooltip="Enable incoming melee deflects."}
obj["INCOMING_ABSORB"]						= { label="Melee Absorbs", tooltip="Enable absorbed incoming melee damage."}
obj["INCOMING_IMMUNE"]						= { label="Melee Immunes", tooltip="Enable incoming melee damage you are immune to."}
obj["INCOMING_SPELL_DAMAGE"]				= { label="Skill Hits", tooltip="Enable incoming skill hits."}
obj["INCOMING_SPELL_DAMAGE_CRIT"]			= { label="Skill Crits", tooltip="Enable incoming skill crits."}
obj["INCOMING_SPELL_DOT"]					= { label="Skill DoTs", tooltip="Enable incoming skill damage over time."}
obj["INCOMING_SPELL_DOT_CRIT"]				= { label="Skill DoT Crits", tooltip="Enable incoming skill damage over time crits."}
obj["INCOMING_SPELL_DAMAGE_SHIELD"]			= { label="Damage Shield Hits", tooltip="Enable incoming damage done by damage shields."}
obj["INCOMING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="Damage Shield Crits", tooltip="Enable incoming crits done by damage shields."}
obj["INCOMING_SPELL_MISS"]					= { label="Skill Misses", tooltip="Enable incoming skill misses."}
obj["INCOMING_SPELL_DODGE"]					= { label="Skill Dodges", tooltip="Enable incoming skill dodges."}
obj["INCOMING_SPELL_PARRY"]					= { label="Skill Parries", tooltip="Enable incoming skill parries."}
obj["INCOMING_SPELL_BLOCK"]					= { label="Skill Blocks", tooltip="Enable incoming skill blocks."}
obj["INCOMING_SPELL_DEFLECT"]				= { label="Skill Deflects", tooltip="Enable incoming skill deflects."}
obj["INCOMING_SPELL_RESIST"]				= { label="Spell Resists", tooltip="Enable incoming spell resists."}
obj["INCOMING_SPELL_ABSORB"]				= { label="Skill Absorbs", tooltip="Enable absorbed damage from incoming skills."}
obj["INCOMING_SPELL_IMMUNE"]				= { label="Skill Immunes", tooltip="Enable incoming skill damage you are immune to."}
obj["INCOMING_SPELL_REFLECT"]				= { label="Skill Reflects", tooltip="Enable incoming skill damage you reflected."}
obj["INCOMING_SPELL_INTERRUPT"]				= { label="Spell Interrupts", tooltip="Enable incoming spell interrupts."}
obj["INCOMING_HEAL"]						= { label="Incoming Heals", tooltip="Enable incoming heals from other players."}
obj["INCOMING_HEAL_CRIT"]					= { label="Incoming Crit Heals", tooltip="Enable incoming crit heals from other players."}
obj["INCOMING_HOT"]							= { label="Incoming Heals Over Time", tooltip="Enable incoming heals over time from other players."}
obj["INCOMING_HOT_CRIT"]					= { label="Incoming Crit Heals Over Time", tooltip="Enable incoming crit heals over time from other players."}
obj["SELF_HEAL"]							= { label="Self Heals", tooltip="Enable self heals."}
obj["SELF_HEAL_CRIT"]						= { label="Self Crit Heals", tooltip="Enable self crit heals."}
obj["SELF_HOT"]								= { label="Self Heals Over Time", tooltip="Enable self heals over time."}
obj["SELF_HOT_CRIT"]						= { label="Self Crit Heals Over Time", tooltip="Enable self crit heals over time."}
obj["INCOMING_ENVIRONMENTAL"]				= { label="Environmental Damage", tooltip="Enable environmental (falling, drowning, lava, etc...) damage."}

obj = L.INCOMING_PET_EVENTS
obj["PET_INCOMING_DAMAGE"]						= { label="Melee Hits", tooltip="Enable your pet's incoming melee hits."}
obj["PET_INCOMING_DAMAGE_CRIT"]					= { label="Melee Crits", tooltip="Enable your pet's incoming melee crits."}
obj["PET_INCOMING_MISS"]						= { label="Melee Misses", tooltip="Enable your pet's incoming melee misses."}
obj["PET_INCOMING_DODGE"]						= { label="Melee Dodges", tooltip="Enable your pet's incoming melee dodges."}
obj["PET_INCOMING_PARRY"]						= { label="Melee Parries", tooltip="Enable your pet's incoming melee parries."}
obj["PET_INCOMING_BLOCK"]						= { label="Melee Blocks", tooltip="Enable your pet's incoming melee blocks."}
obj["PET_INCOMING_DEFLECT"]						= { label="Melee Deflects", tooltip="Enable your pet's incoming melee deflects."}
obj["PET_INCOMING_ABSORB"]						= { label="Melee Absorbs", tooltip="Enable your pet's absorbed incoming melee damage."}
obj["PET_INCOMING_IMMUNE"]						= { label="Melee Immunes", tooltip="Enable melee damage your is pet immune to."}
obj["PET_INCOMING_SPELL_DAMAGE"]				= { label="Skill Hits", tooltip="Enable your pet's incoming skill hits."}
obj["PET_INCOMING_SPELL_DAMAGE_CRIT"]			= { label="Skill Crits", tooltip="Enable your pet's incoming skill crits."}
obj["PET_INCOMING_SPELL_DOT"]					= { label="Skill DoTs", tooltip="Enable your pet's incoming skill damage over time."}
obj["PET_INCOMING_SPELL_DOT_CRIT"]				= { label="Skill DoT Crits", tooltip="Enable your pet's incoming skill damage over time crits."}
obj["PET_INCOMING_SPELL_DAMAGE_SHIELD"]			= { label="Damage Shield Hits", tooltip="Enable incoming damage done to your pet by damage shields."}
obj["PET_INCOMING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="Damage Shield Crits", tooltip="Enable incoming crits done to your pet by damage shields."}
obj["PET_INCOMING_SPELL_MISS"]					= { label="Skill Misses", tooltip="Enable your pet's incoming skill misses."}
obj["PET_INCOMING_SPELL_DODGE"]					= { label="Skill Dodges", tooltip="Enable your pet's incoming skill dodges."}
obj["PET_INCOMING_SPELL_PARRY"]					= { label="Skill Parries", tooltip="Enable your pet's incoming skill parries."}
obj["PET_INCOMING_SPELL_BLOCK"]					= { label="Skill Blocks", tooltip="Enable your pet's incoming skill blocks."}
obj["PET_INCOMING_SPELL_DEFLECT"]				= { label="Skill Deflects", tooltip="Enable your pet's incoming skill deflects."}
obj["PET_INCOMING_SPELL_RESIST"]				= { label="Spell Resists", tooltip="Enable your pet's incoming spell resists."}
obj["PET_INCOMING_SPELL_ABSORB"]				= { label="Skill Absorbs", tooltip="Enable absorbed damage from your pet's incoming skills."}
obj["PET_INCOMING_SPELL_IMMUNE"]				= { label="Skill Immunes", tooltip="Enable incoming skill damage your pet is immune to."}
obj["PET_INCOMING_HEAL"]						= { label="Heals", tooltip="Enable your pet's incoming heals."}
obj["PET_INCOMING_HEAL_CRIT"]					= { label="Crit Heals", tooltip="Enable your pet's incoming crit heals."}
obj["PET_INCOMING_HOT"]							= { label="Heals Over Time", tooltip="Enable your pet's incoming heals over time."}
obj["PET_INCOMING_HOT_CRIT"]					= { label="Crit Heals Over Time", tooltip="Enable your pet's incoming crit heals over time."}



obj = L.OUTGOING_PLAYER_EVENTS
obj["OUTGOING_DAMAGE"]						= { label="Melee Hits", tooltip="Enable outgoing melee hits."}
obj["OUTGOING_DAMAGE_CRIT"]					= { label="Melee Crits", tooltip="Enable outgoing melee crits."}
obj["OUTGOING_MISS"]						= { label="Melee Misses", tooltip="Enable outgoing melee misses."}
obj["OUTGOING_RANGED_DAMAGE"] = {
	label = "Ranged Hits",
	tooltip = "Enable outgoing ranged auto-attack hits, including wand shots.",
}
obj["OUTGOING_RANGED_DAMAGE_CRIT"] = {
	label = "Ranged Crits",
	tooltip = "Enable outgoing ranged auto-attack crits, including wand shots.",
}
obj["OUTGOING_RANGED_MISS"] = {
	label = "Ranged Misses",
	tooltip = "Enable outgoing ranged auto-attack misses, including wand shots.",
}
obj["OUTGOING_DODGE"]						= { label="Melee Dodges", tooltip="Enable outgoing melee dodges."}
obj["OUTGOING_PARRY"]						= { label="Melee Parries", tooltip="Enable outgoing melee parries."}
obj["OUTGOING_BLOCK"]						= { label="Melee Blocks", tooltip="Enable outgoing melee blocks."}
obj["OUTGOING_DEFLECT"]						= { label="Melee Deflects", tooltip="Enable outgoing melee deflects."}
obj["OUTGOING_ABSORB"]						= { label="Melee Absorbs", tooltip="Enable absorbed outgoing melee damage."}
obj["OUTGOING_IMMUNE"]						= { label="Melee Immunes", tooltip="Enable outgoing melee damage the enemy is immune to."}
obj["OUTGOING_EVADE"]						= { label="Melee Evades", tooltip="Enable outgoing melee evades."}
obj["OUTGOING_SPELL_DAMAGE"]				= { label="Skill Hits", tooltip="Enable outgoing skill hits."}
obj["OUTGOING_SPELL_DAMAGE_CRIT"]			= { label="Skill Crits", tooltip="Enable outgoing skill crits."}
obj["OUTGOING_SPELL_DOT"]					= { label="Skill DoTs", tooltip="Enable outgoing skill damage over time."}
obj["OUTGOING_SPELL_DOT_CRIT"]				= { label="Skill DoT Crits", tooltip="Enable outgoing skill damage over time crits."}
obj["OUTGOING_SPELL_DAMAGE_SHIELD"]			= { label="Damage Shield Hits", tooltip="Enable outgoing damage done by damage shields."}
obj["OUTGOING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="Damage Shield Crits", tooltip="Enable outgoing crits done by damage shields."}
obj["OUTGOING_SPELL_MISS"]					= { label="Skill Misses", tooltip="Enable outgoing skill misses."}
obj["OUTGOING_SPELL_DODGE"]					= { label="Skill Dodges", tooltip="Enable outgoing skill dodges."}
obj["OUTGOING_SPELL_PARRY"]					= { label="Skill Parries", tooltip="Enable outgoing skill parries."}
obj["OUTGOING_SPELL_BLOCK"]					= { label="Skill Blocks", tooltip="Enable outgoing skill blocks."}
obj["OUTGOING_SPELL_DEFLECT"]				= { label="Skill Deflects", tooltip="Enable outgoing skill deflects."}
obj["OUTGOING_SPELL_RESIST"]				= { label="Spell Resists", tooltip="Enable outgoing spell resists."}
obj["OUTGOING_SPELL_ABSORB"]				= { label="Skill Absorbs", tooltip="Enable absorbed damage from outgoing skills."}
obj["OUTGOING_SPELL_IMMUNE"]				= { label="Skill Immunes", tooltip="Enable outgoing skill damage the enemy is immune to."}
obj["OUTGOING_SPELL_REFLECT"]				= { label="Skill Reflects", tooltip="Enable outgoing skill damage reflected back to you."}
obj["OUTGOING_SPELL_INTERRUPT"]				= { label="Spell Interrupts", tooltip="Enable outgoing spell interrupts."}
obj["OUTGOING_SPELL_EVADE"]					= { label="Skill Evades", tooltip="Enable outgoing skill evades."}
obj["OUTGOING_HEAL"]						= { label="Heals", tooltip="Enable outgoing heals."}
obj["OUTGOING_HEAL_CRIT"]					= { label="Crit Heals", tooltip="Enable outgoing crit heals."}
obj["OUTGOING_HOT"]							= { label="Heals Over Time", tooltip="Enable outgoing heals over time."}
obj["OUTGOING_HOT_CRIT"]					= { label="Crit Heals Over Time", tooltip="Enable outgoing crit heals over time."}
obj["OUTGOING_DISPEL"]						= { label="Dispels", tooltip="Enable outgoing dispels."}

obj = L.OUTGOING_PET_EVENTS
obj["PET_OUTGOING_DAMAGE"]						= { label="Melee Hits", tooltip="Enable your pet's outgoing melee hits."}
obj["PET_OUTGOING_DAMAGE_CRIT"]					= { label="Melee Crits", tooltip="Enable your pet's outgoing melee crits."}
obj["PET_OUTGOING_MISS"]						= { label="Melee Misses", tooltip="Enable your pet's outgoing melee misses."}
obj["PET_OUTGOING_DODGE"]						= { label="Melee Dodges", tooltip="Enable your pet's outgoing melee dodges."}
obj["PET_OUTGOING_PARRY"]						= { label="Melee Parries", tooltip="Enable your pet's outgoing melee parries."}
obj["PET_OUTGOING_BLOCK"]						= { label="Melee Blocks", tooltip="Enable your pet's outgoing melee blocks."}
obj["PET_OUTGOING_DEFLECT"]						= { label="Melee Deflects", tooltip="Enable your pet's outgoing melee deflects."}
obj["PET_OUTGOING_ABSORB"]						= { label="Melee Absorbs", tooltip="Enable your pet's absorbed outgoing melee damage."}
obj["PET_OUTGOING_IMMUNE"]						= { label="Melee Immunes", tooltip="Enable your pet's outgoing melee damage the enemy is immune to."}
obj["PET_OUTGOING_EVADE"]						= { label="Melee Evades", tooltip="Enable your pet's outgoing melee evades."}
obj["PET_OUTGOING_SPELL_DAMAGE"]				= { label="Skill Hits", tooltip="Enable your pet's outgoing skill hits."}
obj["PET_OUTGOING_SPELL_DAMAGE_CRIT"]			= { label="Skill Crits", tooltip="Enable your pet's outgoing skill crits."}
obj["PET_OUTGOING_SPELL_DOT"]					= { label="Skill DoTs", tooltip="Enable outgoing skill damage over time."}
obj["PET_OUTGOING_SPELL_DOT_CRIT"]				= { label="Skill DoT Crits", tooltip="Enable outgoing skill damage over time crits."}
obj["PET_OUTGOING_SPELL_DAMAGE_SHIELD"]			= { label="Damage Shield Hits", tooltip="Enable outgoing damage done by your pet's damage shields."}
obj["PET_OUTGOING_SPELL_DAMAGE_SHIELD_CRIT"]	= { label="Damage Shield Crits", tooltip="Enable outgoing crits done by your pet's damage shields."}
obj["PET_OUTGOING_SPELL_MISS"]					= { label="Skill Misses", tooltip="Enable your pet's outgoing skill misses."}
obj["PET_OUTGOING_SPELL_DODGE"]					= { label="Skill Dodges", tooltip="Enable your pet's outgoing skill dodges."}
obj["PET_OUTGOING_SPELL_PARRY"]					= { label="Skill Parries", tooltip="Enable your pet's outgoing ability parries."}
obj["PET_OUTGOING_SPELL_BLOCK"]					= { label="Skill Blocks", tooltip="Enable your pet's outgoing skill blocks."}
obj["PET_OUTGOING_SPELL_DEFLECT"]				= { label="Skill Deflects", tooltip="Enable your pet's outgoing skill deflects."}
obj["PET_OUTGOING_SPELL_RESIST"]				= { label="Spell Resists", tooltip="Enable your pet's outgoing spell resists."}
obj["PET_OUTGOING_SPELL_ABSORB"]				= { label="Skill Absorbs", tooltip="Enable your pet's absorbed damage from outgoing skills."}
obj["PET_OUTGOING_SPELL_IMMUNE"]				= { label="Skill Immunes", tooltip="Enable your pet's outgoing skill damage the enemy is immune to."}
obj["PET_OUTGOING_SPELL_EVADE"]					= { label="Skill Evades", tooltip="Enable your pet's outgoing skill evades."}
obj["PET_OUTGOING_HEAL"]						= { label="Heals", tooltip="Enable your pet's outgoing heals."}
obj["PET_OUTGOING_HEAL_CRIT"]					= { label="Crit Heals", tooltip="Enable your pet's outgoing crit heals."}
obj["PET_OUTGOING_HOT"]							= { label="Heals Over Time", tooltip="Enable your pet's outgoing heals over time."}
obj["PET_OUTGOING_HOT_CRIT"]					= { label="Crit Heals Over Time", tooltip="Enable your pet's outgoing crit heals over time."}
obj["PET_OUTGOING_DISPEL"]						= { label="Dispels", tooltip="Enable your pet's outgoing dispels."}



obj = L.NOTIFICATION_EVENTS
obj["NOTIFICATION_DEBUFF"]				= { label="Debuffs", tooltip="Enable debuffs you are afflicted by."}
obj["NOTIFICATION_DEBUFF_STACK"]		= { label="Debuff Stacks", tooltip="Enable debuff stacks you are afflicted by."}
obj["NOTIFICATION_BUFF"]				= { label="Buffs", tooltip="Enable buffs you receive."}
obj["NOTIFICATION_BUFF_STACK"]			= { label="Buff Stacks", tooltip="Enable buff stacks you receive."}
obj["NOTIFICATION_ITEM_BUFF"]			= { label="Item Buffs", tooltip="Enable buffs your items receive."}
obj["NOTIFICATION_DEBUFF_FADE"]			= { label="Debuff Fades", tooltip="Enable debuffs that have faded from you."}
obj["NOTIFICATION_BUFF_FADE"]			= { label="Buff Fades", tooltip="Enable buffs that have faded from you."}
obj["NOTIFICATION_ITEM_BUFF_FADE"]		= { label="Item Buff Fades", tooltip="Enable item buffs that have faded from you."}
obj["NOTIFICATION_ITEM_COOLDOWN"] = { label="Item Ready", tooltip="Notify when a used trinket or potion cooldown finishes."}
obj["NOTIFICATION_ABILITY_READY"] = {
	label = "Ability Ready",
	tooltip = "Notify when a player ability's cooldown finishes.",
}
obj["NOTIFICATION_COMBAT_ENTER"]		= { label="Enter Combat", tooltip="Enable when you have entered combat."}
obj["NOTIFICATION_COMBAT_LEAVE"]		= { label="Leave Combat", tooltip="Enable when you have left combat."}
obj["NOTIFICATION_HONOR_GAIN"]			= { label="Honor Gains", tooltip="Enable when you gain honor."}
obj["NOTIFICATION_RESOURCE_GAIN"] = {
	label = "Resource Gains",
	tooltip = "Show resource gains reported by abilities and effects.",
}
L.RESOURCE_CHECKBOX_TITLE = "Resources"
L.RESOURCE_SOUND_DEFAULT = "Use default sound"
L.RESOURCE_SOUND_EDIT_DEFAULT = "Default Sound"
L.RESOURCE_SOUND_EDIT_HELP = "Edit the sound for this resource."
L.RESOURCE_SOUND_MINIMUM = "Minimum combo points"
L.RESOURCE_SOUND_MINIMUM_HELP = "Play the sound once when you reach this total. Enter 1 to 99. A selected sound defaults to 5 when this field is blank."
L.RESOURCE_CHECKBOX_HELP = "Show gains for this resource when used by your class, specialization, or form."
L.RESOURCE_CHECKBOX_SOUND = "Resource sounds are muted when a hidden resource type needs filtering."
L.RESOURCE_COMBO_POINT = "Combo Point"
obj["NOTIFICATION_REP_GAIN"]			= { label="Reputation Gains", tooltip="Enable when you gain reputation."}
obj["NOTIFICATION_REP_LOSS"]			= { label="Reputation Losses", tooltip="Enable when you lose reputation."}
obj["NOTIFICATION_SKILL_GAIN"]			= { label="Skill Gains", tooltip="Enable when you gain skill points."}
obj["NOTIFICATION_EXPERIENCE_GAIN"]		= { label="Experience Gains", tooltip="Enable when you gain experience points."}
obj["NOTIFICATION_PC_KILLING_BLOW"]		= { label="Player Killing Blows", tooltip="Enable when you get a killing blow against a hostile player."}
obj["NOTIFICATION_NPC_KILLING_BLOW"]	= { label="NPC Killing Blows", tooltip="Enable NPC killing blows and kills whose victim type is unknown."}
obj["NOTIFICATION_EXTRA_ATTACK"]		= { label="Extra Attacks", tooltip="Enable when you gain extra attacks such as windfury, thrash, sword spec, etc."}
obj["NOTIFICATION_PROC"] = { label="Ability Procs", tooltip="Show highlighted ability procs." }
obj["NOTIFICATION_REACTIVE"] = { label="Reactive Abilities", tooltip="Show abilities becoming available in combat." }
obj["NOTIFICATION_CROWD_CONTROL"] = { label="Crowd Control", tooltip="Show crowd control and interrupted control effects." }
obj["NOTIFICATION_ENEMY_BUFF"]			= { label="Enemy Buff Gains", tooltip="Enable buffs your currently targeted enemy gains."}
obj["NOTIFICATION_MONSTER_EMOTE"]		= { label="Monster Emotes", tooltip="Enable emotes by the currently targeted monster."}



obj = L.OUTLINES
obj[1] = "None"
obj[2] = "Thin"
obj[3] = "Thick"
obj[4] = "Monochrome"
obj[5] = "Monochrome + Thin"
obj[6] = "Monochrome + Thick"

obj = L.TEXT_ALIGNS
obj[1] = "Left"
obj[2] = "Center"
obj[3] = "Right"






obj = L.ANIMATION_STYLE_DATA
obj["Angled"]		= "Angled"
obj["Horizontal"]	= "Horizontal"
obj["Parabola"]		= "Parabola"
obj["Straight"]		= "Straight"
obj["Static"]		= "Static"
obj["Pow"]			= "Pow"

obj["Alternate"]	= "Alternate"
obj["Left"]			= "Left"
obj["Right"]		= "Right"
obj["Up"]			= "Up"
obj["Down"]			= "Down"

obj["AngleUp"]			= "Angle Upwards"
obj["AngleDown"]		= "Angle Downwards"
obj["GrowUp"]			= "Grow Upwards"
obj["GrowDown"]			= "Grow Downwards"
obj["CurvedLeft"]		= "Curved Left"
obj["CurvedRight"]		= "Curved Right"
obj["Jiggle"]			= "Jiggle"
obj["Normal"]			= "Normal"

L.MSG_SOUND_PLAYBACK_FAILED = "Sound could not be played. Check the file path and restart WoW after adding new sound files."
L.MSG_INVALID_CUSTOM_SOUND_NAME		= "Invalid sound name."
L.MSG_SOUND_NAME_ALREADY_EXISTS		= "Sound name already exists."
L.MSG_INVALID_SOUND_FILE			= "Sound must be an .mp3 or .ogg file."
L.CHECKBOXES["enableSounds"] = { label="Enable Sounds", tooltip="Play custom sounds assigned to displayed events."}
L.CHECKBOXES["lowHealthSound"] = {
	label = "Low Health Sound",
	tooltip = "Play the low-health warning sound, at most once every 10 seconds. " ..
		"The text warning remains visible when this is unchecked.",
}
L.CHECKBOXES["lowManaSound"] = {
	label = "Low Mana Sound",
	tooltip = "Play the low-mana warning sound, at most once every 10 seconds. " ..
		"The text warning remains visible when this is unchecked.",
}
L.DROPDOWNS["sound"]				= { label="Sound:", tooltip="Selects the sound to play when the event occurs."}
L.BUTTONS["addCustomSound"]			= { label="Add Sound", tooltip="Adds a custom sound to the list of available sounds.\n\nWARNING: The sound file must exist in the target location *BEFORE* WoW was started.\n\nIt is highly recommended to place the file in the MikScrollingBattleText\\Sounds directory to avoid issues."}
L.BUTTONS["customSound"]				= { tooltip="Click to enter a custom sound file." }
L.BUTTONS["playSound"]				= { label="Play", tooltip="Click to play the selected sound."}
L.EDITBOXES["customSoundName"]	= { label="Sound name:", tooltip="The name used to identify the sound.\n\nExample: My Sound"}
L.EDITBOXES["customSoundPath"]	= { label="Sound path:", tooltip="Keep custom sounds in a personal folder outside MikScrollingBattleText to protect them from MSBT updates.\n\nEnter a path relative to your WoW folder, such as Interface\\AddOns\\MySounds\\bell.ogg"}
L.EDITBOXES["soundFile"]		= { label="Sound filename:", tooltip="The name of the sound file to play when the event occurs."}
