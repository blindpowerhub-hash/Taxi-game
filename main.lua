require "import"
import "android.app.*"
import "android.os.*"
import "android.widget.*"
import "android.view.*"
import "android.content.*"
import "android.net.*"
import "android.net.Uri"
import "android.net.ConnectivityManager"
import "android.media.*"
import "android.speech.tts.TextToSpeech"
import "android.hardware.*"
import "android.text.*"
import "android.util.Base64"
import "android.graphics.*"
import "android.graphics.drawable.*"
import "android.view.accessibility.*"
import "java.io.*"
import "java.net.*"
import "java.util.*"
import "java.lang.*"
import "java.lang.reflect.Array"
import "cjson"
import "com.androlua.Http"
import "com.androlua.LuaDialog"

activity.getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE)

-- ========================================================
-- TAXI GAME - ONLINE MULTIPLAYER RACING & BTP VOICE ROOM
-- Developed by Ibrahim Ansari (Blind Tech Power Hub)
-- ========================================================

local FIREBASE_URL = "https://ibrahim-6e4a3-default-rtdb.firebaseio.com/"
local DEFAULT_VERSION = "1.0"
local VERSION_URL = "https://raw.githubusercontent.com/blindpowerhub-hash/Taxi-game/main/virgin.txt"
local UPDATE_CODE_URL = "https://raw.githubusercontent.com/blindpowerhub-hash/Taxi-game/main/main.lua"
local UPDATE_NOTE_URL = "https://raw.githubusercontent.com/blindpowerhub-hash/Taxi-game/main/note.txt"

local prefs = activity.getSharedPreferences("TaxiGameData", Context.MODE_PRIVATE)
local editor = prefs.edit()
local update_prefs = activity.getSharedPreferences("AutoUpdatePrefs", Context.MODE_PRIVATE)

local TX = {
  CURRENT_VERSION = DEFAULT_VERSION,
  PLUGIN_PATH = "",
  updateInProgress = false,
  updateDialogShowing = false,
  updateDismissedThisSession = false,
  binaryUpdateCounter = 0,
  isForeground = true,
  current_user = tostring(prefs.getString("username", "")),
  user_bio = tostring(prefs.getString("bio", "Taxi Driver")),
  user_coins = prefs.getInt("coins", 150),
  games_won = prefs.getInt("games_won", 0),
  games_lost = prefs.getInt("games_lost", 0),
  games_played = prefs.getInt("games_played", 0),
  car_broken = prefs.getBoolean("car_broken", false),
  tts_rate = prefs.getFloat("tts_rate", 1.0),
  selected_tts_engine = tostring(prefs.getString("selected_tts_engine", "")),
  vibration_on = prefs.getBoolean("vibration", true),
  tts = nil,
  vibrator = activity.getSystemService(Context.VIBRATOR_SERVICE),
  sensorManager = activity.getSystemService(Context.SENSOR_SERVICE),
  accelerometer = nil,
  sensorListener = nil,
  steering_state = "center",
  active_players = {},
  verified_map = {},
  blocked_map = {},
  main_container = nil,
  notif_btn = nil,
  active_voice_mp = nil,
  active_voice_btn = nil,
  active_voice_sb = nil,
  active_voice_speed = 1.0,
  voice_prog_handler = Handler(Looper.getMainLooper()),
  voice_prog_runnable = nil,
  voice_cache_dir = ""
}

local SND = {
  notification = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/mixkit-bell-notification-933.wav",
  running_loop = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/vmw_142709290.mp3",
  walking = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/running.mp3",
  money = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/Money_Sound_Effect(128k).mp3",
  fuel = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/fuel_refilling.mp3",
  horn = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/Carhorn MP3_175354589.mp3",
  steering = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/car_steering_sound.mp3",
  seatbelt = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/car_seatbelt_alarm.mp3",
  engine_start = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/Car_Engine_Start.mp3",
  passing = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/Car_passing_sound.mp3",
  car_left = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/Car_engine_left_MP3.mp3",
  car_right = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/car right _142135440.mp3",
  brake = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/Car_Breaking_effect.mp3",
  engine_alt = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/car_acceleration.mp3",
  stop_engine = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_taxi_stop_engine.m4a",
  complete = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_mission_complete.wav",
  lose = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_lose.mp3",
  door_open = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_door_open.mp3",
  door_close = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_door_close.mp3",
  daily_gift = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_daily_gift_reward.mp3",
  ambient = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_crowd_ambient.mp3",
  crash = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_crash.mp3",
  repair = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_car_repair_new.m4a",
  scream = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_crash_scream.mp3",
  city_ambient = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/adq_city_ambient.wav",
  win = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/win2.mp3",
  msg_send = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/msg send.mp3",
  msg_received = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/msg receved.mp3",
  goat = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/goat.mp3",
  duck = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/duck.mp3",
  dog = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/dog sound.mp3",
  cow = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/cow sound effect.mp3",
  alert = "/storage/emulated/0/解说/Tools/Taxi game/Taxi game/alert2.mp3"
}

local FN = {}

-- ========================================================
-- VERSION, PATH RESOLUTION & AUTO-UPDATE (WITH NOTE.TXT)
-- ========================================================

function FN.getCurrentAppVersion()
  local saved_v = tostring(update_prefs.getString("installed_app_version", ""))
  if saved_v ~= "" then
    return saved_v
  end
  return DEFAULT_VERSION
end

TX.CURRENT_VERSION = FN.getCurrentAppVersion()

function FN.resolveTargetPluginPath()
  local detected = ""
  pcall(function()
    local info = debug.getinfo(1, "S")
    if info and info.source then
      local src = tostring(info.source)
      if src:sub(1, 1) == "@" then
        detected = src:sub(2)
      elseif src:sub(1, 1) == "/" then
        detected = src
      end
    end
  end)
  if detected ~= "" and detected:sub(-4):lower() == ".lua" then
    local f = File(detected)
    if f.exists() and f.canWrite() then
      return detected
    end
  end
  local fallback = "/storage/emulated/0/解说/Tools/Taxi game/main.lua"
  if File(fallback).exists() then return fallback end
  return detected ~= "" and detected or fallback
end

TX.PLUGIN_PATH = FN.resolveTargetPluginPath()

-- ========================================================
-- ACCESSIBILITY CLEAN TEXT & BASIC UI HELPERS
-- ========================================================

function FN.cleanLabel(txt)
  local s = tostring(txt or "")
  s = s:gsub("[%<%>%[%]%(%)%{%}%•%|⭐▶]", " ")
  s = s:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
  return s
end

function FN.trim(s)
  if s == nil then return "" end
  return tostring(s):match("^%s*(.-)%s*$")
end

function FN.encodeKey(s)
  local raw = tostring(s or "")
  local ok, enc = pcall(function()
    return Uri.encode(raw)
  end)
  if ok and enc then return enc end
  return (raw:gsub("([^%w%-_%.~])", function(c)
    return string.format("%%%02X", string.byte(c))
  end))
end

function FN.decodeKey(s)
  local raw = tostring(s or "")
  local ok, dec = pcall(function()
    return Uri.decode(raw)
  end)
  if ok and dec then return dec end
  return (raw:gsub("%%(%x%x)", function(h)
    return string.char(tonumber(h, 16))
  end))
end

function FN.tableSize(t)
  local c = 0
  if type(t) == "table" then
    for _ in pairs(t) do c = c + 1 end
  end
  return c
end

function FN.makeLayout(vertical, pad)
  local l = LinearLayout(activity)
  l.setOrientation(vertical and LinearLayout.VERTICAL or LinearLayout.HORIZONTAL)
  if pad then l.setPadding(pad, pad, pad, pad) end
  return l
end

function FN.makeText(txt, size, colorHex)
  local tv = TextView(activity)
  local clean = FN.cleanLabel(txt)
  tv.setText(clean)
  tv.setContentDescription(clean)
  tv.setTextSize(size or 15)
  tv.setTextColor(colorHex or 0xFF1A1A1A)
  return tv
end

function FN.makeButton(txt, bgHex, txtHex)
  local b = Button(activity)
  local clean = FN.cleanLabel(txt)
  b.setText(clean)
  b.setContentDescription(clean)
  if bgHex then b.setBackgroundColor(bgHex) end
  if txtHex then b.setTextColor(txtHex) end
  return b
end

function FN.setButtonLabel(btn, txt)
  if btn == nil then return end
  local clean = FN.cleanLabel(txt)
  pcall(function()
    btn.setText(clean)
    btn.setContentDescription(clean)
  end)
end

function FN.saveLocal()
  editor.putString("username", TX.current_user)
  editor.putString("bio", TX.user_bio)
  editor.putInt("coins", TX.user_coins)
  editor.putInt("games_won", TX.games_won)
  editor.putInt("games_lost", TX.games_lost)
  editor.putInt("games_played", TX.games_played)
  editor.putBoolean("car_broken", TX.car_broken)
  editor.putFloat("tts_rate", TX.tts_rate)
  editor.putString("selected_tts_engine", TX.selected_tts_engine)
  editor.putBoolean("vibration", TX.vibration_on)
  editor.apply()
end

-- ========================================================
-- TTS (WITH ENGINE SELECTOR), SOUND ENGINE & VIBRATION
-- ========================================================

function FN.speak(text)
  local clean = FN.cleanLabel(text)
  if clean == "" then return end
  if TX.tts then
    pcall(function()
      TX.tts.setSpeechRate(TX.tts_rate)
      TX.tts.speak(clean, TextToSpeech.QUEUE_FLUSH, nil)
    end)
  end
end

function FN.initTtsEngine(enginePkg, onReadySpeak)
  if TX.tts then
    pcall(function()
      TX.tts.stop()
      TX.tts.shutdown()
    end)
    TX.tts = nil
  end
  local listener = TextToSpeech.OnInitListener{
    onInit = function(status)
      if status == TextToSpeech.SUCCESS then
        pcall(function() TX.tts.setSpeechRate(TX.tts_rate) end)
        if onReadySpeak then
          FN.speak(onReadySpeak)
        elseif TX.current_user == "" then
          FN.speak("Welcome to Taxi Game. Please enter your username.")
        else
          FN.speak("Welcome back " .. FN.getDisplayName(TX.current_user))
        end
      end
    end
  }
  if enginePkg and enginePkg ~= "" then
    TX.tts = TextToSpeech(activity, listener, enginePkg)
  else
    TX.tts = TextToSpeech(activity, listener)
  end
end

function FN.showSelectTtsEngineDialog(onUpdatedCb)
  if not TX.tts then
    FN.initTtsEngine(TX.selected_tts_engine, nil)
  end
  local engineNames = {"System Default TTS"}
  local enginePkgs = {""}

  pcall(function()
    if TX.tts and TX.tts.getEngines then
      local list = TX.tts.getEngines()
      if list then
        for i = 0, list.size() - 1 do
          local info = list.get(i)
          local lbl = tostring(info.label or info.name or "TTS Engine")
          local pkg = tostring(info.name or "")
          if pkg ~= "" then
            table.insert(engineNames, FN.cleanLabel(lbl))
            table.insert(enginePkgs, pkg)
          end
        end
      end
    end
  end)

  AlertDialog.Builder(activity)
    .setTitle("Select TTS Engine")
    .setItems(engineNames, DialogInterface.OnClickListener{
      onClick = function(_, idx)
        local chosenPkg = enginePkgs[idx + 1] or ""
        local chosenLabel = engineNames[idx + 1] or "Default TTS"
        TX.selected_tts_engine = chosenPkg
        FN.saveLocal()
        FN.initTtsEngine(chosenPkg, "TTS engine changed to " .. chosenLabel)
        if onUpdatedCb then onUpdatedCb(chosenLabel) end
      end
    })
    .setNegativeButton("Cancel", nil)
    .show()
end

function FN.playToneFallback(toneType, ms)
  pcall(function()
    local tg = ToneGenerator(AudioManager.STREAM_NOTIFICATION, 85)
    tg.startTone(toneType or ToneGenerator.TONE_PROP_BEEP, ms or 200)
    Handler(Looper.getMainLooper()).postDelayed(Runnable{
      run = function()
        pcall(function() tg.stopTone() tg.release() end)
      end
    }, (ms or 200) + 50)
  end)
end

function FN.playSound(path, loop, leftVol, rightVol, onDoneCb)
  local mp = nil
  local started = false
  pcall(function()
    local f = File(path)
    if f.exists() and f.length() > 0 then
      mp = MediaPlayer()
      mp.setDataSource(path)
      mp.setLooping(loop and true or false)
      mp.prepare()
      mp.setVolume(leftVol or 1.0, rightVol or 1.0)
      mp.start()
      started = true
      if loop then
        table.insert(TX.active_players, mp)
      else
        mp.setOnCompletionListener(MediaPlayer.OnCompletionListener{
          onCompletion = function(m)
            pcall(function() m.release() end)
            if onDoneCb then onDoneCb() end
          end
        })
      end
    end
  end)
  if not started then
    FN.playToneFallback(ToneGenerator.TONE_PROP_BEEP, 180)
    if not loop and onDoneCb then onDoneCb() end
  end
  return mp
end

function FN.stopAllSounds()
  for _, mp in ipairs(TX.active_players) do
    pcall(function()
      if mp.isPlaying() then mp.stop() end
      mp.release()
    end)
  end
  TX.active_players = {}
end

function FN.vibrate(ms)
  if not TX.vibration_on then return end
  pcall(function()
    if TX.vibrator then
      if Build.VERSION.SDK_INT >= 26 then
        TX.vibrator.vibrate(VibrationEffect.createOneShot(ms or 60, 80))
      else
        TX.vibrator.vibrate(ms or 60)
      end
    end
  end)
end

