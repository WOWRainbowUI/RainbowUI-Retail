-- The full bundle owns scheduling, diagnostics and the public alias.
local _, addon = ...
local RGX = addon
local Timers = addon._timerBars
addon._timerBars = nil
Timers._scheduler = RGX
RGX:RegisterModule("timers", Timers, { category = "library" })
