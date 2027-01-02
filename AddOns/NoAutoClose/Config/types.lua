--- @meta _

--- @class NumyConfig_ColorSwatchButton: Button, ColorSwatchTemplate

--- @class NumyConfig_ColorControlMixin : SettingsListElementTemplate, SettingsControlMixin
--- @field ColorSwatch NumyConfig_ColorSwatchButton
--- @field data NumyConfig_SettingData

--- @class NumyConfig_InputControlMixin : SettingsListElementTemplate, SettingsControlMixin
--- @field InputBox InputBoxTemplate
--- @field OkayButton Button
--- @field data NumyConfig_SettingData

--- @class NumyConfig_ButtonControlMixin : SettingsListElementTemplate
--- @field Button UIPanelButtonTemplate
--- @field data NumyConfig_ButtonSettingData

--- @class NumyConfig_ButtonSettingData
--- @field name string
--- @field tooltip string
--- @field buttonText string
--- @field OnButtonClick fun(button: Button)

--- @class NumyConfig_MultiButtonControlMixin : SettingsListElementTemplate
--- @field ButtonContainer NumyConfig_MultiButton_ButtonContainer
--- @field data NumyConfig_MultiButtonSettingData

--- @class NumyConfig_MultiButton_ButtonContainer
--- @field buttonPool FramePool<UIPanelButtonTemplate>
--- @field plainButtonPool FramePool<Button>
--- @field dropdownPool FramePool<DropdownButton>

--- @class NumyConfig_MultiButtonSettingData
--- @field name string
--- @field tooltip string
--- @field buttonTexts table<number, NumyConfig_DynamicString|NumyConfig_MultiButtonInfo>
--- @field OnButtonClick fun(button: Button, buttonIndex: number)

--- A button of MakeMultiButton: an icon (atlas or texture) or a text button, with its own tooltip and enabled state
--- @class NumyConfig_MultiButtonInfo
--- @field atlas string?
--- @field texture string?
--- @field text NumyConfig_DynamicString?
--- @field tooltip NumyConfig_DynamicString? # replaces the row's tooltip while hovering this button
--- @field isEnabled (fun(): boolean)? # re-evaluated on every refresh
--- @field dropdown NumyConfig_MultiSelectInfo? # a multi-select dropdown instead of a button
--- @field width number? # dropdown width, 110 by default

--- An icon button at the end of a row
--- @class NumyConfig_RowButtonInfo
--- @field atlas string?
--- @field texture string?
--- @field tooltip NumyConfig_DynamicString?
--- @field isEnabled (fun(): boolean)? # re-evaluated on every refresh
--- @field onClick fun()

--- @class NumyConfig_RowButton: Button
--- @field info NumyConfig_RowButtonInfo

--- @class NumyConfig_KeybindingControlMixin : SettingsListElementTemplate, SettingsControlMixin
--- @field Button KeyBindingFrameBindingButtonTemplate
--- @field ButtonContainer { buttonPool: FramePool<NumyConfig_RowButton> }
--- @field data NumyConfig_SettingData
--- @field listening boolean

--- @class NumyConfig_MultiSelectDropdownMixin : SettingsListElementTemplate, SettingsListElementMixin
--- @field Control SettingsDropdownWithButtonsTemplate
--- @field data NumyConfig_MultiSelectData

--- An option of MakeMultiSelectDropdown: a checkbox with a value, or an action button (onClick) that closes the menu
--- @class NumyConfig_MultiSelectOption
--- @field text string
--- @field value any? # not needed for action buttons
--- @field onClick fun()?

--- @class NumyConfig_MultiSelectData: NumyConfig_MultiSelectInfo
--- @field name string?
--- @field tooltip string?

--- @class NumyConfig_MultiSelectInfo
--- @field getOptions fun(): NumyConfig_MultiSelectOption[]
--- @field isSelected fun(value: any): boolean
--- @field setSelected fun(value: any, selected: boolean)
--- @field getSummaryText fun(): string?

--- @class NumyConfig_List
--- @field getEntries fun(): table[]
--- @field makeRows fun(getEntry: (fun(): table?), index: number, entry: table)
--- @field shownPredicate (fun(): boolean)?
--- @field rowCount number
--- @field anchor SettingsListElementInitializer? # the list's last row, or the row above the list while it has none

