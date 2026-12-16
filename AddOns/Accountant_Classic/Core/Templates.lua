-----------------------------------------------------------------------
-- Description: Creates the reusable row templates used by the Accountant Classic UI.
-- This file is used to build the data rows and their text columns for the main frame.
-----------------------------------------------------------------------

---@class ACNamespace
local private = select(2, ...)

-- True when a FontString cannot display its whole text.
-- Note: the columns allow wrapping, so long text may wrap onto a second line that is
-- clipped by the fixed row height; IsTruncated() does not reliably report that case,
-- so the unbounded (single-line) width is checked first.
---@param fontString FontString
---@return boolean
local function isTextTruncated(fontString)
	local canDetect = false
	if fontString.GetUnboundedStringWidth then
		canDetect = true
		if fontString:GetUnboundedStringWidth() > fontString:GetWidth() + 0.5 then
			return true
		end
	end
	if fontString.IsTruncated then
		canDetect = true
		if fontString:IsTruncated() then
			return true
		end
	end
	if fontString.GetNumLines and fontString:GetNumLines() > 1 then
		return true
	end
	-- Unable to detect on this client: always offer the tooltip
	return not canDetect
end

---@param self ACRowColumn
local function column_OnEnter(self)
	if self.fullText then
		-- Character rows: show the full "realm - character" text if it is cut off
		if isTextTruncated(self.Text) then
			GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT")
			-- no wrap: CJK text would otherwise be broken mid-name by the tooltip width limit
			GameTooltip:SetText(self.fullText, 1, 1, 1, 1, false)
			GameTooltip:Show()
		end
		return
	end
	AccountantClassic_LogTypeOnShow(self)
end

---@param parent ACRow
---@param key "Title"|"In"|"Out"
---@param width number
---@param offset number X offset inside the row
---@param font string Font object name
---@param justify "LEFT"|"CENTER"|"RIGHT"
---@return ACRowColumn
local function createRowColumn(parent, key, width, offset, font, justify)
	local button = CreateFrame("Button", parent:GetName()..key, parent) --[[@as ACRowColumn]]
	button:SetSize(width, 19)
	button:EnableMouse(true)
	button:SetPoint("TOPLEFT", parent, "TOPLEFT", offset, 0)
	button.Text = button:CreateFontString(parent:GetName()..key.."_Text", "OVERLAY", font)
	button.Text:SetSize(width, 19)
	button.Text:SetPoint("TOPLEFT", button, "TOPLEFT")
	button.Text:SetJustifyH(justify)
	if button.Text.SetNonSpaceWrap then
		button.Text:SetNonSpaceWrap(true)
	end
	button:SetScript("OnEnter", column_OnEnter)
	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	button:SetScript("OnClick", function(self, btn)
		if btn == "LeftButton" and private.ZoneBreakdown and private.ZoneBreakdown.OnRowColumnClick then
			private.ZoneBreakdown:OnRowColumnClick(self)
		end
	end)
	return button
end

---Adds the Title / In / Out cells to a row frame.
---@param row Frame
---@return ACRow
function AccountantClassic_InitializeRow(row)
	---@cast row ACRow
	row:SetSize(728, 19)
	row.Title 	= createRowColumn(row, "Title", 408, 3, "GameFontNormal", "LEFT")
	row.In 		= createRowColumn(row, "In", 160, 401, "NumberFontNormal", "RIGHT")
	row.Out 	= createRowColumn(row, "Out", 160, 562, "NumberFontNormal", "RIGHT")
	return row
end

---@param parent Frame
---@param name string Global frame name
---@return ACRow
function AccountantClassic_CreateRow(parent, name)
	return AccountantClassic_InitializeRow(CreateFrame("Frame", name, parent))
end

-- Column dividers: the left line of Blizzard's UIFrameMetalVertical texture, drawn over the
-- window background so that each window can use its own column layout.
local DIVIDER_TEXTURE = "Interface\\AddOns\\Accountant_Classic\\Images\\uiframemetalvertical"
local DIVIDER_LEFT, DIVIDER_RIGHT = 10 / 512, 19 / 512 -- 9 px: the line and its shadow
local DIVIDER_WIDTH = 9

---Draws vertical column dividers on parent.
---@param parent Frame
---@param xs number[] Centers of the lines, offset from the left edge of parent
---@param top number Top end of the lines, offset down from the top edge of parent
---@param bottom number Bottom end of the lines, offset down from the top edge of parent
---@return Texture[]
function AccountantClassic_CreateColumnDividers(parent, xs, top, bottom)
	local dividers = {}
	for i, x in ipairs(xs) do
		local line = parent:CreateTexture(nil, "ARTWORK", nil, 1)
		line:SetTexture(DIVIDER_TEXTURE)
		line:SetTexCoord(DIVIDER_LEFT, DIVIDER_RIGHT, 0, 1)
		line:SetWidth(DIVIDER_WIDTH)
		line:SetPoint("TOP", parent, "TOPLEFT", x, -top)
		line:SetPoint("BOTTOM", parent, "TOPLEFT", x, -bottom)
		dividers[i] = line
	end
	return dividers
end

-- Row dividers: 1 px lines in the colour of the lines that used to be part of the window
-- background, so that each window can draw lines that match its own rows.
local ROW_DIVIDER_LEFT, ROW_DIVIDER_RIGHT = 20, 757 -- inside the inner border of the background
local ROW_DIVIDER_R, ROW_DIVIDER_G, ROW_DIVIDER_B = 0.27, 0.26, 0.27

---Draws horizontal row dividers on parent at top, top + step, ... (count lines).
---@param parent Frame
---@param top number First line, offset down from the top edge of parent
---@param step number Distance between two lines
---@param count integer Number of lines
---@return Texture[]
function AccountantClassic_CreateRowDividers(parent, top, step, count)
	local dividers = {}
	for i = 1, count do
		local y = -(top + (i - 1) * step)
		local line = parent:CreateTexture(nil, "ARTWORK", nil, 1)
		line:SetColorTexture(ROW_DIVIDER_R, ROW_DIVIDER_G, ROW_DIVIDER_B, 1)
		line:SetHeight(1)
		line:SetPoint("TOPLEFT", parent, "TOPLEFT", ROW_DIVIDER_LEFT, y)
		line:SetPoint("TOPRIGHT", parent, "TOPLEFT", ROW_DIVIDER_RIGHT, y)
		dividers[i] = line
	end
	return dividers
end
