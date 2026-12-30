
# Simple concepts for the Obsi 2d game framework

## Usage:
to use this module, simply download 'simpleConcepts.lua' and place it in your project directory then require this module in your main.lua file like so:
```lua
local simpleConcepts = require('simpleConcepts')
```
	
## Classes
### Button
Button geometry uses Obsi drawing pixels.
* `text` (string): the text label of the button,
* `textColor` (computercraft color): the color for the label,
* `buttonColor` (computercraft color): the color for the background (rectangle) of the button,
* `x` (number): the top left x co-ord of the button,
* `y` (number): the top left y co-ord of the button,
* `width` (number): the width of the button,
* `height` (number): the height of the button,
* `callback` (function): a callback function for when the button is pressed,
* `optional` (table): this is a table filled with optional keyword arguments, these are as follows:
	- `mode = 'fill'` (string): mode passed to obsi.graphics.rectangle
	- `textLimit` (number) caps the label length in characters. By default the label is clipped to fit the button.
	- `borderColor` (ComputerCraft color) draws a border when supplied.


the button is used as follows: 
```lua
local obsi = require('obsi')
local simpleConcepts = require('simpleConcepts')
local button
function obsi.load()
	button = simpleConcepts.ui.button(
		'ping',
		colors.white,
		colors.red,
		60,
		60,
		120,
		120,
		function(button, x, y, mouseButton)
			print('pong')
		end
	)
end
function obsi.draw()
	button:draw()
end
function obsi.onMousePress(x, y, mouseButton)
	button:handleTouch(x, y, mouseButton, "character")
end

obsi.init()
```

`handleTouch` returns `true` when it invokes the callback. The callback receives the button instance and the original `x`, `y`, and mouse button values. Pass `"character"` for terminal mouse or monitor events. The default input uses drawing pixels.
