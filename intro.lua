-- intro.lua
-- VERSIÓN CON PALETA DE COLORES

local Intro = {}

-- Paleta (solo los colores que necesitamos)
local palette = {
    dark = {0.09, 0.09, 0.11},   
    light = {0.9, 0.9, 0.85}
}

function Intro:enter()
    self.alpha = 0
    self.text = "Un Juego de Quzum"
    self.titleFont = System.Fonts.subtitle -- Usar la fuente del sistema
    
    local function finishIntro() self:finish() end
    local function fadeOut() Timer:tween(1, self, { alpha = 0 }, "quadIn", finishIntro) end
    local function wait() Timer:after(2, fadeOut) end
    local function fadeIn() Timer:tween(1, self, { alpha = 1 }, "quadOut", wait) end
    Timer:after(0.5, fadeIn)
end

function Intro:finish()
    GameState.switch('menu')
end

function Intro:update(dt)
end

function Intro:draw()
    -- ARREGLO DE FONDO
    love.graphics.setBackgroundColor(palette.dark)
    
    love.graphics.setColor(palette.light[1], palette.light[2], palette.light[3], self.alpha)
    
    love.graphics.setFont(self.titleFont)
    love.graphics.printf(self.text, 0, 250, love.graphics.getWidth(), "center")
    
    love.graphics.setColor(1, 1, 1, 1) -- Resetear color
end

function Intro:keypressed(key)
    if key == "escape" or key == "return" or key == "space" then self:finish() end
end

function Intro:mousepressed(x, y, b)
    self:finish()
end

return Intro