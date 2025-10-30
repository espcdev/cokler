-- tween.lua
-- (Esta es la versión correcta y estándar de hump.tween)
--[[
-- TWEEN.LUA
--
-- Copyright (c) 2010-2016 vrld
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--]]
local easing = {
    linear = function(t, b, c, d)
        return c * t / d + b
    end,
    quad = function(t, b, c, d)
        t = t / d
        return c * t * t + b
    end,
    cubic = function(t, b, c, d)
        t = t / d
        return c * t * t * t + b
    end,
    quart = function(t, b, c, d)
        t = t / d
        return c * t * t * t * t + b
    end,
    quint = function(t, b, c, d)
        t = t / d
        return c * t * t * t * t * t + b
    end,
    sine = function(t, b, c, d)
        return -c * math.cos(t / d * (math.pi / 2)) + c + b
    end,
    expo = function(t, b, c, d)
        return c * 2 ^ (10 * (t / d - 1)) + b
    end,
    circ = function(t, b, c, d)
        t = t / d
        return -c * (math.sqrt(1 - t * t) - 1) + b
    end,
    back = function(t, b, c, d)
        local s = 1.70158
        t = t / d
        return c * t * t * ((s + 1) * t - s) + b
    end,
    bounce = function(t, b, c, d)
        t = t / d
        if t < 1 / 2.75 then
            return c * (7.5625 * t * t) + b
        elseif t < 2 / 2.75 then
            t = t - 1.5 / 2.75
            return c * (7.5625 * t * t + .75) + b
        elseif t < 2.5 / 2.75 then
            t = t - 2.25 / 2.75
            return c * (7.5625 * t * t + .9375) + b
        else
            t = t - 2.625 / 2.75
            return c * (7.5625 * t * t + .984375) + b
        end
    end,
    elastic = function(t, b, c, d)
        t = t / d
        if t == 0 then return b end
        if t == 1 then return b + c end
        local p = d * .3
        local s = p / 4
        return c * 2 ^ (-10 * t) * math.sin((t * d - s) * (2 * math.pi) / p) + c + b
    end,
}

local function get_method(name)
    local m, e = name:match("^(.-)%-(.+)$")
    m, e = e and m or name, e and e or 'in-out'

    local f = easing[m] or easing.quad
    if e == 'in' then
        return f
    elseif e == 'out' then
        return function(t, b, c, d)
            return c - f(d - t, 0, c, d) + b
        end
    elseif e == 'in-out' then
        return function(t, b, c, d)
            t = t / (d / 2)
            if t < 1 then
                return f(t, 0, c / 2, 1) + b
            else
                return c / 2 - f(2 - t, 0, c / 2, 1) + b + c / 2
            end
        end
    elseif e == 'out-in' then
        return function(t, b, c, d)
            t = t / (d / 2)
            if t < 1 then
                return b + c / 2 - f(1 - t, 0, c / 2, 1)
            else
                return b + c / 2 + f(t - 1, 0, c / 2, 1)
            end
        end
    end
end


local function new_timer()
    local timer = {
        tweens = {},
        timers = {},
        last_id = 0,
    }

    local function update_tween(tween, dt)
        tween.progress = tween.progress + dt
        if tween.progress >= tween.duration then
            for key, _ in pairs(tween.target) do
                tween.subject[key] = tween.target[key]
            end
            if tween.after then tween.after() end
            return true
        else
            for key, _ in pairs(tween.target) do
                tween.subject[key] = get_method(tween.method)(
                tween.progress, tween.start[key],
                tween.change[key], tween.duration)
            end
            return false
        end
    end

    local function update_timer(timer, dt)
        timer.progress = timer.progress + dt
        if timer.progress >= timer.delay then
            timer.func(unpack(timer.args))
            timer.progress = timer.progress - timer.delay
            if timer.times > 0 then
                timer.times = timer.times - 1
                if timer.times == 0 then
                    return true
                end
            end
            return false
        end
    end

    function timer:tween(duration, subject, target, method, after)
        local tween = {
            subject = subject,
            target = target,
            method = method or 'quad',
            duration = duration or 0,
            progress = 0,
            start = {},
            change = {},
            after = after,
            finish = function(self)
                self.progress = self.duration
                if self.after then self.after() end
            end,
            stop = function(self)
                self.duration = 0
            end,
            tween = function(self, duration, subject, target, method, after)
                return timer:tween(duration, subject, target, method, after)
            end,
        }

        for key, _ in pairs(target) do
            tween.start[key] = subject[key] or 0
            tween.change[key] = target[key] - tween.start[key]
        end

        table.insert(self.tweens, tween)
        return tween
    end

    function timer:after(delay, func, ...)
        self.last_id = self.last_id + 1
        local id = self.last_id

        local timer_instance = {
            id = id,
            delay = delay,
            progress = 0,
            func = func or function() end,
            times = 1,
            args = {select(4, ...)},
            finish = function(self)
                self.progress = self.delay
                self.func(unpack(self.args))
            end
        }

        self.timers[id] = timer_instance
        return id
    end

    function timer:every(delay, func, ...)
        self.last_id = self.last_id + 1
        local id = self.last_id

        local timer_instance = {
            id = id,
            delay = delay,
            progress = 0,
            func = func or function() end,
            times = 0,
            args = {select(4, ...)},
            finish = function(self)
                self.progress = self.delay
                self.func(unpack(self.args))
            end
        }

        self.timers[id] = timer_instance
        return id
    end

    function timer:cancel(id)
        self.timers[id] = nil
    end

    function timer:clear()
        self.tweens = {}
        self.timers = {}
    end

    function timer:update(dt)
        for i = #self.tweens, 1, -1 do
            if update_tween(self.tweens[i], dt) then
                table.remove(self.tweens, i)
            end
        end

        for id, timer in pairs(self.timers) do
            if update_timer(timer, dt) then
                self.timers[id] = nil
            end
        end
    end

    return timer
end

local global_timer = new_timer()
global_timer.new = new_timer

return global_timer