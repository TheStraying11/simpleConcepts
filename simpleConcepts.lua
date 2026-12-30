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
function button:handleTouch(x, y, mouseButton, coordinates)
    if not self.callback then return false end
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
    if hit then
        self:callback(x, y, mouseButton)
        return true
    end
    return false
end

return {
    ui = {
        button = setmetatable(button, { __call = button.new }),
    },
}
