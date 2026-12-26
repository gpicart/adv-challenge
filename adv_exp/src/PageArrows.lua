-- FireRed and LeafGreen's OPTIONS draw the arrows of a long page over the end
-- of the values, and cover GEN 6 REDUCED's last letters
-- (src/ui/game3/option_menu.lua `scrollArrow`).  On the CHALLENGE page they go
-- between the names and the values, about where the other games have them.
local PageArrows = { OWN = 208, BETWEEN = 120 }

local function isOnPage(OptionMenu, title)
  if not (OptionMenu.open and OptionMenu._pages) then return false end
  local page = OptionMenu._pages[#OptionMenu._pages]
  return page ~= nil and page.title == title
end

-- `BagChrome` draws the arrow, `title` is the page's.
function PageArrows.install(OptionMenu, BagChrome, title)
  local own = BagChrome.drawArrow
  BagChrome.drawArrow = function(dir, x, y)
    if x == PageArrows.OWN and isOnPage(OptionMenu, title) then x = PageArrows.BETWEEN end
    return own(dir, x, y)
  end
end

return PageArrows
