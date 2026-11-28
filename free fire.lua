require "import"
import "android.app.*"
import "android.os.*"
import "android.widget.*"
import "android.view.*"
import "android.content.*"
import "android.graphics.Typeface"
import "android.media.MediaPlayer"
import "android.speech.tts.TextToSpeech"
import "android.hardware.*"
import "android.net.Uri"
import "java.util.Locale"
import "java.io.File"
import "java.net.HttpURLConnection"
import "java.net.URL"
import "java.io.OutputStreamWriter"
import "java.io.BufferedReader"
import "java.io.InputStreamReader"
import "java.text.SimpleDateFormat"
import "java.util.Date"
import "java.net.URLEncoder"

-- Safe Ticker Handler
local function safeStopTicker(tickerObj)
    if tickerObj then
        pcall(function() tickerObj.stop() end)
    end
    return nil
end

local hostBridge = _G.TaxiFreeFireBridge
local prefs = activity.getSharedPreferences("FF_Audio_Game_Prefs", Context.MODE_PRIVATE)
local taxiPrefs = activity.getSharedPreferences("TaxiGameData", Context.MODE_PRIVATE)
local FIREBASE_URL = "https://ibrahim-6e4a3-default-rtdb.firebaseio.com/"

local function trimString(s)
    if not s then return "" end
    return (s:gsub("^%s*(.-)%s*$", "%1"))
end

local function cleanSpeakText(s)
    local t = tostring(s or "")
    t = t:gsub("[%<%>%[%]%(%)%{%}%•%|⭐▶]", " ")
    t = t:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
    return t
end

-- Audio Paths
local SOUND_BASE = "/storage/emulated/0/解说/Tools/btp car game hub/blindcargame/"

local SOUNDS = {
    welcomeApp = SOUND_BASE .. "welcome to free fire_114155504.mp3",
    policeSiren = SOUND_BASE .. "Police_#police_#siren_#emergency_#firefighter(128k).mp3",
    booyahEffect = SOUND_BASE .. "Free_Fire_BOOYAH_Sound_Effect__No_Copyright__(128k).mp3",
    carEngine = SOUND_BASE .. "vmw_142709290.mp3",
    gameStart = SOUND_BASE .. "Free_Fire_Game_Start_Sound_Effect_#soundeffects_#nareshsuperstar(128k).mp3",
    booyahVictory = SOUND_BASE .. "Free_Fire_BOOYAH_Sound_Effect__No_Copyright__(128k).mp3",
    walk = SOUND_BASE .. "walk.mp3",
    reload = SOUND_BASE .. "reload.mp3",
    pistol = SOUND_BASE .. "pistol.mp3",
    mp40 = SOUND_BASE .. "mp40_sound_effect_free_fire___mp40_sound___free_fire_mp40_gun_sound___mp40_gun_sound___free_fire(128k).mp3",
    woodpecker = SOUND_BASE .. "WOODPECKER_Gun_sound_effects_in_free_fire____gun_sound_template_freefire__please_likeand_subscribe(128k).mp3",
    ak47 = SOUND_BASE .. "ak47.mp3",
    bs6 = SOUND_BASE .. "machinegun.mp3",
    customGun = SOUND_BASE .. "myinstants_102556284.mp3",
    hit = SOUND_BASE .. "hit1.mp3",
    kill = SOUND_BASE .. "kill.mp3",
    jump = SOUND_BASE .. "free_fire_jump_sound___ff_jump_sound_2026(128k).mp3",
    zombie = SOUND_BASE .. "zombie2.mp3",
    zombieDeath = SOUND_BASE .. "zombie death.mp3",
    heal = SOUND_BASE .. "heel.mp3",
    forest = SOUND_BASE .. "FOREST_BIRDS___SOUND_EFFECTS___HIGH_QUALITY___NO_COPYRIGHT(128k).mp3",
    enemyRight = SOUND_BASE .. "enemy right_104854975.mp3",
    running = SOUND_BASE .. "running.mp3",
    grenade = SOUND_BASE .. "free_fire_grenade_sound(128k).mp3",
    lobby = SOUND_BASE .. "Free_fire_2017_lobby_sound_(128k).mp3",
    money = SOUND_BASE .. "Money_Sound_Effect(128k).mp3",
    punch = SOUND_BASE .. "Punch_Sound_Effect(128k).mp3",
    m1887 = SOUND_BASE .. "m1887_sound___m1887_headshot_sound_effect___m1887_sound_effect_free_fire___free_fire_m1887_sound(128k).mp3",
    rushTactics = SOUND_BASE .. "Lets Rush_Target Locked_Hold This Position_Wipe Them Out_41.mp3",
    masterGame = SOUND_BASE .. "Im the master of this game_110748819.mp3",
    gotYourBack = SOUND_BASE .. "Hold on bro Ive got your back_110929212.mp3",
    helpMe = SOUND_BASE .. "Help me_111143536.mp3",
    headshot = SOUND_BASE .. "Headshot_111314457.mp3",
    goAway = SOUND_BASE .. "Go away _110531746.mp3",
    glooWall = SOUND_BASE .. "Free_Fire's_Global_T_#4-1788583960369.mp3",
    followMe = SOUND_BASE .. "Follow Me_Stay Together_Danger Ahead_Watch Your Back_Re_74.mp3",
    enemySpotted = SOUND_BASE .. "Enemy Spotted_Cover Me_Need Medical Supplies_Get in the S_90.mp3",
    doubleKill = SOUND_BASE .. "Double Kill_113420987.mp3",
    booyah = SOUND_BASE .. "Booyah We are the champions_111028702.mp3",
    attack = SOUND_BASE .. "Attack_111423534.mp3",
    carHitEnemy = SOUND_BASE .. "knocked_down_by_distant_enemy_-_Free_fire_sound_effect__som_de_derrubado_(128k).mp3",
    femaleMedkitReq = SOUND_BASE .. "female character _163501449.mp3",
    victoryLobby = SOUND_BASE .. "Free_fire_2017_lobby_sound_(128k).mp3",
    doorOpen = SOUND_BASE .. "door_open.mp3",
    doorClose = SOUND_BASE .. "door_close.mp3",
    seatbelt = SOUND_BASE .. "seatbelt.mp3",
    crateOpen = SOUND_BASE .. "Free_Fire_Crate_Open_Sound_Effect___FF_Crate_Opening_Sounds_2026(128k).mp3",
    emptyGunCocking = SOUND_BASE .. "gun_cocking_#soundeffects_#nocopyright_#shorts(128k).mp3",
    reloadHD = SOUND_BASE .. "Gun_Reload_Sound_Effect-_HD_(128k).mp3",
    reloadVoice = SOUND_BASE .. "reloading_122650318.mp3"
}

local SOUND_URLS = {
    walk = "https://www.soundjay.com/human/footsteps-dirt-1.mp3",
    running = "https://www.soundjay.com/human/running-dirt-1.mp3",
    pistol = "https://www.soundjay.com/mechanical/gunshot-1.mp3",
    hit = "https://www.soundjay.com/human/punch-1.mp3",
    kill = "https://www.soundjay.com/human/man-screaming-1.mp3",
    zombie = "https://www.soundjay.com/nature/monster-1.mp3",
    zombieDeath = "https://www.soundjay.com/nature/monster-2.mp3",
    carEngine = "https://www.soundjay.com/transportation/car-engine-running-1.mp3",
    crateOpen = "https://www.soundjay.com/mechanical/box-opening-1.mp3",
    reload = "https://www.soundjay.com/mechanical/gun-cocking-1.mp3"
}

local function getFallbackUrl(path)
    for k, v in pairs(SOUNDS) do
        if v == path and SOUND_URLS[k] then
            return SOUND_URLS[k]
        end
    end
    return nil
end

-- Sync Profile & Coins from Taxi Game
local syncedUser = (hostBridge and hostBridge.username) or taxiPrefs.getString("username", "")
local playerName = (syncedUser ~= "" and syncedUser) or prefs.getString("playerName", "")
local userPass = prefs.getString("userPass", "1234")
local isLogged = (playerName ~= "") or prefs.getBoolean("isLogged", false)
local characterVoiceEnabled = prefs.getBoolean("charVoice", true)
local selectedEnginePkg = (hostBridge and hostBridge.ttsEngine) or taxiPrefs.getString("selected_tts_engine", prefs.getString("ttsEnginePkg", ""))
local coins = (hostBridge and hostBridge.coins) or taxiPrefs.getInt("coins", prefs.getInt("coins", 500))
local selectedCharacterIndex = prefs.getInt("selectedCharacter", 1)
local lastResetDate = prefs.getString("lastResetDate", "")
local enableAllCharactersCombined = prefs.getBoolean("allCharCombined", true)

local todayDateStr = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault()).format(Date())
if lastResetDate ~= todayDateStr then
    selectedCharacterIndex = 1
    for i = 2, 5 do
        prefs.edit().putBoolean("char_unlocked_" .. i, false).apply()
    end
    prefs.edit().putString("lastResetDate", todayDateStr).apply()
    prefs.edit().putInt("selectedCharacter", 1).apply()
end

