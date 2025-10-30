-- esencial.lua
-- VERSIÓN CON PALETA DE COLORES, LAYOUT ARREGLADO Y JUICE

local Game = {}

-- [[ Paleta de Colores (Inspirada en Balatro) ]] --
local palette = {
    dark = {0.09, 0.09, 0.11},   -- Azul/Negro muy oscuro (#17171c)
    light = {0.9, 0.9, 0.85},   -- Crema/Blanco hueso (#e6e6d9)
    grey = {0.5, 0.5, 0.55},    -- Gris
    cookie = {0.86, 0.7, 0.53}, -- Marrón claro
    chip = {0.24, 0.16, 0.12}  -- Marrón oscuro
}
----------------------------------------------------

--[[
============================================================
  CLASE DE CLICKER (GALLETA)
============================================================
]]
local Clicker = {}
Clicker.__index = Clicker

function Clicker:new(x, y, radius)
    local obj = {}
    setmetatable(obj, Clicker)
    
    obj.x = x
    obj.y = y
    obj.radius = radius
    obj.animScale = 1
    
    obj.chips = {}
    for i = 1, 10 do
        local angle = math.random() * 2 * math.pi
        local dist = math.random() * (obj.radius * 0.8)
        local chipX = obj.x + math.cos(angle) * dist
        local chipY = obj.y + math.sin(angle) * dist
        local chipSize = math.random(5, 12)
        table.insert(obj.chips, { x = chipX, y = chipY, size = chipSize })
    end
    
    return obj
end

function Clicker:draw()
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.scale(self.animScale)
    
    love.graphics.setColor(0, 0, 0, 0.4)
    love.graphics.circle("fill", 5, 5, self.radius)

    love.graphics.setColor(palette.cookie)
    love.graphics.circle("fill", 0, 0, self.radius)
    
    love.graphics.setColor(palette.chip[1], palette.chip[2], palette.chip[3], 0.8)
    love.graphics.setLineWidth(3)
    love.graphics.circle("line", 0, 0, self.radius)
    love.graphics.setLineWidth(1)
    
    love.graphics.setColor(palette.chip)
    for _, chip in ipairs(self.chips) do
        love.graphics.circle("fill", chip.x - self.x, chip.y - self.y, chip.size)
    end
    
    love.graphics.pop()
    love.graphics.setColor(palette.light)
end

function Clicker:checkHover(mx, my)
    local dist = math.sqrt((mx - self.x)^2 + (my - self.y)^2)
    return dist < self.radius * self.animScale
end

function Clicker:click(onClick)
    Timer:clear()
    self.animScale = 1
    
    local function goNormal() Timer:tween(0.05, self, { animScale = 1.0 }, "quadIn") end
    local function goBig() Timer:tween(0.1, self, { animScale = 1.1 }, "quadOut", goNormal) end
    Timer:tween(0.05, self, { animScale = 0.85 }, "quadOut", goBig)
    
    if onClick then onClick() end
end

--[[
============================================================
  LÓGICA DEL JUEGO
============================================================
]]

function Game:enter()
    self.quzum = 0
    self.cards = {}
    self.equippedCards = { "Slot 1", "Slot 2", "Slot 3" }
    self.quzumPerClick = 1
    self.roundTimer = 30
    self.maxRoundTime = 30
    self.state = "playing"

    -- ARREGLO DE LAYOUT: Mover galleta hacia arriba
    self.clicker = Clicker:new(love.graphics.getWidth() / 2, love.graphics.getHeight() / 2 - 50, 100)
    self.isHoveringClicker = false
    
    self.flyingNumbers = {}

    -- BOTONES DE UI (Usando nueva paleta)
    self.buttons = {}
    self.buttons.goToShop = System.Button:new(love.graphics.getWidth()/2 - 150, 400, 200, 60, "Tienda")
    self.buttons.nextRound = System.Button:new(love.graphics.getWidth()/2 + 150, 400, 200, 60, "Siguiente")
    self.buttons.shopExit = System.Button:new(love.graphics.getWidth()/2, 500, 300, 60, "Siguiente Ronda")
    self.buttons.shopUpgradeClick = System.Button:new(love.graphics.getWidth()/2, 200, 300, 60, "Mejorar Click (+1)")
    
    -- Aplicar paleta a los botones
    for _, btn in pairs(self.buttons) do
        btn.mainColor = palette.light
        btn.shadowColor = {0,0,0}
        btn.textColor = palette.dark
    end
    
    self.buttons.shopUpgradeClick.onClick = function() self:buyClickUpgrade() end
    self.buttons.goToShop.onClick = function() self.state = "shop" end
    self.buttons.nextRound.onClick = function() self:resetRound() end
    self.buttons.shopExit.onClick = function() self:resetRound() end
end

function Game:resetRound()
    self.state = "playing"
    self.roundTimer = self.maxRoundTime
    self.flyingNumbers = {}
end

function Game:buyClickUpgrade()
    local cost = 5 * self.quzumPerClick
    if self.quzum >= cost then
        self.quzum = self.quzum - cost
        self.quzumPerClick = self.quzumPerClick + 1
        local newCost = 5 * self.quzumPerClick
        self.buttons.shopUpgradeClick.text = "Mejorar Click (+1) (Costo: "..newCost..")"
    end
end

function Game:onClicker()
    self.quzum = self.quzum + self.quzumPerClick
    local num = {
        text = "+" .. self.quzumPerClick,
        x = love.mouse.getX() + math.random(-15, 15),
        y = love.mouse.getY() - 10,
        lifetime = 0.6,
        maxLifetime = 0.6,
        alpha = 1
    }
    table.insert(self.flyingNumbers, num)
end

function Game:update(dt)
    local mx, my = love.mouse.getPosition()
    
    for i = #self.flyingNumbers, 1, -1 do
        local num = self.flyingNumbers[i]
        num.y = num.y - 60 * dt
        num.lifetime = num.lifetime - dt
        num.alpha = num.lifetime / num.maxLifetime
        if num.lifetime <= 0 then table.remove(self.flyingNumbers, i) end
    end
    
    if self.state == "playing" then
        self.roundTimer = self.roundTimer - dt
        self.isHoveringClicker = self.clicker:checkHover(mx, my) 
        if self.roundTimer <= 0 then
            self.roundTimer = 0
            self.state = "roundOver"
        end
    elseif self.state == "roundOver" then
        self.buttons.goToShop:checkHover(mx, my)
        self.buttons.nextRound:checkHover(mx, my)
    elseif self.state == "shop" then
        self.buttons.shopExit:checkHover(mx, my)
        self.buttons.shopUpgradeClick:checkHover(mx, my)
    end
end

function Game:draw()
    -- ARREGLO DE FONDO: Poner el color de fondo ANTES de dibujar
    love.graphics.setBackgroundColor(palette.dark)
    
    love.graphics.setColor(palette.light) -- Color de texto principal
    love.graphics.setFont(System.Fonts.main)

    -- Dibujar Quzum (AHORA VISIBLE)
    love.graphics.printf("Quzum: " .. self.quzum, 0, 20, love.graphics.getWidth(), "center")
    
    self:drawEquippedCards()
    
    if self.state == "playing" then self:drawPlaying()
    elseif self.state == "roundOver" then self:drawRoundOver()
    elseif self.state == "shop" then self:drawShop() end
    
    -- Dibujar números flotantes
    love.graphics.setFont(System.Fonts.main)
    for _, num in ipairs(self.flyingNumbers) do
        love.graphics.setColor(palette.light[1], palette.light[2], palette.light[3], num.alpha)
        love.graphics.print(num.text, num.x, num.y)
    end
    love.graphics.setColor(palette.light)
end

function Game:drawPlaying()
    love.graphics.setFont(System.Fonts.title)
    love.graphics.printf(math.ceil(self.roundTimer), 0, 80, love.graphics.getWidth(), "center")
    self.clicker:draw()
end

function Game:drawRoundOver()
    love.graphics.setFont(System.Fonts.title)
    love.graphics.printf("¡Ronda Terminada!", 0, 200, love.graphics.getWidth(), "center")
    self.buttons.goToShop:draw()
    self.buttons.nextRound:draw()
end

function Game:drawShop()
    love.graphics.setFont(System.Fonts.title)
    love.graphics.printf("--- TIENDA ---", 0, 100, love.graphics.getWidth(), "center")
    self.buttons.shopExit:draw()
    self.buttons.shopUpgradeClick:draw()
    local cost = 5 * self.quzumPerClick
    self.buttons.shopUpgradeClick.text = "Mejorar Click (+1) (Costo: "..cost..")"
end

function Game:drawEquippedCards()
    love.graphics.setFont(System.Fonts.card)
    local cardWidth = 100
    local cardHeight = 150
    local startX = (love.graphics.getWidth() - (3 * cardWidth + 2 * 20)) / 2 
    local y = love.graphics.getHeight() - cardHeight - 20
    
    for i, cardName in ipairs(self.equippedCards) do
        local x = startX + (i - 1) * (cardWidth + 20)
        
        -- Usar paleta para las cartas
        System.drawStyledRect(x, y, cardWidth, cardHeight, 3, palette.light, {0,0,0})
        
        love.graphics.setColor(palette.dark) -- Texto oscuro
        love.graphics.printf(cardName, x + 10, y + 20, cardWidth - 20, "left")
    end
    love.graphics.setColor(palette.light) -- Resetear a texto claro
end


function Game:mousepressed(x, y, button)
    if button ~= 1 then return end
    
    if self.state == "playing" then
        if self.isHoveringClicker then
            self.clicker:click(function() self:onClicker() end)
        end
    elseif self.state == "roundOver" then
        self.buttons.goToShop:click(self.buttons.goToShop.onClick)
        self.buttons.nextRound:click(self.buttons.nextRound.onClick)
    elseif self.state == "shop" then
        self.buttons.shopExit:click(self.buttons.shopExit.onClick)
        self.buttons.shopUpgradeClick:click(self.buttons.shopUpgradeClick.onClick)
    end
end

function Game:keypressed(key)
    if key == "escape" then
        GameState.switch('menu')
    end
end

return Game