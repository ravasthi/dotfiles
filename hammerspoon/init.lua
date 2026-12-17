local alert = require "hs.alert"
local hotkey = require "hs.hotkey"
local layouts = require "rpa.utils.layouts"
local monitors = require "rpa.utils.monitors"
local move = require "rpa.utils.move"
local pathwatcher = require "hs.pathwatcher"
local screen = require "hs.screen"
local screenwatcher = require "hs.screen.watcher"
local window = require "hs.window"

-- Startup options -------------------------------------------------------------

-- Functions -------------------------------------------------------------------
----- Misc ---------------------------------------------------------------------
function showConsole()
  hs.openConsole(true)
end

function reloadConfig()
  hs.reload()
  alert.show("Hammerspoon config reloaded.")
end

----- Reload config automatically ----------------------------------------------
function reloadConfigAuto(files)
  doReload = false
  for _, file in pairs(files) do
    if file:sub(-4) == ".lua" then
      doReload = true
    end
  end
  if doReload then
    hs.reload()
    alert.show("Hammerspoon config automatically reloaded.")
  end
end

pathwatcher.new(os.getenv("HOME") .. "/.hammerspoon/", reloadConfigAuto):start()

----- Handle screen changes ----------------------------------------------------
function handleScreenChanges()
  print("Screen configuration changed; reflowing layouts…")
  local screens = monitors.screensWestToEast()

  if #screens == 1 then
    local frame = screens[1]:fullFrame()

    if frame.w == iMacWidth and frame.h == iMacHeight then
      print("Detected iMac; applying layout.")
      layouts.doLayoutImac()
    else
      print("Detected single screen; applying laptop-only layout.")
      layouts.doLayoutLaptopOnly()
    end
  elseif #screens == 2 then
    print("Detected two screens; applying layout.")
    if thunderboltDisplays then
      print("Detected Thunderbolt display; applying layout.")
      layouts.doLayoutWithThunderboltDisplay()
    elseif monitor4k and monitor4k:name() == "LG HDR 4K" then
      print("Detected 4K display; applying layout.")
      layouts.doLayoutWith4kDisplay()
    elseif tv then
      print("Detected TV; applying layout.")
      layouts.doLayoutWithTv()
    end
  elseif #screens == 3 then
    print("Detected three screens; applying layout.")
    layouts.doLayoutWithTwoThunderboltDisplays()
  else
    print("Detected unrecognized screen configuration; applying laptop-only layout.")
    layouts.doLayoutLaptopOnly()
  end
end

screenwatcher.new(handleScreenChanges):start()

-- Key bindings ----------------------------------------------------------------
hotkey.bind({"ctrl"}, "1", nil, move.maximize)
hotkey.bind({"ctrl", "shift"}, "1", nil, move.smallCenter)
hotkey.bind({"ctrl", "shift", "alt"}, "1", nil, move.twoThirdsCenter)
hotkey.bind({"ctrl"}, "2", nil, move.halfLeft)
hotkey.bind({"ctrl", "shift"}, "2", nil, move.halfRight)
hotkey.bind({"ctrl", "shift", "alt"}, "2", nil, move.halfWidthCenter)
hotkey.bind({"ctrl"}, "3", nil, move.halfTop)
hotkey.bind({"ctrl", "shift"}, "3", nil, move.halfBottom)
hotkey.bind({"ctrl"}, "4", nil, move.thirdLeft)
hotkey.bind({"ctrl", "shift"}, "4", nil, move.thirdRight)
hotkey.bind({"ctrl", "shift", "alt"}, "4", nil, move.thirdCenter)
hotkey.bind({"ctrl"}, "5", nil, move.twoThirdsLeft)
hotkey.bind({"ctrl", "shift", "alt"}, "5", nil, move.twoThirdsTopLeft)
hotkey.bind({"ctrl", "cmd", "alt"}, "5", nil, move.twoThirdsBottomLeft)
hotkey.bind({"ctrl", "shift"}, "5", nil, move.twoThirdsRight)
hotkey.bind({"ctrl"}, "6", nil, move.fiveSixthsLeft)
hotkey.bind({"ctrl", "shift"}, "6", nil, move.fiveSixthsRight)
hotkey.bind({"ctrl"}, "7", nil, move.quarterTopLeft)
hotkey.bind({"ctrl", "shift"}, "7", nil, move.quarterBottomLeft)
hotkey.bind({"ctrl"}, "8", nil, move.quarterTopRight)
hotkey.bind({"ctrl", "shift"}, "8", nil, move.quarterBottomRight)
hotkey.bind({"cmd", "alt"}, "up", nil, move.pushUp)
hotkey.bind({"cmd", "alt"}, "right", nil, move.pushRight)
hotkey.bind({"cmd", "alt"}, "down", nil, move.pushDown)
hotkey.bind({"cmd", "alt"}, "left", nil, move.pushLeft)
hotkey.bind({"ctrl", "shift"}, "\\", nil, layouts.doLayoutLaptopOnly)
hotkey.bind({"ctrl", "shift", "alt"}, "\\", nil, layouts.doLayoutWith4kDisplay)
hotkey.bind({"ctrl", "alt"}, "\\", nil, layouts.doLayoutWithTwoThunderboltDisplays)
hotkey.bind({"ctrl"}, "\\", nil, layouts.doLayoutWithThunderboltDisplay)
hotkey.bind({"ctrl"}, "/", nil, layouts.doLayoutWithTv)
hotkey.bind({"ctrl", "shift"}, "/", nil, layouts.doLayoutImac)
hotkey.bind({"ctrl", "shift", "alt"}, "/", nil, layouts.doLayoutWithExtraWideDisplay)
hotkey.bind({"cmd", "ctrl", "shift"}, "l", nil, showConsole)
hotkey.bind({"cmd", "ctrl", "shift"}, "r", nil, reloadConfig)