local function getFormattedPlayerName(rawName)
    if hostBridge and hostBridge.getDisplayName then
        return cleanSpeakText(hostBridge.getDisplayName(rawName))
    end
    local lower = string.lower(rawName or "")
    if lower:find("ibrahim", 1, true) then
        return "Verified Ibrahim Ansari"
    elseif lower:find("blind tech power hub", 1, true) then
        return "BTP Hub Verified"
    else
        return cleanSpeakText(rawName)
    end
end

local characters = {
    { name = "Rookie Commando", price = 0, unlocked = true, desc = "Standard Balance Mode.", speedMultiplier = 1.0, autoSupport = false, isFemale = false, isCarShooter = false },
    { name = "Shadow Elite", price = 200, unlocked = prefs.getBoolean("char_unlocked_2", false), desc = "Fast Reload.", speedMultiplier = 1.3, autoSupport = false, isFemale = false, isCarShooter = false },
    { name = "Pro Tactician", price = 600, unlocked = prefs.getBoolean("char_unlocked_3", false), desc = "Auto Counter Fire.", speedMultiplier = 1.8, autoSupport = true, isFemale = false, isCarShooter = false },
    { name = "Female Tactical Operative", price = 700, unlocked = prefs.getBoolean("char_unlocked_4", false), desc = "Requests Medkits.", speedMultiplier = 1.6, autoSupport = true, isFemale = true, isCarShooter = false },
    { name = "BTP Car Shooter Companion", price = 1000, unlocked = prefs.getBoolean("char_unlocked_5", false), desc = "Auto fires from passenger seat.", speedMultiplier = 2.0, autoSupport = true, isFemale = false, isCarShooter = true }
}

local function saveGameData()
    local ed = prefs.edit()
    ed.putString("playerName", playerName)
    ed.putString("userPass", userPass)
    ed.putBoolean("isLogged", isLogged)
    ed.putBoolean("charVoice", characterVoiceEnabled)
    ed.putString("ttsEnginePkg", selectedEnginePkg)
    ed.putInt("coins", coins)
    ed.putInt("selectedCharacter", selectedCharacterIndex)
    ed.putBoolean("allCharCombined", enableAllCharactersCombined)
    ed.apply()

    taxiPrefs.edit().putInt("coins", coins).apply()
    if hostBridge and hostBridge.onCoinsUpdated then
        pcall(function() hostBridge.onCoinsUpdated(coins) end)
    end
end

-- Speech Engine Init
local tts = nil
local function initTTS(pkgName)
    pcall(function()
        if tts then tts.shutdown() end
        tts = TextToSpeech(activity, TextToSpeech.OnInitListener{
            onInit = function(status)
                if status == TextToSpeech.SUCCESS then
                    tts.setLanguage(Locale.US)
                end
            end
        }, pkgName ~= "" and pkgName or nil)
    end)
end

local function speak(text)
    local clean = cleanSpeakText(text)
    if clean == "" then return end
    if tts and characterVoiceEnabled then
        pcall(function()
            tts.speak(clean, TextToSpeech.QUEUE_FLUSH, nil)
        end)
    end
end

initTTS(selectedEnginePkg)

-- Gameplay Core Data
local MAX_HP = 500
local playerHp = MAX_HP
local enemyHp = MAX_HP
local enemyDistance = 50
local totalEnemies = 1
local enemiesDefeated = 0
local playerDirection = "center"
local enemySide = "right"
local enemyMoveDir = 1

local enemyGuns = {
    { name = "Pistol", sound = SOUNDS.pistol, damage = 15, maxAmmo = 12, currentAmmo = 12 },
    { name = "MP40", sound = SOUNDS.mp40, damage = 10, maxAmmo = 40, currentAmmo = 40 },
    { name = "AK47", sound = SOUNDS.ak47, damage = 25, maxAmmo = 30, currentAmmo = 30 }
}
local enemyCurrentGunIndex = 1
local survivalSeconds = 0
local recentKillCount = 0
local lastLowHealthWarn = 0

local isCarDriving = false
local carPlayer = nil
local policeSirenPlayer = nil
local isEmergencySirenActive = false
local lastTiltTime = 0
local isReloadingState = false
local autoFireTimer = nil
local bombTimer = nil
local gameTimer = nil

local vibrator = activity.getSystemService(Context.VIBRATOR_SERVICE)

local function triggerShortVibration()
    pcall(function()
        if vibrator and vibrator.hasVibrator() then
            if Build.VERSION.SDK_INT >= 26 then
                vibrator.vibrate(VibrationEffect.createOneShot(150, VibrationEffect.DEFAULT_AMPLITUDE))
            else
                vibrator.vibrate(150)
            end
        end
    end)
end

local function triggerLongVibration()
    pcall(function()
        if vibrator and vibrator.hasVibrator() then
            if Build.VERSION.SDK_INT >= 26 then
                vibrator.vibrate(VibrationEffect.createOneShot(800, VibrationEffect.DEFAULT_AMPLITUDE))
            else
                vibrator.vibrate(800)
            end
        end
    end)
end

local guns = {
    { name = "Pistol", sound = SOUNDS.pistol, damage = 35, price = 0, unlocked = true, maxAmmo = 12, currentAmmo = 12, isRapid = false },
    { name = "MP40 Submachine Gun", sound = SOUNDS.mp40, damage = 18, price = 200, unlocked = false, maxAmmo = 40, currentAmmo = 40, isRapid = true },
    { name = "Woodpecker", sound = SOUNDS.woodpecker, damage = 65, price = 150, unlocked = false, maxAmmo = 10, currentAmmo = 10, isRapid = false },
    { name = "AK47", sound = SOUNDS.ak47, damage = 50, price = 250, unlocked = false, maxAmmo = 30, currentAmmo = 30, isRapid = false },
    { name = "BS6 Gun", sound = SOUNDS.bs6, damage = 80, price = 350, unlocked = false, maxAmmo = 40, currentAmmo = 40, isRapid = false },
    { name = "Custom Shotgun", sound = SOUNDS.customGun, damage = 90, price = 450, unlocked = false, maxAmmo = 6, currentAmmo = 6, isRapid = false },
    { name = "M1887 Shotgun", sound = SOUNDS.m1887, damage = 110, price = 600, unlocked = false, maxAmmo = 2, currentAmmo = 2, isRapid = false }
}

for i, g in ipairs(guns) do
    if i > 1 then g.unlocked = prefs.getBoolean("gun_unlocked_" .. i, false) end
end

local currentGunIndex = 1
local isGameRunning = false
local isAutoFiring = false
local isZombieActive = false
local zombieHp = 200
local zombieSide = "left"

local walkPlayer, zombiePlayer, forestPlayer, enemyRightPlayer, runningPlayer, lobbyPlayer, victoryMusicPlayer, booyahSinglePlayer = nil, nil, nil, nil, nil, nil, nil, nil

local function getVolumesForSide(side, distance)
    local distFactor = 1.0
    if distance then
        distFactor = math.max(0.08, 1.0 - (distance / 50.0))
    end
    if side == "left" then
        return 1.0 * distFactor, 0.05 * distFactor
    elseif side == "right" then
        return 0.05 * distFactor, 1.0 * distFactor
    else
        return 0.85 * distFactor, 0.85 * distFactor
    end
end

local function playSFX(path, leftVol, rightVol)
    if not path or path == "" then return end
    pcall(function()
        local mp = MediaPlayer()
        mp.reset()
        if path:find("^http") then
            mp.setDataSource(path)
        else
            local file = File(path)
            if file.exists() then
                mp.setDataSource(activity, Uri.fromFile(file))
            else
                local fallback = getFallbackUrl(path)
                if fallback then
                    mp.setDataSource(fallback)
                else
                    return
                end
            end
        end
        mp.setVolume(leftVol or 1.0, rightVol or 1.0)
        mp.prepareAsync()
        mp.setOnPreparedListener(MediaPlayer.OnPreparedListener{
            onPrepared = function(p) p.start() end
        })
        mp.setOnCompletionListener(MediaPlayer.OnCompletionListener{
            onCompletion = function(p)
                pcall(function() p.release() end)
            end
        })
    end)
end

local function createLoopPlayer(path, leftVol, rightVol)
    local mp = nil
    pcall(function()
        mp = MediaPlayer()
        mp.reset()
        if path:find("^http") then
            mp.setDataSource(path)
        else
            local file = File(path)
            if file.exists() then
                mp.setDataSource(activity, Uri.fromFile(file))
            else
                local fallback = getFallbackUrl(path)
                if fallback then
                    mp.setDataSource(fallback)
                else
                    return nil
                end
            end
        end
        mp.setLooping(true)
        mp.setVolume(leftVol or 0.5, rightVol or 0.5)
        mp.prepareAsync()
        mp.setOnPreparedListener(MediaPlayer.OnPreparedListener{
            onPrepared = function(p) p.start() end
        })
    end)
    return mp
end

local function stopAudioPlayer(player)
    if player then
        pcall(function()
            if player.isPlaying() then player.stop() end
            player.release()
        end)
    end
    return nil
end

local function startPoliceSiren()
    if not isEmergencySirenActive then
        isEmergencySirenActive = true
        policeSirenPlayer = createLoopPlayer(SOUNDS.policeSiren, 0.8, 0.8)
    end
end

local function stopPoliceSiren()
    if isEmergencySirenActive then
        isEmergencySirenActive = false
        policeSirenPlayer = stopAudioPlayer(policeSirenPlayer)
    end
end

