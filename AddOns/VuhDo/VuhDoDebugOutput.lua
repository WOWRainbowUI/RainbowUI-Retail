local _;

local min = math.min;
local max = math.max;
local floor = math.floor;
local ceil = math.ceil;
local pairs = pairs;
local ipairs = ipairs;
local select = select;
local type = type;
local unpack = unpack;
local tostring = tostring;
local xpcall = xpcall;
local geterrorhandler = geterrorhandler;
local debugstack = debugstack;
local format = string.format;
local gsub = string.gsub;
local tinsert = table.insert;
local tconcat = table.concat;
local twipe = table.wipe;

local InCombatLockdown = InCombatLockdown;
local issecretvalue = issecretvalue;
local CreateFrame = CreateFrame;
local GetCursorPosition = GetCursorPosition;

local VUHDO_DEBUG_OUTPUT_SECRET_MARKER = "<secret value>";
local VUHDO_DEBUG_OUTPUT_SECRET_MAX_ENTRIES = 2000;
local VUHDO_DEBUG_OUTPUT_SECRET_ROW_HEIGHT = 12;
local VUHDO_DEBUG_OUTPUT_SECRET_CHAR_WIDTH = 6;
local VUHDO_DEBUG_OUTPUT_SECRET_ITEM_MAX_SHARE = 0.45;
local VUHDO_DEBUG_OUTPUT_SECRET_FIELD_LABEL_MAX_CHARS = 24;
local VUHDO_DEBUG_OUTPUT_SECRET_UNIT_VALUE_MAX_CHARS = 12;
local VUHDO_DEBUG_OUTPUT_SECRET_VALUE_SPEC_CHARS = 6;
local VUHDO_DEBUG_OUTPUT_SECRET_MIN_BLOCK_UNITS = 2;
local VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP = 6;
local VUHDO_DEBUG_OUTPUT_SECRET_MIN_ROWS = 3;
local VUHDO_DEBUG_OUTPUT_SECRET_PANE_DEFAULT_SHARE = 0.3;
local VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET = 44;
local VUHDO_DEBUG_OUTPUT_SECRET_HEADER_HEIGHT = 16;
local VUHDO_DEBUG_OUTPUT_COLOR_SECTION = "|cffFFA500";
local VUHDO_DEBUG_OUTPUT_COLOR_ITEM = "|cffB0E0E6";
local VUHDO_DEBUG_OUTPUT_COLOR_FIELD = "|cff98FB98";
local VUHDO_DEBUG_OUTPUT_DIVIDER_HEIGHT = 8;
local VUHDO_DEBUG_OUTPUT_TEXT_TOP_INSET = 40;
local VUHDO_DEBUG_OUTPUT_TEXT_BOTTOM_INSET = 50;
local VUHDO_DEBUG_OUTPUT_SIDE_INSET = 12;
local VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET = 32;
local VUHDO_DEBUG_OUTPUT_MIN_TEXT_HEIGHT = 80;
local VUHDO_DEBUG_OUTPUT_TEXT_CHILD_HEIGHT = 400;
local VUHDO_DEBUG_OUTPUT_DEFAULT_WIDTH = 1000;
local VUHDO_DEBUG_OUTPUT_DEFAULT_HEIGHT = 720;
local VUHDO_DEBUG_OUTPUT_MIN_WIDTH = 600;
local VUHDO_DEBUG_OUTPUT_MIN_HEIGHT = 400;
local VUHDO_DEBUG_OUTPUT_MAX_SCREEN_SHARE = 0.9;
local VUHDO_DEBUG_OUTPUT_GRIP_SIZE = 16;
local VUHDO_DEBUG_OUTPUT_GRIP_INSET = 4;

local sDebugOutputFrame;
local sDebugOutputTextScrollFrame;
local sDebugOutputTextScrollChild;
local sDebugOutputEditBox;
local sDebugOutputSelectAllButton;
local sDebugOutputTitle;
local sDebugOutputLines = { };

local sDebugOutputDivider;
local sDebugOutputSecretHeader;
local sDebugOutputSecretPane;
local sDebugOutputSecretScrollBar;
local sDebugOutputSecretRowPool = { };
local sDebugOutputSecretFirstRowIndex = 1;
local sDebugOutputSecretPageRowCount = 1;
local sDebugOutputSecretRowWidth = 0;
local sDebugOutputSecretEntries = { };
local sDebugOutputSecretEntryCount = 0;
local sDebugOutputSecretOverflowCount = 0;
local sDebugOutputSecretRowFirstToken = { };
local sDebugOutputSecretRowLastToken = { };
local sDebugOutputSecretRowCount = 0;
local sDebugOutputSecretTokenEntryIndexes = { };
local sDebugOutputSecretTokenIsItem = { };
local sDebugOutputSecretTokenBlocks = { };
local sDebugOutputSecretTokenFirstUnits = { };
local sDebugOutputSecretTokenSpans = { };
local sDebugOutputSecretTokenCount = 0;
local sDebugOutputSecretBlockWidth = 0;
local sDebugOutputSecretItemWidth = 0;
local sDebugOutputSecretFieldLabelWidth = 0;
local sDebugOutputSecretUnitWidth = 0;
local sDebugOutputSecretBlocksPerRow = 1;
local sDebugOutputSecretUnitsPerBlock = 1;
local sDebugOutputSecretPaneHeight = 0;
local sDebugOutputSecretLastGroup;
local sDebugOutputIsCapturing = false;



