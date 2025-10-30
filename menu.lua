-- menu.lua
-- VERSIÓN CON PALETA DE COLORES

local Menu = {}

-- Paleta
local palette = {
    dark = {0.09, 0.09, 0.11},   
    light = {0.9, 0.9, 0.85}
}

function Menu:enter()
    self.title = "QUZUM CLICKER"
    self.titleFont = System.Fonts.title -- Usar la fuente del sistema
    
    self.buttons = {}
    
    local playAction = function() GameState.switch('game') end
    local quitAction = function() love.event.quit() end
    
    self.buttons.play = System.Button:new(love.graphics.getWidth()/2, 300, 250, 60, "Jugar")
    self.buttons.quit = System.Button:new(love.graphics.getWidth()/2, 400, 250, 60, "Salir")
    
    -- Aplicar paleta
    self.buttons.play.onClick = playAction
    self.buttons.play.mainColor = palette.light
    self.buttons.play.textColor = palette.dark
    
    self.buttons.quit.onClick = quitAction
    self.buttons.quit.mainColor = palette.light
    self.buttons.quit.textColor = palette.dark
end

function Menu:update(dt)
    local mx, my = love.mouse.getPosition()
    for name, btn in pairs(self.buttons) do
        btn:checkHover(mx, my)
    end
end

function Menu:draw()
    -- ARREGLO DE FONDO
    love.graphics.setBackgroundColor(palette.dark)
    
    love.graphics.setColor(palette.light)
    love.graphics.setFont(self.titleFont)
    love.graphics.printf(self.title, 0, 150, love.graphics.getWidth(), "center")
    
    for name, btn in pairs(self.buttons) do
        btn:draw()
    end
end

function Menu:mousepressed(x, y, button)
    if button == 1 then
        for name, btn in pairs(self.buttons) do
            btn:click(btn.onClick)
        end
    end
end

return Menu