local function stopCarEngineSound() carPlayer = stopAudioPlayer(carPlayer) end
local function stopLobbySound() lobbyPlayer = stopAudioPlayer(lobbyPlayer) end
local function stopRunningSound() runningPlayer = stopAudioPlayer(runningPlayer) end
local function stopWalkSound() walkPlayer = stopAudioPlayer(walkPlayer) end
local function stopForestSound() forestPlayer = stopAudioPlayer(forestPlayer) end
local function stopEnemyRightSound() enemyRightPlayer = stopAudioPlayer(enemyRightPlayer) end
local function stopZombieSound() zombiePlayer = stopAudioPlayer(zombiePlayer) end

local function stopAllGameAudio()
    stopCarEngineSound()
    stopPoliceSiren()
    stopLobbySound()
    stopRunningSound()
    stopWalkSound()
    stopForestSound()
    stopEnemyRightSound()
    stopZombieSound()
    if victoryMusicPlayer then victoryMusicPlayer = stopAudioPlayer(victoryMusicPlayer) end
    if booyahSinglePlayer then booyahSinglePlayer = stopAudioPlayer(booyahSinglePlayer) end
end

local function startCarEngineSound()
    stopCarEngineSound()
    local lVol, rVol = getVolumesForSide(playerDirection, 0)
    carPlayer = createLoopPlayer(SOUNDS.carEngine, lVol, rVol)
end

local function updateCarEngine3DSound()
    if carPlayer and isCarDriving then
        pcall(function()
            local lVol, rVol = getVolumesForSide(playerDirection, 0)
            carPlayer.setVolume(lVol, rVol)
        end)
    end
end

local function startLobbySound()
    stopLobbySound()
    lobbyPlayer = createLoopPlayer(SOUNDS.lobby, 0.6, 0.6)
end

local function updateRunningSound()
    if isCarDriving or not isGameRunning then return end
    stopRunningSound()
    local lVol, rVol = getVolumesForSide(playerDirection, 0)
    runningPlayer = createLoopPlayer(SOUNDS.running, lVol * 0.4, rVol * 0.4)
end

local function startForestSound()
    stopForestSound()
    forestPlayer = createLoopPlayer(SOUNDS.forest)
end

local function updateEnemyStereoSound()
    if not isGameRunning then return end
    stopEnemyRightSound()
    local lVol, rVol = getVolumesForSide(enemySide, enemyDistance)
    enemyRightPlayer = createLoopPlayer(SOUNDS.running, lVol, rVol)
end

local function startWalkSound()
    if isCarDriving or not isGameRunning then return end
    stopWalkSound()
    local lVol, rVol = getVolumesForSide(playerDirection, 0)
    walkPlayer = createLoopPlayer(SOUNDS.walk, lVol * 0.3, rVol * 0.3)
end

local function updateZombieSound()
    if not isGameRunning then return end
    stopZombieSound()
    local lVol, rVol = getVolumesForSide(zombieSide, 10)
    zombiePlayer = createLoopPlayer(SOUNDS.zombie, lVol * 0.5, rVol * 0.5)
end

-- ========================================================
-- BUILD DEDICATED FREE FIRE DIALOG UI (NO SETCONTENTVIEW CONFLICT)
-- ========================================================

local function makeFFText(txt, size, colorHex)
    local tv = TextView(activity)
    local clean = cleanSpeakText(txt)
    tv.setText(clean)
    tv.setContentDescription(clean)
    tv.setTextSize(size or 15)
    tv.setTextColor(colorHex or 0xFF1A1A1A)
    return tv
end

local function makeFFBtn(txt, bgHex, txtHex)
    local b = Button(activity)
    local clean = cleanSpeakText(txt)
    b.setText(clean)
    b.setContentDescription(clean)
    if bgHex then b.setBackgroundColor(bgHex) end
    if txtHex then b.setTextColor(txtHex) end
    return b
end

local ffScroll = ScrollView(activity)
local mainLayout = LinearLayout(activity)
mainLayout.setOrientation(LinearLayout.VERTICAL)
mainLayout.setPadding(24, 24, 24, 24)
mainLayout.setBackgroundColor(0xFFF5F5F5)
ffScroll.addView(mainLayout)

local headerCard = LinearLayout(activity)
headerCard.setOrientation(LinearLayout.VERTICAL)
headerCard.setPadding(20, 20, 20, 20)
headerCard.setBackgroundColor(0xFFB71C1C)

local txtTitle = makeFFText("Audio Free Fire", 24, 0xFFFFFFFF)
txtTitle.setTypeface(Typeface.DEFAULT_BOLD)
txtTitle.setFocusable(true)
headerCard.addView(txtTitle)

local txtDeveloper = makeFFText("Developed by Ibrahim Ansari", 13, 0xFFFFCDD2)
headerCard.addView(txtDeveloper)

local txtWelcomeUser = makeFFText("Player: " .. getFormattedPlayerName(playerName), 15, 0xFFFFF176)
headerCard.addView(txtWelcomeUser)

mainLayout.addView(headerCard, LinearLayout.LayoutParams(-1, -2))

-- Lobby Menu Buttons
local btnPlayOfflineFF = makeFFBtn("Play Offline Modes", 0xFF2E7D32, 0xFFFFFFFF)
local btnPlayOnlineFF = makeFFBtn("Online Multiplayer", 0xFF1565C0, 0xFFFFFFFF)
local btnOpenShop = makeFFBtn("Game Shop & Characters", 0xFFE65100, 0xFFFFFFFF)
local btnProfile = makeFFBtn("Profile & Wallet", 0xFF455A64, 0xFFFFFFFF)
local btnSettings = makeFFBtn("Settings", 0xFF37474F, 0xFFFFFFFF)
local btnBackToTaxi = makeFFBtn("Back to Taxi Game", 0xFF111111, 0xFFFFFFFF)

mainLayout.addView(btnPlayOfflineFF, LinearLayout.LayoutParams(-1, -2))
mainLayout.addView(btnPlayOnlineFF, LinearLayout.LayoutParams(-1, -2))
mainLayout.addView(btnOpenShop, LinearLayout.LayoutParams(-1, -2))
mainLayout.addView(btnProfile, LinearLayout.LayoutParams(-1, -2))
mainLayout.addView(btnSettings, LinearLayout.LayoutParams(-1, -2))
mainLayout.addView(btnBackToTaxi, LinearLayout.LayoutParams(-1, -2))

-- In-Game Combat Controls
local txtStatus = makeFFText("Lobby", 15, 0xFF0D47A1)
txtStatus.setPadding(0, 12, 0, 6)
txtStatus.setVisibility(View.GONE)
mainLayout.addView(txtStatus)

local txtCoins = makeFFText("Coins: " .. tostring(coins), 15, 0xFF2E7D32)
txtCoins.setVisibility(View.GONE)
mainLayout.addView(txtCoins)

local btnStatus = makeFFBtn("Check Match Status", 0xFF1565C0, 0xFFFFFFFF)
local btnToggleCar = makeFFBtn("Start Drive BTP Car", 0xFF00838F, 0xFFFFFFFF)
local btnFire = makeFFBtn("Fire Center", 0xFFD32F2F, 0xFFFFFFFF)
local btnFireLeft = makeFFBtn("Turn and Fire Left", 0xFFC62828, 0xFFFFFFFF)
local btnFireRight = makeFFBtn("Turn and Fire Right", 0xFFC62828, 0xFFFFFFFF)
local btnAdvanceSneak = makeFFBtn("Approach Enemy", 0xFF2E7D32, 0xFFFFFFFF)
local btnHelpMe = makeFFBtn("Help Teammate", 0xFF455A64, 0xFFFFFFFF)
local btnRevive = makeFFBtn("Deploy Gloo Wall", 0xFF0277BD, 0xFFFFFFFF)
local btnAutoFire = makeFFBtn("Toggle Auto Fire System", 0xFFE65100, 0xFFFFFFFF)
local btnGrenade = makeFFBtn("Deploy 10s Countdown Bomb", 0xFF6A1B9A, 0xFFFFFFFF)
local btnSwitchGun = makeFFBtn("Switch Weapon Pistol", 0xFF37474F, 0xFFFFFFFF)
local btnHeal = makeFFBtn("Heal Medkit 100 HP", 0xFF2E7D32, 0xFFFFFFFF)
local btnJump = makeFFBtn("Jump Dodge", 0xFF546E7A, 0xFFFFFFFF)
local btnReload = makeFFBtn("Reload Gun", 0xFF00695C, 0xFFFFFFFF)
local btnQuitMatch = makeFFBtn("Quit Match", 0xFF212121, 0xFFFFFFFF)

local combatViews = {
    btnStatus, btnToggleCar, btnFire, btnFireLeft, btnFireRight,
    btnAdvanceSneak, btnHelpMe, btnRevive, btnAutoFire, btnGrenade,
    btnSwitchGun, btnHeal, btnJump, btnReload, btnQuitMatch
}
for _, v in ipairs(combatViews) do
    v.setVisibility(View.GONE)
    mainLayout.addView(v, LinearLayout.LayoutParams(-1, -2))
end

local ffMainDialog = AlertDialog.Builder(activity)
    .setTitle("Audio Free Fire")
    .setView(ffScroll)
    .setCancelable(false)
    .create()
ffMainDialog.show()