do
	--
	local tRegion;
	local function VUHDO_createDebugOutputSecretRegion()

		tRegion = sDebugOutputSecretPane:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall");

		tRegion:SetJustifyH("LEFT");
		tRegion:SetWordWrap(false);
		tRegion:Hide();

		return tRegion;

	end



	--
	local tRow;
	local function VUHDO_createDebugOutputSecretRow()

		tRow = {
			["item"] = VUHDO_createDebugOutputSecretRegion(),
			["heading"] = VUHDO_createDebugOutputSecretRegion(),
			["cells"] = { },
		};

		return tRow;

	end



	--
	local tCell;
	local function VUHDO_createDebugOutputSecretCell()

		tCell = {
			["label"] = VUHDO_createDebugOutputSecretRegion(),
			["value"] = VUHDO_createDebugOutputSecretRegion(),
			["yes"] = VUHDO_createDebugOutputSecretRegion(),
			["no"] = VUHDO_createDebugOutputSecretRegion(),
		};

		tCell["yes"]:SetText("yes");
		tCell["no"]:SetText("no");

		return tCell;

	end



	--
	local function VUHDO_hideDebugOutputSecretRow(aRow)

		aRow["item"]:Hide();
		aRow["heading"]:Hide();

		for _, tCell in ipairs(aRow["cells"]) do
			for _, tRegion in pairs(tCell) do
				tRegion:Hide();
			end
		end

		return;

	end



	--
	local function VUHDO_placeDebugOutputSecretRegion(aRegion, anX, aY, aWidth)

		aRegion:ClearAllPoints();
		aRegion:SetPoint("TOPLEFT", sDebugOutputSecretPane, "TOPLEFT", anX, aY);
		aRegion:SetWidth(aWidth);
		aRegion:Show();

		return;

	end



	--
	local tValueRegion;
	local function VUHDO_fillDebugOutputSecretCell(aCell, anEntry, anX, aY, aLabelWidth, aValueWidth)

		aCell["label"]:SetText(format("%s%s|r", VUHDO_DEBUG_OUTPUT_COLOR_FIELD, anEntry["field"]));
		VUHDO_placeDebugOutputSecretRegion(aCell["label"], anX, aY, aLabelWidth);

		if anEntry["isBoolean"] then
			aCell["yes"]:SetAlphaFromBoolean(anEntry[1], 1, 0);
			aCell["no"]:SetAlphaFromBoolean(anEntry[1], 0, 1);
			VUHDO_placeDebugOutputSecretRegion(aCell["yes"], anX + aLabelWidth + VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP, aY, aValueWidth);
			VUHDO_placeDebugOutputSecretRegion(aCell["no"], anX + aLabelWidth + VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP, aY, aValueWidth);

			return;
		end

		tValueRegion = aCell["value"];

		if anEntry["opaqueType"] then
			tValueRegion:SetText(format("(secret %s)", anEntry["opaqueType"]));
		else
			tValueRegion:SetFormattedText(anEntry["format"], unpack(anEntry, 1, anEntry["valueCount"]));
		end

		VUHDO_placeDebugOutputSecretRegion(tValueRegion, anX + aLabelWidth + VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP, aY, aValueWidth);

		return;

	end



	--
	local tFirstEntry;
	local tEntry;
	local tBlockX;
	local tCellIndex;
	local tCell;
	local function VUHDO_fillDebugOutputSecretRow(aRow, aFirstTokenIndex, aLastTokenIndex, aY, aRowWidth)

		VUHDO_hideDebugOutputSecretRow(aRow);

		tFirstEntry = sDebugOutputSecretEntries[sDebugOutputSecretTokenEntryIndexes[aFirstTokenIndex]];

		if tFirstEntry["text"] then
			aRow["heading"]:SetText(tFirstEntry["text"]);
			VUHDO_placeDebugOutputSecretRegion(aRow["heading"], 0, aY, aRowWidth);

			return;
		end

		for tTokenIndex = aFirstTokenIndex, aLastTokenIndex do
			tCellIndex = tTokenIndex - aFirstTokenIndex + 1;
			tCell = aRow["cells"][tCellIndex];

			if not tCell then
				tCell = VUHDO_createDebugOutputSecretCell();
				aRow["cells"][tCellIndex] = tCell;
			end

			tEntry = sDebugOutputSecretEntries[sDebugOutputSecretTokenEntryIndexes[tTokenIndex]];
			tBlockX = (sDebugOutputSecretTokenBlocks[tTokenIndex] - 1) * sDebugOutputSecretBlockWidth;

			if sDebugOutputSecretTokenIsItem[tTokenIndex] then
				tCell["label"]:SetText(format("%s%s|r", VUHDO_DEBUG_OUTPUT_COLOR_ITEM, (gsub(tEntry["item"], "|", "||"))));
				VUHDO_placeDebugOutputSecretRegion(tCell["label"], tBlockX, aY, sDebugOutputSecretItemWidth - VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP);
			else
				VUHDO_fillDebugOutputSecretCell(tCell, tEntry, tBlockX + sDebugOutputSecretItemWidth + (sDebugOutputSecretTokenFirstUnits[tTokenIndex] - 1) * sDebugOutputSecretUnitWidth, aY, sDebugOutputSecretFieldLabelWidth, sDebugOutputSecretTokenSpans[tTokenIndex] * sDebugOutputSecretUnitWidth - sDebugOutputSecretFieldLabelWidth - 2 * VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP);
			end
		end

		return;

	end



	--
	local function VUHDO_beginDebugOutputSecretRowMapRow()

		sDebugOutputSecretRowCount = sDebugOutputSecretRowCount + 1;
		sDebugOutputSecretRowFirstToken[sDebugOutputSecretRowCount] = sDebugOutputSecretTokenCount + 1;
		sDebugOutputSecretRowLastToken[sDebugOutputSecretRowCount] = sDebugOutputSecretTokenCount;

		return;

	end



	--
	local function VUHDO_appendDebugOutputSecretRowMapToken(anEntryIndex, anIsItem, aBlock, aFirstUnit, aSpan)

		sDebugOutputSecretTokenCount = sDebugOutputSecretTokenCount + 1;
		sDebugOutputSecretTokenEntryIndexes[sDebugOutputSecretTokenCount] = anEntryIndex;
		sDebugOutputSecretTokenIsItem[sDebugOutputSecretTokenCount] = anIsItem;
		sDebugOutputSecretTokenBlocks[sDebugOutputSecretTokenCount] = aBlock;
		sDebugOutputSecretTokenFirstUnits[sDebugOutputSecretTokenCount] = aFirstUnit;
		sDebugOutputSecretTokenSpans[sDebugOutputSecretTokenCount] = aSpan;
		sDebugOutputSecretRowLastToken[sDebugOutputSecretRowCount] = sDebugOutputSecretTokenCount;

		return;

	end



	--
	local tStripped;
	local tSpecCount;
	local function VUHDO_estimateDebugOutputSecretValueChars(anEntry)

		if anEntry["isBoolean"] then
			return 3;
		end

		if anEntry["opaqueType"] then
			return #anEntry["opaqueType"] + 9;
		end

		tStripped, tSpecCount = gsub(anEntry["format"], "%%[%d%.%-]*%a", "");

		return #tStripped + tSpecCount * VUHDO_DEBUG_OUTPUT_SECRET_VALUE_SPEC_CHARS;

	end



	--
	local tEntry;
	local tItemChars;
	local tLabelChars;
	local tValueChars;
	local function VUHDO_measureDebugOutputSecretColumns(aRowWidth)

		tItemChars = 1;
		tLabelChars = 1;
		tValueChars = 3;

		for tEntryIndex = 1, sDebugOutputSecretEntryCount do
			tEntry = sDebugOutputSecretEntries[tEntryIndex];

			if not tEntry["text"] then
				tItemChars = max(tItemChars, #tEntry["item"]);
				tLabelChars = max(tLabelChars, #tEntry["field"]);
				tValueChars = max(tValueChars, VUHDO_estimateDebugOutputSecretValueChars(tEntry));
			end
		end

		sDebugOutputSecretFieldLabelWidth = min(tLabelChars, VUHDO_DEBUG_OUTPUT_SECRET_FIELD_LABEL_MAX_CHARS) * VUHDO_DEBUG_OUTPUT_SECRET_CHAR_WIDTH;
		sDebugOutputSecretUnitWidth = sDebugOutputSecretFieldLabelWidth + min(tValueChars, VUHDO_DEBUG_OUTPUT_SECRET_UNIT_VALUE_MAX_CHARS) * VUHDO_DEBUG_OUTPUT_SECRET_CHAR_WIDTH + 2 * VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP;
		sDebugOutputSecretItemWidth = max(VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP + 1, min(tItemChars * VUHDO_DEBUG_OUTPUT_SECRET_CHAR_WIDTH + VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP, floor(aRowWidth * VUHDO_DEBUG_OUTPUT_SECRET_ITEM_MAX_SHARE), aRowWidth - sDebugOutputSecretUnitWidth));
		sDebugOutputSecretBlocksPerRow = max(1, floor(aRowWidth / (sDebugOutputSecretItemWidth + VUHDO_DEBUG_OUTPUT_SECRET_MIN_BLOCK_UNITS * sDebugOutputSecretUnitWidth)));
		sDebugOutputSecretBlockWidth = floor(aRowWidth / sDebugOutputSecretBlocksPerRow);
		sDebugOutputSecretUnitsPerBlock = max(1, floor((sDebugOutputSecretBlockWidth - sDebugOutputSecretItemWidth) / sDebugOutputSecretUnitWidth));

		return;

	end



	--
	local function VUHDO_getDebugOutputSecretEntryUnits(anEntry)

		return min(sDebugOutputSecretUnitsPerBlock, max(1, ceil((sDebugOutputSecretFieldLabelWidth + 2 * VUHDO_DEBUG_OUTPUT_SECRET_COLUMN_GAP + VUHDO_estimateDebugOutputSecretValueChars(anEntry) * VUHDO_DEBUG_OUTPUT_SECRET_CHAR_WIDTH) / sDebugOutputSecretUnitWidth)));

	end



	--
	local tEntry;
	local tEntryIndex;
	local tGroupEnd;
	local tGroupUnits;
	local tBlock;
	local tUsedUnits;
	local tSpan;
	local function VUHDO_buildDebugOutputSecretRowMap(aRowWidth)

		VUHDO_measureDebugOutputSecretColumns(aRowWidth);

		sDebugOutputSecretRowCount = 0;
		sDebugOutputSecretTokenCount = 0;
		tBlock = sDebugOutputSecretBlocksPerRow;
		tEntryIndex = 1;

		while tEntryIndex <= sDebugOutputSecretEntryCount do
			tEntry = sDebugOutputSecretEntries[tEntryIndex];

			if tEntry["text"] then
				VUHDO_beginDebugOutputSecretRowMapRow();
				VUHDO_appendDebugOutputSecretRowMapToken(tEntryIndex, false, 1, 0, 0);

				tBlock = sDebugOutputSecretBlocksPerRow;
				tEntryIndex = tEntryIndex + 1;
			else
				tGroupEnd = tEntryIndex;
				tGroupUnits = VUHDO_getDebugOutputSecretEntryUnits(tEntry);

				while tGroupEnd < sDebugOutputSecretEntryCount and sDebugOutputSecretEntries[tGroupEnd + 1]["item"] == tEntry["item"] do
					tGroupEnd = tGroupEnd + 1;
					tGroupUnits = tGroupUnits + VUHDO_getDebugOutputSecretEntryUnits(sDebugOutputSecretEntries[tGroupEnd]);
				end

				tUsedUnits = sDebugOutputSecretUnitsPerBlock;

				for tGroupEntryIndex = tEntryIndex, tGroupEnd do
					tSpan = VUHDO_getDebugOutputSecretEntryUnits(sDebugOutputSecretEntries[tGroupEntryIndex]);

					if tGroupEntryIndex == tEntryIndex then
						if tGroupUnits > sDebugOutputSecretUnitsPerBlock or tBlock >= sDebugOutputSecretBlocksPerRow then
							VUHDO_beginDebugOutputSecretRowMapRow();

							tBlock = 1;
						else
							tBlock = tBlock + 1;
						end

						VUHDO_appendDebugOutputSecretRowMapToken(tGroupEntryIndex, true, tBlock, 0, 0);

						tUsedUnits = 0;
					elseif tUsedUnits + tSpan > sDebugOutputSecretUnitsPerBlock then
						VUHDO_beginDebugOutputSecretRowMapRow();
						VUHDO_appendDebugOutputSecretRowMapToken(tGroupEntryIndex, true, 1, 0, 0);

						tBlock = 1;
						tUsedUnits = 0;
					end

					VUHDO_appendDebugOutputSecretRowMapToken(tGroupEntryIndex, false, tBlock, tUsedUnits + 1, tSpan);

					tUsedUnits = tUsedUnits + tSpan;
				end

				tEntryIndex = tGroupEnd + 1;
			end
		end

		return;

	end



	--
	local tFirstRowIndex;
	local tLastRowIndex;
	local tRowIndex;
	local tRow;
	local function VUHDO_refreshDebugOutputSecretRows()

		tFirstRowIndex = sDebugOutputSecretFirstRowIndex;
		tLastRowIndex = min(sDebugOutputSecretRowCount, tFirstRowIndex + sDebugOutputSecretPageRowCount - 1);

		sDebugOutputSecretHeader:SetText(format("Secret values, rows %d-%d of %d.", tFirstRowIndex, tLastRowIndex, sDebugOutputSecretRowCount));
		sDebugOutputSecretScrollBar["ScrollUpButton"]:SetEnabled(tFirstRowIndex > 1);
		sDebugOutputSecretScrollBar["ScrollDownButton"]:SetEnabled(tLastRowIndex < sDebugOutputSecretRowCount);
		sDebugOutputSecretScrollBar:GetThumbTexture():SetShown(sDebugOutputSecretRowCount > sDebugOutputSecretPageRowCount);

		for tCnt = 1, sDebugOutputSecretPageRowCount do
			tRow = sDebugOutputSecretRowPool[tCnt];

			if not tRow then
				tRow = VUHDO_createDebugOutputSecretRow();
				sDebugOutputSecretRowPool[tCnt] = tRow;
			end

			tRowIndex = tFirstRowIndex + tCnt - 1;

			if tRowIndex <= sDebugOutputSecretRowCount then
				VUHDO_fillDebugOutputSecretRow(tRow, sDebugOutputSecretRowFirstToken[tRowIndex], sDebugOutputSecretRowLastToken[tRowIndex], -(tCnt - 1) * VUHDO_DEBUG_OUTPUT_SECRET_ROW_HEIGHT, sDebugOutputSecretRowWidth);
			else
				VUHDO_hideDebugOutputSecretRow(tRow);
			end
		end

		for tCnt = sDebugOutputSecretPageRowCount + 1, #sDebugOutputSecretRowPool do
			VUHDO_hideDebugOutputSecretRow(sDebugOutputSecretRowPool[tCnt]);
		end

		return;

	end



	--
	local tTargetFirstRowIndex;
	local function VUHDO_scrollDebugOutputSecretRows(aFirstRowIndex)

		tTargetFirstRowIndex = max(1, min(aFirstRowIndex, sDebugOutputSecretRowCount - sDebugOutputSecretPageRowCount + 1));
		sDebugOutputSecretFirstRowIndex = tTargetFirstRowIndex;

		if sDebugOutputSecretScrollBar:GetValue() ~= tTargetFirstRowIndex - 1 then
			sDebugOutputSecretScrollBar:SetValue(tTargetFirstRowIndex - 1);
		else
			VUHDO_refreshDebugOutputSecretRows();
		end

		return;

	end



	--
	local tFrameWidth;
	local tFrameHeight;
	local tMaxPaneHeight;
	local tTextBottomInset;
	function VUHDO_layoutDebugOutputPanes()

		tFrameWidth = sDebugOutputFrame:GetWidth();
		tFrameHeight = sDebugOutputFrame:GetHeight();
		tTextBottomInset = VUHDO_DEBUG_OUTPUT_TEXT_BOTTOM_INSET;

		VUHDO_PixelUtil.SetWidth(sDebugOutputTextScrollChild, tFrameWidth - VUHDO_DEBUG_OUTPUT_SIDE_INSET - VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET);

		if sDebugOutputSecretEntryCount == 0 then
			sDebugOutputDivider:Hide();
			sDebugOutputSecretHeader:Hide();
			sDebugOutputSecretPane:Hide();
			sDebugOutputSecretScrollBar:Hide();
		else
			tMaxPaneHeight = tFrameHeight - VUHDO_DEBUG_OUTPUT_TEXT_TOP_INSET - VUHDO_DEBUG_OUTPUT_MIN_TEXT_HEIGHT - VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET - VUHDO_DEBUG_OUTPUT_SECRET_HEADER_HEIGHT - VUHDO_DEBUG_OUTPUT_DIVIDER_HEIGHT;
			sDebugOutputSecretPaneHeight = max(VUHDO_DEBUG_OUTPUT_SECRET_MIN_ROWS * VUHDO_DEBUG_OUTPUT_SECRET_ROW_HEIGHT, min(sDebugOutputSecretPaneHeight, tMaxPaneHeight));
			tTextBottomInset = VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET + sDebugOutputSecretPaneHeight + VUHDO_DEBUG_OUTPUT_SECRET_HEADER_HEIGHT + VUHDO_DEBUG_OUTPUT_DIVIDER_HEIGHT;

			VUHDO_buildDebugOutputSecretRowMap(tFrameWidth - VUHDO_DEBUG_OUTPUT_SIDE_INSET - VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET);

			VUHDO_PixelUtil.ClearAllPoints(sDebugOutputSecretPane);
			VUHDO_PixelUtil.SetPoint(sDebugOutputSecretPane, "BOTTOMLEFT", sDebugOutputFrame, "BOTTOMLEFT", VUHDO_DEBUG_OUTPUT_SIDE_INSET, VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET);
			VUHDO_PixelUtil.SetPoint(sDebugOutputSecretPane, "BOTTOMRIGHT", sDebugOutputFrame, "BOTTOMRIGHT", -VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET, VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET);
			VUHDO_PixelUtil.SetHeight(sDebugOutputSecretPane, sDebugOutputSecretPaneHeight);

			sDebugOutputSecretRowWidth = tFrameWidth - VUHDO_DEBUG_OUTPUT_SIDE_INSET - VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET;
			sDebugOutputSecretPageRowCount = max(1, floor(sDebugOutputSecretPaneHeight / VUHDO_DEBUG_OUTPUT_SECRET_ROW_HEIGHT));
			sDebugOutputSecretScrollBar["scrollStep"] = sDebugOutputSecretPageRowCount;
			sDebugOutputSecretScrollBar:SetMinMaxValues(0, max(0, sDebugOutputSecretRowCount - sDebugOutputSecretPageRowCount));

			VUHDO_PixelUtil.ClearAllPoints(sDebugOutputSecretHeader);
			VUHDO_PixelUtil.SetPoint(sDebugOutputSecretHeader, "BOTTOMLEFT", sDebugOutputFrame, "BOTTOMLEFT", VUHDO_DEBUG_OUTPUT_SIDE_INSET, VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET + sDebugOutputSecretPaneHeight);
			VUHDO_PixelUtil.SetWidth(sDebugOutputSecretHeader, tFrameWidth - 2 * VUHDO_DEBUG_OUTPUT_SIDE_INSET);

			VUHDO_PixelUtil.ClearAllPoints(sDebugOutputDivider);
			VUHDO_PixelUtil.SetPoint(sDebugOutputDivider, "BOTTOMLEFT", sDebugOutputFrame, "BOTTOMLEFT", VUHDO_DEBUG_OUTPUT_SIDE_INSET, VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET + sDebugOutputSecretPaneHeight + VUHDO_DEBUG_OUTPUT_SECRET_HEADER_HEIGHT);
			VUHDO_PixelUtil.SetPoint(sDebugOutputDivider, "BOTTOMRIGHT", sDebugOutputFrame, "BOTTOMRIGHT", -VUHDO_DEBUG_OUTPUT_SIDE_INSET, VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET + sDebugOutputSecretPaneHeight + VUHDO_DEBUG_OUTPUT_SECRET_HEADER_HEIGHT);
			VUHDO_PixelUtil.SetHeight(sDebugOutputDivider, VUHDO_DEBUG_OUTPUT_DIVIDER_HEIGHT);

			sDebugOutputSecretPane:Show();
			sDebugOutputSecretScrollBar:Show();
			sDebugOutputSecretHeader:Show();
			sDebugOutputDivider:Show();

			VUHDO_scrollDebugOutputSecretRows(sDebugOutputSecretFirstRowIndex);
		end

		VUHDO_PixelUtil.ClearAllPoints(sDebugOutputTextScrollFrame);
		VUHDO_PixelUtil.SetPoint(sDebugOutputTextScrollFrame, "TOPLEFT", sDebugOutputFrame, "TOPLEFT", VUHDO_DEBUG_OUTPUT_SIDE_INSET, -VUHDO_DEBUG_OUTPUT_TEXT_TOP_INSET);
		VUHDO_PixelUtil.SetPoint(sDebugOutputTextScrollFrame, "BOTTOMRIGHT", sDebugOutputFrame, "BOTTOMRIGHT", -VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET, tTextBottomInset);

		return;

	end



	--
	local tCursorY;
	local function VUHDO_updateDebugOutputDividerDrag()

		_, tCursorY = GetCursorPosition();
		sDebugOutputSecretPaneHeight = tCursorY / sDebugOutputFrame:GetEffectiveScale() - sDebugOutputFrame:GetBottom() - VUHDO_DEBUG_OUTPUT_SECRET_PANE_BOTTOM_INSET - VUHDO_DEBUG_OUTPUT_SECRET_HEADER_HEIGHT - VUHDO_DEBUG_OUTPUT_DIVIDER_HEIGHT / 2;

		VUHDO_layoutDebugOutputPanes();

		return;

	end



	--
	local tCloseButton;
	local tLeft;
	local tRight;
	local tMiddle;
	local tFrameWidth;
	local tFrameHeight;
	local tDividerLine;
	local tResizeGrip;
	function VUHDO_ensureDebugOutputFrames()

		if sDebugOutputFrame then
			return;
		end

		tFrameWidth = min(VUHDO_DEBUG_OUTPUT_DEFAULT_WIDTH, floor(UIParent:GetWidth() * VUHDO_DEBUG_OUTPUT_MAX_SCREEN_SHARE));
		tFrameHeight = min(VUHDO_DEBUG_OUTPUT_DEFAULT_HEIGHT, floor(UIParent:GetHeight() * VUHDO_DEBUG_OUTPUT_MAX_SCREEN_SHARE));
		sDebugOutputSecretPaneHeight = floor(tFrameHeight * VUHDO_DEBUG_OUTPUT_SECRET_PANE_DEFAULT_SHARE);

		sDebugOutputFrame = CreateFrame("Frame", "VuhDoDebugOutputFrame", UIParent, "BackdropTemplate");

		VUHDO_PixelUtil.SetSize(sDebugOutputFrame, tFrameWidth, tFrameHeight);
		sDebugOutputFrame:SetPoint("CENTER");

		sDebugOutputFrame:SetBackdrop( {
			["bgFile"] = "Interface\\Buttons\\WHITE8x8",
			["edgeFile"] = "Interface\\Tooltips\\UI-Tooltip-Border",
			["tile"] = true,
			["tileSize"] = 8,
			["edgeSize"] = 16,
			["insets"] = {
				["left"] = 4,
				["right"] = 4,
				["top"] = 4,
				["bottom"] = 4,
			},
		} );
		sDebugOutputFrame:SetBackdropColor(0.1, 0.1, 0.1, 0.9);
		sDebugOutputFrame:SetBackdropBorderColor(0.6, 0.6, 0.6, 0.8);

		sDebugOutputFrame:SetMovable(true);
		sDebugOutputFrame:SetResizable(true);
		sDebugOutputFrame:SetResizeBounds(VUHDO_DEBUG_OUTPUT_MIN_WIDTH, VUHDO_DEBUG_OUTPUT_MIN_HEIGHT, UIParent:GetWidth(), UIParent:GetHeight());
		sDebugOutputFrame:SetClampedToScreen(true);
		sDebugOutputFrame:EnableMouse(true);

		sDebugOutputFrame:RegisterForDrag("LeftButton");
		sDebugOutputFrame:SetScript("OnDragStart", sDebugOutputFrame.StartMoving);
		sDebugOutputFrame:SetScript("OnDragStop", sDebugOutputFrame.StopMovingOrSizing);

		sDebugOutputTitle = sDebugOutputFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge");

		sDebugOutputTitle:SetPoint("TOP", 0, -8);

		sDebugOutputTextScrollFrame = CreateFrame("ScrollFrame", "VuhDoDebugOutputFrameScrollFrame", sDebugOutputFrame, "UIPanelScrollFrameTemplate");

		sDebugOutputTextScrollChild = CreateFrame("Frame", nil, sDebugOutputTextScrollFrame);

		sDebugOutputTextScrollChild:SetPoint("TOPLEFT");
		sDebugOutputTextScrollChild:SetPoint("TOPRIGHT");
		VUHDO_PixelUtil.SetSize(sDebugOutputTextScrollChild, tFrameWidth - VUHDO_DEBUG_OUTPUT_SIDE_INSET - VUHDO_DEBUG_OUTPUT_SCROLLBAR_INSET, VUHDO_DEBUG_OUTPUT_TEXT_CHILD_HEIGHT);

		sDebugOutputEditBox = CreateFrame("EditBox", nil, sDebugOutputTextScrollChild, "InputBoxTemplate");

		sDebugOutputEditBox:SetPoint("TOPLEFT");
		sDebugOutputEditBox:SetPoint("TOPRIGHT");
		sDebugOutputEditBox:SetMultiLine(true);
		sDebugOutputEditBox:SetAutoFocus(false);
		sDebugOutputEditBox:SetFontObject("GameFontHighlight");

		tLeft = sDebugOutputEditBox["Left"];
		tRight = sDebugOutputEditBox["Right"];
		tMiddle = sDebugOutputEditBox["Middle"];

		if tLeft then
			tLeft:SetVertexColor(1, 1, 1, 0);
		end

		if tRight then
			tRight:SetVertexColor(1, 1, 1, 0);
		end

		if tMiddle then
			tMiddle:SetVertexColor(1, 1, 1, 0);
		end

		sDebugOutputEditBox:SetScript("OnEscapePressed", function()
			if not InCombatLockdown() then
				sDebugOutputFrame:Hide();
			end
		end);

		sDebugOutputTextScrollFrame:SetScrollChild(sDebugOutputTextScrollChild);

		sDebugOutputSelectAllButton = CreateFrame("Button", nil, sDebugOutputFrame, "GameMenuButtonTemplate");

		sDebugOutputSelectAllButton:SetSize(100, 25);
		sDebugOutputSelectAllButton:SetPoint("BOTTOMLEFT", 12, 12);
		sDebugOutputSelectAllButton:SetText("Select All");

		sDebugOutputSelectAllButton:SetScript("OnClick", function()
			if sDebugOutputSelectAllButton:GetText() == "Select All" then
				sDebugOutputEditBox:SetFocus();
				sDebugOutputEditBox:HighlightText();
				sDebugOutputSelectAllButton:SetText("Unselect All");
			else
				sDebugOutputEditBox:HighlightText(0, 0);
				sDebugOutputSelectAllButton:SetText("Select All");
			end
		end);

		tCloseButton = CreateFrame("Button", nil, sDebugOutputFrame, "GameMenuButtonTemplate");

		tCloseButton:SetSize(100, 25);
		tCloseButton:SetPoint("BOTTOMRIGHT", -12, 12);
		tCloseButton:SetText("Close");

		tCloseButton:SetScript("OnClick", function()
			if not InCombatLockdown() then
				sDebugOutputFrame:Hide();
			end
		end);

		sDebugOutputSecretHeader = sDebugOutputFrame:CreateFontString(nil, "ARTWORK", "GameFontNormal");

		sDebugOutputSecretHeader:SetJustifyH("LEFT");
		sDebugOutputSecretHeader:SetWordWrap(false);
		sDebugOutputSecretHeader:Hide();

		sDebugOutputSecretPane = CreateFrame("Frame", nil, sDebugOutputFrame);

		sDebugOutputSecretPane:SetClipsChildren(true);
		sDebugOutputSecretPane:EnableMouseWheel(true);
		sDebugOutputSecretPane:SetScript("OnMouseWheel", function(_, aDelta)
			VUHDO_scrollDebugOutputSecretRows(sDebugOutputSecretFirstRowIndex - aDelta * sDebugOutputSecretPageRowCount);
		end);
		sDebugOutputSecretPane:Hide();

		sDebugOutputSecretScrollBar = CreateFrame("Slider", "VuhDoDebugOutputSecretScrollBar", sDebugOutputFrame, "UIPanelScrollBarTemplate");

		sDebugOutputSecretScrollBar:SetScript("OnValueChanged", function(_, aValue)
			sDebugOutputSecretFirstRowIndex = floor(aValue) + 1;
			VUHDO_refreshDebugOutputSecretRows();
		end);
		sDebugOutputSecretScrollBar:SetPoint("TOPLEFT", sDebugOutputSecretPane, "TOPRIGHT", 6, -16);
		sDebugOutputSecretScrollBar:SetPoint("BOTTOMLEFT", sDebugOutputSecretPane, "BOTTOMRIGHT", 6, 16);
		sDebugOutputSecretScrollBar:SetMinMaxValues(0, 0);
		sDebugOutputSecretScrollBar:SetValueStep(1);
		sDebugOutputSecretScrollBar:SetObeyStepOnDrag(true);
		sDebugOutputSecretScrollBar:SetValue(0);
		sDebugOutputSecretScrollBar:Hide();

		sDebugOutputDivider = CreateFrame("Button", nil, sDebugOutputFrame);

		tDividerLine = sDebugOutputDivider:CreateTexture(nil, "ARTWORK");

		tDividerLine:SetColorTexture(0.6, 0.6, 0.6, 0.8);
		tDividerLine:SetPoint("LEFT");
		tDividerLine:SetPoint("RIGHT");
		VUHDO_PixelUtil.SetHeight(tDividerLine, 2);

		sDebugOutputDivider:SetHighlightTexture("Interface\\Buttons\\WHITE8x8");
		sDebugOutputDivider:GetHighlightTexture():SetVertexColor(1, 0.82, 0, 0.25);

		sDebugOutputDivider:SetScript("OnMouseDown", function(aDivider)
			aDivider:SetScript("OnUpdate", VUHDO_updateDebugOutputDividerDrag);
		end);

		sDebugOutputDivider:SetScript("OnMouseUp", function(aDivider)
			aDivider:SetScript("OnUpdate", nil);
		end);

		sDebugOutputDivider:SetScript("OnHide", function(aDivider)
			aDivider:SetScript("OnUpdate", nil);
		end);

		sDebugOutputDivider:Hide();

		tResizeGrip = CreateFrame("Button", nil, sDebugOutputFrame);

		VUHDO_PixelUtil.SetSize(tResizeGrip, VUHDO_DEBUG_OUTPUT_GRIP_SIZE, VUHDO_DEBUG_OUTPUT_GRIP_SIZE);
		VUHDO_PixelUtil.SetPoint(tResizeGrip, "TOPRIGHT", sDebugOutputFrame, "TOPRIGHT", -VUHDO_DEBUG_OUTPUT_GRIP_INSET, -VUHDO_DEBUG_OUTPUT_GRIP_INSET);
		tResizeGrip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up");
		tResizeGrip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight");
		tResizeGrip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down");
		tResizeGrip:GetNormalTexture():SetTexCoord(0, 1, 1, 0);
		tResizeGrip:GetHighlightTexture():SetTexCoord(0, 1, 1, 0);
		tResizeGrip:GetPushedTexture():SetTexCoord(0, 1, 1, 0);

		tResizeGrip:SetScript("OnMouseDown", function()
			sDebugOutputFrame:StartSizing("TOPRIGHT");
		end);

		tResizeGrip:SetScript("OnMouseUp", function()
			sDebugOutputFrame:StopMovingOrSizing();
		end);

		VUHDO_layoutDebugOutputPanes();

		sDebugOutputFrame:SetScript("OnSizeChanged", VUHDO_layoutDebugOutputPanes);

		return;

	end
end



--
function VUHDO_showDebugOutputFrame(aTitle)

	if InCombatLockdown() then
		VUHDO_Msg("Cannot show debug output during combat.");

		return;
	end

	VUHDO_ensureDebugOutputFrames();

	sDebugOutputTitle:SetText(aTitle);
	sDebugOutputFrame:Show();

	return;

end



do
	--
	local tEntry;
	local function VUHDO_appendDebugOutputSecretEntry()

		sDebugOutputSecretEntryCount = sDebugOutputSecretEntryCount + 1;
		tEntry = sDebugOutputSecretEntries[sDebugOutputSecretEntryCount];

		if not tEntry then
			tEntry = { };
			sDebugOutputSecretEntries[sDebugOutputSecretEntryCount] = tEntry;
		end

		twipe(tEntry);

		return tEntry;

	end



	--
	local tEntry;
	local tValueCount;
	local tValue;
	local tValueType;
	function VUHDO_registerDebugOutputSecret(aGroup, anItem, aField, aFormat, ...)

		if not sDebugOutputIsCapturing then
			return VUHDO_DEBUG_OUTPUT_SECRET_MARKER;
		end

		if sDebugOutputSecretEntryCount >= VUHDO_DEBUG_OUTPUT_SECRET_MAX_ENTRIES then
			sDebugOutputSecretOverflowCount = sDebugOutputSecretOverflowCount + 1;

			return VUHDO_DEBUG_OUTPUT_SECRET_MARKER;
		end

		if aGroup ~= sDebugOutputSecretLastGroup then
			sDebugOutputSecretLastGroup = aGroup;

			if aGroup ~= "" then
				tEntry = VUHDO_appendDebugOutputSecretEntry();
				tEntry["text"] = format("%s** %s|r", VUHDO_DEBUG_OUTPUT_COLOR_SECTION, aGroup);
			end
		end

		tEntry = VUHDO_appendDebugOutputSecretEntry();
		tValueCount = select("#", ...);
		tEntry["item"] = anItem;
		tEntry["field"] = aField;
		tEntry["format"] = aFormat;
		tEntry["valueCount"] = tValueCount;

		for tIdx = 1, tValueCount do
			tValue = select(tIdx, ...);
			tEntry[tIdx] = tValue;
			tValueType = type(tValue);

			if tValueType ~= "number" and tValueType ~= "string" then
				tEntry["opaqueType"] = tValueType;
			end
		end

		if tValueCount == 1 and tEntry["opaqueType"] == "boolean" then
			tEntry["opaqueType"] = nil;
			tEntry["isBoolean"] = true;
		end

		return VUHDO_DEBUG_OUTPUT_SECRET_MARKER;

	end



	--
	local function VUHDO_appendDebugOutputLine(aMessage)

		if issecretvalue(aMessage) then
			tinsert(sDebugOutputLines, VUHDO_registerDebugOutputSecret("Output lines", format("line %d", #sDebugOutputLines + 1), "text", "%s", aMessage));

			return;
		end

		tinsert(sDebugOutputLines, aMessage);

		return;

	end



	--
	local tCaptureErrorStack;
	local function VUHDO_captureDebugOutputErrorHandler(anError)

		geterrorhandler()(anError);

		tCaptureErrorStack = debugstack(1, 20, 3);

		return tostring(anError) .. "\nStacktrace:\n" .. tCaptureErrorStack;

	end



	--
	local tOriginalMsg;
	local tOriginalMsgC;
	local tOutputText;
	local tSuccess;
	local tError;
	local tOverflowEntry;
	function VUHDO_captureDebugOutput(aCallback, ...)

		if InCombatLockdown() then
			VUHDO_Msg("Cannot capture debug output during combat.");

			return;
		end

		VUHDO_ensureDebugOutputFrames();

		twipe(sDebugOutputLines);
		sDebugOutputSecretEntryCount = 0;
		sDebugOutputSecretOverflowCount = 0;
		sDebugOutputSecretLastGroup = nil;
		sDebugOutputIsCapturing = true;
		tOriginalMsg = VUHDO_Msg;
		tOriginalMsgC = VUHDO_MsgC;

		VUHDO_Msg = VUHDO_appendDebugOutputLine;
		VUHDO_MsgC = VUHDO_appendDebugOutputLine;

		tSuccess, tError = xpcall(aCallback, VUHDO_captureDebugOutputErrorHandler, ...);

		VUHDO_Msg = tOriginalMsg;
		VUHDO_MsgC = tOriginalMsgC;
		sDebugOutputIsCapturing = false;

		tOutputText = tconcat(sDebugOutputLines, "\n");

		if not tSuccess then
			if tOutputText ~= "" then
				tOutputText = tOutputText .. "\n";
			end

			tOutputText = tOutputText .. tostring(tError);
		end

		sDebugOutputEditBox:SetText(tOutputText);
		sDebugOutputSelectAllButton:SetText("Select All");
		sDebugOutputEditBox:HighlightText(0, 0);

		if sDebugOutputSecretOverflowCount > 0 then
			tOverflowEntry = VUHDO_appendDebugOutputSecretEntry();
			tOverflowEntry["text"] = format("|cffFF8080+%d more secret values not captured, narrow the dump (unit or indicator argument)|r", sDebugOutputSecretOverflowCount);
		end

		sDebugOutputSecretFirstRowIndex = 1;

		VUHDO_layoutDebugOutputPanes();

		sDebugOutputTextScrollFrame:SetVerticalScroll(0);

		return;

	end
end



--
function VUHDO_showDebugOutput(aTitle, aCallback, ...)

	if InCombatLockdown() then
		aCallback(...);

		return;
	end

	VUHDO_showDebugOutputFrame(aTitle);
	VUHDO_captureDebugOutput(aCallback, ...);

	return;

end