-- ========================================================
-- AUTO-UPDATE ENGINE (GITHUB + NOTE.TXT WHAT'S NEW POPUP)
-- ========================================================

function FN.getByteArrLen(byteArr)
  if byteArr == nil then return 0 end
  local ok, len = pcall(function() return Array.getLength(byteArr) end)
  if ok and type(len) == "number" then return len end
  local ok2, len2 = pcall(function() return #byteArr end)
  if ok2 and type(len2) == "number" then return len2 end
  return 0
end

function FN.writeBytesSafely(targetPath, rawBytes)
  local targetFile = File(targetPath)
  local parent = targetFile.getParentFile()
  if parent ~= nil and not parent.exists() then
    pcall(function() parent.mkdirs() end)
  end
  local tempFile = File(targetPath .. ".temp_update")
  local okTemp = pcall(function()
    local fos = FileOutputStream(tempFile, false)
    fos.write(rawBytes)
    fos.flush()
    fos.close()
  end)
  if okTemp and tempFile.exists() and tempFile.length() > 50 then
    if targetFile.exists() then pcall(function() targetFile.delete() end) end
    local renamed = false
    pcall(function() renamed = tempFile.renameTo(targetFile) end)
    if renamed and targetFile.exists() and targetFile.length() > 50 then
      return true
    end
    pcall(function() tempFile.delete() end)
  end
  local okDirect = pcall(function()
    local fos = FileOutputStream(targetFile, false)
    fos.write(rawBytes)
    fos.flush()
    fos.close()
  end)
  return (okDirect and targetFile.exists() and targetFile.length() > 50)
end

_G.TaxiBinaryUpdateCallbacks = {}
function onTaxiBinaryUpdateDownloaded(taskId, success, onlineVersion, rawBytes)
  local cb = _G.TaxiBinaryUpdateCallbacks[taskId]
  if cb then
    _G.TaxiBinaryUpdateCallbacks[taskId] = nil
    cb(success, onlineVersion, rawBytes)
  end
end

function FN.performAutoUpdate(onlineVersion)
  TX.updateInProgress = true
  TX.PLUGIN_PATH = FN.resolveTargetPluginPath()
  TX.binaryUpdateCounter = TX.binaryUpdateCounter + 1
  local tId = "tx_upd_" .. tostring(TX.binaryUpdateCounter)
  local dlUrl = UPDATE_CODE_URL .. "?t=" .. tostring(System.currentTimeMillis())

  _G.TaxiBinaryUpdateCallbacks[tId] = function(dlOk, verStr, rawBytes)
    if not dlOk or rawBytes == nil or FN.getByteArrLen(rawBytes) <= 50 then
      TX.updateInProgress = false
      AlertDialog.Builder(activity)
        .setTitle("Update Failed")
        .setMessage("Could not download update from server.")
        .setPositiveButton("OK", nil)
        .show()
      return
    end

    local cleanVer = FN.trim(tostring(verStr or ""))
    local finalBytes = rawBytes
    pcall(function()
      local txt = tostring(String(rawBytes, "UTF-8"))
      if cleanVer ~= "" and txt:find("DEFAULT_VERSION", 1, true) then
        txt = txt:gsub('local%s+DEFAULT_VERSION%s*=%s*"[^"]*"', 'local DEFAULT_VERSION = "' .. cleanVer .. '"')
        finalBytes = String(txt).getBytes("UTF-8")
      end
    end)

    local writtenOk = FN.writeBytesSafely(TX.PLUGIN_PATH, finalBytes)
    TX.updateInProgress = false

    if writtenOk then
      if cleanVer ~= "" then
        TX.CURRENT_VERSION = cleanVer
        update_prefs.edit()
          .putString("installed_app_version", cleanVer)
          .putString("lastShownVersion", cleanVer)
          .apply()
      end
      TX.updateDismissedThisSession = true
      FN.playSound(SND.notification)
      FN.vibrate(180)

      AlertDialog.Builder(activity)
        .setTitle("Update Successful")
        .setMessage("Successfully updated to version " .. cleanVer .. ".\n\nClick OK to restart and apply the update.")
        .setCancelable(false)
        .setPositiveButton("OK", DialogInterface.OnClickListener{
          onClick = function()
            FN.stopAllSounds()
            FN.stopVoiceBubblePlayer()
            FN.unregisterSteering()
            local func, err = loadfile(TX.PLUGIN_PATH)
            if func then
              local runOk = pcall(func)
              if not runOk then pcall(function() activity.recreate() end) end
            else
              Toast.makeText(activity, "Reload error: " .. tostring(err), Toast.LENGTH_SHORT).show()
            end
          end
        })
        .show()
    else
      AlertDialog.Builder(activity)
        .setTitle("Update Failed")
        .setMessage("Could not save update file to " .. tostring(TX.PLUGIN_PATH))
        .setPositiveButton("OK", nil)
        .show()
    end
  end

  thread(function(tid, urlStr, ver)
    require "import"
    import "java.net.*"
    import "java.io.*"
    import "java.lang.reflect.Array"

    local ok, byteArr = pcall(function()
      local u = URL(urlStr)
      local conn = u.openConnection()
      conn.setRequestProperty("User-Agent", "Mozilla/5.0 (Linux; Android 10)")
      conn.setConnectTimeout(15000)
      conn.setReadTimeout(20000)
      if conn.getResponseCode() ~= 200 then return nil end
      local inp = conn.getInputStream()
      local baos = ByteArrayOutputStream()
      local buf = byte[4096]
      local n = inp.read(buf)
      while n ~= -1 do
        baos.write(buf, 0, n)
        n = inp.read(buf)
      end
      inp.close()
      baos.flush()
      local res = baos.toByteArray()
      baos.close()
      return res
    end)

    local len = 0
    if ok and byteArr ~= nil then
      pcall(function() len = Array.getLength(byteArr) end)
      if len == 0 then pcall(function() len = #byteArr end) end
    end
    call("onTaxiBinaryUpdateDownloaded", tid, (ok and byteArr ~= nil and len > 50), ver, byteArr)
  end, tId, dlUrl, onlineVersion)
end

function FN.showUpdatePopupWithNote(onlineVer, noteStr)
  if TX.updateDialogShowing then return end
  TX.updateDialogShowing = true
  FN.playSound(SND.notification)
  FN.vibrate(160)

  local cleanNote = FN.trim(tostring(noteStr or ""))
  local msgBody = "New Update Available!\nVersion: " .. onlineVer .. "\nCurrent Version: " .. TX.CURRENT_VERSION
  if cleanNote ~= "" and cleanNote ~= "404: Not Found" then
    msgBody = msgBody .. "\n\nWhat's New:\n" .. cleanNote
  end
  msgBody = msgBody .. "\n\nWould you like to update now?"

  local bld = AlertDialog.Builder(activity)
    .setTitle("New Update Available " .. onlineVer)
    .setMessage(msgBody)
    .setCancelable(false)
    .setPositiveButton("Update Now", DialogInterface.OnClickListener{
      onClick = function()
        TX.updateDialogShowing = false
        Toast.makeText(activity, "Downloading update...", Toast.LENGTH_SHORT).show()
        FN.performAutoUpdate(onlineVer)
      end
    })
    .setNegativeButton("Later", DialogInterface.OnClickListener{
      onClick = function()
        TX.updateDialogShowing = false
        TX.updateDismissedThisSession = true
      end
    })

  if cleanNote ~= "" and cleanNote ~= "404: Not Found" then
    bld.setNeutralButton("What's New", DialogInterface.OnClickListener{
      onClick = function()
        TX.updateDialogShowing = false
        AlertDialog.Builder(activity)
          .setTitle("What's New in Version " .. onlineVer)
          .setMessage(cleanNote)
          .setCancelable(false)
          .setPositiveButton("Update Now", DialogInterface.OnClickListener{
            onClick = function()
              Toast.makeText(activity, "Downloading update...", Toast.LENGTH_SHORT).show()
              FN.performAutoUpdate(onlineVer)
            end
          })
          .setNegativeButton("Later", DialogInterface.OnClickListener{
            onClick = function()
              TX.updateDismissedThisSession = true
            end
          })
          .show()
      end
    })
  end

  bld.show()
end

function FN.checkUpdate(manualCheck)
  if TX.updateInProgress or TX.updateDialogShowing then
    if manualCheck then FN.speak("Update check already in progress.") end
    return
  end
  if (not manualCheck) and TX.updateDismissedThisSession then return end
  if not FN.isNetworkAvailable() then
    if manualCheck then
      AlertDialog.Builder(activity)
        .setTitle("No Internet")
        .setMessage("Please connect to the internet and try again.")
        .setPositiveButton("OK", nil)
        .show()
    end
    return
  end

  if manualCheck then FN.speak("Checking for updates.") end
  TX.CURRENT_VERSION = FN.getCurrentAppVersion()
  local ts = tostring(System.currentTimeMillis())

  Http.get(VERSION_URL .. "?t=" .. ts, nil, "utf-8", nil, function(code, response)
    if code == 200 and response then
      local onlineVer = FN.trim(response)
      local installedVer = tostring(update_prefs.getString("installed_app_version", ""))
      if onlineVer ~= "" and onlineVer ~= TX.CURRENT_VERSION and onlineVer ~= installedVer then
        Http.get(UPDATE_NOTE_URL .. "?t=" .. ts, nil, "utf-8", nil, function(nCode, nResp)
          local noteTxt = (nCode == 200 and nResp) and FN.trim(tostring(nResp)) or ""
          FN.showUpdatePopupWithNote(onlineVer, noteTxt)
        end)
      else
        if onlineVer ~= "" then
          TX.CURRENT_VERSION = onlineVer
          update_prefs.edit().putString("installed_app_version", onlineVer).apply()
        end
        if manualCheck then
          AlertDialog.Builder(activity)
            .setTitle("Up to Date")
            .setMessage("You are already using the latest version " .. TX.CURRENT_VERSION .. ".")
            .setPositiveButton("OK", nil)
            .show()
        end
      end
    elseif manualCheck then
      AlertDialog.Builder(activity)
        .setTitle("Update Check Failed")
        .setMessage("Unable to reach update server HTTP " .. tostring(code) .. ".")
        .setPositiveButton("OK", nil)
        .show()
    end
  end)
end

-- ========================================================
-- ROLES & VERIFICATION (ONLY VERIFIED USERS SEE ADMIN PANEL)
-- ========================================================

function FN.isDeveloper(name)
  local low = FN.trim(tostring(name or "")):lower()
  return (low:find("ibrahim", 1, true) ~= nil or low:find("blind tech power hub", 1, true) ~= nil)
end

function FN.isVerified(name)
  if FN.isDeveloper(name) then return true end
  local low = FN.trim(tostring(name or "")):lower()
  if low == "" then return false end
  if prefs.getBoolean("verified_" .. name, false) then return true end
  for k, v in pairs(TX.verified_map) do
    local dec = FN.trim(FN.decodeKey(tostring(k))):lower()
    if dec == low and (v == true or v == "true") then
      return true
    end
  end
  return false
end

function FN.getDisplayName(name)
  local clean = FN.cleanLabel(name)
  if clean == "" then return "Driver" end
  if prefs.getBoolean("star_" .. clean, false) then
    clean = clean .. " Star"
  end
  if FN.isVerified(name) then
    clean = clean .. " Verified"
  end
  return clean
end

-- ========================================================
-- NETWORK & ZERO-BACKGROUND-DATA FIREBASE ENGINE
-- ========================================================

function FN.isNetworkAvailable()
  local ok, res = pcall(function()
    local cm = activity.getSystemService(Context.CONNECTIVITY_SERVICE)
    local info = cm.getActiveNetworkInfo()
    return (info ~= nil and info.isConnected())
  end)
  return ok and res
end

function FN.httpGet(path, cb)
  if not TX.isForeground or not FN.isNetworkAvailable() then
    if cb then cb(false, nil) end
    return
  end
  local url = FIREBASE_URL .. path
  Http.get(url, nil, "utf-8", nil, function(code, resp)
    if not TX.isForeground then return end
    if cb then cb(code == 200, resp) end
  end)
end

function FN.httpPutOrPost(path, method, dataTbl, cb)
  if not FN.isNetworkAvailable() then
    if cb then cb(false, nil) end
    return
  end
  local jsonStr = ""
  if type(dataTbl) == "string" then
    jsonStr = cjson.encode(dataTbl)
  elseif type(dataTbl) == "boolean" or type(dataTbl) == "number" then
    jsonStr = tostring(dataTbl)
  else
    local ok, enc = pcall(cjson.encode, dataTbl)
    if not ok then
      if cb then cb(false, nil) end
      return
    end
    jsonStr = enc
  end

  local url = FIREBASE_URL .. path
  local function done(code, resp)
    if cb then cb(code == 200 or code == 201, resp) end
  end

  if method == "PUT" and Http.put then
    Http.put(url, jsonStr, "utf-8", nil, done)
  else
    Http.post(url, jsonStr, "utf-8", nil, done)
  end
end

function FN.httpDelete(path, cb)
  if not FN.isNetworkAvailable() then
    if cb then cb(false, nil) end
    return
  end
  Http.delete(FIREBASE_URL .. path, nil, "utf-8", nil, function(code, resp)
    if cb then cb(code == 200, resp) end
  end)
end

-- ========================================================
-- STEERING SENSOR MANAGER
-- ========================================================

TX.accelerometer = TX.sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

function FN.registerSteering(onLeft, onRight, onCenter)
  if TX.sensorListener ~= nil then return end
  TX.sensorListener = SensorEventListener({
    onSensorChanged = function(event)
      local x = event.values[0]
      if x > 3.5 then
        if TX.steering_state ~= "left" then
          TX.steering_state = "left"
          FN.playSound(SND.steering)
          FN.vibrate(50)
          if onLeft then onLeft() end
        end
      elseif x < -3.5 then
        if TX.steering_state ~= "right" then
          TX.steering_state = "right"
          FN.playSound(SND.steering)
          FN.vibrate(50)
          if onRight then onRight() end
        end
      elseif x > -1.5 and x < 1.5 then
        if TX.steering_state ~= "center" then
          TX.steering_state = "center"
          if onCenter then onCenter() end
        end
      end
    end,
    onAccuracyChanged = function(s, a) end
  })
  TX.sensorManager.registerListener(TX.sensorListener, TX.accelerometer, SensorManager.SENSOR_DELAY_NORMAL)
end

function FN.unregisterSteering()
  if TX.sensorListener ~= nil then
    pcall(function() TX.sensorManager.unregisterListener(TX.sensorListener) end)
    TX.sensorListener = nil
    TX.steering_state = "center"
  end
end

-- ========================================================
-- WHATSAPP-STYLE VOICE MESSAGE CACHE, RECORDER & PLAYER
-- ========================================================

function FN.initVoiceCacheDir()
  local ok, p = pcall(function()
    local base = activity.getExternalFilesDir(nil) or activity.getFilesDir()
    local d = File(tostring(base.getAbsolutePath()) .. "/taxi_voice_cache")
    if not d.exists() then d.mkdirs() end
    return tostring(d.getAbsolutePath())
  end)
  TX.voice_cache_dir = (ok and p) or tostring(activity.getCacheDir().getAbsolutePath())
end
FN.initVoiceCacheDir()

function FN.getVoiceCachePath(msgId)
  local safe = tostring(msgId or "v"):gsub("[^%w_]", "_")
  return TX.voice_cache_dir .. "/v_" .. safe .. ".m4a"
end

function FN.saveBase64ToVoiceFile(msgId, b64)
  if not msgId or not b64 or b64 == "" then return false end
  local outP = FN.getVoiceCachePath(msgId)
  local ok, res = pcall(function()
    local f = File(outP)
    if f.exists() and f.length() > 0 then return true end
    local decoded = Base64.decode(tostring(b64), Base64.DEFAULT)
    local fos = FileOutputStream(outP)
    fos.write(decoded)
    fos.flush()
    fos.close()
    return true
  end)
  return ok and res
end

function FN.encodeFileToBase64(path)
  local ok, res = pcall(function()
    local f = File(path)
    if not f.exists() then return nil end
    local len = f.length()
    if len <= 0 or len > 750000 then return nil end
    local fis = FileInputStream(f)
    local arr = Array.newInstance(Byte.TYPE, len)
    local off = 0
    while off < len do
      local r = fis.read(arr, off, len - off)
      if r < 0 then break end
      off = off + r
    end
    fis.close()
    return Base64.encodeToString(arr, Base64.NO_WRAP)
  end)
  return ok and res or nil
end

function FN.startVoiceRecording(outPath)
  local rec = MediaRecorder()
  local ok = pcall(function()
    rec.setAudioSource(MediaRecorder.AudioSource.VOICE_RECOGNITION)
    rec.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
    rec.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
    rec.setAudioSamplingRate(24000)
    rec.setAudioEncodingBitRate(48000)
    rec.setOutputFile(outPath)
    rec.prepare()
    rec.start()
  end)
  if ok then return rec end
  pcall(function() rec.release() end)

  local rec2 = MediaRecorder()
  local ok2 = pcall(function()
    rec2.setAudioSource(MediaRecorder.AudioSource.MIC)
    rec2.setOutputFormat(MediaRecorder.OutputFormat.THREE_GPP)
    rec2.setAudioEncoder(MediaRecorder.AudioEncoder.AMR_NB)
    rec2.setOutputFile(outPath)
    rec2.prepare()
    rec2.start()
  end)
  if ok2 then return rec2 end
  pcall(function() rec2.release() end)
  return nil
end

function FN.stopVoiceBubblePlayer()
  if TX.voice_prog_runnable then
    pcall(function() TX.voice_prog_handler.removeCallbacks(TX.voice_prog_runnable) end)
    TX.voice_prog_runnable = nil
  end
  if TX.active_voice_mp then
    pcall(function()
      if TX.active_voice_mp.isPlaying() then TX.active_voice_mp.stop() end
      TX.active_voice_mp.release()
    end)
    TX.active_voice_mp = nil
  end
  if TX.active_voice_btn then
    local orig = TX.active_voice_btn.getTag()
    if orig then FN.setButtonLabel(TX.active_voice_btn, tostring(orig)) end
    TX.active_voice_btn = nil
  end
  if TX.active_voice_sb then
    pcall(function() TX.active_voice_sb.setProgress(0) end)
    TX.active_voice_sb = nil
  end
end

function FN.buildWhatsAppVoiceBubble(parentLayout, msgId, b64Data, durSec)
  FN.saveBase64ToVoiceFile(msgId, b64Data)
  local durStr = tostring(durSec or "1") .. "s"
  local row = FN.makeLayout(false, 4)
  local playLabel = "Play Voice " .. durStr
  local playBtn = FN.makeButton(playLabel, 0xFF1565C0, 0xFFFFFFFF)
  playBtn.setTag(playLabel)

  local speedBtn = FN.makeButton("1x", 0xFFE0E0E0, 0xFF111111)
  row.addView(playBtn, LinearLayout.LayoutParams(0, -2, 1))
  row.addView(speedBtn, LinearLayout.LayoutParams(-2, -2))
  parentLayout.addView(row, LinearLayout.LayoutParams(-1, -2))

  local sb = SeekBar(activity)
  sb.setMax(100)
  sb.setProgress(0)
  sb.setContentDescription("Voice progress slider")
  parentLayout.addView(sb, LinearLayout.LayoutParams(-1, -2))

  speedBtn.setOnClickListener(function()
    if TX.active_voice_speed == 1.0 then
      TX.active_voice_speed = 1.5
      FN.setButtonLabel(speedBtn, "1.5x")
    elseif TX.active_voice_speed == 1.5 then
      TX.active_voice_speed = 2.0
      FN.setButtonLabel(speedBtn, "2x")
    else
      TX.active_voice_speed = 1.0
      FN.setButtonLabel(speedBtn, "1x")
    end
    if TX.active_voice_btn == playBtn and TX.active_voice_mp and Build.VERSION.SDK_INT >= 23 then
      pcall(function()
        local p = TX.active_voice_mp.getPlaybackParams()
        p.setSpeed(TX.active_voice_speed)
        TX.active_voice_mp.setPlaybackParams(p)
      end)
    end
  end)

  sb.setOnSeekBarChangeListener(SeekBar.OnSeekBarChangeListener{
    onProgressChanged = function(s, prog, fromUser)
      if fromUser and TX.active_voice_btn == playBtn and TX.active_voice_mp then
        pcall(function()
          local tot = TX.active_voice_mp.getDuration()
          if tot > 0 then TX.active_voice_mp.seekTo(math.floor((prog / 100) * tot)) end
        end)
      end
    end,
    onStartTrackingTouch = function() end,
    onStopTrackingTouch = function() end
  })

  playBtn.setOnClickListener(function()
    if TX.active_voice_btn == playBtn then
      FN.stopVoiceBubblePlayer()
      return
    end
    FN.stopVoiceBubblePlayer()
    local filePath = FN.getVoiceCachePath(msgId)
    if not File(filePath).exists() then
      FN.saveBase64ToVoiceFile(msgId, b64Data)
    end
    local ok = pcall(function()
      local mp = MediaPlayer()
      mp.setDataSource(filePath)
      mp.prepare()
      if Build.VERSION.SDK_INT >= 23 then
        local p = mp.getPlaybackParams()
        p.setSpeed(TX.active_voice_speed)
        mp.setPlaybackParams(p)
      end
      mp.start()
      TX.active_voice_mp = mp
      TX.active_voice_btn = playBtn
      TX.active_voice_sb = sb
      FN.setButtonLabel(playBtn, "Stop Voice")

      TX.voice_prog_runnable = Runnable{
        run = function()
          if TX.active_voice_mp and TX.active_voice_btn == playBtn then
            pcall(function()
              if TX.active_voice_mp.isPlaying() then
                local cur = TX.active_voice_mp.getCurrentPosition()
                local tot = TX.active_voice_mp.getDuration()
                if tot > 0 then sb.setProgress(math.floor((cur / tot) * 100)) end
                TX.voice_prog_handler.postDelayed(TX.voice_prog_runnable, 250)
              end
            end)
          end
        end
      }
      TX.voice_prog_handler.postDelayed(TX.voice_prog_runnable, 250)

      mp.setOnCompletionListener(MediaPlayer.OnCompletionListener{
        onCompletion = function()
          FN.stopVoiceBubblePlayer()
        end
      })
    end)
    if not ok then
      FN.stopVoiceBubblePlayer()
      FN.speak("Unable to play voice message.")
    end
  end)
end

-- ========================================================
-- NOTIFICATIONS SYSTEM (FIXED PARSING FOR ALL FORMATS)
-- ========================================================

function FN.parseNotificationsList(rawJson)
  local list = {}
  if not rawJson or rawJson == "null" or rawJson == "{}" then return list end
  local ok, data = pcall(cjson.decode, rawJson)
  if not ok or type(data) ~= "table" then return list end

  for k, v in pairs(data) do
    if type(v) == "table" then
      local mTxt = tostring(v.message or v.text or v.msg or "")
      if FN.trim(mTxt) ~= "" then
        table.insert(list, {
          id = tostring(k),
          msg = mTxt,
          time = tostring(v.time or ""),
          sender = tostring(v.sender or "Admin")
        })
      end
    elseif type(v) == "string" and FN.trim(v) ~= "" then
      table.insert(list, {
        id = tostring(k),
        msg = v,
        time = "",
        sender = "Admin"
      })
    end
  end
  table.sort(list, function(a, b) return a.id > b.id end)
  return list
end

function FN.syncRolesAndNotifications()
  if not TX.isForeground or not FN.isNetworkAvailable() then return end

  FN.httpGet("verified_users.json", function(okV, resV)
    if okV and resV and resV ~= "null" then
      local ok, data = pcall(cjson.decode, resV)
      if ok and type(data) == "table" then TX.verified_map = data end
    end
  end)

  FN.httpGet("system/notifications.json", function(okN, resN)
    if not okN or not TX.notif_btn then return end
    local items = FN.parseNotificationsList(resN)
    local count = #items
    if count > 0 then
      FN.setButtonLabel(TX.notif_btn, "Notifications " .. tostring(count))
    else
      FN.setButtonLabel(TX.notif_btn, "Notifications")
    end
  end)
end

function FN.showNotificationsDialog()
  local layout = FN.makeLayout(true, 14)
  local scroll = ScrollView(activity)
  local listBox = FN.makeLayout(true, 8)
  scroll.addView(listBox)
  layout.addView(scroll, LinearLayout.LayoutParams(-1, 520))

  listBox.addView(FN.makeText("Loading notifications...", 14))

  local dlg = AlertDialog.Builder(activity)
    .setTitle("Notifications")
    .setView(layout)
    .setPositiveButton("Close", nil)
    .create()
  dlg.show()

  FN.httpGet("system/notifications.json", function(ok, res)
    listBox.removeAllViews()
    local items = ok and FN.parseNotificationsList(res) or {}

    if #items == 0 then
      listBox.addView(FN.makeText("No notifications right now.", 15))
      FN.speak("No notifications found.")
    else
      FN.playSound(SND.alert)
      FN.speak("Showing " .. tostring(#items) .. " notifications.")
      for _, it in ipairs(items) do
        local card = FN.makeLayout(true, 12)
        card.setBackgroundColor(0xFFEEEEEE)
        local hdr = FN.makeText("From " .. FN.getDisplayName(it.sender) .. " " .. it.time, 12, 0xFF0D47A1)
        local body = FN.makeText(it.msg, 15, 0xFF111111)
        card.addView(hdr)
        card.addView(body)
        listBox.addView(card, LinearLayout.LayoutParams(-1, -2))
      end
    end
  end)
end

-- ========================================================
-- BTP VOICE ROOM (SEPARATE DIALOG, REAL-TIME, HOLD/LOCK VOICE, 5-DAY AUTO-DELETE)
-- ========================================================

function FN.cleanupOldBtpMessages(msgsTbl)
  if type(msgsTbl) ~= "table" then return end
  local fiveDaysMs = 5 * 24 * 60 * 60 * 1000
  local nowMs = System.currentTimeMillis()
  for k, v in pairs(msgsTbl) do
    if type(v) == "table" then
      local ts = tonumber(v.ts_ms or k) or 0
      if ts > 0 and (nowMs - ts) > fiveDaysMs then
        FN.httpDelete("btp_room/messages/" .. tostring(k) .. ".json", nil)
      end
    end
  end
end

function FN.openBtpVoiceRoomDialog()
  local root = FN.makeLayout(true, 12)

  local topRow = FN.makeLayout(false, 6)
  topRow.setBackgroundColor(0xFFE8F5E9)
  local onlineTv = FN.makeText("BTP Voice Room Online: 1", 16, 0xFF1B5E20)
  topRow.addView(onlineTv, LinearLayout.LayoutParams(0, -2, 1))

  local clearBtn = FN.makeButton("Clear View", 0xFFE0E0E0, 0xFF111111)
  topRow.addView(clearBtn, LinearLayout.LayoutParams(-2, -2))
  root.addView(topRow)

  local scroll = ScrollView(activity)
  local chatList = FN.makeLayout(true, 8)
  scroll.addView(chatList)
  root.addView(scroll, LinearLayout.LayoutParams(-1, 360))

  local replyBar = FN.makeLayout(false, 6)
  replyBar.setBackgroundColor(0xFFE0E0E0)
  replyBar.setVisibility(View.GONE)
  local replyTv = FN.makeText("", 12)
  local cancelReplyBtn = FN.makeButton("Cancel")
  replyBar.addView(replyTv, LinearLayout.LayoutParams(0, -2, 1))
  replyBar.addView(cancelReplyBtn, LinearLayout.LayoutParams(-2, -2))
  root.addView(replyBar)

  local replyTarget = nil
  cancelReplyBtn.setOnClickListener(function()
    replyTarget = nil
    replyBar.setVisibility(View.GONE)
  end)

  local inputRow = FN.makeLayout(false, 4)
  local msgInput = EditText(activity)
  msgInput.setHint("Type message in BTP Room...")
  msgInput.setSingleLine(true)
  local sendBtn = FN.makeButton("Send", 0xFF1565C0, 0xFFFFFFFF)
  inputRow.addView(msgInput, LinearLayout.LayoutParams(0, -2, 1))
  inputRow.addView(sendBtn, LinearLayout.LayoutParams(-2, -2))
  root.addView(inputRow)

  local voiceBox = FN.makeLayout(true, 8)
  voiceBox.setBackgroundColor(0xFFECEFF1)

  local recStatusTv = FN.makeText("Hold Record button to speak, release to send, swipe up to lock", 12, 0xFF37474F)
  voiceBox.addView(recStatusTv)

  local holdVoiceBtn = FN.makeButton("Hold to Record Voice", 0xFFD32F2F, 0xFFFFFFFF)
  voiceBox.addView(holdVoiceBtn, LinearLayout.LayoutParams(-1, -2))

  local lockedRow = FN.makeLayout(false, 2)
  lockedRow.setVisibility(View.GONE)
  local pauseResumeBtn = FN.makeButton("Pause", 0xFFFFA000, 0xFFFFFFFF)
  local previewRecBtn = FN.makeButton("Preview", 0xFF0288D1, 0xFFFFFFFF)
  local sendLockedBtn = FN.makeButton("Send", 0xFF2E7D32, 0xFFFFFFFF)
  local discardLockedBtn = FN.makeButton("Discard", 0xFF616161, 0xFFFFFFFF)

  lockedRow.addView(pauseResumeBtn, LinearLayout.LayoutParams(0, -2, 1))
  lockedRow.addView(previewRecBtn, LinearLayout.LayoutParams(0, -2, 1))
  lockedRow.addView(sendLockedBtn, LinearLayout.LayoutParams(0, -2, 1))
  lockedRow.addView(discardLockedBtn, LinearLayout.LayoutParams(0, -2, 1))
  voiceBox.addView(lockedRow, LinearLayout.LayoutParams(-1, -2))
  root.addView(voiceBox)

  local dialog = AlertDialog.Builder(activity)
    .setTitle("BTP Voice Room")
    .setView(root)
    .setNegativeButton("Leave Room", nil)
    .create()
  dialog.show()

  local roomActive = true
  local lastHash = ""
  local isFirstLoad = true
  local pollHandler = Handler(Looper.getMainLooper())
  local pollRunnable = nil

  local recState = "idle"
  local mediaRec = nil
  local previewMp = nil
  local recFilePath = TX.voice_cache_dir .. "/btp_hold_rec.m4a"
  local recSec = 0
  local recTimerHandler = Handler(Looper.getMainLooper())
  local recTimerRunnable = nil
  local touchStartY = 0

  local function stopPreview()
    if previewMp then
      pcall(function()
        if previewMp.isPlaying() then previewMp.stop() end
        previewMp.release()
      end)
      previewMp = nil
    end
    FN.setButtonLabel(previewRecBtn, "Preview")
  end

  local function resetRecorder()
    recState = "idle"
    recSec = 0
    if recTimerRunnable then
      pcall(function() recTimerHandler.removeCallbacks(recTimerRunnable) end)
      recTimerRunnable = nil
    end
    if mediaRec then
      pcall(function() mediaRec.stop() mediaRec.release() end)
      mediaRec = nil
    end
    stopPreview()
    holdVoiceBtn.setVisibility(View.VISIBLE)
    FN.setButtonLabel(holdVoiceBtn, "Hold to Record Voice")
    lockedRow.setVisibility(View.GONE)
    recStatusTv.setText("Hold Record button to speak, release to send, swipe up to lock")
  end

  local function sendRecordedVoiceFile()
    local finalSec = math.max(1, recSec)
    if mediaRec then
      pcall(function() mediaRec.stop() mediaRec.release() end)
      mediaRec = nil
    end
    if recTimerRunnable then
      pcall(function() recTimerHandler.removeCallbacks(recTimerRunnable) end)
      recTimerRunnable = nil
    end
    stopPreview()

    local b64 = FN.encodeFileToBase64(recFilePath)
    resetRecorder()
    if not b64 or b64 == "" then
      FN.speak("Recording too short.")
      return
    end

    local nowMs = System.currentTimeMillis()
    local msgId = tostring(nowMs)
    FN.saveBase64ToVoiceFile(msgId, b64)

    local payload = {
      sender = TX.current_user,
      type = "voice",
      content = b64,
      duration = finalSec,
      time = os.date("%I:%M %p"),
      ts_ms = nowMs
    }
    if replyTarget then
      payload.reply_to = replyTarget
      replyTarget = nil
      replyBar.setVisibility(View.GONE)
    end

    FN.playSound(SND.msg_send)
    FN.httpPutOrPost("btp_room/messages/" .. msgId .. ".json", "PUT", payload, function(ok)
      if ok then FN.speak("Voice message sent.") end
    end)
  end

  local function startRecTimer()
    if recTimerRunnable then
      pcall(function() recTimerHandler.removeCallbacks(recTimerRunnable) end)
    end
    recTimerRunnable = Runnable{
      run = function()
        if (recState == "holding" or recState == "locked") and roomActive then
          recSec = recSec + 1
          if recState == "holding" then
            recStatusTv.setText("Recording " .. tostring(recSec) .. "s Release to send, Swipe up to lock")
          else
            recStatusTv.setText("Recording Locked " .. tostring(recSec) .. "s")
          end
          if recSec >= 60 then
            sendRecordedVoiceFile()
          else
            recTimerHandler.postDelayed(recTimerRunnable, 1000)
          end
        end
      end
    }
    recTimerHandler.postDelayed(recTimerRunnable, 1000)
  end

  holdVoiceBtn.setOnTouchListener(View.OnTouchListener{
    onTouch = function(v, event)
      local act = event.getAction()
      if act == MotionEvent.ACTION_DOWN then
        if recState ~= "idle" then return true end
        FN.stopVoiceBubblePlayer()
        local oldF = File(recFilePath)
        if oldF.exists() then oldF.delete() end

        mediaRec = FN.startVoiceRecording(recFilePath)
        if not mediaRec then
          FN.speak("Microphone permission required.")
          return true
        end
        recState = "holding"
        recSec = 0
        touchStartY = event.getY()
        FN.vibrate(70)
        FN.setButtonLabel(holdVoiceBtn, "Recording Release to Send Swipe Up to Lock")
        recStatusTv.setText("Recording 0s Release to send, Swipe up to lock")
        startRecTimer()
        return true

      elseif act == MotionEvent.ACTION_MOVE then
        if recState == "holding" then
          local diffY = touchStartY - event.getY()
          if diffY > 80 then
            recState = "locked"
            FN.vibrate(100)
            FN.speak("Recording locked. Use Pause, Preview, Send, or Discard.")
            holdVoiceBtn.setVisibility(View.GONE)
            lockedRow.setVisibility(View.VISIBLE)
            FN.setButtonLabel(pauseResumeBtn, "Pause")
            recStatusTv.setText("Recording Locked " .. tostring(recSec) .. "s")
          end
        end
        return true

      elseif act == MotionEvent.ACTION_UP or act == MotionEvent.ACTION_CANCEL then
        if recState == "holding" then
          sendRecordedVoiceFile()
        end
        return true
      end
      return false
    end
  })

  pauseResumeBtn.setOnClickListener(function()
    if Build.VERSION.SDK_INT < 24 or not mediaRec then
      FN.speak("Pause requires Android 7 or above.")
      return
    end
    if recState == "locked" then
      pcall(function() mediaRec.pause() end)
      recState = "paused"
      FN.setButtonLabel(pauseResumeBtn, "Resume")
      recStatusTv.setText("Recording Paused at " .. tostring(recSec) .. "s")
      FN.speak("Recording paused.")
    elseif recState == "paused" then
      pcall(function() mediaRec.resume() end)
      recState = "locked"
      FN.setButtonLabel(pauseResumeBtn, "Pause")
      recStatusTv.setText("Recording Resumed " .. tostring(recSec) .. "s")
      FN.speak("Recording resumed.")
    end
  end)

  previewRecBtn.setOnClickListener(function()
    if previewMp then
      stopPreview()
      return
    end
    if mediaRec and recState == "locked" and Build.VERSION.SDK_INT >= 24 then
      pcall(function() mediaRec.pause() end)
      recState = "paused"
      FN.setButtonLabel(pauseResumeBtn, "Resume")
    end
    pcall(function()
      local f = File(recFilePath)
      if f.exists() and f.length() > 0 then
        previewMp = MediaPlayer()
        previewMp.setDataSource(recFilePath)
        previewMp.prepare()
        previewMp.start()
        FN.setButtonLabel(previewRecBtn, "Stop Preview")
        previewMp.setOnCompletionListener(MediaPlayer.OnCompletionListener{
          onCompletion = function() stopPreview() end
        })
      end
    end)
  end)

  sendLockedBtn.setOnClickListener(function()
    sendRecordedVoiceFile()
  end)

  discardLockedBtn.setOnClickListener(function()
    resetRecorder()
    FN.speak("Voice recording discarded.")
  end)

  clearBtn.setOnClickListener(function()
    chatList.removeAllViews()
    FN.speak("Chat view cleared.")
  end)

  FN.httpPutOrPost("btp_room/online/" .. FN.encodeKey(TX.current_user) .. ".json", "PUT", System.currentTimeMillis(), nil)

  local function closeBtpRoom()
    roomActive = false
    resetRecorder()
    FN.stopVoiceBubblePlayer()
    if pollRunnable then
      pcall(function() pollHandler.removeCallbacks(pollRunnable) end)
      pollRunnable = nil
    end
    FN.httpDelete("btp_room/online/" .. FN.encodeKey(TX.current_user) .. ".json", nil)
  end

  dialog.setOnDismissListener(DialogInterface.OnDismissListener{ onDismiss = closeBtpRoom })

  sendBtn.setOnClickListener(function()
    local txt = FN.trim(msgInput.getText())
    if txt == "" then return end
    local nowMs = System.currentTimeMillis()
    local payload = {
      sender = TX.current_user,
      type = "text",
      content = txt,
      time = os.date("%I:%M %p"),
      ts_ms = nowMs
    }
    if replyTarget then
      payload.reply_to = replyTarget
      replyTarget = nil
      replyBar.setVisibility(View.GONE)
    end
    msgInput.setText("")
    FN.playSound(SND.msg_send)
    FN.httpPutOrPost("btp_room/messages/" .. tostring(nowMs) .. ".json", "PUT", payload, nil)
  end)

  local function pollBtpRoom()
    if not roomActive or not TX.isForeground then return end

    FN.httpGet("btp_room/online.json", function(okO, resO)
      if not roomActive then return end
      local onlineCnt = 1
      if okO and resO and resO ~= "null" then
        local decOk, oTbl = pcall(cjson.decode, resO)
        if decOk and type(oTbl) == "table" then
          local activeCnt = 0
          local nowMs = System.currentTimeMillis()
          for uk, ts in pairs(oTbl) do
            if (nowMs - (tonumber(ts) or 0)) < 60000 then
              activeCnt = activeCnt + 1
            else
              FN.httpDelete("btp_room/online/" .. tostring(uk) .. ".json", nil)
            end
          end
          onlineCnt = math.max(1, activeCnt)
        end
      end
      onlineTv.setText("BTP Voice Room Online: " .. tostring(onlineCnt))
      dialog.setTitle("BTP Voice Room Online: " .. tostring(onlineCnt))
    end)

    FN.httpPutOrPost("btp_room/online/" .. FN.encodeKey(TX.current_user) .. ".json", "PUT", System.currentTimeMillis(), nil)

    FN.httpGet('btp_room/messages.json?orderBy="$key"&limitToLast=40', function(okM, resM)
      if not roomActive then return end
      if okM and resM and resM ~= "null" then
        local decOk, mTbl = pcall(cjson.decode, resM)
        if decOk and type(mTbl) == "table" then
          FN.cleanupOldBtpMessages(mTbl)
          local list = {}
          local keys = {}
          for k, v in pairs(mTbl) do
            if type(v) == "table" then
              v.id = k
              table.insert(list, v)
              table.insert(keys, tostring(k))
            end
          end
          table.sort(keys)
          local curHash = table.concat(keys, ",")
          if curHash ~= lastHash and TX.active_voice_mp == nil then
            lastHash = curHash
            table.sort(list, function(a, b) return tostring(a.id) < tostring(b.id) end)
            chatList.removeAllViews()

            local latestMsg = list[#list]
            if not isFirstLoad and latestMsg and FN.trim(tostring(latestMsg.sender)):lower() ~= FN.trim(TX.current_user):lower() then
              FN.playSound(SND.msg_received)
              if latestMsg.type == "voice" then
                FN.speak("Voice message from " .. FN.cleanLabel(latestMsg.sender))
              else
                FN.speak(FN.cleanLabel(latestMsg.sender) .. " says " .. FN.cleanLabel(latestMsg.content))
              end
            end
            isFirstLoad = false

            for _, m in ipairs(list) do
              local isMe = (FN.trim(tostring(m.sender)):lower() == FN.trim(TX.current_user):lower())
              local bubble = FN.makeLayout(true, 10)
              bubble.setBackgroundColor(isMe and 0xFFDCF8C6 or 0xFFFFFFFF)
              bubble.setFocusable(true)
              bubble.setClickable(true)

              if type(m.reply_to) == "table" then
                local qBox = FN.makeLayout(true, 6)
                qBox.setBackgroundColor(0xFFE0E0E0)
                qBox.addView(FN.makeText("Replying to " .. FN.cleanLabel(m.reply_to.sender) .. ": " .. FN.cleanLabel(m.reply_to.text), 11))
                bubble.addView(qBox, LinearLayout.LayoutParams(-1, -2))
              end

              local senderLbl = isMe and "You" or FN.getDisplayName(m.sender)
              if m.type == "voice" then
                bubble.addView(FN.makeText(senderLbl .. " Voice Message", 14, 0xFF0D47A1))
                FN.buildWhatsAppVoiceBubble(bubble, m.id, m.content, m.duration)
              else
                bubble.addView(FN.makeText(senderLbl .. ": " .. FN.cleanLabel(m.content), 15))
              end

              bubble.addView(FN.makeText(tostring(m.time or ""), 11, 0xFF666666))
              chatList.addView(bubble, LinearLayout.LayoutParams(-1, -2))

              bubble.setOnClickListener(function()
                local opts = {"Reply", "Delete for Me"}
                if isMe or FN.isVerified(TX.current_user) then
                  table.insert(opts, "Delete for Everyone")
                end
                AlertDialog.Builder(activity)
                  .setTitle("Message Options")
                  .setItems(opts, DialogInterface.OnClickListener{
                    onClick = function(_, w)
                      local ch = opts[w + 1]
                      if ch == "Reply" then
                        replyTarget = { sender = m.sender, text = (m.type == "voice" and "Voice Message" or m.content) }
                        replyTv.setText("Replying to " .. FN.cleanLabel(m.sender))
                        replyBar.setVisibility(View.VISIBLE)
                        msgInput.requestFocus()
                      elseif ch == "Delete for Me" then
                        bubble.setVisibility(View.GONE)
                      elseif ch == "Delete for Everyone" then
                        FN.httpDelete("btp_room/messages/" .. tostring(m.id) .. ".json", nil)
                        lastHash = ""
                      end
                    end
                  }).show()
              end)
            end

            scroll.post(Runnable{ run = function() scroll.fullScroll(ScrollView.FOCUS_DOWN) end })
          end
        end
      end
    end)

    pollRunnable = Runnable{ run = pollBtpRoom }
    pollHandler.postDelayed(pollRunnable, 2500)
  end

  FN.speak("Joined BTP Voice Room.")
  pollBtpRoom()
end

-- ========================================================
-- ONLINE MULTIPLAYER (AVAILABLE ROOMS WITH TIME & COUNT, 20s AUTO-EXPIRE, HOUSE A/B, KICK 10 COINS)
-- ========================================================

function FN.showOnlineMultiplayerDialog()
  if TX.car_broken then
    FN.speak("Your car is broken. Please repair it in Settings first.")
    Toast.makeText(activity, "Car is broken! Repair first.", Toast.LENGTH_SHORT).show()
    return
  end

  local root = FN.makeLayout(true, 14)

  local createBtn = FN.makeButton("Create Room", 0xFF2E7D32, 0xFFFFFFFF)
  root.addView(createBtn, LinearLayout.LayoutParams(-1, -2))

  local headerTv = FN.makeText("Available Rooms Loading...", 16, 0xFF0D47A1)
  headerTv.setPadding(0, 14, 0, 8)
  root.addView(headerTv)

  local scroll = ScrollView(activity)
  local roomsListBox = FN.makeLayout(true, 8)
  scroll.addView(roomsListBox)
  root.addView(scroll, LinearLayout.LayoutParams(-1, 440))

  local lobbyDlg = AlertDialog.Builder(activity)
    .setTitle("Online Multiplayer")
    .setView(root)
    .setNegativeButton("Close", nil)
    .create()
  lobbyDlg.show()

  local isBrowserOpen = true
  local browserHandler = Handler(Looper.getMainLooper())
  local browserRunnable = nil

  lobbyDlg.setOnDismissListener(DialogInterface.OnDismissListener{
    onDismiss = function()
      isBrowserOpen = false
      if browserRunnable then pcall(function() browserHandler.removeCallbacks(browserRunnable) end) end
    end
  })

  createBtn.setOnClickListener(function()
    local cBox = FN.makeLayout(true, 14)

    cBox.addView(FN.makeText("Room Title:", 14, 0xFF0D47A1))
    local rNameInp = EditText(activity)
    rNameInp.setHint("Enter Room Title")
    rNameInp.setText(TX.current_user .. " Room")
    cBox.addView(rNameInp)

    local pointOptions = {
      "100 Points Short Race",
      "200 Points Standard Race",
      "300 Points Pro Race",
      "500 Points Championship",
      "1000 Points Grand Prix"
    }
    local pointValues = {100, 200, 300, 500, 1000}
    local selectedPointIdx = 1

    cBox.addView(FN.makeText("Select Target Points:", 14, 0xFF0D47A1))
    local selectPointsBtn = FN.makeButton("Target: " .. pointOptions[selectedPointIdx], 0xFFE3F2FD, 0xFF0D47A1)
    cBox.addView(selectPointsBtn, LinearLayout.LayoutParams(-1, -2))

    selectPointsBtn.setOnClickListener(function()
      AlertDialog.Builder(activity)
        .setTitle("Select Target Points")
        .setItems(pointOptions, DialogInterface.OnClickListener{
          onClick = function(_, idx)
            selectedPointIdx = idx + 1
            FN.setButtonLabel(selectPointsBtn, "Target: " .. pointOptions[selectedPointIdx])
            FN.speak("Selected " .. pointOptions[selectedPointIdx])
          end
        })
        .show()
    end)

    AlertDialog.Builder(activity)
      .setTitle("Create Multiplayer Room")
      .setView(cBox)
      .setPositiveButton("Create", DialogInterface.OnClickListener{
        onClick = function()
          local rName = FN.cleanLabel(rNameInp.getText())
          if rName == "" then rName = TX.current_user .. " Room" end
          local targetScore = pointValues[selectedPointIdx] or 100
          local nowMs = System.currentTimeMillis()
          local createdClock = os.date("%I:%M %p")

          local roomId = "room_" .. tostring(nowMs)
          local playersTbl = {}
          playersTbl[FN.encodeKey(TX.current_user)] = {
            name = TX.current_user,
            house = "House A",
            door_step = "pending",
            health = 100,
            score = 0,
            animals_hit = 0,
            finished = false
          }

          local roomPayload = {
            id = roomId,
            room_name = rName,
            creator = TX.current_user,
            target_score = targetScore,
            status = "waiting",
            created_time = createdClock,
            created_ms = nowMs,
            last_activity_ms = nowMs,
            players = playersTbl
          }

          FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. ".json", "PUT", roomPayload, function(ok)
            if ok then
              isBrowserOpen = false
              lobbyDlg.dismiss()
              FN.playSound(SND.notification)
              FN.speak("Room " .. rName .. " created.")
              FN.openMultiplayerWaitingAndGameDialog(roomId, true)
            else
              FN.speak("Failed to create room. Check internet connection.")
            end
          end)
        end
      })
      .setNegativeButton("Cancel", nil)
      .show()
  end)

  local function refreshAvailableRooms()
    if not isBrowserOpen or not TX.isForeground then return end
    FN.httpGet("taxi_mp_rooms.json", function(ok, res)
      if not isBrowserOpen then return end
      roomsListBox.removeAllViews()
      local availList = {}
      local nowMs = System.currentTimeMillis()

      if ok and res and res ~= "null" then
        local decOk, data = pcall(cjson.decode, res)
        if decOk and type(data) == "table" then
          for rid, r in pairs(data) do
            if type(r) == "table" then
              local lastAct = tonumber(r.last_activity_ms or r.created_ms) or 0
              local st = tostring(r.status or "waiting")
              -- Auto expire after 20 seconds of inactivity in waiting state
              if st == "waiting" and lastAct > 0 and (nowMs - lastAct) > 20000 then
                FN.httpDelete("taxi_mp_rooms/" .. tostring(rid) .. ".json", nil)
              elseif st == "waiting" then
                r.id = rid
                table.insert(availList, r)
              end
            end
          end
        end
      end

      table.sort(availList, function(a, b) return (tonumber(a.created_ms) or 0) > (tonumber(b.created_ms) or 0) end)
      headerTv.setText("Available Rooms: " .. tostring(#availList))

      if #availList == 0 then
        roomsListBox.addView(FN.makeText("No active rooms right now. Tap Create Room to host one.", 14))
      else
        for idx, rm in ipairs(availList) do
          local card = FN.makeLayout(true, 12)
          card.setBackgroundColor(0xFFE3F2FD)
          card.setFocusable(true)
          card.setClickable(true)

          local pCount = type(rm.players) == "table" and FN.tableSize(rm.players) or 0
          local joinWord = (pCount == 1) and "1 joined" or (tostring(pCount) .. " joined")
          local cTime = tostring(rm.created_time or "Just now")
          local titleStr = FN.cleanLabel(rm.room_name or ("Room " .. tostring(idx)))
          local subStr = "Active Created at " .. cTime .. " " .. joinWord .. " Target: " .. tostring(rm.target_score or 100) .. " Points"

          card.addView(FN.makeText(titleStr, 17, 0xFF0D47A1))
          card.addView(FN.makeText(subStr, 13, 0xFF1B5E20))

          local joinBtn = FN.makeButton("Enter " .. titleStr, 0xFF1565C0, 0xFFFFFFFF)
          card.addView(joinBtn, LinearLayout.LayoutParams(-1, -2))

          local function enterThisRoom()
            local isCreator = (FN.trim(tostring(rm.creator)):lower() == FN.trim(TX.current_user):lower())
            local assignedHouse = isCreator and "House A" or "Waiting"
            local nowEnterMs = System.currentTimeMillis()
            local pData = {
              name = TX.current_user,
              house = assignedHouse,
              door_step = "pending",
              health = 100,
              score = 0,
              animals_hit = 0,
              finished = false
            }
            FN.httpPutOrPost("taxi_mp_rooms/" .. rm.id .. "/last_activity_ms.json", "PUT", nowEnterMs, nil)
            FN.httpPutOrPost("taxi_mp_rooms/" .. rm.id .. "/players/" .. FN.encodeKey(TX.current_user) .. ".json", "PUT", pData, function(jOk)
              if jOk then
                local joinEvent = {
                  sender = "System",
                  text = FN.cleanLabel(TX.current_user) .. " entered this room",
                  ts = nowEnterMs
                }
                FN.httpPutOrPost("taxi_mp_rooms/" .. rm.id .. "/chat/" .. tostring(nowEnterMs) .. ".json", "PUT", joinEvent, nil)
                isBrowserOpen = false
                lobbyDlg.dismiss()
                FN.openMultiplayerWaitingAndGameDialog(rm.id, isCreator)
              end
            end)
          end

          joinBtn.setOnClickListener(enterThisRoom)
          card.setOnClickListener(enterThisRoom)
          roomsListBox.addView(card, LinearLayout.LayoutParams(-1, -2))
        end
      end
    end)

    browserRunnable = Runnable{ run = refreshAvailableRooms }
    browserHandler.postDelayed(browserRunnable, 2500)
  end

  FN.speak("Online Multiplayer. Tap Create Room or enter an available room.")
  refreshAvailableRooms()
end

-- ========================================================
-- MULTIPLAYER ROOM LOBBY (HOUSE A/B, WAITING LIST, KICK 10 COINS, DOOR GATE & RACING)
-- ========================================================

function FN.openMultiplayerWaitingAndGameDialog(roomId, isCreator)
  local root = FN.makeLayout(true, 12)

  local roomTitleTv = FN.makeText("Multiplayer Room", 19, 0xFF0D47A1)
  root.addView(roomTitleTv)

  local statusSummaryTv = FN.makeText("House A: 1 | House B: 0 | Waiting List: 0", 14, 0xFF1B5E20)
  statusSummaryTv.setPadding(0, 4, 0, 8)
  root.addView(statusSummaryTv)

  -- House A, House B & Waiting List Container
  local teamsBox = FN.makeLayout(true, 6)
  teamsBox.setBackgroundColor(0xFFF5F5F5)
  root.addView(teamsBox, LinearLayout.LayoutParams(-1, -2))

  -- Creator Controls Row (Start Game + Delete Room)
  local creatorCtrlRow = FN.makeLayout(false, 4)
  creatorCtrlRow.setVisibility(isCreator and View.VISIBLE or View.GONE)
  local startRaceBtn = FN.makeButton("Start Game", 0xFF2E7D32, 0xFFFFFFFF)
  local deleteRoomBtn = FN.makeButton("Delete Room", 0xFFD32F2F, 0xFFFFFFFF)
  creatorCtrlRow.addView(startRaceBtn, LinearLayout.LayoutParams(0, -2, 1))
  creatorCtrlRow.addView(deleteRoomBtn, LinearLayout.LayoutParams(0, -2, 1))
  root.addView(creatorCtrlRow)

  -- Individual Door Open & Door Close Gate Panel
  local doorGatePanel = FN.makeLayout(true, 10)
  doorGatePanel.setBackgroundColor(0xFFFFF3E0)
  doorGatePanel.setVisibility(View.GONE)

  local doorGateStatusTv = FN.makeText("First open your taxi door, then close your taxi door.", 15, 0xFFE65100)
  doorGatePanel.addView(doorGateStatusTv)

  local mpOpenDoorBtn = FN.makeButton("Open Door", 0xFF1565C0, 0xFFFFFFFF)
  local mpCloseDoorBtn = FN.makeButton("Close Door", 0xFF2E7D32, 0xFFFFFFFF)
  mpCloseDoorBtn.setVisibility(View.GONE)

  doorGatePanel.addView(mpOpenDoorBtn, LinearLayout.LayoutParams(-1, -2))
  doorGatePanel.addView(mpCloseDoorBtn, LinearLayout.LayoutParams(-1, -2))
  root.addView(doorGatePanel)

  -- Live Racing Panel (Health, Score, Horn, Brake, Accelerate)
  local racePanel = FN.makeLayout(true, 8)
  racePanel.setBackgroundColor(0xFFE8F5E9)
  racePanel.setVisibility(View.GONE)

  local raceHealthTv = FN.makeText("Health: 100% | Score: 0", 15, 0xFF1B5E20)
  racePanel.addView(raceHealthTv)

  local raceSpeedTv = FN.makeText("Speed: 50 km/h", 14, 0xFFD84315)
  racePanel.addView(raceSpeedTv)

  local raceBtnRow = FN.makeLayout(false, 4)
  local mpHornBtn = FN.makeButton("Horn", 0xFF1565C0, 0xFFFFFFFF)
  local mpBrakeBtn = FN.makeButton("Brake", 0xFFD32F2F, 0xFFFFFFFF)
  local mpAccelBtn = FN.makeButton("Accelerate", 0xFF2E7D32, 0xFFFFFFFF)
  raceBtnRow.addView(mpHornBtn, LinearLayout.LayoutParams(0, -2, 1))
  raceBtnRow.addView(mpBrakeBtn, LinearLayout.LayoutParams(0, -2, 1))
  raceBtnRow.addView(mpAccelBtn, LinearLayout.LayoutParams(0, -2, 1))
  racePanel.addView(raceBtnRow)
  root.addView(racePanel)

  -- Room Chat & Live Events Feed
  local chatScroll = ScrollView(activity)
  local chatBox = FN.makeLayout(true, 6)
  chatScroll.addView(chatBox)
  root.addView(chatScroll, LinearLayout.LayoutParams(-1, 170))

  local msgRow = FN.makeLayout(false, 4)
  local roomMsgInp = EditText(activity)
  roomMsgInp.setHint("Send message in room...")
  roomMsgInp.setSingleLine(true)
  local roomSendBtn = FN.makeButton("Send Message", 0xFF1565C0, 0xFFFFFFFF)
  msgRow.addView(roomMsgInp, LinearLayout.LayoutParams(0, -2, 1))
  msgRow.addView(roomSendBtn, LinearLayout.LayoutParams(-2, -2))
  root.addView(msgRow)

  local dlg = AlertDialog.Builder(activity)
    .setTitle("Multiplayer Room")
    .setView(root)
    .setNegativeButton("Leave Room", nil)
    .create()
  dlg.show()

  local roomOpen = true
  local doorGateAnnounced = false
  local myLocalDoorState = "pending"
  local raceStarted = false
  local raceEnded = false
  local lastChatKey = ""
  local lastHornKey = ""
  local myScore = 0
  local myHealth = 100
  local animalsHit = 0
  local targetScore = 100
  local currentHazard = "none"
  local speedMult = 1
  local wasKickedOut = false
  local roomDeletedByCreator = false

  local pollHandler = Handler(Looper.getMainLooper())
  local pollRunnable = nil

  local function touchRoomActivity()
    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/last_activity_ms.json", "PUT", System.currentTimeMillis(), nil)
  end

  local function cleanupMpRoom()
    roomOpen = false
    raceStarted = false
    FN.stopAllSounds()
    FN.unregisterSteering()
    if pollRunnable then pcall(function() pollHandler.removeCallbacks(pollRunnable) end) end

    if roomDeletedByCreator then
      FN.httpDelete("taxi_mp_rooms/" .. roomId .. ".json", nil)
      return
    end

    if not wasKickedOut and not raceEnded then
      local leftTs = System.currentTimeMillis()
      FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/last_activity_ms.json", "PUT", leftTs, nil)
      FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/chat/" .. tostring(leftTs) .. ".json", "PUT", {
        sender = "System",
        text = FN.cleanLabel(TX.current_user) .. " left this room",
        ts = leftTs
      }, nil)
      -- Creator can leave and come back later (room stays active for 20s inactivity window); guests get removed
      if not isCreator then
        FN.httpDelete("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. ".json", nil)
      end
    end
  end

  dlg.setOnDismissListener(DialogInterface.OnDismissListener{ onDismiss = cleanupMpRoom })

  deleteRoomBtn.setOnClickListener(function()
    if not isCreator then return end
    roomDeletedByCreator = true
    FN.speak("Room deleted.")
    dlg.dismiss()
  end)

  roomSendBtn.setOnClickListener(function()
    local txt = FN.trim(roomMsgInp.getText())
    if txt == "" then return end
    roomMsgInp.setText("")
    local ts = System.currentTimeMillis()
    touchRoomActivity()
    FN.playSound(SND.msg_send)
    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/chat/" .. tostring(ts) .. ".json", "PUT", {
      sender = TX.current_user,
      text = txt,
      ts = ts
    }, nil)
  end)

  -- Start Game Button (Creator Only, Kicks Out Extra Waiting List Players)
  startRaceBtn.setOnClickListener(function()
    if not isCreator then return end
    AlertDialog.Builder(activity)
      .setTitle("Confirm Start Game")
      .setMessage("Start race with House A and House B? Any extra players in the Waiting List will be kicked out of the room.")
      .setPositiveButton("Start Game", DialogInterface.OnClickListener{
        onClick = function()
          FN.httpGet("taxi_mp_rooms/" .. roomId .. "/players.json", function(okP, resP)
            local houseBCount = 0
            if okP and resP and resP ~= "null" then
              local decOk, pTbl = pcall(cjson.decode, resP)
              if decOk and type(pTbl) == "table" then
                for pKey, pObj in pairs(pTbl) do
                  if type(pObj) == "table" then
                    local h = tostring(pObj.house or "Waiting")
                    if h == "House B" then
                      houseBCount = houseBCount + 1
                    elseif h ~= "House A" then
                      -- Kick out all unassigned waiting list users
                      FN.httpDelete("taxi_mp_rooms/" .. roomId .. "/players/" .. tostring(pKey) .. ".json", nil)
                    end
                  end
                end
              end
            end
            if houseBCount == 0 then
              FN.speak("Please assign at least one player to House B from the waiting list before starting.")
              Toast.makeText(activity, "Assign a player to House B first!", Toast.LENGTH_SHORT).show()
              return
            end
            touchRoomActivity()
            FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/status.json", "PUT", "door_check", function(ok)
              if ok then
                FN.speak("Game started. Open your door and close your door.")
              end
            end)
          end)
        end
      })
      .setNegativeButton("Cancel", nil)
      .show()
  end)

  mpOpenDoorBtn.setOnClickListener(function()
    if myLocalDoorState ~= "pending" then return end
    myLocalDoorState = "opened"
    mpOpenDoorBtn.setVisibility(View.GONE)
    mpCloseDoorBtn.setVisibility(View.VISIBLE)
    FN.playSound(SND.door_open)
    doorGateStatusTv.setText("Door is OPEN. Now tap Close Door to start racing.")
    FN.speak("Door opened. Now tap Close Door.")
    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/door_step.json", "PUT", "opened", nil)
  end)

  mpCloseDoorBtn.setOnClickListener(function()
    if myLocalDoorState ~= "opened" then return end
    myLocalDoorState = "closed"
    mpCloseDoorBtn.setVisibility(View.GONE)
    FN.playSound(SND.door_close)
    doorGateStatusTv.setText("Door CLOSED. Waiting for opponent to close door...")
    FN.speak("Door closed. Waiting for opponent.")
    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/door_step.json", "PUT", "closed", nil)
  end)

  mpHornBtn.setOnClickListener(function()
    FN.playSound(SND.horn)
    local hTs = System.currentTimeMillis()
    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/horn_event.json", "PUT", {
      by = TX.current_user,
      ts = hTs
    }, nil)
    if currentHazard == "traffic" or currentHazard:find("animal", 1, true) then
      currentHazard = "none"
      FN.speak("Animal cleared with horn.")
    end
  end)

  mpBrakeBtn.setOnClickListener(function()
    FN.playSound(SND.brake)
    raceSpeedTv.setText("Speed: 30 km/h Braking")
    if currentHazard ~= "none" then
      currentHazard = "none"
      FN.speak("Braked safely.")
    end
  end)

  mpAccelBtn.setOnClickListener(function()
    FN.playSound(SND.engine_alt)
    speedMult = 2
    raceSpeedTv.setText("Speed: 110 km/h Fast")
    FN.speak("Accelerating fast.")
    Handler(Looper.getMainLooper()).postDelayed(Runnable{
      run = function()
        speedMult = 1
        if raceStarted and not raceEnded then
          raceSpeedTv.setText("Speed: 55 km/h")
        end
      end
    }, 3000)
  end)

  local function postCrashBroadcast(reasonText)
    local ts = System.currentTimeMillis()
    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/chat/" .. tostring(ts) .. ".json", "PUT", {
      sender = "System",
      text = reasonText,
      ts = ts
    }, nil)
  end

  local function runMpDrivingStep()
    if not roomOpen or not raceStarted or raceEnded then return end

    if myHealth <= 0 then
      FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/status.json", "PUT", "finished", nil)
      return
    end

    if myScore >= targetScore then
      FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/finished.json", "PUT", true, nil)
      FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/status.json", "PUT", "finished", nil)
      return
    end

    currentHazard = "none"
    Handler(Looper.getMainLooper()).postDelayed(Runnable{
      run = function()
        if not roomOpen or not raceStarted or raceEnded then return end

        local ev = math.random(1, 7)
        local side = math.random(1, 2)
        local vL = (side == 1) and 1.0 or 0.0
        local vR = (side == 2) and 1.0 or 0.0
        local sideStr = (side == 1) and "left" or "right"

        if ev == 1 then
          FN.speak("Goat on " .. sideStr .. "! Horn or dodge!")
          FN.playSound(SND.goat, false, vL, vR)
          currentHazard = "animal_Goat"
        elseif ev == 2 then
          FN.speak("Duck on " .. sideStr .. "! Horn or dodge!")
          FN.playSound(SND.duck, false, vL, vR)
          currentHazard = "animal_Duck"
        elseif ev == 3 then
          FN.speak("Dog on " .. sideStr .. "! Horn or dodge!")
          FN.playSound(SND.dog, false, vL, vR)
          currentHazard = "animal_Dog"
        elseif ev == 4 then
          FN.speak("Cow on " .. sideStr .. "! Horn or dodge!")
          FN.playSound(SND.cow, false, vL, vR)
          currentHazard = "animal_Cow"
        elseif ev == 5 then
          FN.speak("Traffic car on " .. sideStr .. "!")
          FN.playSound((side == 1) and SND.car_left or SND.car_right, false, vL, vR)
          currentHazard = "car_" .. sideStr
        else
          FN.playSound(SND.passing)
        end

        if currentHazard ~= "none" then
          local hSnap = currentHazard
          Handler(Looper.getMainLooper()).postDelayed(Runnable{
            run = function()
              if roomOpen and raceStarted and not raceEnded and currentHazard == hSnap then
                FN.playSound(SND.crash)
                FN.vibrate(160)
                if hSnap:find("animal_", 1, true) then
                  local animalName = hSnap:gsub("animal_", "")
                  animalsHit = animalsHit + 1
                  myHealth = math.max(0, myHealth - 20)
                  myScore = math.max(0, myScore - 15)
                  local msg = FN.cleanLabel(TX.current_user) .. " crashed into a " .. animalName .. "! Health " .. tostring(myHealth) .. " percent"
                  FN.speak(msg)
                  postCrashBroadcast(msg)
                else
                  myHealth = math.max(0, myHealth - 15)
                  myScore = math.max(0, myScore - 10)
                  local msg = FN.cleanLabel(TX.current_user) .. " car crashed! Health " .. tostring(myHealth) .. " percent"
                  FN.speak(msg)
                  postCrashBroadcast(msg)
                end
                FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/health.json", "PUT", myHealth, nil)
                FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/animals_hit.json", "PUT", animalsHit, nil)
                FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/score.json", "PUT", myScore, nil)
              end
            end
          }, 3000)
        end

        myScore = myScore + (10 * speedMult)
        FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. FN.encodeKey(TX.current_user) .. "/score.json", "PUT", myScore, nil)
        runMpDrivingStep()
      end
    }, 4500 / speedMult)
  end

  local function beginRaceNow()
    if raceStarted then return end
    raceStarted = true
    creatorCtrlRow.setVisibility(View.GONE)
    doorGatePanel.setVisibility(View.GONE)
    racePanel.setVisibility(View.VISIBLE)

    -- Play Car Engine Start Sound for all players when race begins
    FN.playSound(SND.engine_start, false, 1.0, 1.0, function()
      if raceStarted and not raceEnded then
        FN.playSound(SND.running_loop, true)
      end
    end)
    FN.speak("Car engine started! Race is on. Reach " .. tostring(targetScore) .. " points.")

    FN.registerSteering(
      function() if currentHazard ~= "none" then currentHazard = "none" FN.speak("Dodged left") end end,
      function() if currentHazard ~= "none" then currentHazard = "none" FN.speak("Dodged right") end end,
      nil
    )
    runMpDrivingStep()
  end

  local function showFinalRankings(playersTbl)
    if raceEnded then return end
    raceEnded = true
    raceStarted = false
    FN.stopAllSounds()
    FN.unregisterSteering()

    local ranking = {}
    if type(playersTbl) == "table" then
      for _, p in pairs(playersTbl) do
        if type(p) == "table" then
          local rawSc = tonumber(p.score) or 0
          local hits = tonumber(p.animals_hit) or 0
          local hp = tonumber(p.health) or 0
          local netSc = rawSc - (hits * 5)
          table.insert(ranking, {
            name = tostring(p.name or "Player"),
            house = tostring(p.house or "House A"),
            score = netSc,
            health = hp,
            hits = hits
          })
        end
      end
    end

    table.sort(ranking, function(a, b)
      if a.health <= 0 and b.health > 0 then return false end
      if b.health <= 0 and a.health > 0 then return true end
      if a.score ~= b.score then return a.score > b.score end
      return a.hits < b.hits
    end)

    local r1 = ranking[1]
    local r2 = ranking[2]
    local summaryLines = {}
    if r1 then
      table.insert(summaryLines, "Rank 1 Winner: " .. FN.getDisplayName(r1.name) .. " " .. r1.house .. " Score " .. tostring(r1.score) .. " Health " .. tostring(r1.health) .. " percent Animals Hit " .. tostring(r1.hits))
    end
    if r2 then
      table.insert(summaryLines, "Rank 2: " .. FN.getDisplayName(r2.name) .. " " .. r2.house .. " Score " .. tostring(r2.score) .. " Health " .. tostring(r2.health) .. " percent Animals Hit " .. tostring(r2.hits))
    end

    local iAmWinner = (r1 and FN.trim(r1.name):lower() == FN.trim(TX.current_user):lower())
    TX.games_played = TX.games_played + 1
    if iAmWinner then
      TX.games_won = TX.games_won + 1
      TX.user_coins = TX.user_coins + 200
      FN.playSound(SND.win)
    else
      TX.games_lost = TX.games_lost + 1
      FN.playSound(SND.complete)
    end
    FN.saveLocal()

    local resMsg = table.concat(summaryLines, "\n\n")
    FN.speak(resMsg)

    AlertDialog.Builder(activity)
      .setTitle("Race Result Rank 1 & Rank 2")
      .setMessage(resMsg)
      .setCancelable(false)
      .setPositiveButton("OK", DialogInterface.OnClickListener{
        onClick = function()
          dlg.dismiss()
        end
      })
      .show()
  end

  local function pollRoomState()
    if not roomOpen or not TX.isForeground then return end

    FN.httpGet("taxi_mp_rooms/" .. roomId .. ".json", function(ok, res)
      if not roomOpen then return end
      if not ok or not res or res == "null" then
        FN.speak("Room closed or expired.")
        dlg.dismiss()
        return
      end

      local decOk, rdata = pcall(cjson.decode, res)
      if not decOk or type(rdata) ~= "table" then return end

      -- Check if current user was kicked out by creator
      local myKey = FN.encodeKey(TX.current_user)
      if type(rdata.players) ~= "table" or rdata.players[myKey] == nil then
        wasKickedOut = true
        FN.speak("You were removed from the room.")
        Toast.makeText(activity, "You were kicked out of the room.", Toast.LENGTH_SHORT).show()
        dlg.dismiss()
        return
      end

      -- Play Opponent's Horn Sound Live
      if type(rdata.horn_event) == "table" then
        local hTs = tostring(rdata.horn_event.ts or "")
        local hBy = FN.trim(tostring(rdata.horn_event.by or "")):lower()
        if hTs ~= "" and hTs ~= lastHornKey then
          lastHornKey = hTs
          if hBy ~= "" and hBy ~= FN.trim(TX.current_user):lower() then
            FN.playSound(SND.horn)
          end
        end
      end

      targetScore = tonumber(rdata.target_score) or 100
      local rName = FN.cleanLabel(rdata.room_name or "Multiplayer Room")
      roomTitleTv.setText(rName .. " Target: " .. tostring(targetScore) .. " Points")
      dlg.setTitle(rName)

      local st = tostring(rdata.status or "waiting")
      local allDoorsClosed = true
      local activeRacersCount = 0

      local houseACount = 0
      local houseBCount = 0
      local waitingCount = 0

      teamsBox.removeAllViews()
      local liveHealthLines = {}

      for pKey, pObj in pairs(rdata.players) do
        if type(pObj) == "table" then
          local pName = tostring(pObj.name or "Player")
          local pHouse = tostring(pObj.house or "Waiting")
          local pDoor = tostring(pObj.door_step or "pending")
          local pHp = tonumber(pObj.health) or 100
          local pSc = tonumber(pObj.score) or 0
          local pHits = tonumber(pObj.animals_hit) or 0

          if pHouse == "House A" then
            houseACount = houseACount + 1
            activeRacersCount = activeRacersCount + 1
            if pDoor ~= "closed" then allDoorsClosed = false end
          elseif pHouse == "House B" then
            houseBCount = houseBCount + 1
            activeRacersCount = activeRacersCount + 1
            if pDoor ~= "closed" then allDoorsClosed = false end
          else
            waitingCount = waitingCount + 1
          end

          table.insert(liveHealthLines, FN.cleanLabel(pName) .. " " .. pHouse .. " | Health: " .. tostring(pHp) .. "% | Score: " .. tostring(pSc) .. " | Hits: " .. tostring(pHits))

          local doorInfo = (st == "door_check" and (pHouse == "House A" or pHouse == "House B")) and (" Door: " .. pDoor) or ""
          local btnLabel = pHouse .. ": " .. FN.getDisplayName(pName) .. doorInfo
          if pHouse == "Waiting" then
            btnLabel = "Waiting List: " .. FN.getDisplayName(pName)
          end

          local pBtn = FN.makeButton(btnLabel, (pHouse == "Waiting") and 0xFFFFF8E1 or 0xFFFFFFFF, 0xFF111111)
          teamsBox.addView(pBtn, LinearLayout.LayoutParams(-1, -2))

          pBtn.setOnClickListener(function()
            if not isCreator then
              FN.speak("Only the room creator can manage teams or kick players.")
              return
            end
            if FN.trim(pName):lower() == FN.trim(TX.current_user):lower() then
              FN.speak("You are the room creator in House A.")
              return
            end
            local actionOpts = {
              "Join House B",
              "Move to Waiting List",
              "Kick Out Costs 10 Coins"
            }
            AlertDialog.Builder(activity)
              .setTitle("Manage " .. FN.cleanLabel(pName))
              .setItems(actionOpts, DialogInterface.OnClickListener{
                onClick = function(_, w)
                  touchRoomActivity()
                  if w == 0 then
                    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. tostring(pKey) .. "/house.json", "PUT", "House B", function(hOk)
                      if hOk then FN.speak(FN.cleanLabel(pName) .. " joined House B.") end
                    end)
                  elseif w == 1 then
                    FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/players/" .. tostring(pKey) .. "/house.json", "PUT", "Waiting", function(hOk)
                      if hOk then FN.speak(FN.cleanLabel(pName) .. " moved to waiting list.") end
                    end)
                  elseif w == 2 then
                    if TX.user_coins < 10 then
                      FN.speak("You need 10 coins to kick out a player.")
                      Toast.makeText(activity, "Not enough coins 10 required!", Toast.LENGTH_SHORT).show()
                      return
                    end
                    TX.user_coins = TX.user_coins - 10
                    FN.saveLocal()
                    FN.httpDelete("taxi_mp_rooms/" .. roomId .. "/players/" .. tostring(pKey) .. ".json", function(kOk)
                      if kOk then
                        local kTs = System.currentTimeMillis()
                        FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/chat/" .. tostring(kTs) .. ".json", "PUT", {
                          sender = "System",
                          text = FN.cleanLabel(pName) .. " was kicked out by host",
                          ts = kTs
                        }, nil)
                        FN.speak("Kicked out " .. FN.cleanLabel(pName) .. ". 10 coins deducted.")
                      end
                    end)
                  end
                end
              }).show()
          end)
        end
      end

      statusSummaryTv.setText("House A: " .. tostring(houseACount) .. " | House B: " .. tostring(houseBCount) .. " | Waiting List: " .. tostring(waitingCount))
      raceHealthTv.setText(table.concat(liveHealthLines, "\n"))

      -- Render Room Chat & Entry/Exit/Crash Announcements with Direct TTS
      if type(rdata.chat) == "table" then
        local cList = {}
        local cKeys = {}
        for ck, cv in pairs(rdata.chat) do
          if type(cv) == "table" then
            cv.id = ck
            table.insert(cList, cv)
            table.insert(cKeys, tostring(ck))
          end
        end
        table.sort(cKeys)
        local cHash = table.concat(cKeys, ",")
        if cHash ~= lastChatKey then
          lastChatKey = cHash
          table.sort(cList, function(a, b) return tostring(a.id) < tostring(b.id) end)
          chatBox.removeAllViews()
          for _, cm in ipairs(cList) do
            local line = (cm.sender == "System") and FN.cleanLabel(cm.text) or (FN.cleanLabel(cm.sender) .. ": " .. FN.cleanLabel(cm.text))
            chatBox.addView(FN.makeText(line, 13))
          end
          local lastCm = cList[#cList]
          if lastCm and FN.trim(tostring(lastCm.sender)):lower() ~= FN.trim(TX.current_user):lower() then
            FN.playSound(SND.msg_received)
            local speakLine = (lastCm.sender == "System") and FN.cleanLabel(lastCm.text) or (FN.cleanLabel(lastCm.sender) .. " says " .. FN.cleanLabel(lastCm.text))
            FN.speak(speakLine)
          end
          chatScroll.post(Runnable{ run = function() chatScroll.fullScroll(ScrollView.FOCUS_DOWN) end })
        end
      end

      -- Keep waiting room alive while creator is present
      if st == "waiting" and isCreator then
        touchRoomActivity()
      end

      -- Door Open & Close Gate Phase
      if st == "door_check" then
        creatorCtrlRow.setVisibility(View.GONE)
        doorGatePanel.setVisibility(View.VISIBLE)
        if not doorGateAnnounced then
          doorGateAnnounced = true
          FN.playSound(SND.notification)
          FN.speak("First open door, then close door.")
        end
        if activeRacersCount >= 2 and allDoorsClosed then
          if isCreator then
            FN.httpPutOrPost("taxi_mp_rooms/" .. roomId .. "/status.json", "PUT", "playing", nil)
          end
          beginRaceNow()
        end
      elseif st == "playing" and not raceStarted and not raceEnded then
        beginRaceNow()
      elseif st == "finished" and not raceEnded then
        showFinalRankings(rdata.players)
        return
      end
    end)

    pollRunnable = Runnable{ run = pollRoomState }
    pollHandler.postDelayed(pollRunnable, 2000)
  end

  pollRoomState()