local function updateStatus()
    local activeGun = guns[currentGunIndex]
    local eGun = enemyGuns[enemyCurrentGunIndex]
    local statusStr = "Player HP: " .. playerHp .. " | Enemy HP: " .. enemyHp .. " " .. eGun.name .. " | Dist: " .. enemyDistance .. "m " .. enemySide .. " | Ammo: " .. activeGun.currentAmmo .. " of " .. activeGun.maxAmmo
    if isZombieActive then
        statusStr = statusStr .. " | Zombie HP: " .. zombieHp .. " " .. zombieSide
    end
    txtStatus.setText(cleanSpeakText(statusStr))
    txtCoins.setText("Coins: " .. tostring(coins))
end

local sensorManager = activity.getSystemService(Context.SENSOR_SERVICE)
local accelerometer = sensorManager.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

local sensorListener = SensorEventListener({
    onSensorChanged = function(event)
        if not isGameRunning or not isCarDriving then return end
        local currentTime = System.currentTimeMillis()
        if currentTime - lastTiltTime < 300 then return end

        local x = event.values[0]
        if x > 3.5 then
            if playerDirection ~= "left" then
                playerDirection = "left"
                updateCarEngine3DSound()
                speak("Steering Left")
                lastTiltTime = currentTime
                updateStatus()
            end
        elseif x < -3.5 then
            if playerDirection ~= "right" then
                playerDirection = "right"
                updateCarEngine3DSound()
                speak("Steering Right")
                lastTiltTime = currentTime
                updateStatus()
            end
        elseif math.abs(x) < 1.5 then
            if playerDirection ~= "center" then
                playerDirection = "center"
                updateCarEngine3DSound()
                lastTiltTime = currentTime
                updateStatus()
            end
        end
    end,
    onAccuracyChanged = function(sensor, accuracy) end
})

local function registerSensor()
    if accelerometer then sensorManager.registerListener(sensorListener, accelerometer, SensorManager.SENSOR_DELAY_GAME) end
end

local function unregisterSensor()
    if sensorManager then pcall(function() sensorManager.unregisterListener(sensorListener) end) end
end

local function stopAutoFire()
    isAutoFiring = false
    autoFireTimer = safeStopTicker(autoFireTimer)
    btnAutoFire.setText("Toggle Auto Fire System")
end

local function exitFreeFireToTaxiHub()
    isGameRunning = false
    stopAutoFire()
    bombTimer = safeStopTicker(bombTimer)
    gameTimer = safeStopTicker(gameTimer)
    stopAllGameAudio()
    unregisterSensor()
    if tts then
        pcall(function()
            tts.stop()
            tts.shutdown()
        end)
        tts = nil
    end
    saveGameData()
    pcall(function() ffMainDialog.dismiss() end)
    if hostBridge and hostBridge.returnToTaxiMenu then
        hostBridge.returnToTaxiMenu()
    end
end

-- Two-finger swipe gestures inside Free Fire window
local touchStartX, touchStartY = 0, 0
mainLayout.setOnTouchListener(View.OnTouchListener{
    onTouch = function(v, event)
        if not isGameRunning then return false end
        local action = event.getAction() & MotionEvent.ACTION_MASK
        if event.getPointerCount() == 2 then
            if action == MotionEvent.ACTION_POINTER_DOWN or action == MotionEvent.ACTION_DOWN then
                touchStartX = (event.getX(0) + event.getX(1)) / 2
                touchStartY = (event.getY(0) + event.getY(1)) / 2
            elseif action == MotionEvent.ACTION_POINTER_UP or action == MotionEvent.ACTION_UP then
                local deltaX = ((event.getX(0) + event.getX(1)) / 2) - touchStartX
                local deltaY = ((event.getY(0) + event.getY(1)) / 2) - touchStartY

                if math.abs(deltaX) > math.abs(deltaY) then
                    if deltaX > 100 then
                        playerDirection = "right"
                        speak("Moved Right")
                        updateRunningSound()
                        updateStatus()
                    elseif deltaX < -100 then
                        playerDirection = "left"
                        speak("Moved Left")
                        updateRunningSound()
                        updateStatus()
                    end
                else
                    if deltaY > 100 then
                        playerDirection = "center"
                        speak("Moved Center")
                        updateRunningSound()
                        updateStatus()
                    elseif deltaY < -100 then
                        playSFX(SOUNDS.heal)
                        playerHp = math.min(MAX_HP, playerHp + 100)
                        if playerHp >= 100 then stopPoliceSiren() end
                        speak("Healed 100 Health Points.")
                        updateStatus()
                    end
                end
            end
            return true
        end
        return false
    end
})

playSFX(SOUNDS.welcomeApp)
startLobbySound()

local function setGameUIVisible(visible)
    local vis = visible and View.VISIBLE or View.GONE
    local inverseVis = visible and View.GONE or View.VISIBLE

    btnPlayOfflineFF.setVisibility(inverseVis)
    btnPlayOnlineFF.setVisibility(inverseVis)
    btnOpenShop.setVisibility(inverseVis)
    btnProfile.setVisibility(inverseVis)
    btnSettings.setVisibility(inverseVis)
    btnBackToTaxi.setVisibility(inverseVis)
    txtWelcomeUser.setVisibility(inverseVis)

    txtStatus.setVisibility(vis)
    txtCoins.setVisibility(vis)
    for _, v in ipairs(combatViews) do
        v.setVisibility(vis)
    end
end

local function checkEmergencyHealthState()
    if playerHp < 100 then
        startPoliceSiren()
    else
        stopPoliceSiren()
    end
end

local function gameOver(won)
    isGameRunning = false
    stopAutoFire()
    bombTimer = safeStopTicker(bombTimer)
    gameTimer = safeStopTicker(gameTimer)
    unregisterSensor()
    stopAllGameAudio()
    saveGameData()

    if won then
        txtStatus.setText("VICTORY! Booyah!")
        playSFX(SOUNDS.booyahVictory)
        playSFX(SOUNDS.booyah)
        speak("Booyah! You won the match!")
    else
        txtStatus.setText("DEFEAT!")
        playSFX(SOUNDS.goAway)
        triggerLongVibration()
        speak("Game Over! Returned to Free Fire lobby.")
        startLobbySound()
    end
    setGameUIVisible(false)
end

local function performPunchAttack(targetDir)
    if not isGameRunning then return end
    if targetDir then playerDirection = targetDir end

    local pLeft, pRight = getVolumesForSide(playerDirection, enemyDistance)
    playSFX(SOUNDS.punch, pLeft, pRight)
    triggerShortVibration()

    if playerDirection == enemySide then
        playSFX(SOUNDS.hit, pLeft, pRight)
        local punchDamage = 35
        enemyHp = math.max(0, enemyHp - punchDamage)
        speak("Punch hit! Dealt " .. punchDamage .. " damage.")

        if enemyHp <= 0 then
            playSFX(SOUNDS.kill, pLeft, pRight)
            playSFX(SOUNDS.headshot)
            triggerLongVibration()
            enemiesDefeated = enemiesDefeated + 1
            recentKillCount = recentKillCount + 1
            coins = coins + 50
            saveGameData()

            if enemiesDefeated >= totalEnemies then
                gameOver(true)
            else
                enemyHp = MAX_HP
                enemyDistance = 50
                local sides = {"left", "center", "right"}
                enemySide = sides[math.random(1, 3)]
                speak("Enemy knocked out with Punch! Next enemy on " .. enemySide)
                updateEnemyStereoSound()
            end
        end
    else
        speak("Punch missed!")
    end
    updateStatus()
end

