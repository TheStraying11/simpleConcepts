local graphics = require("obsi").graphics

local button = {}
button.__index = button

-- Button geometry is expressed in Obsi drawing pixels.
function button:new(text, textColor, buttonColor, x, y, width, height, callback, optional)
    optional = optional or {}
    return setmetatable({
        text = text,
        textColor = textColor,
        buttonColor = buttonColor,
        x = x,
        y = y,
        width = width,
        height = height,
        callback = callback,
        mode = optional.mode or "fill",
        textLimit = optional.textLimit,
        borderColor = optional.borderColor,
    }, button)
end

function button:layout()
    local width, height = graphics.getSize()
    local pixelWidth, pixelHeight = graphics.getPixelSize()
    local scaleX, scaleY = pixelWidth / width, pixelHeight / height
    local limit = math.floor(self.width / scaleX)
    local text = self.text:sub(1, math.min(self.textLimit or limit, limit))
    local textX = math.floor((self.x - 1 + (self.width - #text * scaleX) / 2) / scaleX) + 1
    local textY = math.floor((self.y - 1 + self.height / 2) / scaleY) + 1
    return {
        scaleX = scaleX, scaleY = scaleY,
        text = text, textX = textX, textY = textY,
    }
end

function button:draw()
    local oldBackground, oldForeground = graphics.bgColor, graphics.fgColor
    local layout = self:layout()
    graphics.setForegroundColor(self.buttonColor)
    graphics.rectangle(self.mode, self.x, self.y, self.width, self.height)
    if self.borderColor then
        graphics.setForegroundColor(self.borderColor)
        graphics.rectangle("line", self.x, self.y, self.width, self.height)
    end
    graphics.write(layout.text, layout.textX, layout.textY, self.textColor, self.buttonColor)
    graphics.setBackgroundColor(oldBackground)
    graphics.setForegroundColor(oldForeground)
end

function button:setText(text)
    self.text = text
end

-- Pixel coordinates are the default. Pass "character" for mouse_click or
-- monitor_touch. Fractional character positions retain their precision.
function button:contains(x, y, coordinates)
    local hit
    local px, py = x, y
    if coordinates == "character" then
        local layout = self:layout()
        local sx, sy = layout.scaleX, layout.scaleY
        if x % 1 == 0 and y % 1 == 0 then
            -- Give native cell events a whole-cell target centered on the label.
            local left = math.floor((self.x - 1) / sx) + 1
            local width = math.ceil(self.width / sx)
            local height = math.ceil(self.height / sy)
            local top = layout.textY - math.floor(height / 2)
            hit = x >= left and x < left + width and y >= top and y < top + height
        else
            px, py = (x - 1) * sx + 1, (y - 1) * sy + 1
        end
    end
    if hit == nil then
        hit = px >= self.x and px < self.x + self.width
            and py >= self.y and py < self.y + self.height
    end
    return hit
end

function button:handleTouch(x, y, mouseButton, coordinates)
    if self.callback and self:contains(x, y, coordinates) then
        self:callback(x, y, mouseButton)
        return true
    end
    return false
end

local dropdown = {}
dropdown.__index = dropdown

function dropdown:new(text, textColor, buttonColor, x, y, width, rowHeight, options, callback, optional)
    optional = optional or {}
    return setmetatable({
        text = text,
        textColor = textColor,
        buttonColor = buttonColor,
        optionColor = optional.optionColor or buttonColor,
        selectedColor = optional.selectedColor or buttonColor,
        x = x,
        y = y,
        width = width,
        rowHeight = rowHeight,
        options = options or {},
        callback = callback,
        maxVisible = math.max(1, math.floor(optional.maxVisible or 5)),
        borderColor = optional.borderColor,
        first = 1,
        expanded = false,
    }, dropdown)
end

function dropdown:setOptions(options)
    self.options = options
    self.first = 1
    if self.selected then
        for _, value in ipairs(options) do
            if value == self.selected then return end
        end
    end
    self.selected = nil
    if #options == 0 then self.expanded = false end
end

function dropdown:setExpanded(expanded)
    self.expanded = expanded and #self.options > 0 or false
end

function dropdown:row(index, text, background)
    return button:new(text, self.textColor, background, self.x,
        self.y + index * self.rowHeight, self.width, self.rowHeight, nil,
        {borderColor = self.borderColor})
end

function dropdown:header()
    return self:row(0, (self.selected or self.text) .. (self.expanded and " ^" or " v"), self.buttonColor)
end

function dropdown:visibleCount()
    return math.min(self.maxVisible, #self.options)
end

function dropdown:optionRow(row)
    local value = self.options[self.first + row - 1]
    local background = value == self.selected and self.selectedColor or self.optionColor
    return self:row(row, value, background)
end

function dropdown:draw()
    self:header():draw()
    if self.expanded then
        for row = 1, self:visibleCount() do self:optionRow(row):draw() end
    end
end

function dropdown:handleTouch(x, y, mouseButton, coordinates)
    if self:header():contains(x, y, coordinates) then
        self:setExpanded(not self.expanded)
        return true
    end
    if self.expanded then
        self:setExpanded(false)
        for row = 1, self:visibleCount() do
            if self:optionRow(row):contains(x, y, coordinates) then
                local index = self.first + row - 1
                self.selected = self.options[index]
                if self.callback then self:callback(self.selected, index, mouseButton) end
                return true
            end
        end
    end
    return false
end

function dropdown:handleScroll(direction, x, y, coordinates)
    if not self.expanded then return false end
    local withinMenu = self:header():contains(x, y, coordinates)
    for row = 1, self:visibleCount() do
        if self:optionRow(row):contains(x, y, coordinates) then withinMenu = true end
    end
    if not withinMenu then return false end
    local lastFirst = #self.options - self:visibleCount() + 1
    self.first = math.max(1, math.min(lastFirst, self.first + direction))
    return true
end

return {
    ui = {
        button = setmetatable(button, { __call = button.new }),
        dropdown = setmetatable(dropdown, { __call = dropdown.new }),
    },
}