end

-- ========================================================
-- OFFLINE TAXI GAME MODE (UNCHANGED)
-- ========================================================

function FN.startOfflineDriverMode()
  if TX.car_broken then
    FN.speak("Your car is broken. Repairing costs 20 coins.")
    if TX.user_coins >= 20 then
      TX.user_coins = TX.user_coins - 20
      TX.car_broken = false
      FN.saveLocal()
      FN.playSound(SND.repair)
      FN.speak("Car repaired. Starting ride.")
    else
      FN.speak("Not enough coins to repair.")
      return
    end
  end

  FN.stopAllSounds()
  TX.main_container.removeAllViews()

  local engineRunning = false
  local currentHazard = "none"
  local currentSpeedKmh = 0
  local targetSpeedKmh = 0
  local rideDistanceKm = math.random(8, 22)
  local passNames = {"Amit", "Rahul", "Priya", "Rohan", "Sneha"}
  local passName = passNames[math.random(1, #passNames)]

  local scroll = ScrollView(activity)
  local box = FN.makeLayout(true, 14)
  scroll.addView(box)
  TX.main_container.addView(scroll, LinearLayout.LayoutParams(-1, -1))

  local titleTv = FN.makeText("Offline Taxi Game", 22, 0xFF0D47A1)
  box.addView(titleTv)

  local statusTv = FN.makeText("Passenger " .. passName .. " is waiting for pickup", 15, 0xFF1B5E20)
  box.addView(statusTv)

  local speedTv = FN.makeText("Current Speed: 0 km/h | Distance Left: " .. tostring(rideDistanceKm) .. " km", 16, 0xFFD84315)
  speedTv.setPadding(0, 8, 0, 12)
  box.addView(speedTv)

  local preBox = FN.makeLayout(true, 4)
  local acceptBtn = FN.makeButton("Accept Passenger Request", 0xFF2E7D32, 0xFFFFFFFF)
  local doorOpenBtn = FN.makeButton("Open Taxi Door", 0xFF1565C0, 0xFFFFFFFF)
  local doorCloseBtn = FN.makeButton("Close Taxi Door", 0xFF0277BD, 0xFFFFFFFF)
  local seatbeltBtn = FN.makeButton("Fasten Seatbelt", 0xFF00838F, 0xFFFFFFFF)
  local startEngineBtn = FN.makeButton("Start Engine", 0xFFE65100, 0xFFFFFFFF)

  doorOpenBtn.setVisibility(View.GONE)
  doorCloseBtn.setVisibility(View.GONE)
  seatbeltBtn.setVisibility(View.GONE)
  startEngineBtn.setVisibility(View.GONE)

  preBox.addView(acceptBtn)
  preBox.addView(doorOpenBtn)
  preBox.addView(doorCloseBtn)
  preBox.addView(seatbeltBtn)
  preBox.addView(startEngineBtn)
  box.addView(preBox)

  local driveBox = FN.makeLayout(true, 4)
  driveBox.setVisibility(View.GONE)

  local accelBtn = FN.makeButton("Accelerate Increase Speed", 0xFF2E7D32, 0xFFFFFFFF)
  local brakeBtn = FN.makeButton("Apply Brake Slow Down", 0xFFC62828, 0xFFFFFFFF)
  local hornBtn = FN.makeButton("Blow Horn", 0xFF1565C0, 0xFFFFFFFF)
  local stopQuitBtn = FN.makeButton("Stop Engine and Quit", 0xFF424242, 0xFFFFFFFF)

  driveBox.addView(accelBtn)
  driveBox.addView(brakeBtn)
  driveBox.addView(hornBtn)
  driveBox.addView(stopQuitBtn)
  box.addView(driveBox)

  local speedHandler = Handler(Looper.getMainLooper())
  local speedRunnable = nil
  local driveHandler = Handler(Looper.getMainLooper())
  local driveRunnable = nil

  local function stopOfflineSession()
    engineRunning = false
    FN.stopAllSounds()
    FN.unregisterSteering()
    if speedRunnable then pcall(function() speedHandler.removeCallbacks(speedRunnable) end) end
    if driveRunnable then pcall(function() driveHandler.removeCallbacks(driveRunnable) end) end
  end

  acceptBtn.setOnClickListener(function()
    acceptBtn.setVisibility(View.GONE)
    FN.playSound(SND.notification)
    statusTv.setText("Passenger " .. passName .. " is walking to your taxi")
    FN.speak("Ride accepted. Passenger is walking.")
    FN.playSound(SND.walking)
    Handler(Looper.getMainLooper()).postDelayed(Runnable{
      run = function()
        statusTv.setText("Passenger arrived. Tap Open Taxi Door.")
        FN.speak("Passenger arrived. Tap Open Taxi Door.")
        doorOpenBtn.setVisibility(View.VISIBLE)
      end
    }, 3000)
  end)

  doorOpenBtn.setOnClickListener(function()
    doorOpenBtn.setVisibility(View.GONE)
    FN.playSound(SND.door_open)
    statusTv.setText("Door is open. Tap Close Taxi Door.")
    FN.speak("Door opened. Now tap Close Taxi Door.")
    doorCloseBtn.setVisibility(View.VISIBLE)
  end)

  doorCloseBtn.setOnClickListener(function()
    doorCloseBtn.setVisibility(View.GONE)
    FN.playSound(SND.door_close)
    statusTv.setText("Door closed. Fasten your seatbelt.")
    FN.speak("Door closed. Please fasten seatbelt.")
    seatbeltBtn.setVisibility(View.VISIBLE)
  end)

  seatbeltBtn.setOnClickListener(function()
    seatbeltBtn.setVisibility(View.GONE)
    FN.playSound(SND.seatbelt)
    statusTv.setText("Seatbelt fastened. Tap Start Engine.")
    FN.speak("Seatbelt fastened. Now tap Start Engine.")
    startEngineBtn.setVisibility(View.VISIBLE)
  end)

  local function startSpeedometerLoop()
    speedRunnable = Runnable{
      run = function()
        if not engineRunning then return end
        if currentSpeedKmh < targetSpeedKmh then
          currentSpeedKmh = math.min(targetSpeedKmh, currentSpeedKmh + 6)
        elseif currentSpeedKmh > targetSpeedKmh then
          currentSpeedKmh = math.max(targetSpeedKmh, currentSpeedKmh - 8)
        end
        speedTv.setText("Real-Time Speed: " .. tostring(currentSpeedKmh) .. " km/h | Distance Left: " .. tostring(math.max(0, rideDistanceKm)) .. " km")
        speedHandler.postDelayed(speedRunnable, 400)
      end
    }
    speedHandler.postDelayed(speedRunnable, 400)
  end

  local function triggerOfflineCrash()
    stopOfflineSession()
    FN.playSound(SND.crash)
    FN.playSound(SND.scream)
    TX.user_coins = math.max(0, TX.user_coins - 10)
    TX.car_broken = true
    TX.games_played = TX.games_played + 1
    TX.games_lost = TX.games_lost + 1
    FN.saveLocal()
    FN.speak("Crash! 10 coins deducted and your car is broken.")
    Handler(Looper.getMainLooper()).postDelayed(Runnable{ run = FN.showMainMenu }, 3000)
  end

  local function runOfflineDrivingLoop()
    if not engineRunning then return end
    if rideDistanceKm <= 0 then
      stopOfflineSession()
      FN.playSound(SND.win)
      TX.user_coins = TX.user_coins + 150
      TX.games_won = TX.games_won + 1
      TX.games_played = TX.games_played + 1
      FN.saveLocal()
      FN.speak("Destination reached! You earned 150 coins.")
      Handler(Looper.getMainLooper()).postDelayed(Runnable{ run = FN.showMainMenu }, 2500)
      return
    end

    currentHazard = "none"
    local stepDelay = (currentSpeedKmh >= 85) and 3200 or 5000

    driveRunnable = Runnable{
      run = function()
        if not engineRunning then return end
        local ev = math.random(1, 8)
        local side = math.random(1, 2)
        local vL = (side == 1) and 1.0 or 0.0
        local vR = (side == 2) and 1.0 or 0.0
        local sideStr = (side == 1) and "left" or "right"

        if ev == 1 then
          FN.speak("Car coming from " .. sideStr .. "! Dodge!")
          FN.playSound((side == 1) and SND.car_left or SND.car_right, false, vL, vR)
          currentHazard = "car_" .. sideStr
        elseif ev == 2 then
          FN.speak("Traffic ahead! Blow horn or brake!")
          currentHazard = "traffic"
        elseif ev == 3 then
          FN.speak("Goat on " .. sideStr .. "!")
          FN.playSound(SND.goat, false, vL, vR)
          currentHazard = "animal"
        elseif ev == 4 then
          FN.speak("Cow on " .. sideStr .. "!")
          FN.playSound(SND.cow, false, vL, vR)
          currentHazard = "animal"
        elseif ev == 5 then
          FN.speak("Dog on " .. sideStr .. "!")
          FN.playSound(SND.dog, false, vL, vR)
          currentHazard = "animal"
        else
          FN.playSound(SND.passing)
        end

        if currentHazard ~= "none" then
          local hCheck = currentHazard
          Handler(Looper.getMainLooper()).postDelayed(Runnable{
            run = function()
              if engineRunning and currentHazard == hCheck then
                triggerOfflineCrash()
              end
            end
          }, 3400)
        end

        local kmStep = (currentSpeedKmh >= 85) and 2 or 1
        rideDistanceKm = rideDistanceKm - kmStep
        FN.speak(tostring(math.max(0, rideDistanceKm)) .. " km left at " .. tostring(currentSpeedKmh) .. " km per hour.")
        runOfflineDrivingLoop()
      end
    }
    driveHandler.postDelayed(driveRunnable, stepDelay)
  end

  startEngineBtn.setOnClickListener(function()
    startEngineBtn.setVisibility(View.GONE)
    preBox.setVisibility(View.GONE)
    statusTv.setText("Engine Starting...")
    FN.speak("Starting engine. Accelerate or tilt phone to steer.")

    FN.playSound(SND.engine_start, false, 1.0, 1.0, function()
      engineRunning = true
      targetSpeedKmh = 45
      driveBox.setVisibility(View.VISIBLE)
      statusTv.setText("Driving with Passenger " .. passName)
      FN.playSound(SND.running_loop, true)

      FN.registerSteering(
        function() if currentHazard ~= "none" and currentHazard ~= "traffic" then currentHazard = "none" FN.speak("Dodged left") end end,
        function() if currentHazard ~= "none" and currentHazard ~= "traffic" then currentHazard = "none" FN.speak("Dodged right") end end,
        function() end
      )

      startSpeedometerLoop()
      runOfflineDrivingLoop()
    end)
  end)

  accelBtn.setOnClickListener(function()
    if not engineRunning then return end
    FN.playSound(SND.engine_alt)
    targetSpeedKmh = math.min(120, targetSpeedKmh + 25)
    FN.speak("Accelerating to " .. tostring(targetSpeedKmh) .. " km per hour.")
  end)

  brakeBtn.setOnClickListener(function()
    if not engineRunning then return end
    FN.playSound(SND.brake)
    targetSpeedKmh = math.max(20, targetSpeedKmh - 30)
    if currentHazard ~= "none" then
      currentHazard = "none"
      FN.speak("Braked safely. Speed " .. tostring(targetSpeedKmh))
    else
      FN.speak("Slowing down to " .. tostring(targetSpeedKmh))
    end
  end)

  hornBtn.setOnClickListener(function()
    FN.playSound(SND.horn)
    if currentHazard == "traffic" or currentHazard == "animal" then
      currentHazard = "none"
      FN.speak("Path cleared with horn.")
    end
  end)

  stopQuitBtn.setOnClickListener(function()
    stopOfflineSession()
    FN.playSound(SND.stop_engine)
    FN.speak("Engine stopped.")
    Handler(Looper.getMainLooper()).postDelayed(Runnable{ run = FN.showMainMenu }, 1500)
  end)

  FN.speak("New passenger request from " .. passName .. ". Tap Accept Passenger Request.")
end

-- ========================================================
-- DRIVER PROFILE & STATS DIALOG (WALLET + GAMES WON/LOST)
-- ========================================================

function FN.showDriverStatsAndWalletDialog()
  local box = FN.makeLayout(true, 16)

  box.addView(FN.makeText("Driver: " .. FN.getDisplayName(TX.current_user), 18, 0xFF0D47A1))
  box.addView(FN.makeText("Bio: " .. TX.user_bio, 14, 0xFF424242))
  box.addView(FN.makeText("Wallet Balance: " .. tostring(TX.user_coins) .. " Coins", 16, 0xFF2E7D32))
  box.addView(FN.makeText("Total Games Played: " .. tostring(TX.games_played), 15))
  box.addView(FN.makeText("Games Won: " .. tostring(TX.games_won), 15, 0xFF1B5E20))
  box.addView(FN.makeText("Games Lost: " .. tostring(TX.games_lost), 15, 0xFFC62828))
  box.addView(FN.makeText("Taxi Status: " .. (TX.car_broken and "Broken Needs Repair" or "Good Condition"), 14))

  AlertDialog.Builder(activity)
    .setTitle("Driver Stats & Wallet")
    .setView(box)
    .setPositiveButton("Close", nil)
    .show()

  FN.speak("Driver " .. FN.cleanLabel(TX.current_user) .. ". Wallet " .. tostring(TX.user_coins) .. " coins. Games won " .. tostring(TX.games_won) .. ". Games lost " .. tostring(TX.games_lost))
end

-- ========================================================
-- ADVANCED ADMIN PANEL (ONLY VISIBLE TO VERIFIED USERS)
-- ========================================================

function FN.showAdminPanelDialog()
  if not FN.isVerified(TX.current_user) then
    FN.speak("Access denied. Only verified users can open Admin Panel.")
    return
  end

  local root = FN.makeLayout(true, 14)

  root.addView(FN.makeText("Broadcast Notification to All Players:", 15, 0xFF0D47A1))
  local notifInp = EditText(activity)
  notifInp.setHint("Write announcement notification...")
  root.addView(notifInp)

  local sendNotifBtn = FN.makeButton("Send Notification", 0xFF2E7D32, 0xFFFFFFFF)
  root.addView(sendNotifBtn, LinearLayout.LayoutParams(-1, -2))

  sendNotifBtn.setOnClickListener(function()
    local msg = FN.cleanLabel(notifInp.getText())
    if msg == "" then
      FN.speak("Please enter a notification message.")
      return
    end
    local id = tostring(System.currentTimeMillis())
    local payload = {
      message = msg,
      sender = TX.current_user,
      time = os.date("%I:%M %p, %d %b")
    }
    FN.httpPutOrPost("system/notifications/" .. id .. ".json", "PUT", payload, function(ok)
      if ok then
        notifInp.setText("")
        FN.playSound(SND.notification)
        FN.speak("Notification sent to all players.")
        FN.syncRolesAndNotifications()
      else
        FN.speak("Failed to send notification.")
      end
    end)
  end)

  local manageUsersBtn = FN.makeButton("Manage Players Verify, Star & Block", 0xFF1565C0, 0xFFFFFFFF)
  root.addView(manageUsersBtn, LinearLayout.LayoutParams(-1, -2))

  manageUsersBtn.setOnClickListener(function()
    FN.httpGet("users.json", function(ok, res)
      local uList = {}
      if ok and res and res ~= "null" then
        local decOk, uTbl = pcall(cjson.decode, res)
        if decOk and type(uTbl) == "table" then
          for k, v in pairs(uTbl) do
            local name = (type(v) == "table" and v.username) or FN.decodeKey(tostring(k))
            if name and name ~= "" then table.insert(uList, name) end
          end
        end
      end
      if #uList == 0 then
        FN.speak("No registered players found.")
        return
      end
      table.sort(uList)
      AlertDialog.Builder(activity)
        .setTitle("Select Player to Manage")
        .setItems(uList, DialogInterface.OnClickListener{
          onClick = function(_, idx)
            local target = uList[idx + 1]
            local isVer = FN.isVerified(target)
            local actions = {
              isVer and "Remove Verified Badge" or "Give Verified Badge",
              "Give Star Badge",
              "Block Player"
            }
            AlertDialog.Builder(activity)
              .setTitle("Manage " .. FN.getDisplayName(target))
              .setItems(actions, DialogInterface.OnClickListener{
                onClick = function(_, aIdx)
                  if aIdx == 0 then
                    if isVer then
                      FN.httpDelete("verified_users/" .. FN.encodeKey(target) .. ".json", function()
                        editor.putBoolean("verified_" .. target, false).apply()
                        TX.verified_map[FN.encodeKey(target)] = nil
                        FN.speak("Removed verified badge from " .. target)
                      end)
                    else
                      FN.httpPutOrPost("verified_users/" .. FN.encodeKey(target) .. ".json", "PUT", true, function()
                        editor.putBoolean("verified_" .. target, true).apply()
                        TX.verified_map[FN.encodeKey(target)] = true
                        FN.speak(target .. " is now a verified user.")
                      end)
                    end
                  elseif aIdx == 1 then
                    editor.putBoolean("star_" .. target, true).apply()
                    FN.speak("Star badge given to " .. target)
                  elseif aIdx == 2 then
                    FN.httpPutOrPost("blocked/" .. FN.encodeKey(target) .. ".json", "PUT", true, function()
                      FN.speak(target .. " has been blocked.")
                    end)
                  end
                end
              }).show()
          end
        }).show()
    end)
  end)

  local clearNotifBtn = FN.makeButton("Clear All Notifications", 0xFFD32F2F, 0xFFFFFFFF)
  root.addView(clearNotifBtn, LinearLayout.LayoutParams(-1, -2))

  clearNotifBtn.setOnClickListener(function()
    FN.httpDelete("system/notifications.json", function(ok)
      if ok then
        FN.speak("All notifications cleared.")
        FN.syncRolesAndNotifications()
      end
    end)
  end)

  AlertDialog.Builder(activity)
    .setTitle("Admin Panel Verified")
    .setView(root)
    .setPositiveButton("Close", nil)
    .show()
  FN.speak("Admin Panel opened.")
end

-- ========================================================
-- SETTINGS (WITH SELECT TTS ENGINE & DYNAMIC VERSION ABOUT)
-- ========================================================

function FN.showSettingsDialog()
  local root = FN.makeLayout(true, 14)
  TX.CURRENT_VERSION = FN.getCurrentAppVersion()

  local checkUpdateBtn = FN.makeButton("Check for Update Version " .. TX.CURRENT_VERSION, 0xFF2E7D32, 0xFFFFFFFF)
  local selectTtsBtn = FN.makeButton("Select TTS Engine", 0xFF1565C0, 0xFFFFFFFF)
  local ttsSpeedBtn = FN.makeButton("Speech Speed: " .. tostring(TX.tts_rate) .. "x", 0xFFEEEEEE, 0xFF111111)
  local vibBtn = FN.makeButton("Vibration: " .. (TX.vibration_on and "ON" or "OFF"), 0xFFEEEEEE, 0xFF111111)
  local bioBtn = FN.makeButton("Edit Driver Bio: " .. TX.user_bio, 0xFFEEEEEE, 0xFF111111)
  local repairBtn = FN.makeButton(TX.car_broken and "Repair Broken Taxi 20 Coins" or "Taxi Condition Good", 0xFF00838F, 0xFFFFFFFF)
  local aboutBtn = FN.makeButton("About Taxi Game", 0xFF37474F, 0xFFFFFFFF)
  local logoutBtn = FN.makeButton("Log Out", 0xFFD32F2F, 0xFFFFFFFF)

  root.addView(checkUpdateBtn)
  root.addView(selectTtsBtn)
  root.addView(ttsSpeedBtn)
  root.addView(vibBtn)
  root.addView(bioBtn)
  root.addView(repairBtn)
  root.addView(aboutBtn)
  root.addView(logoutBtn)

  local dlg = AlertDialog.Builder(activity)
    .setTitle("Settings")
    .setView(root)
    .setPositiveButton("Close", nil)
    .create()
  dlg.show()

  checkUpdateBtn.setOnClickListener(function()
    FN.checkUpdate(true)
  end)

  selectTtsBtn.setOnClickListener(function()
    FN.showSelectTtsEngineDialog(function(chosenLabel)
      FN.setButtonLabel(selectTtsBtn, "Select TTS Engine: " .. chosenLabel)
    end)
  end)

  bioBtn.setOnClickListener(function()
    local inp = EditText(activity)
    inp.setText(TX.user_bio)
    AlertDialog.Builder(activity)
      .setTitle("Edit Bio")
      .setView(inp)
      .setPositiveButton("Save", DialogInterface.OnClickListener{
        onClick = function()
          local b = FN.cleanLabel(inp.getText())
          if b ~= "" then
            TX.user_bio = b
            FN.saveLocal()
            FN.setButtonLabel(bioBtn, "Edit Driver Bio: " .. TX.user_bio)
            FN.speak("Bio saved.")
          end
        end
      }).show()
  end)

  ttsSpeedBtn.setOnClickListener(function()
    if TX.tts_rate == 1.0 then TX.tts_rate = 1.3
    elseif TX.tts_rate == 1.3 then TX.tts_rate = 1.6
    else TX.tts_rate = 1.0 end
    FN.saveLocal()
    FN.setButtonLabel(ttsSpeedBtn, "Speech Speed: " .. tostring(TX.tts_rate) .. "x")
    FN.speak("Speech speed updated.")
  end)

  vibBtn.setOnClickListener(function()
    TX.vibration_on = not TX.vibration_on
    FN.saveLocal()
    FN.setButtonLabel(vibBtn, "Vibration: " .. (TX.vibration_on and "ON" or "OFF"))
    FN.speak("Vibration " .. (TX.vibration_on and "enabled" or "disabled"))
  end)

  repairBtn.setOnClickListener(function()
    if not TX.car_broken then
      FN.speak("Your taxi is in good condition.")
      return
    end
    if TX.user_coins >= 20 then
      TX.user_coins = TX.user_coins - 20
      TX.car_broken = false
      FN.saveLocal()
      FN.playSound(SND.repair)
      FN.setButtonLabel(repairBtn, "Taxi Condition Good")
      FN.speak("Taxi repaired successfully.")
    else
      FN.speak("Not enough coins to repair.")
    end
  end)

  aboutBtn.setOnClickListener(function()
    TX.CURRENT_VERSION = FN.getCurrentAppVersion()
    AlertDialog.Builder(activity)
      .setTitle("About Taxi Game")
      .setMessage(
        "Taxi Game\n"
        .. "Version: " .. TX.CURRENT_VERSION .. "\n"
        .. "Developed by Ibrahim Ansari\n"
        .. "Blind Tech Power Hub\n\n"
        .. "Features real-time Online Multiplayer car racing with House A and House B teams, waiting list management, live health and horn sync, BTP Voice Room with hold and lock voice messages, and Offline Taxi Mode."
      )
      .setPositiveButton("OK", nil)
      .show()
  end)

  logoutBtn.setOnClickListener(function()
    dlg.dismiss()
    TX.current_user = ""
    FN.saveLocal()
    FN.showLoginScreen()
  end)
end

-- ========================================================
-- MAIN DASHBOARD INTERFACE (TITLE: TAXI GAME, DRIVER STATS BUTTON)
-- ========================================================

function FN.showMainMenu()
  FN.stopAllSounds()
  FN.unregisterSteering()
  TX.main_container.removeAllViews()

  local scroll = ScrollView(activity)
  local root = FN.makeLayout(true, 14)
  scroll.addView(root)
  TX.main_container.addView(scroll, LinearLayout.LayoutParams(-1, -1))

  -- Top Header Card (Title: Taxi Game, Developer, Clickable Driver Name for Stats & Wallet)
  local headerCard = FN.makeLayout(true, 14)
  headerCard.setBackgroundColor(0xFF0D47A1)

  local titleTv = FN.makeText("Taxi Game", 24, 0xFFFFFFFF)
  titleTv.setFocusable(true)
  headerCard.addView(titleTv)

  local devTv = FN.makeText("Developed by Ibrahim Ansari", 13, 0xFFE3F2FD)
  headerCard.addView(devTv)

  local driverProfileBtn = FN.makeButton(FN.getDisplayName(TX.current_user) .. " Tap for Stats & Wallet", 0xFF1565C0, 0xFFFFF176)
  driverProfileBtn.setOnClickListener(FN.showDriverStatsAndWalletDialog)
  headerCard.addView(driverProfileBtn, LinearLayout.LayoutParams(-1, -2))

  root.addView(headerCard, LinearLayout.LayoutParams(-1, -2))

  TX.notif_btn = FN.makeButton("Notifications", 0xFF1565C0, 0xFFFFFFFF)
  TX.notif_btn.setOnClickListener(FN.showNotificationsDialog)
  root.addView(TX.notif_btn, LinearLayout.LayoutParams(-1, -2))

  local onlineMpBtn = FN.makeButton("Online Multiplayer", 0xFF2E7D32, 0xFFFFFFFF)
  onlineMpBtn.setOnClickListener(FN.showOnlineMultiplayerDialog)
  root.addView(onlineMpBtn, LinearLayout.LayoutParams(-1, -2))

  local btpRoomBtn = FN.makeButton("BTP Voice Room", 0xFF00695C, 0xFFFFFFFF)
  btpRoomBtn.setOnClickListener(FN.openBtpVoiceRoomDialog)
  root.addView(btpRoomBtn, LinearLayout.LayoutParams(-1, -2))

  local offlineBtn = FN.makeButton("Play Offline", 0xFFE65100, 0xFFFFFFFF)
  offlineBtn.setOnClickListener(FN.startOfflineDriverMode)
  root.addView(offlineBtn, LinearLayout.LayoutParams(-1, -2))

  local settingsBtn = FN.makeButton("Settings", 0xFF37474F, 0xFFFFFFFF)
  settingsBtn.setOnClickListener(FN.showSettingsDialog)
  root.addView(settingsBtn, LinearLayout.LayoutParams(-1, -2))

  if FN.isVerified(TX.current_user) then
    local adminBtn = FN.makeButton("Admin Panel", 0xFF111111, 0xFFFFFFFF)
    adminBtn.setOnClickListener(FN.showAdminPanelDialog)
    root.addView(adminBtn, LinearLayout.LayoutParams(-1, -2))
  end

  FN.syncRolesAndNotifications()
end

function FN.showLoginScreen()
  TX.main_container.removeAllViews()
  local box = FN.makeLayout(true, 20)

  local title = FN.makeText("Taxi Game", 26, 0xFF0D47A1)
  box.addView(title)
  box.addView(FN.makeText("Developed by Ibrahim Ansari", 14, 0xFF555555))

  local nameInp = EditText(activity)
  nameInp.setHint("Enter Your Driver Name")
  nameInp.setSingleLine(true)
  box.addView(nameInp)

  local loginBtn = FN.makeButton("Enter Game", 0xFF2E7D32, 0xFFFFFFFF)
  box.addView(loginBtn, LinearLayout.LayoutParams(-1, -2))

  TX.main_container.addView(box)

  loginBtn.setOnClickListener(function()
    local uname = FN.cleanLabel(nameInp.getText())
    if uname == "" then
      FN.speak("Please enter your name first.")
      return
    end
    TX.current_user = uname
    FN.saveLocal()
    FN.httpPutOrPost("users/" .. FN.encodeKey(uname) .. ".json", "PUT", {
      username = uname,
      last_seen = System.currentTimeMillis()
    }, nil)
    FN.speak("Login successful. Welcome " .. FN.getDisplayName(uname))
    FN.showMainMenu()
  end)
end

-- ========================================================
-- ZERO BACKGROUND DATA LIFECYCLE HOOKS
-- ========================================================

function onPause()
  TX.isForeground = false
  FN.stopAllSounds()
  FN.unregisterSteering()
end

function onResume()
  TX.isForeground = true
  if TX.current_user ~= "" then
    FN.syncRolesAndNotifications()
  end
end

function onStop()
  TX.isForeground = false
  FN.stopAllSounds()
  FN.stopVoiceBubblePlayer()
  FN.unregisterSteering()
end

function onDestroy()
  TX.isForeground = false
  FN.stopAllSounds()
  FN.stopVoiceBubblePlayer()
  FN.unregisterSteering()
  if TX.tts then pcall(function() TX.tts.shutdown() end) end
end

-- ========================================================
-- ROOT CONTAINER & STARTUP
-- ========================================================

TX.main_container = FrameLayout(activity)
TX.main_container.setBackgroundColor(0xFFF5F5F5)
activity.setContentView(TX.main_container)

FN.initTtsEngine(TX.selected_tts_engine, nil)

if TX.current_user == "" then
  FN.showLoginScreen()
else
  FN.httpGet("verified_users.json", function(ok, res)
    if ok and res and res ~= "null" then
      local decOk, data = pcall(cjson.decode, res)
      if decOk and type(data) == "table" then TX.verified_map = data end
    end
    FN.showMainMenu()
  end)
end

Handler(Looper.getMainLooper()).postDelayed(Runnable({
  run = function()
    FN.checkUpdate(false)
  end
}), 3000)
