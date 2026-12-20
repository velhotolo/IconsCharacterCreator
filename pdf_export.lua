-- Pure-Lua PDF 1.4 Character Sheet Generator for ICONS: The Assembled Edition.
-- Print-friendly layout inspired by classic superhero character sheets.
-- Filled fields (Name, Origin, 6 Abilities, Stamina, Determination) are printed cleanly;
-- all unfilled sections contain ONLY blank writing lines / sketch frame (no placeholder text).

local PDFExport = {}

local PAGE_W = 612
local PAGE_H = 792

-- Converts a UTF-8 Lua string to WinAnsi (Latin-1) escaped PDF literal text.
local function escapePDFText(str)
    str = tostring(str or "")
    local out = {}
    local i, len = 1, #str
    while i <= len do
        local b1 = str:byte(i)
        local cp
        if b1 < 0x80 then
            cp = b1
            i = i + 1
        elseif b1 >= 0xC2 and b1 <= 0xDF and i + 1 <= len then
            local b2 = str:byte(i + 1)
            cp = (b1 - 0xC0) * 64 + (b2 - 0x80)
            i = i + 2
        elseif b1 >= 0xE0 and b1 <= 0xEF and i + 2 <= len then
            local b2, b3 = str:byte(i + 1), str:byte(i + 2)
            cp = (b1 - 0xE0) * 4096 + (b2 - 0x80) * 64 + (b3 - 0x80)
            i = i + 3
        elseif b1 >= 0xF0 and b1 <= 0xF4 and i + 3 <= len then
            i = i + 4
            cp = 32
        else
            cp = b1
            i = i + 1
        end

        -- Map common Unicode punctuation into WinAnsi equivalents
        if cp == 0x2013 or cp == 0x2014 then cp = 45       -- en/em dash -> '-'
        elseif cp == 0x2018 or cp == 0x2019 then cp = 39   -- smart single quotes
        elseif cp == 0x201C or cp == 0x201D then cp = 34   -- smart double quotes
        elseif cp > 255 then cp = 63                       -- '?'
        end

        if cp == 92 then      -- '\'
            out[#out + 1] = "\\\\"
        elseif cp == 40 then  -- '('
            out[#out + 1] = "\\("
        elseif cp == 41 then  -- ')'
            out[#out + 1] = "\\)"
        elseif cp >= 32 and cp <= 126 then
            out[#out + 1] = string.char(cp)
        elseif cp >= 160 and cp <= 255 then
            out[#out + 1] = string.format("\\%03o", cp)
        end
    end
    return table.concat(out)
end

-- Approximate width of Helvetica / Helvetica-Bold text in points (for clean centering).
local function approxWidth(str, size, bold)
    local factor = bold and 0.56 or 0.52
    return #tostring(str or "") * size * factor
end

local function trimStr(s)
    if type(s) ~= "string" then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Helper builder using top-down coordinates (y = 0 at top of page, y = 792 at bottom).
local function newCanvas()
    local cmds = {}
    local C = {}

    local function fy(y) return PAGE_H - y end
    local function add(s) cmds[#cmds + 1] = s end

    function C.strokeGray(g) add(string.format("%.3f G", g)) end
    function C.fillGray(g)   add(string.format("%.3f g", g)) end
    function C.lineWidth(w)  add(string.format("%.2f w", w)) end

    function C.line(x1, y1, x2, y2)
        add(string.format("%.2f %.2f m %.2f %.2f l S", x1, fy(y1), x2, fy(y2)))
    end

    function C.rectFill(x, y, w, h, gray)
        C.fillGray(gray)
        add(string.format("%.2f %.2f %.2f %.2f re f", x, fy(y + h), w, h))
    end

    function C.rectStroke(x, y, w, h, lw, gray)
        C.strokeGray(gray or 0)
        C.lineWidth(lw or 1)
        add(string.format("%.2f %.2f %.2f %.2f re S", x, fy(y + h), w, h))
    end

    function C.rectFillStroke(x, y, w, h, fillG, strokeG, lw)
        C.fillGray(fillG)
        C.strokeGray(strokeG or 0)
        C.lineWidth(lw or 1)
        add(string.format("%.2f %.2f %.2f %.2f re B", x, fy(y + h), w, h))
    end

    function C.text(fontTag, size, x, yTop, str, gray)
        if not str or str == "" then return end
        C.fillGray(gray or 0)
        local baseline = fy(yTop + size * 0.78)
        add(string.format("BT /%s %.2f Tf %.2f %.2f Td (%s) Tj ET",
            fontTag, size, x, baseline, escapePDFText(str)))
    end

    function C.textCenter(fontTag, size, x, w, yTop, str, gray)
        if not str or str == "" then return end
        local tw = approxWidth(str, size, fontTag == "F2")
        local tx = x + math.max(2, (w - tw) * 0.5)
        C.text(fontTag, size, tx, yTop, str, gray)
    end

    function C.textRight(fontTag, size, xRight, yTop, str, gray)
        if not str or str == "" then return end
        local tw = approxWidth(str, size, fontTag == "F2")
        C.text(fontTag, size, xRight - tw, yTop, str, gray)
    end

    -- Classic print-friendly comic section header bar (dark slate/charcoal, crisp white title)
    function C.sectionHeader(x, y, w, h, title)
        C.rectFill(x, y, w, h, 0.14)
        C.text("F2", 10, x + 7, y + (h - 10) * 0.5, title, 1.0)
    end

    -- Draws clean empty ruled lines inside a panel (zero text written on them!)
    function C.ruledLines(x, yStart, w, count, spacing, gray)
        C.strokeGray(gray or 0.62)
        C.lineWidth(0.55)
        for i = 0, count - 1 do
            local ly = yStart + i * spacing
            C.line(x, ly, x + w, ly)
        end
    end

    function C.buildStream()
        return table.concat(cmds, "\n") .. "\n"
    end

    return C
end

-- Builds the complete PDF 1.4 binary string for a character table.
function PDFExport.buildPDF(char)
    char = char or {}
    local c = newCanvas()

    local M = 30                      -- Outer margin
    local X0, Y0 = M, M               -- Top-left of sheet frame
    local FW = PAGE_W - M * 2         -- Frame width = 552 pt
    local FH = PAGE_H - M * 2 - 14    -- Frame height = 718 pt (leaves room for subtle footer)

    -- White page background & comic-style double outer frame (print-friendly!)
    c.rectStroke(X0, Y0, FW, FH, 2.2, 0.08)
    c.rectStroke(X0 + 3, Y0 + 3, FW - 6, FH - 6, 0.7, 0.20)

    local IX = X0 + 6
    local IW = FW - 12                -- Inner usable width = 540 pt
    local curY = Y0 + 6

    -- =====================================================================
    -- TOP TITLE BANNER: ICONS ASSEMBLED — CHARACTER SHEET
    -- =====================================================================
    local titleH = 26
    c.rectFill(IX, curY, IW, titleH, 0.10)
    c.text("F2", 14, IX + 10, curY + 5, "ICONS ASSEMBLED", 1.0)
    c.textRight("F2", 10.5, IX + IW - 10, curY + 7.5, "CHARACTER SHEET", 0.90)
    curY = curY + titleH + 5

    -- =====================================================================
    -- BAND 1: IDENTITY STRIP (3 columns matching reference PDF)
    -- Col 1: NAME / ORIGIN | Col 2: REAL NAME / SECRET ID: Y/N | Col 3: PLAYER / CAMPAIGN
    -- =====================================================================
    local idH = 54
    local colW = IW / 3
    c.rectStroke(IX, curY, IW, idH, 1.2, 0.12)
    c.strokeGray(0.20)
    c.lineWidth(0.9)
    c.line(IX + colW, curY, IX + colW, curY + idH)
    c.line(IX + colW * 2, curY, IX + colW * 2, curY + idH)

    local r1LineY = curY + 22
    local r2LineY = curY + 46

    -- Column 1: NAME (filled if provided) & ORIGIN (filled if provided)
    local c1x = IX + 7
    c.text("F2", 8.5, c1x, curY + 11, "NAME:", 0.10)
    c.strokeGray(0.50); c.lineWidth(0.6)
    c.line(c1x + 36, r1LineY, IX + colW - 8, r1LineY)
    local nameTxt = trimStr(char.name)
    if nameTxt ~= "" then
        c.text("F2", 10.5, c1x + 40, curY + 9, nameTxt:sub(1, 24), 0.05)
    end

    c.text("F2", 8.5, c1x, curY + 35, "ORIGIN:", 0.10)
    c.strokeGray(0.50); c.lineWidth(0.6)
    c.line(c1x + 42, r2LineY, IX + colW - 8, r2LineY)
    local origTxt = trimStr(char.origin)
    if origTxt ~= "" then
        c.text("F1", 10, c1x + 46, curY + 33.5, origTxt:sub(1, 22), 0.05)
    end

    -- Column 2: REAL NAME (blank line only) & SECRET ID: Y / N
    local c2x = IX + colW + 7
    c.text("F2", 8.5, c2x, curY + 11, "REAL NAME:", 0.10)
    c.strokeGray(0.50); c.lineWidth(0.6)
    c.line(c2x + 60, r1LineY, IX + colW * 2 - 8, r1LineY)

    c.text("F2", 8.5, c2x, curY + 35, "SECRET ID:", 0.10)
    c.rectStroke(c2x + 62, curY + 35, 9, 9, 0.85, 0.15)
    c.text("F2", 8.5, c2x + 75, curY + 35, "Y", 0.10)
    c.rectStroke(c2x + 96, curY + 35, 9, 9, 0.85, 0.15)
    c.text("F2", 8.5, c2x + 109, curY + 35, "N", 0.10)

    -- Column 3: PLAYER (blank line only) & CAMPAIGN (blank line only)
    local c3x = IX + colW * 2 + 7
    c.text("F2", 8.5, c3x, curY + 11, "PLAYER:", 0.10)
    c.strokeGray(0.50); c.lineWidth(0.6)
    c.line(c3x + 45, r1LineY, IX + IW - 8, r1LineY)

    c.text("F2", 8.5, c3x, curY + 35, "CAMPAIGN:", 0.10)
    c.strokeGray(0.50); c.lineWidth(0.6)
    c.line(c3x + 56, r2LineY, IX + IW - 8, r2LineY)

    curY = curY + idH + 6

    -- =====================================================================
    -- BAND 2: LEFT = ABILITIES + STAMINA & DETERMINATION | RIGHT = POWERS
    -- =====================================================================
    local b2H = 226
    local abW = 190
    local gap = 6
    local pwX = IX + abW + gap
    local pwW = IW - abW - gap

    -- Left box: Abilities + Derived
    c.rectStroke(IX, curY, abW, b2H, 1.2, 0.12)
    c.sectionHeader(IX, curY, abW, 18, "ABILITIES")

    local abilities = {
        { label = "PROWESS",      val = char.prowess },
        { label = "COORDINATION", val = char.coordination },
        { label = "STRENGTH",     val = char.strength },
        { label = "INTELLECT",    val = char.intellect },
        { label = "AWARENESS",    val = char.awareness },
        { label = "WILLPOWER",    val = char.willpower },
    }

    local rowY = curY + 23
    local rowStep = 23
    for _, ab in ipairs(abilities) do
        c.text("F2", 9.5, IX + 9, rowY + 4.5, ab.label, 0.10)
        -- Subtle horizontal guide line from label to value box
        c.strokeGray(0.75); c.lineWidth(0.45)
        c.line(IX + 9, rowY + 18, IX + abW - 44, rowY + 18)
        -- Value box
        local bx, by, bw, bh = IX + abW - 40, rowY + 1, 32, 18
        c.rectFillStroke(bx, by, bw, bh, 0.96, 0.15, 1.0)
        if ab.val ~= nil then
            c.textCenter("F2", 11.5, bx, bw, by + 2.5, tostring(ab.val), 0.05)
        end
        rowY = rowY + rowStep
    end

    -- Divider between 6 core abilities and Stamina / Determination
    local divY = rowY + 2
    c.strokeGray(0.20); c.lineWidth(1.0)
    c.line(IX + 6, divY, IX + abW - 6, divY)

    -- Derived stat rows (ICONS Assembled: STAMINA & DETERMINATION)
    -- Each has a filled MAX box + a blank CURRENT box for pencil tracking!
    local derived = {
        { label = "STAMINA",       val = char.maxEnergy },
        { label = "DETERMINATION", val = char.maxDetermination },
    }
    local dY = divY + 8
    for _, dv in ipairs(derived) do
        c.text("F2", 9.2, IX + 9, dY + 5, dv.label, 0.10)
        -- Filled Max box
        local bx1, bw1, bh1 = IX + abW - 76, 32, 20
        c.rectFillStroke(bx1, dY + 1, bw1, bh1, 0.94, 0.12, 1.1)
        if dv.val ~= nil then
            c.textCenter("F2", 11.5, bx1, bw1, dY + 4, tostring(dv.val), 0.05)
        end
        -- Slash separator + empty Current box for player pencil notes
        c.textCenter("F1", 10, bx1 + bw1, 8, dY + 4.5, "/", 0.35)
        local bx2 = IX + abW - 36
        c.rectFillStroke(bx2, dY + 1, 28, bh1, 1.0, 0.25, 0.9)
        dY = dY + 27
    end

    -- Right box: POWERS (only clean empty ruled lines!)
    c.rectStroke(pwX, curY, pwW, b2H, 1.2, 0.12)
    c.sectionHeader(pwX, curY, pwW, 18, "POWERS")
    c.ruledLines(pwX + 8, curY + 37, pwW - 16, 10, 19.5, 0.62)

    curY = curY + b2H + 6

    -- =====================================================================
    -- BAND 3: 3 EQUAL COLUMNS — SPECIALTIES | QUALITIES | WEAPONS / EQUIPMENT
    -- (All unfilled -> clean empty ruled lines ONLY, zero text on lines!)
    -- =====================================================================
    local b3H = 166
    local c3W = (IW - gap * 2) / 3
    local b3Cols = {
        { title = "SPECIALTIES" },
        { title = "QUALITIES" },
        { title = "WEAPONS / EQUIPMENT" },
    }
    for idx, col in ipairs(b3Cols) do
        local cx = IX + (idx - 1) * (c3W + gap)
        c.rectStroke(cx, curY, c3W, b3H, 1.2, 0.12)
        c.sectionHeader(cx, curY, c3W, 18, col.title)
        c.ruledLines(cx + 7, curY + 37, c3W - 14, 7, 19.5, 0.62)
    end

    curY = curY + b3H + 6

    -- =====================================================================
    -- BAND 4: BOTTOM ROW — BACKGROUND (left ~60%) & CHARACTER SKETCH (right ~40%)
    -- =====================================================================
    local b4H = (Y0 + FH - 6) - curY
    local bgW = math.floor((IW - gap) * 0.60)
    local skX = IX + bgW + gap
    local skW = IW - bgW - gap

    -- Background (clean empty ruled lines ONLY!)
    c.rectStroke(IX, curY, bgW, b4H, 1.2, 0.12)
    c.sectionHeader(IX, curY, bgW, 18, "BACKGROUND")
    local bgLines = math.floor((b4H - 28) / 19.5)
    c.ruledLines(IX + 8, curY + 38, bgW - 16, bgLines, 19.5, 0.62)

    -- Character Sketch (clean empty white drawing box!)
    c.rectStroke(skX, curY, skW, b4H, 1.2, 0.12)
    c.sectionHeader(skX, curY, skW, 18, "CHARACTER SKETCH")

    -- Subtle print-friendly footer below frame
    c.text("F1", 7.5, X0 + 2, Y0 + FH + 4, "ICONS Assembled Edition — Character Sheet", 0.42)

    -- =====================================================================
    -- ASSEMBLE SPEC-COMPLIANT PDF 1.4 BINARY
    -- =====================================================================
    local stream = c.buildStream()
    local objects = {
        "1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n",
        "2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n",
        string.format(
            "3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 %d %d] /Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >>\nendobj\n",
            PAGE_W, PAGE_H
        ),
        "4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>\nendobj\n",
        "5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>\nendobj\n",
        string.format("6 0 obj\n<< /Length %d >>\nstream\n%sendstream\nendobj\n", #stream, stream),
    }

    local parts = { "%PDF-1.4\n%\226\227\207\211\n" }
    local offset = #parts[1]
    local offsets = {}

    for idx, obj in ipairs(objects) do
        offsets[idx] = offset
        parts[#parts + 1] = obj
        offset = offset + #obj
    end

    local xrefPos = offset
    parts[#parts + 1] = string.format("xref\n0 %d\n0000000000 65535 f \n", #objects + 1)
    for idx = 1, #objects do
        parts[#parts + 1] = string.format("%010d 00000 n \n", offsets[idx])
    end

    parts[#parts + 1] = string.format(
        "trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n",
        #objects + 1, xrefPos
    )

    return table.concat(parts)
end

-- Writes the PDF into LÖVE's save directory and returns (ok, filename, fullPathOrErr).
function PDFExport.save(char)
    local rawName = trimStr(char and char.name or "")
    if rawName == "" then rawName = "Hero" end
    local safe = rawName:gsub("[^%w%-_]+", "_"):gsub("^_+", ""):gsub("_+$", "")
    if safe == "" then safe = "Hero" end
    local filename = safe .. "_ICONS_Sheet.pdf"

    local pdfBytes = PDFExport.buildPDF(char)
    local ok, err = love.filesystem.write(filename, pdfBytes)
    if not ok then
        return false, filename, err or "Failed to write PDF file"
    end

    local saveDir = love.filesystem.getSaveDirectory()
    local fullPath = saveDir .. "/" .. filename
    return true, filename, fullPath
end

return PDFExport