local function performPlayerFireTargeted(targetDir, isAuto)
    if not isGameRunning then return end

    if isReloadingState then
        if not isAuto then speak("Reloading in progress! Wait a second.") end
        return
    end

    if targetDir then
        playerDirection = targetDir
        updateRunningSound()
    end

    local pLeft, pRight = getVolumesForSide(playerDirection, enemyDistance)
    local isTargetHit = (playerDirection == enemySide)
    local activeGun = guns[currentGunIndex]

    if isCarDriving then
        if isTargetHit and enemyDistance <= 35 then
            playSFX(SOUNDS.carHitEnemy, pLeft, pRight)
            triggerLongVibration()
            enemyHp = 0
            speak("Enemy knocked down by car!")
        else
            playSFX(SOUNDS.pistol, pLeft, pRight)
        end
    else
        local roundsToFire = activeGun.isRapid and 3 or 1

        if activeGun.currentAmmo <= 0 then
            playSFX(SOUNDS.emptyGunCocking, pLeft, pRight)
            speak("Out of ammo! Punching enemy!")
            performPunchAttack(targetDir)
            return
        end

        for r = 1, roundsToFire do
            if activeGun.currentAmmo > 0 then
                activeGun.currentAmmo = activeGun.currentAmmo - 1
                playSFX(activeGun.sound, pLeft, pRight)

                if isTargetHit then
                    playSFX(SOUNDS.hit, pLeft, pRight)
                    enemyHp = enemyHp - activeGun.damage
                end

                if isZombieActive and playerDirection == zombieSide then
                    zombieHp = zombieHp - activeGun.damage
                    if zombieHp <= 0 then
                        isZombieActive = false
                        stopZombieSound()
                        playSFX(SOUNDS.zombieDeath)
                        speak("Zombie Defeated!")
                    end
                end
            end
        end
    end

    if enemyHp <= 0 then
        playSFX(SOUNDS.kill, pLeft, pRight)
        playSFX(SOUNDS.headshot)
        triggerLongVibration()
        enemiesDefeated = enemiesDefeated + 1
        recentKillCount = recentKillCount + 1
        coins = coins + 50
        saveGameData()

        if recentKillCount == 2 then
            playSFX(SOUNDS.doubleKill)
        end

        if enemiesDefeated >= totalEnemies then
            gameOver(true)
        else
            enemyHp = MAX_HP
            enemyDistance = 50
            local sides = {"left", "center", "right"}
            enemySide = sides[math.random(1, 3)]

            enemyCurrentGunIndex = math.random(1, #enemyGuns)
            enemyGuns[enemyCurrentGunIndex].currentAmmo = enemyGuns[enemyCurrentGunIndex].maxAmmo

            speak("Headshot! Enemy defeated. Next enemy on " .. enemySide .. " with " .. enemyGuns[enemyCurrentGunIndex].name)
            updateEnemyStereoSound()
            updateStatus()
        end
    else
        updateStatus()
    end
end

local function triggerEnemyAttack()
    if not isGameRunning or enemyHp <= 0 then return end

    local eGun = enemyGuns[enemyCurrentGunIndex]
    local eLeft, eRight = getVolumesForSide(enemySide, enemyDistance)
    local pLeft, pRight = getVolumesForSide(playerDirection, 0)

    if eGun.currentAmmo > 0 then
        eGun.currentAmmo = eGun.currentAmmo - 1
        playSFX(eGun.sound, eLeft, eRight)
        playSFX(SOUNDS.hit, pLeft, pRight)
        triggerShortVibration()
        playerHp = playerHp - eGun.damage

        speak("Enemy fired " .. eGun.name .. " from " .. enemyDistance .. " meters!")
    else
        if math.random(1, 2) == 1 then
            playSFX(SOUNDS.reload, eLeft, eRight)
            eGun.currentAmmo = eGun.maxAmmo
            speak("Enemy reloaded " .. eGun.name .. "!")
        else
            enemyCurrentGunIndex = (enemyCurrentGunIndex % #enemyGuns) + 1
            local newGun = enemyGuns[enemyCurrentGunIndex]
            newGun.currentAmmo = newGun.maxAmmo
            playSFX(SOUNDS.emptyGunCocking, eLeft, eRight)
            speak("Enemy switched weapon to " .. newGun.name .. "!")
        end
    end

    checkEmergencyHealthState()
    if playerHp <= 0 then
        gameOver(false)
    end
end

local function triggerLootBoxDrop()
    local lVol, rVol = getVolumesForSide(playerDirection, 0)
    playSFX(SOUNDS.crateOpen, lVol, rVol)

    local lootTable = {
        { item = "MP40 Gun", action = function() guns[2].unlocked = true; currentGunIndex = 2 end, desc = "Unlocked MP40 Submachine Gun!" },
        { item = "Woodpecker Gun", action = function() guns[3].unlocked = true; currentGunIndex = 3 end, desc = "Unlocked Woodpecker Gun!" },
        { item = "Health Pack", action = function() playerHp = math.min(MAX_HP, playerHp + 150) end, desc = "Restored 150 Health Points!" },
        { item = "Ammo Refill", action = function() guns[currentGunIndex].currentAmmo = guns[currentGunIndex].maxAmmo end, desc = "Refilled Full Ammo!" },
        { item = "Gold Coins", action = function() coins = coins + 200 end, desc = "Found 200 Gold Coins!" }
    }

    local drop = lootTable[math.random(1, #lootTable)]
    drop.action()
    saveGameData()
    updateStatus()
    speak("Loot Box Opened! " .. drop.desc)
end

local function startGame(modeCount, teamCount)
    stopLobbySound()
    stopAllGameAudio()

    playSFX(SOUNDS.gameStart)
    setGameUIVisible(true)

    totalEnemies = modeCount
    enemiesDefeated = 0
    recentKillCount = 0
    playerHp = MAX_HP
    enemyHp = MAX_HP
    enemyDistance = 50
    enemySide = "right"
    enemyMoveDir = 1
    isGameRunning = true
    isCarDriving = false
    isZombieActive = false
    isReloadingState = false

    enemyCurrentGunIndex = 1
    for _, eg in ipairs(enemyGuns) do eg.currentAmmo = eg.maxAmmo end

    stopAutoFire()

    for _, g in ipairs(guns) do
        g.currentAmmo = g.maxAmmo
    end

    local activeChar = characters[selectedCharacterIndex]

    registerSensor()
    updateStatus()
    startWalkSound()
    updateRunningSound()
    startForestSound()
    updateEnemyStereoSound()

    speak("Game Started. " .. activeChar.name .. " Ready!")

    gameTimer = safeStopTicker(gameTimer)
    gameTimer = Ticker()
    gameTimer.Interval = 1000
    gameTimer.onTick = function()
        if not isGameRunning or not gameTimer then return end

        survivalSeconds = survivalSeconds + 1

        if survivalSeconds % 3 == 0 then
            if enemySide == "right" then
                enemySide = "center"
            elseif enemySide == "center" then
                enemySide = (enemyMoveDir == 1) and "left" or "right"
            elseif enemySide == "left" then
                enemySide = "center"
                enemyMoveDir = -1
            end
            if enemySide == "right" then enemyMoveDir = 1 end
            updateEnemyStereoSound()

            if math.random(1, 3) == 1 then
                triggerEnemyAttack()
            end
        end

        if survivalSeconds % 10 == 0 then
            speak("Enemy distance " .. enemyDistance .. " meters on " .. enemySide)
        end

        if survivalSeconds % 18 == 0 and math.random(1, 2) == 1 then
            triggerLootBoxDrop()
        end

        if survivalSeconds % 25 == 0 and not isZombieActive then
            isZombieActive = true
            zombieHp = 200
            local sides = {"left", "right"}
            zombieSide = sides[math.random(1, 2)]
            updateZombieSound()
            speak("Warning! Zombie approaching from " .. zombieSide)
        end

        if isZombieActive then
            playerHp = playerHp - 5
            triggerShortVibration()
            checkEmergencyHealthState()
            if playerHp <= 0 then gameOver(false); return end
        end

        local hasCarShooter = activeChar.isCarShooter or (enableAllCharactersCombined and characters[5].unlocked)
        local hasAutoSupport = activeChar.autoSupport or (enableAllCharactersCombined and characters[3].unlocked)
        local hasFemaleMedkit = activeChar.isFemale or (enableAllCharactersCombined and characters[4].unlocked)

        if hasCarShooter and isCarDriving then
            performPlayerFireTargeted(enemySide, true)
        elseif hasAutoSupport and math.random(1, 4) == 1 then
            performPlayerFireTargeted(enemySide, true)
        end

        if hasFemaleMedkit and playerHp < 150 and (survivalSeconds - lastLowHealthWarn > 15) then
            local lVol, rVol = getVolumesForSide(playerDirection, 0)
            playSFX(SOUNDS.femaleMedkitReq, lVol, rVol)
            lastLowHealthWarn = survivalSeconds
        end

        local speedStep = math.floor(1 * activeChar.speedMultiplier)
        if enemyDistance > 5 then
            enemyDistance = math.max(0, enemyDistance - speedStep)
            updateEnemyStereoSound()
        elseif enemyDistance <= 5 then
            local pLeft, pRight = getVolumesForSide(playerDirection, 0)
            playerHp = playerHp - 10
            playSFX(SOUNDS.hit, pLeft, pRight)
            triggerShortVibration()
            checkEmergencyHealthState()
            if playerHp <= 0 then
                gameOver(false)
                return
            end
        end
        updateStatus()
    end
    gameTimer.start()
end

-- Offline Mode Selector
btnPlayOfflineFF.setOnClickListener(function()
    stopAllGameAudio()
    playSFX(SOUNDS.gameStart)
    local options = {
        "1 vs 1 Mode Solo Showdown",
        "1 vs 6 Mode Solo Survival",
        "2 vs 5 Mode Duos Tactical",
        "3 vs 10 Mode Squad Warfare"
    }
    AlertDialog.Builder(activity)
        .setTitle("Select Offline Game Mode")
        .setItems(options, DialogInterface.OnClickListener{
            onClick = function(dialog, which)
                if which == 0 then startGame(1, 1)
                elseif which == 1 then startGame(6, 1)
                elseif which == 2 then startGame(5, 2)
                elseif which == 3 then startGame(10, 3)
                end
            end
        })
        .setNegativeButton("Cancel", DialogInterface.OnClickListener{
            onClick = function() startLobbySound() end
        })
        .show()
end)

-- Firebase Rest API for Free Fire Multiplayer
local function httpRest(urlMethod, endPoint, jsonPayload, callback)
    local curActivity = activity
    thread(function(urlMethod, endPoint, jsonPayload, callback, curActivity)
        require "import"
        pcall(function()
            local safeEndPoint = endPoint:gsub(" ", "%%20")
            local url = URL(FIREBASE_URL .. safeEndPoint .. ".json")
            local conn = url.openConnection()
            conn.setRequestMethod(urlMethod)
            conn.setDoInput(true)
            conn.setRequestProperty("Content-Type", "application/json; charset=UTF-8")
            conn.setRequestProperty("Accept", "application/json")

            if jsonPayload and (urlMethod == "POST" or urlMethod == "PUT") then
                conn.setDoOutput(true)
                local os = conn.getOutputStream()
                local writer = OutputStreamWriter(os, "UTF-8")
                writer.write(jsonPayload)
                writer.flush()
                writer.close()
            end

            local inStream = conn.getInputStream()
            local reader = BufferedReader(InputStreamReader(inStream))
            local response = ""
            local line = reader.readLine()
            while line ~= nil do
                response = response .. line
                line = reader.readLine()
            end
            reader.close()
            if callback then
                curActivity.runOnUiThread(Runnable({
                    run = function() callback(response) end
                }))
            end
        end)
    end, urlMethod, endPoint, jsonPayload, callback, curActivity)
end

local openMultiplayerWindow

local function openRoomDashboard(roomId, isCreator)
    local roomLayout = LinearLayout(activity)
    roomLayout.setOrientation(LinearLayout.VERTICAL)
    roomLayout.setPadding(16, 16, 16, 16)

    local vName = getFormattedPlayerName(playerName)

    local txtRoomHeader = makeFFText("Room Title: " .. roomId, 18, 0xFF0D47A1)
    txtRoomHeader.setTypeface(Typeface.DEFAULT_BOLD)
    roomLayout.addView(txtRoomHeader)

    local txtHouseA = makeFFText("House A Creator: " .. (isCreator and vName or "Creator"), 15, 0xFF1B5E20)
    roomLayout.addView(txtHouseA)

    local txtHouseB = makeFFText("House B User: 0", 15, 0xFFE65100)
    roomLayout.addView(txtHouseB)

    txtHouseB.setOnClickListener(function()
        if isCreator then
            httpRest("GET", "ff_rooms/" .. roomId .. "/houseB", nil, function(res)
                if res and res ~= "null" and res ~= '"0"' then
                    local hBUser = res:gsub('"', '')
                    if hBUser ~= "0" then
                        AlertDialog.Builder(activity)
                            .setTitle("Manage User: " .. hBUser)
                            .setItems({"Assign to House A", "Remove User from Room"}, DialogInterface.OnClickListener{
                                onClick = function(dialog, which)
                                    if which == 0 then
                                        httpRest("PUT", "ff_rooms/" .. roomId .. "/houseA", '"' .. hBUser .. '"', function() end)
                                        speak(hBUser .. " assigned to House A")
                                    elseif which == 1 then
                                        httpRest("PUT", "ff_rooms/" .. roomId .. "/houseB", '"0"', function() end)
                                        speak(hBUser .. " removed from room.")
                                    end
                                end
                            })
                            .setNegativeButton("Cancel", nil)
                            .show()
                    end
                end
            end)
        end
    end)

    local chatListView = ListView(activity)
    chatListView.layout_height = "150dp"
    roomLayout.addView(chatListView)

    local chatInputLayout = LinearLayout(activity)
    chatInputLayout.setOrientation(LinearLayout.HORIZONTAL)

    local editChatMsg = EditText(activity)
    editChatMsg.setHint("Type room message...")
    editChatMsg.layout_weight = 1
    chatInputLayout.addView(editChatMsg)

    local btnSendChat = makeFFBtn("Send", 0xFF1565C0, 0xFFFFFFFF)
    chatInputLayout.addView(btnSendChat)

    roomLayout.addView(chatInputLayout)

    local btnStartMultiGame = makeFFBtn("Start Match", 0xFF2E7D32, 0xFFFFFFFF)
    if not isCreator then btnStartMultiGame.setVisibility(View.GONE) end
    roomLayout.addView(btnStartMultiGame)

    local roomSyncTimer = nil
    local lastMessageCount = 0

    local roomDialog = AlertDialog.Builder(activity)
        .setTitle("Free Fire Room Lobby")
        .setView(roomLayout)
        .setCancelable(false)
        .setNegativeButton("Leave Room", DialogInterface.OnClickListener{
            onClick = function()
                roomSyncTimer = safeStopTicker(roomSyncTimer)
                if not isCreator then
                    httpRest("PUT", "ff_rooms/" .. roomId .. "/houseB", '"0"', function() end)
                else
                    httpRest("DELETE", "ff_rooms/" .. roomId, nil, function() end)
                end
                openMultiplayerWindow()
            end
        })
        .show()

    btnSendChat.setOnClickListener(function()
        local msgText = trimString(tostring(editChatMsg.getText()))
        if msgText ~= "" then
            editChatMsg.setText("")
            playSFX(SOUNDS.pistol, 1.0, 1.0)
            httpRest("POST", "ff_rooms/" .. roomId .. "/chats", '{"sender":"' .. vName .. '", "text":"' .. msgText .. '"}', function() end)
        end
    end)

    btnStartMultiGame.setOnClickListener(function()
        httpRest("PUT", "ff_rooms/" .. roomId .. "/status", '"playing"', function()
            roomSyncTimer = safeStopTicker(roomSyncTimer)
            roomDialog.dismiss()
            startGame(2, 2)
        end)
    end)

    roomSyncTimer = Ticker()
    roomSyncTimer.Interval = 2500
    roomSyncTimer.onTick = function()
        httpRest("GET", "ff_rooms/" .. roomId, nil, function(res)
            if res and res ~= "null" then
                if res:find('"status":"playing"') and not isCreator then
                    roomSyncTimer = safeStopTicker(roomSyncTimer)
                    roomDialog.dismiss()
                    startGame(2, 2)
                    return
                end

                if res:find('"houseB":"([^"]+)"') then
                    local hB = res:match('"houseB":"([^"]+)"')
                    txtHouseB.setText("House B User: " .. hB)
                    if hB == "0" and not isCreator then
                        roomSyncTimer = safeStopTicker(roomSyncTimer)
                        roomDialog.dismiss()
                        speak("You have been removed from the room.")
                        openMultiplayerWindow()
                        return
                    end
                end

                if res:find('"houseA":"([^"]+)"') then
                    local hA = res:match('"houseA":"([^"]+)"')
                    txtHouseA.setText("House A: " .. hA)
                end

                if res:find('"chats":%s*{') then
                    local currentChats = {}
                    for sender, txt in res:gmatch('"sender":"([^"]+)","text":"([^"]+)"') do
                        table.insert(currentChats, sender .. ": " .. txt)
                    end

                    if #currentChats > lastMessageCount then
                        playSFX(SOUNDS.gotYourBack, 0.8, 0.8)
                        lastMessageCount = #currentChats
                        local adapter = ArrayAdapter(activity, android.R.layout.simple_list_item_1, currentChats)
                        chatListView.setAdapter(adapter)
                        chatListView.setSelection(#currentChats - 1)
                    end
                end

                if isCreator and res:find('"joinRequests":"([^"]+)"') then
                    local reqUser = res:match('"joinRequests":"([^"]+)"')
                    if reqUser and reqUser ~= "none" then
                        httpRest("PUT", "ff_rooms/" .. roomId .. "/joinRequests", '"none"', function() end)
                        AlertDialog.Builder(activity)
                            .setTitle("Join Request")
                            .setMessage(reqUser .. " wants to join your room.")
                            .setPositiveButton("Accept into House B", DialogInterface.OnClickListener{
                                onClick = function()
                                    httpRest("PUT", "ff_rooms/" .. roomId .. "/houseB", '"' .. reqUser .. '"', function() end)
                                end
                            })
                            .setNegativeButton("Decline", nil)
                            .show()
                    end
                end
            end
        end)
    end
    roomSyncTimer.start()
end

local function openWaitingForAcceptanceDialog(roomId)
    local checkTimer = nil
    local waitDialog = AlertDialog.Builder(activity)
        .setTitle("Room Join Pending")
        .setMessage("Waiting for Creator to accept...")
        .setCancelable(false)
        .setNegativeButton("Cancel", DialogInterface.OnClickListener{
            onClick = function()
                checkTimer = safeStopTicker(checkTimer)
                openMultiplayerWindow()
            end
        })
        .show()

    checkTimer = Ticker()
    checkTimer.Interval = 2000
    checkTimer.onTick = function()
        httpRest("GET", "ff_rooms/" .. roomId, nil, function(res)
            if res and res ~= "null" then
                local vName = getFormattedPlayerName(playerName)
                if res:find('"houseB":"' .. vName .. '"') then
                    checkTimer = safeStopTicker(checkTimer)
                    waitDialog.dismiss()
                    openRoomDashboard(roomId, false)
                end
            end
        end)
    end
    checkTimer.start()
end

openMultiplayerWindow = function()
    local mpLayout = LinearLayout(activity)
    mpLayout.setOrientation(LinearLayout.VERTICAL)
    mpLayout.setPadding(16, 16, 16, 16)

    local vName = getFormattedPlayerName(playerName)
    local txtMPTitle = makeFFText("Free Fire Multiplayer - " .. vName, 18, 0xFF0D47A1)
    mpLayout.addView(txtMPTitle)

    local btnCreateRoom = makeFFBtn("Create Room", 0xFF2E7D32, 0xFFFFFFFF)
    mpLayout.addView(btnCreateRoom)

    local btnRefreshRoom = makeFFBtn("Refresh Room", 0xFF1565C0, 0xFFFFFFFF)
    mpLayout.addView(btnRefreshRoom)

    local txtAvail = makeFFText("Available Rooms:", 16, 0xFF111111)
    mpLayout.addView(txtAvail)

    local roomListView = ListView(activity)
    mpLayout.addView(roomListView)

    local txtEmptyStatus = makeFFText("No active rooms available. Create your own room and wait!", 14, 0xFF666666)
    txtEmptyStatus.setVisibility(View.GONE)
    mpLayout.addView(txtEmptyStatus)

    local activeMultiplayerDialog = AlertDialog.Builder(activity)
        .setTitle("Free Fire Multiplayer")
        .setView(mpLayout)
        .setNegativeButton("Exit", nil)
        .show()

    local roomListKeys = {}
    local roomDisplayList = {}

    local function fetchRooms()
        httpRest("GET", "ff_rooms", nil, function(res)
            roomListKeys = {}
            roomDisplayList = {}
            if res and res ~= "null" and res ~= "{}" then
                pcall(function()
                    for key in res:gmatch('"([^%s{]+)"%s*:%s*{') do
                        table.insert(roomListKeys, key)
                        table.insert(roomDisplayList, "Room: " .. key)
                    end
                end)
            end

            if #roomDisplayList == 0 then
                txtEmptyStatus.setVisibility(View.VISIBLE)
                roomListView.setVisibility(View.GONE)
                speak("No active rooms available. Create your own room and wait!")
            else
                txtEmptyStatus.setVisibility(View.GONE)
                roomListView.setVisibility(View.VISIBLE)
                local adapter = ArrayAdapter(activity, android.R.layout.simple_list_item_1, roomDisplayList)
                roomListView.setAdapter(adapter)
            end
        end)
    end

    btnRefreshRoom.setOnClickListener(function() fetchRooms() end)
    fetchRooms()

    btnCreateRoom.setOnClickListener(function()
        local roomInput = EditText(activity)
        local cleanName = (playerName ~= "" and playerName or "Player"):gsub("%s+", "_")
        local defaultRoomName = cleanName .. "_FF_Room"

        roomInput.setHint("Enter Room Title")
        roomInput.setText(defaultRoomName)

        AlertDialog.Builder(activity)
            .setTitle("Create Your Room")
            .setView(roomInput)
            .setPositiveButton("Create Room", DialogInterface.OnClickListener{
                onClick = function()
                    local rName = trimString(tostring(roomInput.getText()))
                    if rName == "" then rName = defaultRoomName end
                    local safeRoomId = rName:gsub("[^%w%-_]", "_")

                    if activeMultiplayerDialog then activeMultiplayerDialog.dismiss() end
                    local sdf = SimpleDateFormat("HH:mm:ss", Locale.getDefault())
                    local currentTimeStr = sdf.format(Date())
                    local jsonBody = '{"creator":"' .. vName .. '", "roomName":"' .. safeRoomId .. '", "selectedGame":"Free Fire Game", "houseA":"' .. vName .. '", "houseB":"0", "userStatus":"online", "createdTime":"' .. currentTimeStr .. '", "status":"waiting", "joinRequests":"none", "lastMsg":"Room Created"}'

                    httpRest("PUT", "ff_rooms/" .. safeRoomId, jsonBody, function(res)
                        openRoomDashboard(safeRoomId, true)
                    end)
                end
            })
            .setNegativeButton("Cancel", nil)
            .show()
    end)

    roomListView.setOnItemClickListener(AdapterView.OnItemClickListener({
        onItemClick = function(parent, view, position, id)
            if roomListKeys[position + 1] then
                local rId = roomListKeys[position + 1]
                if activeMultiplayerDialog then activeMultiplayerDialog.dismiss() end
                httpRest("PUT", "ff_rooms/" .. rId .. "/joinRequests", '"' .. vName .. '"', function()
                    openWaitingForAcceptanceDialog(rId)
                end)
            end
        end
    }))
end

btnPlayOnlineFF.setOnClickListener(openMultiplayerWindow)

-- Shop & Characters
btnOpenShop.setOnClickListener(function()
    local shopMenuOptions = { "Weapons Shop", "Character Selection & Unlock All" }
    AlertDialog.Builder(activity)
        .setTitle("FREE FIRE SHOP Coins: " .. tostring(coins))
        .setItems(shopMenuOptions, DialogInterface.OnClickListener{
            onClick = function(dialog, which)
                if which == 0 then
                    local shopItems = {}
                    for i, g in ipairs(guns) do
                        local statusStr = g.unlocked and " UNLOCKED" or (" LOCKED " .. g.price .. " Coins")
                        table.insert(shopItems, g.name .. statusStr)
                    end
                    AlertDialog.Builder(activity)
                        .setTitle("GUNS SHOP")
                        .setItems(shopItems, DialogInterface.OnClickListener{
                            onClick = function(_, gIdx)
                                local idx = gIdx + 1
                                local g = guns[idx]
                                local pLeft, pRight = getVolumesForSide(playerDirection, 0)
                                if g.unlocked then
                                    currentGunIndex = idx
                                    btnSwitchGun.setText("Switch Weapon " .. g.name .. " " .. g.currentAmmo .. " of " .. g.maxAmmo)
                                    playSFX(SOUNDS.gotYourBack, pLeft, pRight)
                                    speak("Equipped " .. g.name)
                                elseif coins >= g.price then
                                    coins = coins - g.price
                                    g.unlocked = true
                                    currentGunIndex = idx
                                    prefs.edit().putBoolean("gun_unlocked_" .. idx, true).apply()
                                    saveGameData()
                                    playSFX(SOUNDS.money)
                                    btnSwitchGun.setText("Switch Weapon " .. g.name .. " " .. g.currentAmmo .. " of " .. g.maxAmmo)
                                    speak("Successfully unlocked " .. g.name)
                                else
                                    speak("Not enough coins to unlock weapon.")
                                end
                            end
                        })
                        .setNegativeButton("Back", nil)
                        .show()
                else
                    local charItems = {}
                    for i, c in ipairs(characters) do
                        local isSel = (i == selectedCharacterIndex) and " ACTIVE" or ""
                        local statusStr = c.unlocked and (" UNLOCKED" .. isSel) or (" LOCKED " .. c.price .. " Coins")
                        table.insert(charItems, c.name .. statusStr .. "\nDescription: " .. c.desc)
                    end
                    table.insert(charItems, "UNLOCK ALL CHARACTERS 1500 Coins")

                    AlertDialog.Builder(activity)
                        .setTitle("CHARACTER SHOP")
                        .setItems(charItems, DialogInterface.OnClickListener{
                            onClick = function(_, cIdx)
                                if cIdx == #charItems - 1 then
                                    if coins >= 1500 then
                                        coins = coins - 1500
                                        for i, c in ipairs(characters) do
                                            c.unlocked = true
                                            prefs.edit().putBoolean("char_unlocked_" .. i, true).apply()
                                        end
                                        enableAllCharactersCombined = true
                                        saveGameData()
                                        playSFX(SOUNDS.money)
                                        speak("All Characters Unlocked and Combined Powers Activated!")
                                    else
                                        speak("Not enough coins to unlock all characters.")
                                    end
                                else
                                    local idx = cIdx + 1
                                    local c = characters[idx]
                                    local pLeft, pRight = getVolumesForSide(playerDirection, 0)
                                    if c.unlocked then
                                        selectedCharacterIndex = idx
                                        saveGameData()
                                        playSFX(SOUNDS.gotYourBack, pLeft, pRight)
                                        speak("Selected Character " .. c.name)
                                    elseif coins >= c.price then
                                        coins = coins - c.price
                                        c.unlocked = true
                                        selectedCharacterIndex = idx
                                        prefs.edit().putBoolean("char_unlocked_" .. idx, true).apply()
                                        saveGameData()
                                        playSFX(SOUNDS.money)
                                        speak("Unlocked and Activated " .. c.name)
                                    else
                                        speak("Not enough coins to unlock.")
                                    end
                                end
                            end
                        })
                        .setNegativeButton("Back", nil)
                        .show()
                end
            end
        })
        .setNegativeButton("Close", nil)
        .show()
end)

-- Profile & Settings
local function showProfileDialog()
    local vName = getFormattedPlayerName(playerName)
    local profMsg = "Player: " .. vName .. "\n\n" ..
                    "Wallet Balance: " .. tostring(coins) .. " Coins\n" ..
                    "Selected Character: " .. characters[selectedCharacterIndex].name .. "\n" ..
                    "Combined Skills Mode: " .. (enableAllCharactersCombined and "ENABLED" or "DISABLED") .. "\n\n" ..
                    "Creator: Ibrahim Ansari\nCopyright 2026 All Rights Reserved."

    AlertDialog.Builder(activity)
        .setTitle("Profile")
        .setMessage(profMsg)
        .setNegativeButton("Back", nil)
        .show()
end

btnProfile.setOnClickListener(showProfileDialog)

btnSettings.setOnClickListener(function()
    local setOptions = {
        "Profile Information",
        "Character Voice Currently " .. (characterVoiceEnabled and "ON" or "OFF"),
        "All Characters Active Mode Currently " .. (enableAllCharactersCombined and "ACTIVE" or "OFF"),
        "Select TTS Engine",
        "About Free Fire"
    }
    AlertDialog.Builder(activity)
        .setTitle("Free Fire Settings")
        .setItems(setOptions, DialogInterface.OnClickListener{
            onClick = function(dialog, which)
                if which == 0 then
                    showProfileDialog()
                elseif which == 1 then
                    characterVoiceEnabled = not characterVoiceEnabled
                    saveGameData()
                elseif which == 2 then
                    enableAllCharactersCombined = not enableAllCharactersCombined
                    saveGameData()
                    speak("All Characters Combined Mode is " .. (enableAllCharactersCombined and "Activated" or "Deactivated"))
                elseif which == 3 then
                    pcall(function()
                        local engines = tts.getEngines()
                        local engineNames = {}
                        local enginePkgs = {}
                        for i = 0, engines.size() - 1 do
                            local eng = engines.get(i)
                            table.insert(engineNames, cleanSpeakText(eng.label))
                            table.insert(enginePkgs, eng.name)
                        end
                        AlertDialog.Builder(activity)
                            .setTitle("Select TTS Engine")
                            .setItems(engineNames, DialogInterface.OnClickListener{
                                onClick = function(_, w)
                                    selectedEnginePkg = enginePkgs[w + 1]
                                    prefs.edit().putString("ttsEnginePkg", selectedEnginePkg).apply()
                                    taxiPrefs.edit().putString("selected_tts_engine", selectedEnginePkg).apply()
                                    saveGameData()
                                    initTTS(selectedEnginePkg)
                                    speak("TTS Engine Changed Successfully.")
                                end
                            })
                            .setNegativeButton("Back", nil)
                            .show()
                    end)
                elseif which == 4 then
                    AlertDialog.Builder(activity)
                        .setTitle("About Audio Free Fire")
                        .setMessage("Audio Free Fire Edition\n\n1. Fully Accessible 3D Audio Combat Engine\n2. Dynamic Distance Stereo Enemy Fire System\n3. MP40 Fast Burst Sound & Switch Weapons\n4. Enemy Gun Switching & Ammo Limits\n5. Combined Characters Active Skills Support\n\nCreator: Ibrahim Ansari\nCopyright 2026 All Rights Reserved.")
                        .setPositiveButton("OK", nil)
                        .show()
                end
            end
        })
        .setNegativeButton("Close", nil)
        .show()
end)

btnBackToTaxi.setOnClickListener(exitFreeFireToTaxiHub)
btnQuitMatch.setOnClickListener(function() gameOver(false) end)

btnToggleCar.setOnClickListener(function()
    if not isGameRunning then return end
    isCarDriving = not isCarDriving
    if isCarDriving then
        stopRunningSound()
        stopWalkSound()
        startCarEngineSound()
        btnToggleCar.setText("Exit BTP Car")
        speak("BTP Car Started!")
        triggerLongVibration()
    else
        stopCarEngineSound()
        btnToggleCar.setText("Start Drive BTP Car")
        speak("Exited BTP Car.")
        startWalkSound()
        updateRunningSound()
    end
    updateStatus()
end)

btnStatus.setOnClickListener(function()
    if not isGameRunning then return end
    local activeGun = guns[currentGunIndex]
    local eGun = enemyGuns[enemyCurrentGunIndex]
    local msg = "Player HP: " .. playerHp .. ". Enemy distance " .. enemyDistance .. " meters on " .. enemySide .. " side holding " .. eGun.name .. ". Your Ammo " .. activeGun.currentAmmo .. " of " .. activeGun.maxAmmo
    if isZombieActive then
        msg = msg .. " Zombie approaching from " .. zombieSide
    end
    speak(msg)
end)

btnAdvanceSneak.setOnClickListener(function()
    if not isGameRunning then return end
    if enemyDistance > 5 then
        enemyDistance = math.max(0, enemyDistance - (isCarDriving and 15 or 8))
        local lVol, rVol = getVolumesForSide(playerDirection, 0)
        if not isCarDriving then playSFX(SOUNDS.walk, lVol, rVol) end
        updateEnemyStereoSound()
        speak("Approaching enemy. Distance: " .. enemyDistance .. " meters.")
    end
    if enemyDistance <= 0 then
        local pLeft, pRight = getVolumesForSide(enemySide, enemyDistance)
        playSFX(SOUNDS.hit, pLeft, pRight)
        triggerShortVibration()
        playerHp = playerHp - 40
        speak("Enemy attacked you in close combat!")
        checkEmergencyHealthState()
        if playerHp <= 0 then
            gameOver(false)
            return
        end
    end
    updateStatus()
end)

btnFire.setOnClickListener(function() performPlayerFireTargeted("center", false) end)
btnFireLeft.setOnClickListener(function() performPlayerFireTargeted("left", false) end)
btnFireRight.setOnClickListener(function() performPlayerFireTargeted("right", false) end)

btnAutoFire.setOnClickListener(function()
    if not isGameRunning then return end
    if isAutoFiring then
        stopAutoFire()
        speak("Auto Fire Deactivated!")
    else
        isAutoFiring = true
        btnAutoFire.setText("Stop Auto Fire")
        speak("Auto Fire Activated!")
        local activeGun = guns[currentGunIndex]
        local fireInterval = activeGun.isRapid and 100 or 280
        autoFireTimer = safeStopTicker(autoFireTimer)
        autoFireTimer = Ticker()
        autoFireTimer.Interval = fireInterval
        autoFireTimer.onTick = function()
            if not isGameRunning or not isAutoFiring or not autoFireTimer then
                stopAutoFire()
                return
            end
            performPlayerFireTargeted(playerDirection, true)
        end
        autoFireTimer.start()
    end
end)

btnHeal.setOnClickListener(function()
    if not isGameRunning then return end
    playSFX(SOUNDS.heal)
    playerHp = math.min(MAX_HP, playerHp + 100)
    checkEmergencyHealthState()
    speak("Healed 100 Health Points.")
    updateStatus()
end)

btnReload.setOnClickListener(function()
    if not isGameRunning then return end
    local activeGun = guns[currentGunIndex]
    if activeGun.currentAmmo == activeGun.maxAmmo then
        speak("Ammo already full!")
        return
    end
    isReloadingState = true
    local pLeft, pRight = getVolumesForSide(playerDirection, 0)
    playSFX(SOUNDS.reload, pLeft, pRight)
    playSFX(SOUNDS.reloadHD, pLeft, pRight)
    playSFX(SOUNDS.reloadVoice, pLeft, pRight)
    speak("Reloading weapon... Please wait!")
    task(1000, function()
        if isGameRunning then
            activeGun.currentAmmo = activeGun.maxAmmo
            isReloadingState = false
            speak("Reload complete! Ammo full.")
            updateStatus()
        end
    end)
end)

btnJump.setOnClickListener(function()
    if not isGameRunning then return end
    playSFX(SOUNDS.jump)
    speak("Jumped.")
end)

btnGrenade.setOnClickListener(function()
    if not isGameRunning then return end
    if bombTimer then speak("Bomb already deployed!"); return end
    local secondsLeft = 10
    speak("Bomb Deployed!")
    bombTimer = Ticker()
    bombTimer.Interval = 1000
    bombTimer.onTick = function()
        if not isGameRunning or not bombTimer then
            bombTimer = safeStopTicker(bombTimer)
            return
        end
        if secondsLeft > 0 then
            playSFX(SOUNDS.emptyGunCocking)
            secondsLeft = secondsLeft - 1
        else
            bombTimer = safeStopTicker(bombTimer)
            local pLeft, pRight = getVolumesForSide(enemySide, enemyDistance)
            playSFX(SOUNDS.grenade, pLeft, pRight)
            triggerLongVibration()
            enemyHp = math.max(0, enemyHp - 250)
            speak("BOOM! Bomb Exploded! Dealt 250 massive damage to enemy!")
            if enemyHp <= 0 then
                performPlayerFireTargeted(enemySide, false)
            else
                updateStatus()
            end
        end
    end
    bombTimer.start()
end)

btnRevive.setOnClickListener(function()
    if not isGameRunning then return end
    local pLeft, pRight = getVolumesForSide(playerDirection, 0)
    playSFX(SOUNDS.glooWall, pLeft, pRight)
    playSFX(SOUNDS.gotYourBack, pLeft, pRight)
    speak("Gloo Wall Deployed!")
end)

btnHelpMe.setOnClickListener(function()
    if not isGameRunning then return end
    local hLeft, hRight = getVolumesForSide(enemySide, enemyDistance)
    playSFX(SOUNDS.helpMe, hLeft, hRight)
    speak("Requesting Gloo Wall & Tactical Backup!")
end)

btnSwitchGun.setOnClickListener(function()
    local nextIndex = (currentGunIndex % #guns) + 1
    local tries = 0
    while not guns[nextIndex].unlocked and tries < #guns do
        nextIndex = (nextIndex % #guns) + 1
        tries = tries + 1
    end
    currentGunIndex = nextIndex
    local g = guns[currentGunIndex]
    local pLeft, pRight = getVolumesForSide(playerDirection, 0)
    playSFX(SOUNDS.emptyGunCocking, pLeft, pRight)
    btnSwitchGun.setText("Switch Weapon " .. g.name .. " " .. g.currentAmmo .. " of " .. g.maxAmmo)
    speak("Equipped " .. g.name .. ". Enemy distance is " .. enemyDistance .. " meters.")
    updateStatus()
end)