--- @class NumyConfig_ListRowEntry
--- @field getEntry fun(): table?
--- @field entry table? # the entry at the last refresh

--- @class NumyConfig_SoundSelectorMixin: SettingsDropdownControlTemplate
--- @field PreviewIcon Button
--- @field Control SettingsDropdownWithButtonsTemplate

--- @class NumyConfig_ExpandSettingData
--- @field name string
--- @field nameGetter fun(): string
--- @field tooltip NumyConfig_DynamicString?
--- @field checkboxTooltip NumyConfig_DynamicString?
--- @field expanded boolean
--- @field setting AddOnSettingMixin?
--- @field refreshDisplay fun()

--- @class NumyConfig_ExpandMixin: EventFrame
--- @field Button NumyConfig_Expand_Button
--- @field Tooltip DefaultTooltipMixin

--- @class NumyConfig_Expand_Button: Button
--- @field Left Texture
--- @field Right Texture
--- @field Text FontString
--- @field Checkbox NumyConfig_Expand_Checkbox

--- @class NumyConfig_Expand_Checkbox: CheckButton, SettingsCheckboxMixin

--- @class NumyConfig_TextMixin: Frame, DefaultTooltipMixin
--- @field Text FontString

--- @class NumyConfig_HeaderMixin: Frame, DefaultTooltipMixin
--- @field Title FontString

--- @class NumyConfig_SoundData: NumyConfig_SettingData
--- @field playSoundCallback fun(sound: string)
--- @field options fun(): NumyConfig_DropDownOptions

--- @class NumyConfig_SettingData
--- @field setting AddOnSettingMixin
--- @field parseValue NumyConfig_InputParser?
--- @field onSubmit fun(text: string)?
--- @field buttons NumyConfig_RowButtonInfo[]? # MakeKeybinding: icon buttons after the key button # MakeSubmitInput: hands over the text and clears the input, instead of storing it
--- @field name string
--- @field options table
--- @field tooltip string

--- @class NumyConfig_SliderOptions: SettingsSliderOptionsMixin
--- @field minValue number
--- @field maxValue number
--- @field steps number

--- A string, or a function returning one; functions are called again whenever the row refreshes, see Config:NotifyChange()
--- @alias NumyConfig_DynamicString string|fun(): string

--- @alias NumyConfig_InputParser fun(text: string): any # nil rejects the input

--- @alias NumyConfig_DropDownOptions table<number, string|{ text: string, label: string?, tooltip: string?, value: any, _actualValue: any? }>

-------------------------------------------------------------
--- @class NumyConfig_AceAddon: AceAddon
local NumyConfig_AceAddon = {}

--- @param name string
--- @param ... string List of libraries to embed into the addon
--- @return NumyConfig_Module
function NumyConfig_AceAddon:NewModule(name, ...) end

--- @return fun(table: table<string, NumyConfig_Module>, index?: string): string, NumyConfig_Module iterator
--- @return table<string, NumyConfig_Module> table # moduleName -> module
function NumyConfig_AceAddon:IterateModules() end

--- @class NumyConfig_Module: AceAddon
--- @field BuildConfig nil|fun(self: NumyConfig_Module, configBuilder: NumyConfigBuilder, db: table) # db = the module's private database
local Module = {};

Module.NewModule = NumyConfig_AceAddon.NewModule;
Module.IterateModules = NumyConfig_AceAddon.IterateModules;

--- @return string # The description of the module. Will be displayed in the options
function Module:GetDescription() end

--- @return string # The short name of the module. Will be used as option header
function Module:GetName() end

--- @return SettingsCategoryMixin category
--- @return SettingsVerticalLayoutMixin layout
function Settings.RegisterVerticalLayoutCategory(name) end

--- @param minValue number? # Minimum value (default: 0)
--- @param maxValue number? # Maximum value (default: 1)
--- @param rate number? # Size between steps; Defaults to 100 steps
--- @return NumyConfig_SliderOptions
function Settings.CreateSliderOptions(minValue, maxValue, rate) end
