{\rtf1\ansi\ansicpg1252\cocoartf2822
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 --!strict\
-- GOIROLA Blox Fruits Toolkit\
-- Archivo \'fanico, Luau. Un solo LocalScript en StarterPlayerScripts.\
-- Ubicaci\'f3n: StarterPlayer > StarterPlayerScripts > Goirola\
-- Dependencias: DataStoreService, HttpService, Players.\
-- Instalaci\'f3n: pegar en LocalScript, ejecutar en Roblox Studio.\
\
local Players = game:GetService("Players")\
local DataStoreService = game:GetService("DataStoreService")\
local HttpService = game:GetService("HttpService")\
\
local player = Players.LocalPlayer\
\
-- ============================================================\
-- CONFIG\
-- ============================================================\
local CONFIG = \{\
    storageKey = "GoirolaV4",\
    storeName = "GoirolaData",\
    version = "4.0.0",\
    maxHistory = 500,\
    ui = \{\
        primary = Color3.fromRGB(18, 18, 22),\
        surface = Color3.fromRGB(28, 28, 34),\
        accent = Color3.fromRGB(120, 200, 255),\
        text = Color3.fromRGB(235, 235, 240),\
        muted = Color3.fromRGB(150, 150, 160),\
        danger = Color3.fromRGB(220, 90, 90),\
        ok = Color3.fromRGB(120, 220, 140),\
        font = Enum.Font.Gotham,\
    \},\
\}\
\
-- ============================================================\
-- UTILS\
-- ============================================================\
local Utils = \{\}\
\
function Utils.clamp(n, lo, hi)\
    if n < lo then return lo end\
    if n > hi then return hi end\
    return n\
end\
\
function Utils.trim(s)\
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))\
end\
\
function Utils.lower(s)\
    return string.lower(s)\
end\
\
function Utils.now()\
    return os.time()\
end\
\
function Utils.uuid()\
    return HttpService:GenerateGUID(false)\
end\
\
function Utils.deepCopy(t)\
    if type(t) ~= "table" then return t end\
    local out = \{\}\
    for k, v in pairs(t) do\
        out[k] = Utils.deepCopy(v)\
    end\
    return out\
end\
\
function Utils.round(n, places)\
    local p = places or 0\
    local m = 10 ^ p\
    return math.floor(n * m + 0.5) / m\
end\
\
function Utils.formatNumber(n)\
    local s = tostring(math.floor(n))\
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()\
    if out:sub(1, 1) == "," then out = out:sub(2) end\
    return out\
end\
\
-- ============================================================\
-- SEMILLA DEL CAT\'c1LOGO (valores estimados, editables)\
-- ============================================================\
local SEED_FRUITS = \{\
    \{ id = "rocket",  name = "Rocket",  rarity = "Common",    category = "Natural", value = 1000,  price = 5000,   desc = "Movilidad b\'e1sica." \},\
    \{ id = "spin",    name = "Spin",    rarity = "Common",    category = "Natural", value = 1200,  price = 7500,   desc = "Giro de \'e1rea." \},\
    \{ id = "blade",   name = "Blade",   rarity = "Common",    category = "Natural", value = 1400,  price = 10000,  desc = "Cortes r\'e1pidos." \},\
    \{ id = "spring",  name = "Spring",  rarity = "Common",    category = "Natural", value = 1600,  price = 12000,  desc = "Saltos el\'e1sticos." \},\
    \{ id = "bomb",    name = "Bomb",    rarity = "Common",    category = "Natural", value = 1800,  price = 15000,  desc = "Explosi\'f3n de \'e1rea." \},\
    \{ id = "smoke",   name = "Smoke",   rarity = "Common",    category = "Natural", value = 2000,  price = 18000,  desc = "Nube de humo." \},\
    \{ id = "spike",   name = "Spike",   rarity = "Uncommon",  category = "Natural", value = 2600,  price = 22000,  desc = "Pinchos defensivos." \},\
    \{ id = "flame",   name = "Flame",   rarity = "Uncommon",  category = "Natural", value = 3000,  price = 25000,  desc = "Llamas y dash." \},\
    \{ id = "falcon",  name = "Falcon",  rarity = "Uncommon",  category = "Beast",   value = 3400,  price = 28000,  desc = "Vuelo corto." \},\
    \{ id = "ice",     name = "Ice",     rarity = "Rare",      category = "Natural", value = 4500,  price = 35000,  desc = "Congela." \},\
    \{ id = "sand",    name = "Sand",    rarity = "Rare",      category = "Natural", value = 4800,  price = 38000,  desc = "Arenas de control." \},\
    \{ id = "dark",    name = "Dark",    rarity = "Rare",      category = "Natural", value = 5000,  price = 40000,  desc = "Absorbe y empuja." \},\
    \{ id = "diamond", name = "Diamond", rarity = "Rare",      category = "Natural", value = 5200,  price = 42000,  desc = "Defensa y proyectiles." \},\
    \{ id = "light",   name = "Light",   rarity = "Rare",      category = "Natural", value = 5500,  price = 45000,  desc = "Dash y disparos." \},\
    \{ id = "rubber",  name = "Rubber",  rarity = "Rare",      category = "Natural", value = 5700,  price = 47000,  desc = "Rebotes." \},\
    \{ id = "barrier", name = "Barrier", rarity = "Rare",      category = "Natural", value = 6000,  price = 50000,  desc = "Muros y escudos." \},\
    \{ id = "ghost",   name = "Ghost",   rarity = "Rare",      category = "Natural", value = 6200,  price = 52000,  desc = "Fase y proyecci\'f3n." \},\
    \{ id = "magma",   name = "Magma",   rarity = "Legendary", category = "Natural", value = 8500,  price = 70000,  desc = "\'c1rea masiva." \},\
    \{ id = "quake",   name = "Quake",   rarity = "Legendary", category = "Natural", value = 9000,  price = 75000,  desc = "Ondas s\'edsmicas." \},\
    \{ id = "buddha",  name = "Buddha",  rarity = "Legendary", category = "Beast",   value = 10000, price = 80000,  desc = "Transformaci\'f3n grande." \},\
    \{ id = "love",    name = "Love",    rarity = "Legendary", category = "Natural", value = 9500,  price = 77000,  desc = "Control y da\'f1o." \},\
    \{ id = "spider",  name = "Spider",  rarity = "Legendary", category = "Natural", value = 9800,  price = 79000,  desc = "Trampas." \},\
    \{ id = "sound",   name = "Sound",   rarity = "Legendary", category = "Natural", value = 9900,  price = 79500,  desc = "Ondas sonoras." \},\
    \{ id = "phoenix", name = "Phoenix", rarity = "Legendary", category = "Beast",   value = 10200, price = 82000,  desc = "Regeneraci\'f3n y vuelo." \},\
    \{ id = "portal",  name = "Portal",  rarity = "Legendary", category = "Natural", value = 10500, price = 85000,  desc = "Teletransporte." \},\
    \{ id = "rumble",  name = "Rumble",  rarity = "Legendary", category = "Natural", value = 10800, price = 88000,  desc = "Rayos y dash." \},\
    \{ id = "pain",    name = "Pain",    rarity = "Legendary", category = "Natural", value = 11000, price = 90000,  desc = "Da\'f1o espejo." \},\
    \{ id = "blizzard",name = "Blizzard",rarity = "Legendary", category = "Natural", value = 11200, price = 92000,  desc = "Hielo en \'e1rea." \},\
    \{ id = "gravity", name = "Gravity", rarity = "Mythical",  category = "Natural", value = 14000, price = 110000, desc = "Control de gravedad." \},\
    \{ id = "mammoth", name = "Mammoth", rarity = "Mythical",  category = "Beast",   value = 14500, price = 115000, desc = "Transformaci\'f3n pesada." \},\
    \{ id = "tremor",  name = "Tremor",  rarity = "Mythical",  category = "Natural", value = 15000, price = 120000, desc = "Ondas s\'edsmicas." \},\
    \{ id = "dough",   name = "Dough",   rarity = "Mythical",  category = "Natural", value = 16000, price = 130000, desc = "Combo de \'e9lite." \},\
    \{ id = "shadow",  name = "Shadow",  rarity = "Mythical",  category = "Natural", value = 16500, price = 135000, desc = "Sombras." \},\
    \{ id = "venom",   name = "Venom",   rarity = "Mythical",  category = "Natural", value = 17000, price = 140000, desc = "Veneno y tanque." \},\
    \{ id = "control", name = "Control", rarity = "Mythical",  category = "Natural", value = 17500, price = 145000, desc = "Dominio de \'e1rea." \},\
    \{ id = "spirit",  name = "Spirit",  rarity = "Mythical",  category = "Natural", value = 18000, price = 150000, desc = "Esp\'edritus." \},\
    \{ id = "dragon",  name = "Dragon",  rarity = "Mythical",  category = "Beast",   value = 22000, price = 180000, desc = "Drag\'f3n." \},\
    \{ id = "leopard", name = "Leopard", rarity = "Mythical",  category = "Beast",   value = 23000, price = 190000, desc = "Felino veloz." \},\
    \{ id = "kitsune", name = "Kitsune", rarity = "Mythical",  category = "Beast",   value = 26000, price = 220000, desc = "Zorro m\'edtico." \},\
    \{ id = "gas",     name = "Gas",     rarity = "Mythical",  category = "Natural", value = 15500, price = 125000, desc = "Nubes t\'f3xicas." \},\
\}\
\
local RARITIES = \{ Common = 1, Uncommon = 2, Rare = 3, Legendary = 4, Mythical = 5 \}\
local RARITY_LIST = \{ "Common", "Uncommon", "Rare", "Legendary", "Mythical" \}\
\
-- ============================================================\
-- CATALOG MANAGER\
-- ============================================================\
local Catalog = \{\}\
Catalog.__index = Catalog\
\
function Catalog.new(seed)\
    local self = setmetatable(\{\}, Catalog)\
    self.items = \{\}\
    self.byId = \{\}\
    self.lastUpdate = Utils.now()\
    for _, f in ipairs(seed) do\
        self:add(f)\
    end\
    return self\
end\
\
function Catalog:add(entry)\
    if not entry or not entry.id or not entry.name then\
        return false, "entrada inv\'e1lida"\
    end\
    if self.byId[entry.id] then\
        return false, "id duplicado: " .. tostring(entry.id)\
    end\
    if not RARITIES[entry.rarity] then\
        return false, "rareza inv\'e1lida: " .. tostring(entry.rarity)\
    end\
    local record = \{\
        id = entry.id,\
        name = entry.name,\
        rarity = entry.rarity,\
        category = entry.category or "Natural",\
        value = tonumber(entry.value) or 0,\
        price = tonumber(entry.price) or 0,\
        desc = entry.desc or "",\
        visual = entry.visual or entry.id,\
        available = entry.available ~= false,\
        updatedAt = entry.updatedAt or Utils.now(),\
    \}\
    table.insert(self.items, record)\
    self.byId[record.id] = record\
    self.lastUpdate = Utils.now()\
    return true\
end\
\
function Catalog:remove(id)\
    if not self.byId[id] then return false end\
    self.byId[id] = nil\
    for i, v in ipairs(self.items) do\
        if v.id == id then\
            table.remove(self.items, i)\
            self.lastUpdate = Utils.now()\
            return true\
        end\
    end\
    return false\
end\
\
function Catalog:edit(id, patch)\
    local rec = self.byId[id]\
    if not rec then return false, "no existe" end\
    for k, v in pairs(patch) do\
        if k ~= "id" then\
            rec[k] = v\
        end\
    end\
    rec.updatedAt = Utils.now()\
    self.lastUpdate = Utils.now()\
    return true\
end\
\
function Catalog:get(id)\
    return self.byId[id]\
end\
\
function Catalog:all()\
    return self.items\
end\
\
function Catalog:copy()\
    local out = \{\}\
    for _, v in ipairs(self.items) do\
        table.insert(out, Utils.deepCopy(v))\
    end\
    return out\
end\
\
-- ============================================================\
-- FRUIT MANAGER (inventario en memoria)\
-- ============================================================\
local FruitManager = \{\}\
FruitManager.__index = FruitManager\
\
function FruitManager.new(catalog)\
    local self = setmetatable(\{\}, FruitManager)\
    self.catalog = catalog\
    self.entries = \{\}\
    self.history = \{\}\
    self.listeners = \{\}\
    return self\
end\
\
function FruitManager:subscribe(fn)\
    table.insert(self.listeners, fn)\
    return function()\
        for i, v in ipairs(self.listeners) do\
            if v == fn then\
                table.remove(self.listeners, i)\
                break\
            end\
        end\
    end\
end\
\
function FruitManager:emit()\
    for _, fn in ipairs(self.listeners) do\
        pcall(fn)\
    end\
end\
\
function FruitManager:log(kind, id, before, after, note)\
    local rec = self.catalog:get(id)\
    local value = rec and rec.value or 0\
    table.insert(self.history, \{\
        id = Utils.uuid(),\
        at = Utils.now(),\
        kind = kind,\
        fruitId = id,\
        fruitName = rec and rec.name or id,\
        before = before,\
        after = after,\
        value = value,\
        note = note or "",\
    \})\
    if #self.history > CONFIG.maxHistory then\
        table.remove(self.history, 1)\
    end\
end\
\
function FruitManager:qty(id)\
    local e = self.entries[id]\
    return e and e.qty or 0\
end\
\
function FruitManager:add(id, amount)\
    local n = math.floor(tonumber(amount) or 1)\
    if n <= 0 then return false, "cantidad inv\'e1lida" end\
    if not self.catalog:get(id) then return false, "fruta desconocida" end\
    local before = self:qty(id)\
    local e = self.entries[id]\
    if not e then\
        e = \{ qty = 0, favorite = false, firstSeen = Utils.now(), lastSeen = Utils.now() \}\
        self.entries[id] = e\
    end\
    e.qty = before + n\
    e.lastSeen = Utils.now()\
    self:log("add", id, before, e.qty)\
    self:emit()\
    return true\
end\
\
function FruitManager:setQty(id, amount)\
    local n = math.floor(tonumber(amount) or 0)\
    if n < 0 then return false, "cantidad negativa" end\
    if not self.catalog:get(id) then return false, "fruta desconocida" end\
    local before = self:qty(id)\
    if before == n then return true end\
    local e = self.entries[id]\
    if not e then\
        if n == 0 then return true end\
        e = \{ qty = 0, favorite = false, firstSeen = Utils.now(), lastSeen = Utils.now() \}\
        self.entries[id] = e\
    end\
    e.qty = n\
    e.lastSeen = Utils.now()\
    self:log("set", id, before, n)\
    self:emit()\
    return true\
end\
\
function FruitManager:remove(id)\
    if not self.catalog:get(id) then return false, "fruta desconocida" end\
    local before = self:qty(id)\
    self.entries[id] = nil\
    self:log("remove", id, before, 0)\
    self:emit()\
    return true\
end\
\
function FruitManager:toggleFavorite(id)\
    if not self.catalog:get(id) then return false, "fruta desconocida" end\
    local e = self.entries[id]\
    if not e then\
        e = \{ qty = 0, favorite = false, firstSeen = Utils.now(), lastSeen = Utils.now() \}\
        self.entries[id] = e\
    end\
    e.favorite = not e.favorite\
    e.lastSeen = Utils.now()\
    self:log("favorite", id, e.qty, e.qty, e.favorite and "on" or "off")\
    self:emit()\
    return true\
end\
\
function FruitManager:isFavorite(id)\
    local e = self.entries[id]\
    return e ~= nil and e.favorite\
end\
\
function FruitManager:totalValue()\
    local total = 0\
    for id, e in pairs(self.entries) do\
        local rec = self.catalog:get(id)\
        if rec then\
            total += rec.value * e.qty\
        end\
    end\
    return total\
end\
\
function FruitManager:totalUnits()\
    local total = 0\
    for _, e in pairs(self.entries) do\
        total += e.qty\
    end\
    return total\
end\
\
function FruitManager:uniqueCount()\
    local n = 0\
    for _, e in pairs(self.entries) do\
        if e.qty > 0 then n += 1 end\
    end\
    return n\
end\
\
function FruitManager:list()\
    local out = \{\}\
    for id, e in pairs(self.entries) do\
        local rec = self.catalog:get(id)\
        if rec then\
            table.insert(out, \{\
                id = id,\
                name = rec.name,\
                rarity = rec.rarity,\
                category = rec.category,\
                unitValue = rec.value,\
                qty = e.qty,\
                totalValue = rec.value * e.qty,\
                favorite = e.favorite,\
                firstSeen = e.firstSeen,\
                lastSeen = e.lastSeen,\
            \})\
        end\
    end\
    return out\
end\
\
function FruitManager:clear()\
    self.entries = \{\}\
    self:log("clear", "-", 0, 0)\
    self:emit()\
end\
\
-- ============================================================\
-- APP BASE (m\'f3dulos siguientes se enchufan aqu\'ed)\
-- ============================================================\
local App = \{\
    config = CONFIG,\
    utils = Utils,\
    catalog = Catalog.new(SEED_FRUITS),\
    fruitManager = nil,\
    rarities = RARITIES,\
    rarityList = RARITY_LIST,\
\}\
App.fruitManager = FruitManager.new(App.catalog)\
\
_G.GOIROLA = App\
\
print("[GOIROLA] base cargada. version " .. CONFIG.version)\
print("[GOIROLA] catalogo semilla: " .. #App.catalog:all() .. " frutas")-- ============================================================\
-- INVENTORY MANAGER\
-- ============================================================\
local Inventory = \{\}\
Inventory.__index = Inventory\
\
function Inventory.new(fruitManager)\
    local self = setmetatable(\{\}, Inventory)\
    self.fm = fruitManager\
    self.sortField = "name"\
    self.sortAsc = true\
    self.query = ""\
    self.rarityFilter = ""\
    self.categoryFilter = ""\
    self.valueMin = nil\
    self.valueMax = nil\
    self.onlyFavorites = false\
    return self\
end\
\
function Inventory:setQuery(q)\
    self.query = Utils.lower(Utils.trim(q or ""))\
    return self\
end\
\
function Inventory:setRarity(r)\
    self.rarityFilter = r or ""\
    return self\
end\
\
function Inventory:setCategory(c)\
    self.categoryFilter = c or ""\
    return self\
end\
\
function Inventory:setValueRange(lo, hi)\
    self.valueMin = lo\
    self.valueMax = hi\
    return self\
end\
\
function Inventory:setOnlyFavorites(b)\
    self.onlyFavorites = b and true or false\
    return self\
end\
\
function Inventory:setSort(field, asc)\
    local allowed = \{ name = true, qty = true, value = true, total = true, rarity = true \}\
    if allowed[field] then\
        self.sortField = field\
        self.sortAsc = asc ~= false\
    end\
    return self\
end\
\
function Inventory:clearFilters()\
    self.query = ""\
    self.rarityFilter = ""\
    self.categoryFilter = ""\
    self.valueMin = nil\
    self.valueMax = nil\
    self.onlyFavorites = false\
    return self\
end\
\
function Inventory:matches(entry)\
    if self.onlyFavorites and not entry.favorite then return false end\
    if self.rarityFilter ~= "" and entry.rarity ~= self.rarityFilter then return false end\
    if self.categoryFilter ~= "" and entry.category ~= self.categoryFilter then return false end\
    if self.valueMin ~= nil and entry.unitValue < self.valueMin then return false end\
    if self.valueMax ~= nil and entry.unitValue > self.valueMax then return false end\
    if self.query ~= "" then\
        local hay = Utils.lower(entry.name) .. " " .. Utils.lower(entry.id)\
        if not string.find(hay, self.query, 1, true) then return false end\
    end\
    return true\
end\
\
function Inventory:compare(a, b)\
    local field = self.sortField\
    local av, bv\
    if field == "name" then\
        av, bv = Utils.lower(a.name), Utils.lower(b.name)\
    elseif field == "qty" then\
        av, bv = a.qty, b.qty\
    elseif field == "value" then\
        av, bv = a.unitValue, b.unitValue\
    elseif field == "total" then\
        av, bv = a.totalValue, b.totalValue\
    elseif field == "rarity" then\
        av, bv = RARITIES[a.rarity] or 0, RARITIES[b.rarity] or 0\
    else\
        av, bv = Utils.lower(a.name), Utils.lower(b.name)\
    end\
    if av == bv then return a.id < b.id end\
    if self.sortAsc then return av < bv else return av > bv end\
end\
\
function Inventory:results()\
    local raw = self.fm:list()\
    local filtered = \{\}\
    for _, e in ipairs(raw) do\
        if self:matches(e) then\
            table.insert(filtered, e)\
        end\
    end\
    table.sort(filtered, function(a, b) return self:compare(a, b) end)\
    return filtered\
end\
\
function Inventory:count()\
    return #self:results()\
end\
\
function Inventory:add(id, qty)\
    return self.fm:add(id, qty)\
end\
\
function Inventory:update(id, qty)\
    return self.fm:setQty(id, qty)\
end\
\
function Inventory:remove(id)\
    return self.fm:remove(id)\
end\
\
function Inventory:summary()\
    local results = self:results()\
    local units, total = 0, 0\
    for _, e in ipairs(results) do\
        units += e.qty\
        total += e.totalValue\
    end\
    return \{\
        entries = #results,\
        units = units,\
        totalValue = total,\
        filters = \{\
            query = self.query,\
            rarity = self.rarityFilter,\
            category = self.categoryFilter,\
            valueMin = self.valueMin,\
            valueMax = self.valueMax,\
            onlyFavorites = self.onlyFavorites,\
            sortField = self.sortField,\
            sortAsc = self.sortAsc,\
        \},\
    \}\
end\
\
function Inventory:toTable()\
    local out = \{\}\
    for id, e in pairs(self.fm.entries) do\
        table.insert(out, \{ id = id, qty = e.qty, favorite = e.favorite \})\
    end\
    return out\
end\
\
function Inventory:fromTable(data)\
    if type(data) ~= "table" then return false, "datos inv\'e1lidos" end\
    self.fm:clear()\
    for _, row in ipairs(data) do\
        if type(row) == "table" and row.id and tonumber(row.qty) then\
            if self.fm.catalog:get(row.id) then\
                local q = math.max(0, math.floor(row.qty))\
                if q > 0 then self.fm:setQty(row.id, q) end\
                if row.favorite then self.fm:toggleFavorite(row.id) end\
            end\
        end\
    end\
    return true\
end\
\
-- ============================================================\
-- FAVORITES MANAGER\
-- ============================================================\
local Favorites = \{\}\
Favorites.__index = Favorites\
\
function Favorites.new(fruitManager)\
    local self = setmetatable(\{\}, Favorites)\
    self.fm = fruitManager\
    return self\
end\
\
function Favorites:add(id)\
    if not self.fm.catalog:get(id) then return false, "fruta desconocida" end\
    if self.fm:isFavorite(id) then return true end\
    return self.fm:toggleFavorite(id)\
end\
\
function Favorites:remove(id)\
    if not self.fm:isFavorite(id) then return true end\
    return self.fm:toggleFavorite(id)\
end\
\
function Favorites:toggle(id)\
    return self.fm:toggleFavorite(id)\
end\
\
function Favorites:is(id)\
    return self.fm:isFavorite(id)\
end\
\
function Favorites:count()\
    return #self:list()\
end\
\
function Favorites:list()\
    local out = \{\}\
    for _, e in ipairs(self.fm:list()) do\
        if e.favorite then table.insert(out, e) end\
    end\
    table.sort(out, function(a, b)\
        return (RARITIES[a.rarity] or 0) > (RARITIES[b.rarity] or 0)\
    end)\
    return out\
end\
\
function Favorites:byRarity(r)\
    local out = \{\}\
    for _, e in ipairs(self:list()) do\
        if e.rarity == r then table.insert(out, e) end\
    end\
    return out\
end\
\
function Favorites:sort(field, asc)\
    local out = self:list()\
    local allowed = \{ name = true, qty = true, value = true, rarity = true \}\
    if not allowed[field] then field = "rarity" end\
    table.sort(out, function(a, b)\
        local av, bv\
        if field == "name" then\
            av, bv = Utils.lower(a.name), Utils.lower(b.name)\
        elseif field == "qty" then\
            av, bv = a.qty, b.qty\
        elseif field == "value" then\
            av, bv = a.unitValue, b.unitValue\
        else\
            av, bv = RARITIES[a.rarity] or 0, RARITIES[b.rarity] or 0\
        end\
        if av == bv then return a.id < b.id end\
        if asc ~= false then return av < bv else return av > bv end\
    end)\
    return out\
end\
\
function Favorites:toTable()\
    local out = \{\}\
    for _, e in ipairs(self.fm:list()) do\
        if e.favorite then table.insert(out, e.id) end\
    end\
    return out\
end\
\
function Favorites:fromTable(ids)\
    if type(ids) ~= "table" then return false, "datos inv\'e1lidos" end\
    for _, e in ipairs(self.fm:list()) do\
        if e.favorite then self.fm:toggleFavorite(e.id) end\
    end\
    for _, id in ipairs(ids) do\
        if self.fm.catalog:get(id) and not self.fm:isFavorite(id) then\
            self.fm:toggleFavorite(id)\
        end\
    end\
    return true\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA then\
    _G.GOIROLA.inventory = Inventory.new(_G.GOIROLA.fruitManager)\
    _G.GOIROLA.favorites = Favorites.new(_G.GOIROLA.fruitManager)\
    print("[GOIROLA] modulos inventory + favorites cargados")\
else\
    warn("[GOIROLA] base no encontrada. pega primero el bloque base.")\
end-- ============================================================\
-- STATISTICS ENGINE\
-- ============================================================\
local Statistics = \{\}\
Statistics.__index = Statistics\
\
function Statistics.new(fruitManager)\
    local self = setmetatable(\{\}, Statistics)\
    self.fm = fruitManager\
    return self\
end\
\
function Statistics:compute()\
    local entries = self.fm:list()\
    local totalUnits = 0\
    local totalValue = 0\
    local unique = 0\
    local favoriteCount = 0\
    local byRarity = \{\}\
    local byCategory = \{\}\
    local maxValue, minValue = nil, nil\
    local mostRepeated = nil\
    local highestValue = nil\
    local lowestValue = nil\
\
    for _, r in ipairs(RARITY_LIST) do\
        byRarity[r] = \{ count = 0, units = 0, value = 0 \}\
    end\
\
    for _, e in ipairs(entries) do\
        totalUnits += e.qty\
        totalValue += e.totalValue\
        if e.qty > 0 then unique += 1 end\
        if e.favorite then favoriteCount += 1 end\
\
        local rb = byRarity[e.rarity]\
        if rb then\
            rb.count += 1\
            rb.units += e.qty\
            rb.value += e.totalValue\
        end\
\
        local cb = byCategory[e.category]\
        if not cb then\
            cb = \{ count = 0, units = 0, value = 0 \}\
            byCategory[e.category] = cb\
        end\
        cb.count += 1\
        cb.units += e.qty\
        cb.value += e.totalValue\
\
        if maxValue == nil or e.unitValue > maxValue then\
            maxValue = e.unitValue\
            highestValue = e\
        end\
        if minValue == nil or e.unitValue < minValue then\
            minValue = e.unitValue\
            lowestValue = e\
        end\
        if mostRepeated == nil or e.qty > mostRepeated.qty then\
            mostRepeated = e\
        end\
    end\
\
    local average = 0\
    if #entries > 0 then\
        average = totalValue / totalUnits\
    end\
\
    return \{\
        totalEntries = #entries,\
        totalUnits = totalUnits,\
        unique = unique,\
        favorites = favoriteCount,\
        totalValue = totalValue,\
        averageValue = average,\
        mostRepeated = mostRepeated,\
        highest = highestValue,\
        lowest = lowestValue,\
        byRarity = byRarity,\
        byCategory = byCategory,\
        computedAt = Utils.now(),\
    \}\
end\
\
function Statistics:format()\
    local s = self:compute()\
    local lines = \{\}\
    table.insert(lines, string.format("Total registros: %d", s.totalEntries))\
    table.insert(lines, string.format("Unidades totales: %d", s.totalUnits))\
    table.insert(lines, string.format("Frutas \'fanicas: %d", s.unique))\
    table.insert(lines, string.format("Favoritas: %d", s.favorites))\
    table.insert(lines, string.format("Valor total estimado: %s", Utils.formatNumber(s.totalValue)))\
    table.insert(lines, string.format("Valor promedio: %s", Utils.formatNumber(s.averageValue)))\
    if s.mostRepeated then\
        table.insert(lines, string.format("M\'e1s repetida: %s x%d", s.mostRepeated.name, s.mostRepeated.qty))\
    end\
    if s.highest then\
        table.insert(lines, string.format("M\'e1s valiosa: %s (%s)", s.highest.name, Utils.formatNumber(s.highest.unitValue)))\
    end\
    if s.lowest then\
        table.insert(lines, string.format("Menos valiosa: %s (%s)", s.lowest.name, Utils.formatNumber(s.lowest.unitValue)))\
    end\
    table.insert(lines, "-- Por rareza --")\
    for _, r in ipairs(RARITY_LIST) do\
        local b = s.byRarity[r]\
        if b then\
            table.insert(lines, string.format("%s: %d frutas, %d unidades, %s", r, b.count, b.units, Utils.formatNumber(b.value)))\
        end\
    end\
    table.insert(lines, "-- Por categor\'eda --")\
    local cats = \{\}\
    for c in pairs(s.byCategory) do table.insert(cats, c) end\
    table.sort(cats)\
    for _, c in ipairs(cats) do\
        local b = s.byCategory[c]\
        table.insert(lines, string.format("%s: %d frutas, %d unidades, %s", c, b.count, b.units, Utils.formatNumber(b.value)))\
    end\
    return table.concat(lines, "\\n")\
end\
\
-- ============================================================\
-- SEARCH ENGINE\
-- ============================================================\
local Search = \{\}\
Search.__index = Search\
\
function Search.new(fruitManager)\
    local self = setmetatable(\{\}, Search)\
    self.fm = fruitManager\
    return self\
end\
\
function Search:byName(term, source)\
    local q = Utils.lower(Utils.trim(term or ""))\
    local pool = source or self.fm:list()\
    if q == "" then return Utils.deepCopy(pool) end\
    local out = \{\}\
    for _, e in ipairs(pool) do\
        local hay = Utils.lower(e.name) .. " " .. Utils.lower(e.id)\
        if string.find(hay, q, 1, true) then\
            table.insert(out, e)\
        end\
    end\
    return out\
end\
\
function Search:byRarity(r, source)\
    local pool = source or self.fm:list()\
    local out = \{\}\
    for _, e in ipairs(pool) do\
        if e.rarity == r then table.insert(out, e) end\
    end\
    return out\
end\
\
function Search:byCategory(c, source)\
    local pool = source or self.fm:list()\
    local out = \{\}\
    for _, e in ipairs(pool) do\
        if e.category == c then table.insert(out, e) end\
    end\
    return out\
end\
\
function Search:byValueRange(lo, hi, source)\
    local pool = source or self.fm:list()\
    local out = \{\}\
    for _, e in ipairs(pool) do\
        if (lo == nil or e.unitValue >= lo) and (hi == nil or e.unitValue <= hi) then\
            table.insert(out, e)\
        end\
    end\
    return out\
end\
\
function Search:favoritesOnly(source)\
    local pool = source or self.fm:list()\
    local out = \{\}\
    for _, e in ipairs(pool) do\
        if e.favorite then table.insert(out, e) end\
    end\
    return out\
end\
\
function Search:apply(spec)\
    spec = spec or \{\}\
    local pool = self.fm:list()\
    if spec.name then pool = self:byName(spec.name, pool) end\
    if spec.rarity then pool = self:byRarity(spec.rarity, pool) end\
    if spec.category then pool = self:byCategory(spec.category, pool) end\
    if spec.minValue ~= nil or spec.maxValue ~= nil then\
        pool = self:byValueRange(spec.minValue, spec.maxValue, pool)\
    end\
    if spec.favoritesOnly then pool = self:favoritesOnly(pool) end\
\
    local field = spec.sortField or "name"\
    local asc = spec.sortAsc ~= false\
    table.sort(pool, function(a, b)\
        local av, bv\
        if field == "name" then\
            av, bv = Utils.lower(a.name), Utils.lower(b.name)\
        elseif field == "qty" then\
            av, bv = a.qty, b.qty\
        elseif field == "value" then\
            av, bv = a.unitValue, b.unitValue\
        elseif field == "total" then\
            av, bv = a.totalValue, b.totalValue\
        elseif field == "rarity" then\
            av, bv = RARITIES[a.rarity] or 0, RARITIES[b.rarity] or 0\
        else\
            av, bv = Utils.lower(a.name), Utils.lower(b.name)\
        end\
        if av == bv then return a.id < b.id end\
        if asc then return av < bv else return av > bv end\
    end)\
    return pool\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA then\
    _G.GOIROLA.statistics = Statistics.new(_G.GOIROLA.fruitManager)\
    _G.GOIROLA.search = Search.new(_G.GOIROLA.fruitManager)\
    print("[GOIROLA] modulos statistics + search cargados")\
else\
    warn("[GOIROLA] base no encontrada. pega primero el bloque base.")\
end-- ============================================================\
-- FRUIT VALUE ANALYZER\
-- ============================================================\
local ValueAnalyzer = \{\}\
ValueAnalyzer.__index = ValueAnalyzer\
\
function ValueAnalyzer.new(fruitManager)\
    local self = setmetatable(\{\}, ValueAnalyzer)\
    self.fm = fruitManager\
    self.snapshots = \{\}  -- id -> last observed value\
    return self\
end\
\
function ValueAnalyzer:unitValue(id)\
    local rec = self.fm.catalog:get(id)\
    if not rec then return nil end\
    return rec.value\
end\
\
function ValueAnalyzer:totalValue(id, qty)\
    local unit = self:unitValue(id)\
    if not unit then return nil end\
    return unit * math.max(0, math.floor(qty or 0))\
end\
\
function ValueAnalyzer:compare(ids)\
    if type(ids) ~= "table" or #ids < 2 then\
        return false, "se necesitan al menos dos ids"\
    end\
    local out = \{\}\
    for _, id in ipairs(ids) do\
        local rec = self.fm.catalog:get(id)\
        if not rec then return false, "fruta desconocida: " .. tostring(id) end\
        table.insert(out, \{\
            id = id,\
            name = rec.name,\
            rarity = rec.rarity,\
            unitValue = rec.value,\
            qty = self.fm:qty(id),\
        \})\
    end\
    table.sort(out, function(a, b) return a.unitValue > b.unitValue end)\
    local diff = out[1].unitValue - out[#out].unitValue\
    local pct = 0\
    if out[#out].unitValue > 0 then\
        pct = (diff / out[#out].unitValue) * 100\
    end\
    return true, \{ items = out, difference = diff, percent = pct \}\
end\
\
function ValueAnalyzer:snapshot()\
    local s = \{\}\
    for _, e in ipairs(self.fm.catalog:all()) do\
        s[e.id] = e.value\
    end\
    self.snapshots = s\
    return true\
end\
\
function ValueAnalyzer:drift()\
    local out = \{\}\
    for id, oldValue in pairs(self.snapshots) do\
        local rec = self.fm.catalog:get(id)\
        if rec and rec.value ~= oldValue then\
            table.insert(out, \{\
                id = id,\
                name = rec.name,\
                from = oldValue,\
                to = rec.value,\
                delta = rec.value - oldValue,\
            \})\
        end\
    end\
    table.sort(out, function(a, b) return math.abs(a.delta) > math.abs(b.delta) end)\
    return out\
end\
\
function ValueAnalyzer:markStale(thresholdSeconds)\
    local t = thresholdSeconds or 60 * 60 * 24 * 7\
    local now = Utils.now()\
    local out = \{\}\
    for _, rec in ipairs(self.fm.catalog:all()) do\
        if now - rec.updatedAt > t then\
            table.insert(out, rec)\
        end\
    end\
    return out\
end\
\
function ValueAnalyzer:setValue(id, value, note)\
    local rec = self.fm.catalog:get(id)\
    if not rec then return false, "fruta desconocida" end\
    local n = tonumber(value)\
    if not n or n < 0 then return false, "valor inv\'e1lido" end\
    local old = rec.value\
    self.fm.catalog:edit(id, \{ value = n, updatedAt = Utils.now() \})\
    table.insert(self.fm.history, \{\
        id = Utils.uuid(),\
        at = Utils.now(),\
        kind = "value",\
        fruitId = id,\
        fruitName = rec.name,\
        before = old,\
        after = n,\
        value = n,\
        note = note or "manual",\
    \})\
    self.fm:emit()\
    return true\
end\
\
-- ============================================================\
-- TRADE CALCULATOR\
-- ============================================================\
local TradeCalculator = \{\}\
TradeCalculator.__index = TradeCalculator\
\
function TradeCalculator.new(fruitManager)\
    local self = setmetatable(\{\}, TradeCalculator)\
    self.fm = fruitManager\
    self.sideA = \{\}\
    self.sideB = \{\}\
    return self\
end\
\
function TradeCalculator:_sideMap(side)\
    if side == "A" then return self.sideA end\
    if side == "B" then return self.sideB end\
    return nil\
end\
\
function TradeCalculator:add(side, id, qty)\
    local map = self:_sideMap(side)\
    if not map then return false, "lado inv\'e1lido" end\
    local rec = self.fm.catalog:get(id)\
    if not rec then return false, "fruta desconocida" end\
    local n = math.max(1, math.floor(tonumber(qty) or 1))\
    map[id] = (map[id] or 0) + n\
    return true\
end\
\
function TradeCalculator:set(side, id, qty)\
    local map = self:_sideMap(side)\
    if not map then return false, "lado inv\'e1lido" end\
    local rec = self.fm.catalog:get(id)\
    if not rec then return false, "fruta desconocida" end\
    local n = math.floor(tonumber(qty) or 0)\
    if n < 0 then return false, "cantidad negativa" end\
    if n == 0 then\
        map[id] = nil\
    else\
        map[id] = n\
    end\
    return true\
end\
\
function TradeCalculator:remove(side, id)\
    local map = self:_sideMap(side)\
    if not map then return false, "lado inv\'e1lido" end\
    map[id] = nil\
    return true\
end\
\
function TradeCalculator:clearSide(side)\
    local map = self:_sideMap(side)\
    if not map then return false, "lado inv\'e1lido" end\
    for k in pairs(map) do map[k] = nil end\
    return true\
end\
\
function TradeCalculator:clear()\
    self:clearSide("A")\
    self:clearSide("B")\
    return true\
end\
\
function TradeCalculator:_sideSummary(map)\
    local items = \{\}\
    local total = 0\
    for id, qty in pairs(map) do\
        local rec = self.fm.catalog:get(id)\
        if rec then\
            local sub = rec.value * qty\
            total += sub\
            table.insert(items, \{\
                id = id,\
                name = rec.name,\
                rarity = rec.rarity,\
                qty = qty,\
                unitValue = rec.value,\
                subtotal = sub,\
            \})\
        end\
    end\
    table.sort(items, function(a, b) return a.subtotal > b.subtotal end)\
    return items, total\
end\
\
function TradeCalculator:evaluate()\
    local itemsA, totalA = self:_sideSummary(self.sideA)\
    local itemsB, totalB = self:_sideSummary(self.sideB)\
    local diff = totalA - totalB\
    local maxSide = math.max(totalA, totalB)\
    local percent = 0\
    if maxSide > 0 then\
        percent = (math.abs(diff) / maxSide) * 100\
    end\
    local verdict\
    if diff > 0 then\
        verdict = "lado A entrega m\'e1s valor"\
    elseif diff < 0 then\
        verdict = "lado B entrega m\'e1s valor"\
    else\
        verdict = "intercambio equilibrado"\
    end\
    return \{\
        sideA = \{ items = itemsA, total = totalA \},\
        sideB = \{ items = itemsB, total = totalB \},\
        difference = diff,\
        percent = percent,\
        verdict = verdict,\
        computedAt = Utils.now(),\
    \}\
end\
\
function TradeCalculator:format()\
    local r = self:evaluate()\
    local lines = \{\}\
    table.insert(lines, "== LADO A ==")\
    for _, it in ipairs(r.sideA.items) do\
        table.insert(lines, string.format("  %s x%d = %s", it.name, it.qty, Utils.formatNumber(it.subtotal)))\
    end\
    table.insert(lines, string.format("Total A: %s", Utils.formatNumber(r.sideA.total)))\
    table.insert(lines, "== LADO B ==")\
    for _, it in ipairs(r.sideB.items) do\
        table.insert(lines, string.format("  %s x%d = %s", it.name, it.qty, Utils.formatNumber(it.subtotal)))\
    end\
    table.insert(lines, string.format("Total B: %s", Utils.formatNumber(r.sideB.total)))\
    table.insert(lines, string.format("Diferencia: %s", Utils.formatNumber(math.abs(r.difference))))\
    table.insert(lines, string.format("Porcentaje: %.2f%%", r.percent))\
    table.insert(lines, "Resultado: " .. r.verdict)\
    return table.concat(lines, "\\n")\
end\
\
function TradeCalculator:export()\
    return \{\
        sideA = Utils.deepCopy(self.sideA),\
        sideB = Utils.deepCopy(self.sideB),\
        result = self:evaluate(),\
    \}\
end\
\
function TradeCalculator:import(data)\
    if type(data) ~= "table" then return false, "datos inv\'e1lidos" end\
    self.sideA = \{\}\
    self.sideB = \{\}\
    if type(data.sideA) == "table" then\
        for id, qty in pairs(data.sideA) do\
            if self.fm.catalog:get(id) and tonumber(qty) then\
                self.sideA[id] = math.max(0, math.floor(qty))\
            end\
        end\
    end\
    if type(data.sideB) == "table" then\
        for id, qty in pairs(data.sideB) do\
            if self.fm.catalog:get(id) and tonumber(qty) then\
                self.sideB[id] = math.max(0, math.floor(qty))\
            end\
        end\
    end\
    return true\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA then\
    _G.GOIROLA.valueAnalyzer = ValueAnalyzer.new(_G.GOIROLA.fruitManager)\
    _G.GOIROLA.trade = TradeCalculator.new(_G.GOIROLA.fruitManager)\
    print("[GOIROLA] modulos value + trade cargados")\
else\
    warn("[GOIROLA] base no encontrada. pega primero el bloque base.")\
end-- ============================================================\
-- HISTORY MANAGER\
-- ============================================================\
local History = \{\}\
History.__index = History\
\
function History.new(fruitManager)\
    local self = setmetatable(\{\}, History)\
    self.fm = fruitManager\
    return self\
end\
\
function History:all()\
    local out = \{\}\
    for _, h in ipairs(self.fm.history) do\
        table.insert(out, h)\
    end\
    return out\
end\
\
function History:recent(n)\
    local out = \{\}\
    local total = #self.fm.history\
    local start = math.max(1, total - (n or 20) + 1)\
    for i = total, start, -1 do\
        table.insert(out, self.fm.history[i])\
    end\
    return out\
end\
\
function History:byKind(kind)\
    local out = \{\}\
    for _, h in ipairs(self.fm.history) do\
        if h.kind == kind then table.insert(out, h) end\
    end\
    return out\
end\
\
function History:byFruit(id)\
    local out = \{\}\
    for _, h in ipairs(self.fm.history) do\
        if h.fruitId == id then table.insert(out, h) end\
    end\
    return out\
end\
\
function History:byDateRange(fromTs, toTs)\
    local out = \{\}\
    for _, h in ipairs(self.fm.history) do\
        if h.at >= fromTs and h.at <= toTs then\
            table.insert(out, h)\
        end\
    end\
    return out\
end\
\
function History:search(term)\
    local q = Utils.lower(Utils.trim(term or ""))\
    if q == "" then return self:all() end\
    local out = \{\}\
    for _, h in ipairs(self.fm.history) do\
        local hay = Utils.lower(h.fruitName or "") .. " " .. Utils.lower(h.note or "") .. " " .. Utils.lower(h.kind or "")\
        if string.find(hay, q, 1, true) then\
            table.insert(out, h)\
        end\
    end\
    return out\
end\
\
function History:removeById(id)\
    for i, h in ipairs(self.fm.history) do\
        if h.id == id then\
            table.remove(self.fm.history, i)\
            return true\
        end\
    end\
    return false\
end\
\
function History:clear()\
    self.fm.history = \{\}\
    return true\
end\
\
function History:format(list)\
    local items = list or self:all()\
    local lines = \{\}\
    for _, h in ipairs(items) do\
        local ts = os.date("%Y-%m-%d %H:%M", h.at)\
        table.insert(lines, string.format("[%s] %s %s %s->%s (%s)",\
            ts, h.kind, h.fruitName or h.fruitId, tostring(h.before), tostring(h.after), h.note or ""))\
    end\
    return table.concat(lines, "\\n")\
end\
\
function History:toTable()\
    return Utils.deepCopy(self.fm.history)\
end\
\
function History:fromTable(data)\
    if type(data) ~= "table" then return false, "datos inv\'e1lidos" end\
    self.fm.history = \{\}\
    for _, h in ipairs(data) do\
        if type(h) == "table" and h.id and h.at and h.kind then\
            table.insert(self.fm.history, \{\
                id = h.id,\
                at = tonumber(h.at) or Utils.now(),\
                kind = h.kind,\
                fruitId = h.fruitId or "",\
                fruitName = h.fruitName or "",\
                before = tonumber(h.before) or 0,\
                after = tonumber(h.after) or 0,\
                value = tonumber(h.value) or 0,\
                note = h.note or "",\
            \})\
        end\
    end\
    if #self.fm.history > CONFIG.maxHistory then\
        local trimmed = \{\}\
        local start = #self.fm.history - CONFIG.maxHistory + 1\
        for i = start, #self.fm.history do\
            table.insert(trimmed, self.fm.history[i])\
        end\
        self.fm.history = trimmed\
    end\
    return true\
end\
\
-- ============================================================\
-- DATA MANAGER\
-- ============================================================\
local DataManager = \{\}\
DataManager.__index = DataManager\
\
function DataManager.new(app)\
    local self = setmetatable(\{\}, DataManager)\
    self.app = app\
    self.store = nil\
    self.loaded = false\
    self.lastSave = 0\
    self.autoSaveInterval = 60\
    self.lastError = nil\
    return self\
end\
\
function DataManager:_getStore()\
    if self.store then return self.store end\
    local ok, store = pcall(function()\
        return DataStoreService:GetDataStore(CONFIG.storeName)\
    end)\
    if ok and store then\
        self.store = store\
        return store\
    end\
    self.lastError = "store no disponible"\
    return nil\
end\
\
function DataManager:serialize()\
    local app = self.app\
    local payload = \{\
        version = CONFIG.version,\
        savedAt = Utils.now(),\
        inventory = app.inventory and app.inventory:toTable() or \{\},\
        favorites = app.favorites and app.favorites:toTable() or \{\},\
        history = app.history and app.history:toTable() or \{\},\
        config = app.settings and app.settings:toTable() or \{\},\
        catalog = \{\},\
    \}\
    if app.catalog then\
        for _, rec in ipairs(app.catalog:all()) do\
            table.insert(payload.catalog, \{\
                id = rec.id,\
                value = rec.value,\
                price = rec.price,\
                available = rec.available,\
                updatedAt = rec.updatedAt,\
            \})\
        end\
    end\
    return payload\
end\
\
function DataManager:deserialize(payload)\
    if type(payload) ~= "table" then return false, "payload inv\'e1lido" end\
    local app = self.app\
    if payload.catalog and app.catalog then\
        for _, row in ipairs(payload.catalog) do\
            local rec = app.catalog:get(row.id)\
            if rec then\
                rec.value = tonumber(row.value) or rec.value\
                rec.price = tonumber(row.price) or rec.price\
                rec.available = row.available ~= false\
                rec.updatedAt = tonumber(row.updatedAt) or rec.updatedAt\
            end\
        end\
    end\
    if payload.inventory and app.inventory then\
        app.inventory:fromTable(payload.inventory)\
    end\
    if payload.favorites and app.favorites then\
        app.favorites:fromTable(payload.favorites)\
    end\
    if payload.history and app.history then\
        app.history:fromTable(payload.history)\
    end\
    if payload.config and app.settings then\
        app.settings:fromTable(payload.config)\
    end\
    return true\
end\
\
function DataManager:_key()\
    return CONFIG.storageKey .. "_" .. tostring(player.UserId)\
end\
\
function DataManager:save()\
    local payload = self:serialize()\
    local ok, json = pcall(function()\
        return HttpService:JSONEncode(payload)\
    end)\
    if not ok then\
        self.lastError = "encode fall\'f3"\
        return false, self.lastError\
    end\
\
    -- localStorage local (persiste en este cliente)\
    pcall(function()\
        local ls = game:GetService("ReplicatedStorage")\
        -- no-op; persistencia real v\'eda DataStore abajo\
    end)\
\
    local store = self:_getStore()\
    if store then\
        local rok, rerr = pcall(function()\
            store:SetAsync(self:_key(), json)\
        end)\
        if rok then\
            self.lastSave = Utils.now()\
            self.lastError = nil\
            return true\
        end\
        self.lastError = tostring(rerr)\
    end\
\
    -- fallback: guardar en un StringValue local del jugador\
    local okFallback = pcall(function()\
        local pg = player:FindFirstChild("PlayerGui")\
        local holder = pg and pg:FindFirstChild("GoirolaSave")\
        if not holder then\
            holder = Instance.new("StringValue")\
            holder.Name = "GoirolaSave"\
            holder.Parent = pg or player\
        end\
        holder.Value = json\
    end)\
    if okFallback then\
        self.lastSave = Utils.now()\
        return true\
    end\
    return false, self.lastError or "save fall\'f3"\
end\
\
function DataManager:load()\
    local store = self:_getStore()\
    local payload\
    if store then\
        local ok, data = pcall(function()\
            return store:GetAsync(self:_key())\
        end)\
        if ok and type(data) == "string" and data ~= "" then\
            local dok, decoded = pcall(function()\
                return HttpService:JSONDecode(data)\
            end)\
            if dok then payload = decoded end\
        end\
    end\
\
    if not payload then\
        pcall(function()\
            local holder = player:FindFirstChild("GoirolaSave")\
            if holder and holder.Value ~= "" then\
                local dok, decoded = pcall(function()\
                    return HttpService:JSONDecode(holder.Value)\
                end)\
                if dok then payload = decoded end\
            end\
        end)\
    end\
\
    if not payload then\
        self.loaded = true\
        return true\
    end\
\
    local okDes = self:deserialize(payload)\
    self.loaded = okDes\
    return okDes\
end\
\
function DataManager:export(format)\
    local payload = self:serialize()\
    if format == "table" then\
        return Utils.deepCopy(payload)\
    end\
    local ok, json = pcall(function()\
        return HttpService:JSONEncode(payload)\
    end)\
    if not ok then return nil, "encode fall\'f3" end\
    return json\
end\
\
function DataManager:import(raw)\
    local payload\
    if type(raw) == "table" then\
        payload = raw\
    elseif type(raw) == "string" then\
        local ok, decoded = pcall(function()\
            return HttpService:JSONDecode(raw)\
        end)\
        if not ok then return false, "json inv\'e1lido" end\
        payload = decoded\
    else\
        return false, "tipo inv\'e1lido"\
    end\
    return self:deserialize(payload)\
end\
\
function DataManager:startAutoSave()\
    task.spawn(function()\
        while true do\
            task.wait(self.autoSaveInterval)\
            pcall(function() self:save() end)\
        end\
    end)\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA then\
    _G.GOIROLA.history = History.new(_G.GOIROLA.fruitManager)\
    _G.GOIROLA.data = DataManager.new(_G.GOIROLA)\
    _G.GOIROLA.data:load()\
    _G.GOIROLA.data:startAutoSave()\
    print("[GOIROLA] modulos history + data cargados")\
else\
    warn("[GOIROLA] base no encontrada. pega primero el bloque base.")\
end-- ============================================================\
-- SETTINGS MANAGER\
-- ============================================================\
local Settings = \{\}\
Settings.__index = Settings\
\
local DEFAULTS = \{\
    language = "es",\
    theme = "dark",\
    transparency = 0.05,\
    uiScale = 1.0,\
    notifications = true,\
    defaultSort = "name",\
    defaultSortAsc = true,\
    currency = "USD",\
    inventoryOrder = "name",\
    exportFormat = "json",\
\}\
\
function Settings.new()\
    local self = setmetatable(\{\}, Settings)\
    self.values = Utils.deepCopy(DEFAULTS)\
    self.listeners = \{\}\
    return self\
end\
\
function Settings:get(key)\
    return self.values[key]\
end\
\
function Settings:set(key, value)\
    if DEFAULTS[key] == nil then\
        return false, "clave desconocida"\
    end\
    local t = type(DEFAULTS[key])\
    if type(value) ~= t then\
        return false, "tipo incorrecto"\
    end\
    if t == "number" then\
        if key == "transparency" then\
            value = Utils.clamp(value, 0, 0.95)\
        elseif key == "uiScale" then\
            value = Utils.clamp(value, 0.75, 1.5)\
        end\
    end\
    self.values[key] = value\
    for _, fn in ipairs(self.listeners) do pcall(fn, key, value) end\
    return true\
end\
\
function Settings:subscribe(fn)\
    table.insert(self.listeners, fn)\
    return function()\
        for i, v in ipairs(self.listeners) do\
            if v == fn then table.remove(self.listeners, i); break end\
        end\
    end\
end\
\
function Settings:toTable()\
    return Utils.deepCopy(self.values)\
end\
\
function Settings:fromTable(data)\
    if type(data) ~= "table" then return false, "datos inv\'e1lidos" end\
    for k, v in pairs(data) do\
        if DEFAULTS[k] ~= nil and type(v) == type(DEFAULTS[k]) then\
            self.values[k] = v\
        end\
    end\
    return true\
end\
\
function Settings:reset()\
    self.values = Utils.deepCopy(DEFAULTS)\
    for _, fn in ipairs(self.listeners) do pcall(fn, "reset", nil) end\
    return true\
end\
\
-- ============================================================\
-- UI CORE\
-- ============================================================\
local UI = \{\}\
UI.__index = UI\
\
local function make(className, props, children)\
    local inst = Instance.new(className)\
    for k, v in pairs(props or \{\}) do\
        if k ~= "Parent" then\
            inst[k] = v\
        end\
    end\
    if children then\
        for _, child in ipairs(children) do\
            child.Parent = inst\
        end\
    end\
    if props and props.Parent then\
        inst.Parent = props.Parent\
    end\
    return inst\
end\
\
local function corner(parent, radius)\
    make("UICorner", \{ CornerRadius = UDim.new(0, radius or 8), Parent = parent \})\
    return parent\
end\
\
local function stroke(parent, color, thickness)\
    make("UIStroke", \{ Color = color or CONFIG.ui.accent, Thickness = thickness or 1, Parent = parent \})\
    return parent\
end\
\
local function padding(parent, p)\
    make("UIPadding", \{\
        PaddingTop = UDim.new(0, p),\
        PaddingBottom = UDim.new(0, p),\
        PaddingLeft = UDim.new(0, p),\
        PaddingRight = UDim.new(0, p),\
        Parent = parent,\
    \})\
    return parent\
end\
\
local function label(parent, text, size, color, font)\
    return make("TextLabel", \{\
        Text = text,\
        BackgroundTransparency = 1,\
        Size = size or UDim2.new(1, 0, 1, 0),\
        Font = font or CONFIG.ui.font,\
        TextColor3 = color or CONFIG.ui.text,\
        TextSize = 14,\
        TextXAlignment = Enum.TextXAlignment.Left,\
        Parent = parent,\
    \})\
end\
\
function UI.new(app)\
    local self = setmetatable(\{\}, UI)\
    self.app = app\
    self.tabs = \{\}\
    self.screens = \{\}\
    self.activeTab = nil\
    self.notifications = \{\}\
    return self\
end\
\
function UI:buildRoot()\
    local pg = player:WaitForChild("PlayerGui")\
    local existing = pg:FindFirstChild("GoirolaRoot")\
    if existing then existing:Destroy() end\
\
    local screen = make("ScreenGui", \{\
        Name = "GoirolaRoot",\
        ResetOnSpawn = false,\
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,\
        IgnoreGuiInset = true,\
        Parent = pg,\
    \})\
    self.root = screen\
\
    local panel = make("Frame", \{\
        Name = "Panel",\
        Size = UDim2.new(0, 720, 0, 460),\
        Position = UDim2.new(0.5, -360, 0.5, -230),\
        BackgroundColor3 = CONFIG.ui.primary,\
        BackgroundTransparency = self.app.settings:get("transparency") or 0.05,\
        BorderSizePixel = 0,\
        Parent = screen,\
    \})\
    corner(panel, 12)\
    stroke(panel, CONFIG.ui.accent, 1)\
    self.panel = panel\
\
    local topbar = make("Frame", \{\
        Name = "Topbar",\
        Size = UDim2.new(1, 0, 0, 48),\
        BackgroundColor3 = CONFIG.ui.surface,\
        BorderSizePixel = 0,\
        Parent = panel,\
    \})\
    corner(topbar, 12)\
    self.topbar = topbar\
\
    label(topbar, "GOIROLA", UDim2.new(0, 200, 1, 0), CONFIG.ui.accent).Position = UDim2.new(0, 16, 0, 0)\
    label(topbar, "Blox Fruits Toolkit v" .. CONFIG.version, UDim2.new(0, 260, 1, 0), CONFIG.ui.muted).Position = UDim2.new(0, 160, 0, 0)\
\
    local close = make("TextButton", \{\
        Name = "Close",\
        Size = UDim2.new(0, 32, 0, 32),\
        Position = UDim2.new(1, -40, 0, 8),\
        BackgroundColor3 = CONFIG.ui.danger,\
        Text = "X",\
        TextColor3 = CONFIG.ui.text,\
        Font = CONFIG.ui.font,\
        TextSize = 14,\
        BorderSizePixel = 0,\
        Parent = topbar,\
    \})\
    corner(close, 8)\
    close.MouseButton1Click:Connect(function()\
        panel.Visible = false\
    end)\
\
    local tabBar = make("Frame", \{\
        Name = "TabBar",\
        Size = UDim2.new(0, 160, 1, -56),\
        Position = UDim2.new(0, 8, 0, 52),\
        BackgroundColor3 = CONFIG.ui.surface,\
        BorderSizePixel = 0,\
        Parent = panel,\
    \})\
    corner(tabBar, 10)\
    self.tabBar = tabBar\
\
    local content = make("Frame", \{\
        Name = "Content",\
        Size = UDim2.new(1, -184, 1, -64),\
        Position = UDim2.new(0, 176, 0, 56),\
        BackgroundColor3 = CONFIG.ui.surface,\
        BorderSizePixel = 0,\
        Parent = panel,\
    \})\
    corner(content, 10)\
    self.content = content\
\
    local list = make("UIListLayout", \{\
        Padding = UDim.new(0, 8),\
        SortOrder = Enum.SortOrder.LayoutOrder,\
        Parent = tabBar,\
    \})\
    list.HorizontalAlignment = Enum.HorizontalAlignment.Center\
    padding(tabBar, 8)\
\
    self:open("Dashboard")\
    return self\
end\
\
local TAB_ORDER = \{\
    "Dashboard", "Fruits", "Inventory", "Favorites",\
    "Values", "Trade Calculator", "Statistics", "History", "Settings",\
\}\
\
function UI:buildTabs()\
    for i, name in ipairs(TAB_ORDER) do\
        local btn = make("TextButton", \{\
            Name = "Tab_" .. name,\
            Size = UDim2.new(1, -8, 0, 32),\
            BackgroundColor3 = CONFIG.ui.primary,\
            Text = name,\
            TextColor3 = CONFIG.ui.text,\
            Font = CONFIG.ui.font,\
            TextSize = 13,\
            TextXAlignment = Enum.TextXAlignment.Left,\
            LayoutOrder = i,\
            BorderSizePixel = 0,\
            Parent = self.tabBar,\
        \})\
        corner(btn, 6)\
        make("UIPadding", \{\
            PaddingLeft = UDim.new(0, 10),\
            Parent = btn,\
        \})\
        btn.MouseButton1Click:Connect(function()\
            self:open(name)\
        end)\
        self.tabs[name] = btn\
    end\
end\
\
function UI:setActiveTab(name)\
    for n, btn in pairs(self.tabs) do\
        if n == name then\
            btn.BackgroundColor3 = CONFIG.ui.accent\
            btn.TextColor3 = CONFIG.ui.primary\
        else\
            btn.BackgroundColor3 = CONFIG.ui.primary\
            btn.TextColor3 = CONFIG.ui.text\
        end\
    end\
    self.activeTab = name\
end\
\
function UI:clearContent()\
    for _, c in ipairs(self.content:GetChildren()) do\
        if c:IsA("GuiObject") then c:Destroy() end\
    end\
end\
\
function UI:open(name)\
    self:setActiveTab(name)\
    self:clearContent()\
    local builder = self.screens[name]\
    if builder then\
        builder(self.content)\
    else\
        label(self.content, "[" .. name .. "] a\'fan no conectado.", UDim2.new(1, -20, 0, 24), CONFIG.ui.muted).Position = UDim2.new(0, 10, 0, 10)\
    end\
end\
\
function UI:register(name, builder)\
    self.screens[name] = builder\
end\
\
function UI:notify(text, kind)\
    local pg = player:WaitForChild("PlayerGui")\
    local holder = pg:FindFirstChild("GoirolaNotify")\
    if not holder then\
        holder = make("ScreenGui", \{\
            Name = "GoirolaNotify",\
            ResetOnSpawn = false,\
            Parent = pg,\
        \})\
    end\
    local color = kind == "error" and CONFIG.ui.danger or (kind == "ok" and CONFIG.ui.ok or CONFIG.ui.accent)\
    local card = make("Frame", \{\
        Size = UDim2.new(0, 260, 0, 44),\
        Position = UDim2.new(1, -280, 0, 16 + (#holder:GetChildren() * 52)),\
        BackgroundColor3 = CONFIG.ui.surface,\
        BorderSizePixel = 0,\
        Parent = holder,\
    \})\
    corner(card, 8)\
    stroke(card, color, 1)\
    label(card, text, UDim2.new(1, -16, 1, 0), CONFIG.ui.text).Position = UDim2.new(0, 10, 0, 0)\
    task.delay(3, function()\
        if card and card.Parent then card:Destroy() end\
    end)\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA then\
    _G.GOIROLA.settings = Settings.new()\
    _G.GOIROLA.ui = UI.new(_G.GOIROLA)\
    _G.GOIROLA.ui:buildRoot()\
    _G.GOIROLA.ui:buildTabs()\
    print("[GOIROLA] modulos settings + ui core cargados")\
else\
    warn("[GOIROLA] base no encontrada. pega primero el bloque base.")\
end-- ============================================================\
-- SCREENS \'97 BATCH 1\
-- ============================================================\
local Screens = \{\}\
Screens.__index = Screens\
\
local function make(className, props, children)\
    local inst = Instance.new(className)\
    for k, v in pairs(props or \{\}) do\
        if k ~= "Parent" then inst[k] = v end\
    end\
    if children then\
        for _, child in ipairs(children) do child.Parent = inst end\
    end\
    if props and props.Parent then inst.Parent = props.Parent end\
    return inst\
end\
\
local function corner(parent, radius)\
    make("UICorner", \{ CornerRadius = UDim.new(0, radius or 8), Parent = parent \})\
    return parent\
end\
\
local function label(parent, text, size, color, pos)\
    local l = make("TextLabel", \{\
        Text = text,\
        BackgroundTransparency = 1,\
        Size = size or UDim2.new(1, -20, 0, 20),\
        Position = pos or UDim2.new(0, 10, 0, 8),\
        Font = CONFIG.ui.font,\
        TextColor3 = color or CONFIG.ui.text,\
        TextSize = 14,\
        TextXAlignment = Enum.TextXAlignment.Left,\
        Parent = parent,\
    \})\
    return l\
end\
\
local function button(parent, text, size, pos, color)\
    local b = make("TextButton", \{\
        Text = text,\
        Size = size,\
        Position = pos,\
        BackgroundColor3 = color or CONFIG.ui.accent,\
        TextColor3 = CONFIG.ui.primary,\
        Font = CONFIG.ui.font,\
        TextSize = 13,\
        BorderSizePixel = 0,\
        Parent = parent,\
    \})\
    corner(b, 6)\
    return b\
end\
\
local function textbox(parent, placeholder, size, pos)\
    local box = make("TextBox", \{\
        Text = "",\
        PlaceholderText = placeholder,\
        PlaceholderColor3 = CONFIG.ui.muted,\
        Size = size,\
        Position = pos,\
        BackgroundColor3 = CONFIG.ui.primary,\
        TextColor3 = CONFIG.ui.text,\
        Font = CONFIG.ui.font,\
        TextSize = 13,\
        ClearTextOnFocus = false,\
        BorderSizePixel = 0,\
        TextXAlignment = Enum.TextXAlignment.Left,\
        Parent = parent,\
    \})\
    corner(box, 6)\
    make("UIPadding", \{ PaddingLeft = UDim.new(0, 8), Parent = box \})\
    return box\
end\
\
local function scrollList(parent)\
    local scroll = make("ScrollingFrame", \{\
        Size = UDim2.new(1, -20, 1, -100),\
        Position = UDim2.new(0, 10, 0, 90),\
        BackgroundTransparency = 1,\
        BorderSizePixel = 0,\
        ScrollBarThickness = 4,\
        ScrollBarImageColor3 = CONFIG.ui.muted,\
        CanvasSize = UDim2.new(0, 0, 0, 0),\
        Parent = parent,\
    \})\
    local layout = make("UIListLayout", \{\
        Padding = UDim.new(0, 6),\
        SortOrder = Enum.SortOrder.LayoutOrder,\
        Parent = scroll,\
    \})\
    local function autosize()\
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)\
    end\
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(autosize)\
    return scroll\
end\
\
function Screens.new(app)\
    local self = setmetatable(\{\}, Screens)\
    self.app = app\
    return self\
end\
\
function Screens:dashboard(parent)\
    local app = self.app\
    local stats = app.statistics:compute()\
    label(parent, "Dashboard", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
\
    local cards = \{\
        \{ "Registros", tostring(stats.totalEntries) \},\
        \{ "Unidades", tostring(stats.totalUnits) \},\
        \{ "\'danicas", tostring(stats.unique) \},\
        \{ "Favoritas", tostring(stats.favorites) \},\
        \{ "Valor total", Utils.formatNumber(stats.totalValue) \},\
        \{ "Promedio", Utils.formatNumber(stats.averageValue) \},\
    \}\
    for i, c in ipairs(cards) do\
        local x = ((i - 1) % 3) * 220\
        local y = math.floor((i - 1) / 3) * 80\
        local card = make("Frame", \{\
            Size = UDim2.new(0, 210, 0, 70),\
            Position = UDim2.new(0, 10 + x, 0, 40 + y),\
            BackgroundColor3 = CONFIG.ui.primary,\
            BorderSizePixel = 0,\
            Parent = parent,\
        \})\
        corner(card, 10)\
        label(card, c[1], UDim2.new(1, -20, 0, 18), CONFIG.ui.muted, UDim2.new(0, 10, 0, 8))\
        label(card, c[2], UDim2.new(1, -20, 0, 28), CONFIG.ui.text, UDim2.new(0, 10, 0, 28)).TextSize = 20\
    end\
\
    local recentLabel = label(parent, "Historial reciente", UDim2.new(1, -20, 0, 20), CONFIG.ui.muted, UDim2.new(0, 10, 0, 210))\
    recentLabel.TextSize = 12\
    local list = scrollList(parent)\
    list.Size = UDim2.new(1, -20, 1, -280)\
    list.Position = UDim2.new(0, 10, 0, 236)\
    for i, h in ipairs(app.history:recent(6)) do\
        local row = make("Frame", \{\
            Size = UDim2.new(1, -8, 0, 28),\
            BackgroundColor3 = CONFIG.ui.primary,\
            BorderSizePixel = 0,\
            LayoutOrder = i,\
            Parent = list,\
        \})\
        corner(row, 6)\
        local ts = os.date("%H:%M", h.at)\
        label(row, string.format("%s  %s  %s  %s->%s", ts, h.kind, h.fruitName, tostring(h.before), tostring(h.after)),\
            UDim2.new(1, -16, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0)).TextSize = 12\
    end\
end\
\
function Screens:fruits(parent)\
    local app = self.app\
    label(parent, "Fruits \'97 Cat\'e1logo", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
    local search = textbox(parent, "Buscar fruta...", UDim2.new(0, 260, 0, 30), UDim2.new(0, 10, 0, 38))\
    local addBox = textbox(parent, "id", UDim2.new(0, 120, 0, 30), UDim2.new(0, 280, 0, 38))\
    local addQty = textbox(parent, "qty", UDim2.new(0, 60, 0, 30), UDim2.new(0, 406, 0, 38))\
    local addBtn = button(parent, "A\'f1adir", UDim2.new(0, 100, 0, 30), UDim2.new(0, 474, 0, 38))\
    local list = scrollList(parent)\
\
    local function render()\
        for _, c in ipairs(list:GetChildren()) do\
            if c:IsA("GuiObject") then c:Destroy() end\
        end\
        local term = Utils.lower(search.Text)\
        local items = \{\}\
        for _, rec in ipairs(app.catalog:all()) do\
            local hay = Utils.lower(rec.name) .. " " .. Utils.lower(rec.id)\
            if term == "" or string.find(hay, term, 1, true) then\
                table.insert(items, rec)\
            end\
        end\
        table.sort(items, function(a, b) return a.name < b.name end)\
        for i, rec in ipairs(items) do\
            local row = make("Frame", \{\
                Size = UDim2.new(1, -8, 0, 34),\
                BackgroundColor3 = CONFIG.ui.primary,\
                BorderSizePixel = 0,\
                LayoutOrder = i,\
                Parent = list,\
            \})\
            corner(row, 6)\
            label(row, rec.name, UDim2.new(0, 140, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0))\
            label(row, rec.rarity, UDim2.new(0, 100, 1, 0), CONFIG.ui.muted, UDim2.new(0, 150, 0, 0))\
            label(row, Utils.formatNumber(rec.value), UDim2.new(0, 90, 1, 0), CONFIG.ui.accent, UDim2.new(0, 250, 0, 0))\
            label(row, "tienes: " .. tostring(app.fruitManager:qty(rec.id)), UDim2.new(0, 120, 1, 0), CONFIG.ui.muted, UDim2.new(0, 340, 0, 0))\
            local fav = button(row, app.fruitManager:isFavorite(rec.id) and "\uc0\u9733 " or "\u9734 ", UDim2.new(0, 30, 0, 26), UDim2.new(1, -40, 0, 4),\
                app.fruitManager:isFavorite(rec.id) and CONFIG.ui.ok or CONFIG.ui.surface)\
            fav.MouseButton1Click:Connect(function()\
                app.fruitManager:toggleFavorite(rec.id)\
                render()\
            end)\
        end\
    end\
\
    search:GetPropertyChangedSignal("Text"):Connect(render)\
    addBtn.MouseButton1Click:Connect(function()\
        local id = Utils.lower(Utils.trim(addBox.Text))\
        local qty = tonumber(addQty.Text) or 1\
        local ok, err = app.fruitManager:add(id, qty)\
        if ok then\
            app.ui:notify("a\'f1adido: " .. id, "ok")\
        else\
            app.ui:notify("fall\'f3: " .. tostring(err), "error")\
        end\
        addBox.Text = ""\
        addQty.Text = ""\
        render()\
    end)\
    render()\
end\
\
function Screens:inventory(parent)\
    local app = self.app\
    label(parent, "Inventory", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
    local search = textbox(parent, "Buscar...", UDim2.new(0, 200, 0, 30), UDim2.new(0, 10, 0, 38))\
    local sortBtn = button(parent, "Orden: nombre", UDim2.new(0, 150, 0, 30), UDim2.new(0, 216, 0, 38), CONFIG.ui.surface)\
    sortBtn.TextColor3 = CONFIG.ui.text\
    local onlyFav = button(parent, "Solo favoritos", UDim2.new(0, 140, 0, 30), UDim2.new(0, 372, 0, 38), CONFIG.ui.surface)\
    onlyFav.TextColor3 = CONFIG.ui.text\
\
    local scroll = scrollList(parent)\
    local fields = \{ "name", "qty", "value", "total", "rarity" \}\
    local fieldIndex = 1\
\
    local function apply()\
        app.inventory:setQuery(search.Text)\
        app.inventory:setSort(fields[fieldIndex], true)\
        app.inventory:setOnlyFavorites(app.inventory.onlyFavorites)\
        sortBtn.Text = "Orden: " .. fields[fieldIndex]\
    end\
\
    local function render()\
        apply()\
        for _, c in ipairs(scroll:GetChildren()) do\
            if c:IsA("GuiObject") then c:Destroy() end\
        end\
        local rows = app.inventory:results()\
        if #rows == 0 then\
            label(scroll, "vac\'edo \'97 a\'f1ade frutas desde Fruits", UDim2.new(1, -8, 0, 30), CONFIG.ui.muted, UDim2.new(0, 8, 0, 8))\
            return\
        end\
        for i, e in ipairs(rows) do\
            local row = make("Frame", \{\
                Size = UDim2.new(1, -8, 0, 36),\
                BackgroundColor3 = CONFIG.ui.primary,\
                BorderSizePixel = 0,\
                LayoutOrder = i,\
                Parent = scroll,\
            \})\
            corner(row, 6)\
            label(row, e.name, UDim2.new(0, 130, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0))\
            label(row, e.rarity, UDim2.new(0, 90, 1, 0), CONFIG.ui.muted, UDim2.new(0, 140, 0, 0))\
            label(row, "x" .. tostring(e.qty), UDim2.new(0, 40, 1, 0), CONFIG.ui.accent, UDim2.new(0, 230, 0, 0))\
            label(row, Utils.formatNumber(e.totalValue), UDim2.new(0, 110, 1, 0), CONFIG.ui.accent, UDim2.new(0, 280, 0, 0))\
            local minus = button(row, "-", UDim2.new(0, 28, 0, 26), UDim2.new(1, -140, 0, 5), CONFIG.ui.surface)\
            minus.TextColor3 = CONFIG.ui.text\
            minus.MouseButton1Click:Connect(function()\
                app.fruitManager:setQty(e.id, math.max(0, e.qty - 1))\
                render()\
            end)\
            local plus = button(row, "+", UDim2.new(0, 28, 0, 26), UDim2.new(1, -106, 0, 5), CONFIG.ui.surface)\
            plus.TextColor3 = CONFIG.ui.text\
            plus.MouseButton1Click:Connect(function()\
                app.fruitManager:setQty(e.id, e.qty + 1)\
                render()\
            end)\
            local del = button(row, "x", UDim2.new(0, 28, 0, 26), UDim2.new(1, -72, 0, 5), CONFIG.ui.danger)\
            del.MouseButton1Click:Connect(function()\
                app.fruitManager:remove(e.id)\
                render()\
            end)\
        end\
    end\
\
    search:GetPropertyChangedSignal("Text"):Connect(render)\
    sortBtn.MouseButton1Click:Connect(function()\
        fieldIndex = (fieldIndex % #fields) + 1\
        render()\
    end)\
    onlyFav.MouseButton1Click:Connect(function()\
        app.inventory:setOnlyFavorites(not app.inventory.onlyFavorites)\
        onlyFav.BackgroundColor3 = app.inventory.onlyFavorites and CONFIG.ui.accent or CONFIG.ui.surface\
        onlyFav.TextColor3 = app.inventory.onlyFavorites and CONFIG.ui.primary or CONFIG.ui.text\
        render()\
    end)\
    render()\
end\
\
function Screens:favorites(parent)\
    local app = self.app\
    label(parent, "Favorites", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
    local scroll = scrollList(parent)\
    scroll.Position = UDim2.new(0, 10, 0, 40)\
    scroll.Size = UDim2.new(1, -20, 1, -50)\
\
    local function render()\
        for _, c in ipairs(scroll:GetChildren()) do\
            if c:IsA("GuiObject") then c:Destroy() end\
        end\
        local favs = app.favorites:list()\
        if #favs == 0 then\
            label(scroll, "ninguna favorita a\'fan", UDim2.new(1, -8, 0, 30), CONFIG.ui.muted, UDim2.new(0, 8, 0, 8))\
            return\
        end\
        for i, e in ipairs(favs) do\
            local row = make("Frame", \{\
                Size = UDim2.new(1, -8, 0, 34),\
                BackgroundColor3 = CONFIG.ui.primary,\
                BorderSizePixel = 0,\
                LayoutOrder = i,\
                Parent = scroll,\
            \})\
            corner(row, 6)\
            label(row, "\uc0\u9733  " .. e.name, UDim2.new(0, 180, 1, 0), CONFIG.ui.ok, UDim2.new(0, 8, 0, 0))\
            label(row, e.rarity, UDim2.new(0, 100, 1, 0), CONFIG.ui.muted, UDim2.new(0, 190, 0, 0))\
            label(row, "x" .. tostring(e.qty), UDim2.new(0, 50, 1, 0), CONFIG.ui.accent, UDim2.new(0, 290, 0, 0))\
            label(row, Utils.formatNumber(e.totalValue), UDim2.new(0, 110, 1, 0), CONFIG.ui.accent, UDim2.new(0, 340, 0, 0))\
            local off = button(row, "quitar", UDim2.new(0, 70, 0, 26), UDim2.new(1, -80, 0, 4), CONFIG.ui.surface)\
            off.TextColor3 = CONFIG.ui.text\
            off.MouseButton1Click:Connect(function()\
                app.favorites:remove(e.id)\
                render()\
            end)\
        end\
    end\
    render()\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA and _G.GOIROLA.ui then\
    local s = Screens.new(_G.GOIROLA)\
    _G.GOIROLA.ui:register("Dashboard", function(p) s:dashboard(p) end)\
    _G.GOIROLA.ui:register("Fruits", function(p) s:fruits(p) end)\
    _G.GOIROLA.ui:register("Inventory", function(p) s:inventory(p) end)\
    _G.GOIROLA.ui:register("Favorites", function(p) s:favorites(p) end)\
    _G.GOIROLA.screens = s\
    print("[GOIROLA] screens batch 1 cargados")\
else\
    warn("[GOIROLA] ui no encontrada. pega primero el bloque ui core.")\
end-- ============================================================\
-- SCREENS \'97 BATCH 2\
-- ============================================================\
local Screens2 = \{\}\
Screens2.__index = Screens2\
\
local function make(className, props, children)\
    local inst = Instance.new(className)\
    for k, v in pairs(props or \{\}) do\
        if k ~= "Parent" then inst[k] = v end\
    end\
    if children then\
        for _, child in ipairs(children) do child.Parent = inst end\
    end\
    if props and props.Parent then inst.Parent = props.Parent end\
    return inst\
end\
\
local function corner(parent, radius)\
    make("UICorner", \{ CornerRadius = UDim.new(0, radius or 8), Parent = parent \})\
    return parent\
end\
\
local function label(parent, text, size, color, pos)\
    return make("TextLabel", \{\
        Text = text,\
        BackgroundTransparency = 1,\
        Size = size or UDim2.new(1, -20, 0, 20),\
        Position = pos or UDim2.new(0, 10, 0, 8),\
        Font = CONFIG.ui.font,\
        TextColor3 = color or CONFIG.ui.text,\
        TextSize = 14,\
        TextXAlignment = Enum.TextXAlignment.Left,\
        Parent = parent,\
    \})\
end\
\
local function button(parent, text, size, pos, color)\
    local b = make("TextButton", \{\
        Text = text,\
        Size = size,\
        Position = pos,\
        BackgroundColor3 = color or CONFIG.ui.accent,\
        TextColor3 = CONFIG.ui.primary,\
        Font = CONFIG.ui.font,\
        TextSize = 13,\
        BorderSizePixel = 0,\
        Parent = parent,\
    \})\
    corner(b, 6)\
    return b\
end\
\
local function textbox(parent, placeholder, size, pos)\
    local box = make("TextBox", \{\
        Text = "",\
        PlaceholderText = placeholder,\
        PlaceholderColor3 = CONFIG.ui.muted,\
        Size = size,\
        Position = pos,\
        BackgroundColor3 = CONFIG.ui.primary,\
        TextColor3 = CONFIG.ui.text,\
        Font = CONFIG.ui.font,\
        TextSize = 13,\
        ClearTextOnFocus = false,\
        BorderSizePixel = 0,\
        TextXAlignment = Enum.TextXAlignment.Left,\
        Parent = parent,\
    \})\
    corner(box, 6)\
    make("UIPadding", \{ PaddingLeft = UDim.new(0, 8), Parent = box \})\
    return box\
end\
\
local function scrollList(parent, yOffset, heightOffset)\
    local scroll = make("ScrollingFrame", \{\
        Size = UDim2.new(1, -20, 1, heightOffset or -100),\
        Position = UDim2.new(0, 10, 0, yOffset or 90),\
        BackgroundTransparency = 1,\
        BorderSizePixel = 0,\
        ScrollBarThickness = 4,\
        ScrollBarImageColor3 = CONFIG.ui.muted,\
        CanvasSize = UDim2.new(0, 0, 0, 0),\
        Parent = parent,\
    \})\
    local layout = make("UIListLayout", \{\
        Padding = UDim.new(0, 6),\
        SortOrder = Enum.SortOrder.LayoutOrder,\
        Parent = scroll,\
    \})\
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()\
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)\
    end)\
    return scroll\
end\
\
function Screens2.new(app)\
    local self = setmetatable(\{\}, Screens2)\
    self.app = app\
    return self\
end\
\
function Screens2:values(parent)\
    local app = self.app\
    label(parent, "Values \'97 Analizador", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
    local idBox = textbox(parent, "id fruta", UDim2.new(0, 140, 0, 28), UDim2.new(0, 10, 0, 38))\
    local valBox = textbox(parent, "nuevo valor", UDim2.new(0, 120, 0, 28), UDim2.new(0, 158, 0, 38))\
    local setBtn = button(parent, "Set valor", UDim2.new(0, 110, 0, 28), UDim2.new(0, 286, 0, 38))\
    local snapBtn = button(parent, "Snapshot", UDim2.new(0, 100, 0, 28), UDim2.new(0, 404, 0, 38), CONFIG.ui.surface)\
    snapBtn.TextColor3 = CONFIG.ui.text\
    local driftBtn = button(parent, "Drift", UDim2.new(0, 80, 0, 28), UDim2.new(0, 512, 0, 38), CONFIG.ui.surface)\
    driftBtn.TextColor3 = CONFIG.ui.text\
\
    local list = scrollList(parent)\
    local function render()\
        for _, c in ipairs(list:GetChildren()) do\
            if c:IsA("GuiObject") then c:Destroy() end\
        end\
        local items = app.catalog:copy()\
        table.sort(items, function(a, b) return a.value > b.value end)\
        for i, rec in ipairs(items) do\
            local row = make("Frame", \{\
                Size = UDim2.new(1, -8, 0, 32),\
                BackgroundColor3 = CONFIG.ui.primary,\
                BorderSizePixel = 0,\
                LayoutOrder = i,\
                Parent = list,\
            \})\
            corner(row, 6)\
            label(row, rec.name, UDim2.new(0, 140, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0))\
            label(row, rec.rarity, UDim2.new(0, 100, 1, 0), CONFIG.ui.muted, UDim2.new(0, 150, 0, 0))\
            label(row, Utils.formatNumber(rec.value), UDim2.new(0, 120, 1, 0), CONFIG.ui.accent, UDim2.new(0, 250, 0, 0))\
            label(row, os.date("%Y-%m-%d", rec.updatedAt), UDim2.new(0, 120, 1, 0), CONFIG.ui.muted, UDim2.new(0, 380, 0, 0))\
        end\
    end\
\
    setBtn.MouseButton1Click:Connect(function()\
        local id = Utils.lower(Utils.trim(idBox.Text))\
        local v = tonumber(valBox.Text)\
        if not id or not v then\
            app.ui:notify("id o valor inv\'e1lido", "error")\
            return\
        end\
        local ok, err = app.valueAnalyzer:setValue(id, v, "manual")\
        if ok then app.ui:notify("valor actualizado", "ok") else app.ui:notify("fall\'f3: " .. tostring(err), "error") end\
        idBox.Text = ""\
        valBox.Text = ""\
        render()\
    end)\
    snapBtn.MouseButton1Click:Connect(function()\
        app.valueAnalyzer:snapshot()\
        app.ui:notify("snapshot tomado", "ok")\
    end)\
    driftBtn.MouseButton1Click:Connect(function()\
        local drift = app.valueAnalyzer:drift()\
        if #drift == 0 then\
            app.ui:notify("sin cambios desde snapshot")\
            return\
        end\
        local lines = \{\}\
        for _, d in ipairs(drift) do\
            table.insert(lines, string.format("%s %s->%s", d.name, tostring(d.from), tostring(d.to)))\
        end\
        app.ui:notify(table.concat(lines, ", "))\
    end)\
    render()\
end\
\
function Screens2:trade(parent)\
    local app = self.app\
    label(parent, "Trade Calculator", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
\
    local function sidePanel(side, xOff)\
        local frame = make("Frame", \{\
            Size = UDim2.new(0, 240, 0, 220),\
            Position = UDim2.new(0, 10 + xOff, 0, 38),\
            BackgroundColor3 = CONFIG.ui.primary,\
            BorderSizePixel = 0,\
            Parent = parent,\
        \})\
        corner(frame, 8)\
        label(frame, "Lado " .. side, UDim2.new(1, -20, 0, 20), CONFIG.ui.accent, UDim2.new(0, 10, 0, 6))\
        local idB = textbox(frame, "id", UDim2.new(0, 110, 0, 26), UDim2.new(0, 10, 0, 30))\
        local qtyB = textbox(frame, "qty", UDim2.new(0, 50, 0, 26), UDim2.new(0, 126, 0, 30))\
        local addB = button(frame, "+", UDim2.new(0, 50, 0, 26), UDim2.new(0, 182, 0, 30))\
        local listFrame = make("ScrollingFrame", \{\
            Size = UDim2.new(1, -20, 0, 120),\
            Position = UDim2.new(0, 10, 0, 64),\
            BackgroundTransparency = 1,\
            BorderSizePixel = 0,\
            ScrollBarThickness = 3,\
            CanvasSize = UDim2.new(0, 0, 0, 0),\
            Parent = frame,\
        \})\
        local layout = make("UIListLayout", \{ Padding = UDim.new(0, 4), Parent = listFrame \})\
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()\
            listFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)\
        end)\
        local totalLbl = label(frame, "total: 0", UDim2.new(1, -20, 0, 20), CONFIG.ui.muted, UDim2.new(0, 10, 0, 192))\
\
        local function render()\
            for _, c in ipairs(listFrame:GetChildren()) do\
                if c:IsA("GuiObject") then c:Destroy() end\
            end\
            local map = side == "A" and app.trade.sideA or app.trade.sideB\
            local idx = 0\
            for id, q in pairs(map) do\
                idx += 1\
                local rec = app.catalog:get(id)\
                local row = make("Frame", \{\
                    Size = UDim2.new(1, -4, 0, 22),\
                    BackgroundColor3 = CONFIG.ui.surface,\
                    BorderSizePixel = 0,\
                    LayoutOrder = idx,\
                    Parent = listFrame,\
                \})\
                corner(row, 4)\
                label(row, (rec and rec.name or id) .. " x" .. tostring(q), UDim2.new(1, -30, 1, 0), CONFIG.ui.text, UDim2.new(0, 6, 0, 0)).TextSize = 12\
                local x = button(row, "x", UDim2.new(0, 22, 0, 18), UDim2.new(1, -24, 0, 2), CONFIG.ui.danger)\
                x.TextSize = 11\
                x.MouseButton1Click:Connect(function()\
                    app.trade:remove(side, id)\
                    render()\
                end)\
            end\
            local _, total = app.trade:_sideSummary(map)\
            totalLbl.Text = "total: " .. Utils.formatNumber(total)\
        end\
\
        addB.MouseButton1Click:Connect(function()\
            local id = Utils.lower(Utils.trim(idB.Text))\
            local q = tonumber(qtyB.Text) or 1\
            local ok, err = app.trade:add(side, id, q)\
            if ok then\
                idB.Text = ""\
                qtyB.Text = ""\
                render()\
            else\
                app.ui:notify(tostring(err), "error")\
            end\
        end)\
        render()\
        return render\
    end\
\
    local rA = sidePanel("A", 0)\
    local rB = sidePanel("B", 260)\
\
    local evalBtn = button(parent, "Evaluar", UDim2.new(0, 120, 0, 30), UDim2.new(0, 10, 0, 268))\
    local resultLbl = label(parent, "\'97", UDim2.new(1, -260, 0, 60), CONFIG.ui.text, UDim2.new(0, 140, 0, 268))\
    resultLbl.TextSize = 13\
    evalBtn.MouseButton1Click:Connect(function()\
        rA(); rB()\
        local r = app.trade:evaluate()\
        resultLbl.Text = string.format("A: %s  B: %s\\nDiff: %s (%.1f%%)\\n%s",\
            Utils.formatNumber(r.sideA.total),\
            Utils.formatNumber(r.sideB.total),\
            Utils.formatNumber(math.abs(r.difference)),\
            r.percent,\
            r.verdict)\
    end)\
end\
\
function Screens2:statistics(parent)\
    local app = self.app\
    label(parent, "Statistics", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
    local stats = app.statistics:compute()\
    local scroll = scrollList(parent, 40, -50)\
    local lines = \{\}\
    for _, l in ipairs(string.split and string.split(app.statistics:format(), "\\n") or \{\}) do\
        table.insert(lines, l)\
    end\
    if #lines == 0 then\
        local f = app.statistics:format()\
        for l in string.gmatch(f, "[^\\n]+") do\
            table.insert(lines, l)\
        end\
    end\
    for i, l in ipairs(lines) do\
        local row = make("Frame", \{\
            Size = UDim2.new(1, -8, 0, 22),\
            BackgroundColor3 = CONFIG.ui.primary,\
            BorderSizePixel = 0,\
            LayoutOrder = i,\
            Parent = scroll,\
        \})\
        corner(row, 4)\
        label(row, l, UDim2.new(1, -16, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0)).TextSize = 12\
    end\
end\
\
function Screens2:history(parent)\
    local app = self.app\
    label(parent, "History", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
    local search = textbox(parent, "buscar...", UDim2.new(0, 240, 0, 28), UDim2.new(0, 10, 0, 38))\
    local clearB = button(parent, "Clear", UDim2.new(0, 80, 0, 28), UDim2.new(0, 258, 0, 38), CONFIG.ui.danger)\
    local list = scrollList(parent)\
    local function render()\
        for _, c in ipairs(list:GetChildren()) do\
            if c:IsA("GuiObject") then c:Destroy() end\
        end\
        local rows = app.history:search(search.Text)\
        local idx = 0\
        for i = #rows, math.max(1, #rows - 200), -1 do\
            idx += 1\
            local h = rows[i]\
            local row = make("Frame", \{\
                Size = UDim2.new(1, -8, 0, 24),\
                BackgroundColor3 = CONFIG.ui.primary,\
                BorderSizePixel = 0,\
                LayoutOrder = idx,\
                Parent = list,\
            \})\
            corner(row, 4)\
            label(row, string.format("[%s] %s %s %s->%s",\
                os.date("%m-%d %H:%M", h.at), h.kind, h.fruitName, tostring(h.before), tostring(h.after)),\
                UDim2.new(1, -16, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0)).TextSize = 12\
        end\
    end\
    search:GetPropertyChangedSignal("Text"):Connect(render)\
    clearB.MouseButton1Click:Connect(function()\
        app.history:clear()\
        render()\
    end)\
    render()\
end\
\
function Screens2:settings(parent)\
    local app = self.app\
    label(parent, "Settings", UDim2.new(1, -20, 0, 24), CONFIG.ui.accent, UDim2.new(0, 10, 0, 8))\
\
    local function row(title, key, kind)\
        local frame = make("Frame", \{\
            Size = UDim2.new(1, -20, 0, 36),\
            BackgroundColor3 = CONFIG.ui.primary,\
            BorderSizePixel = 0,\
            Parent = parent,\
        \})\
        corner(frame, 6)\
        label(frame, title, UDim2.new(0, 180, 1, 0), CONFIG.ui.text, UDim2.new(0, 8, 0, 0))\
        local cur = app.settings:get(key)\
        local b = button(frame, tostring(cur), UDim2.new(0, 100, 0, 26), UDim2.new(1, -110, 0, 5), CONFIG.ui.surface)\
        b.TextColor3 = CONFIG.ui.text\
        b.MouseButton1Click:Connect(function()\
            local v = app.settings:get(key)\
            if kind == "bool" then\
                app.settings:set(key, not v)\
            elseif kind == "lang" then\
                app.settings:set(key, v == "es" and "en" or "es")\
            elseif kind == "num" then\
                local nv = math.floor((tonumber(v) or 0) * 10 + 1) / 10\
                if nv > 1.5 then nv = 0.75 end\
                app.settings:set(key, nv)\
            elseif kind == "sort" then\
                local opts = \{ "name", "qty", "value", "rarity" \}\
                local idx = 1\
                for i, o in ipairs(opts) do if o == v then idx = i end end\
                app.settings:set(key, opts[(idx % #opts) + 1])\
            elseif kind == "currency" then\
                local opts = \{ "USD", "EUR", "MXN" \}\
                local idx = 1\
                for i, o in ipairs(opts) do if o == v then idx = i end end\
                app.settings:set(key, opts[(idx % #opts) + 1])\
            elseif kind == "format" then\
                local opts = \{ "json", "table" \}\
                local idx = 1\
                for i, o in ipairs(opts) do if o == v then idx = i end end\
                app.settings:set(key, opts[(idx % #opts) + 1])\
            end\
            b.Text = tostring(app.settings:get(key))\
        end)\
        return frame\
    end\
\
    local y = 38\
    local entries = \{\
        \{ "Idioma", "language", "lang" \},\
        \{ "Notificaciones", "notifications", "bool" \},\
        \{ "Transparencia", "transparency", "num" \},\
        \{ "Escala UI", "uiScale", "num" \},\
        \{ "Orden por defecto", "defaultSort", "sort" \},\
        \{ "Moneda", "currency", "currency" \},\
        \{ "Formato export", "exportFormat", "format" \},\
    \}\
    local list = make("ScrollingFrame", \{\
        Size = UDim2.new(1, -20, 1, -60),\
        Position = UDim2.new(0, 10, 0, 38),\
        BackgroundTransparency = 1,\
        BorderSizePixel = 0,\
        ScrollBarThickness = 4,\
        CanvasSize = UDim2.new(0, 0, 0, 0),\
        Parent = parent,\
    \})\
    local layout = make("UIListLayout", \{ Padding = UDim.new(0, 6), Parent = list \})\
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()\
        list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)\
    end)\
    for i, e in ipairs(entries) do\
        local r = row(e[1], e[2], e[3])\
        r.Parent = list\
        r.LayoutOrder = i\
        r.Size = UDim2.new(1, -8, 0, 36)\
    end\
    local saveBtn = button(parent, "Guardar", UDim2.new(0, 110, 0, 28), UDim2.new(0, 10, 1, -36))\
    local expBtn = button(parent, "Exportar", UDim2.new(0, 110, 0, 28), UDim2.new(0, 126, 1, -36), CONFIG.ui.surface)\
    expBtn.TextColor3 = CONFIG.ui.text\
    local resetBtn = button(parent, "Reset", UDim2.new(0, 90, 0, 28), UDim2.new(0, 242, 1, -36), CONFIG.ui.danger)\
    saveBtn.MouseButton1Click:Connect(function()\
        local ok, err = app.data:save()\
        if ok then app.ui:notify("guardado", "ok") else app.ui:notify("fall\'f3: " .. tostring(err), "error") end\
    end)\
    expBtn.MouseButton1Click:Connect(function()\
        local data = app.data:export(app.settings:get("exportFormat"))\
        if data then\
            print("[GOIROLA EXPORT]", data)\
            app.ui:notify("exportado a output")\
        end\
    end)\
    resetBtn.MouseButton1Click:Connect(function()\
        app.settings:reset()\
        app.ui:open("Settings")\
    end)\
end\
\
-- ============================================================\
-- ENCHUFE AL APP\
-- ============================================================\
if _G.GOIROLA and _G.GOIROLA.ui then\
    local s2 = Screens2.new(_G.GOIROLA)\
    _G.GOIROLA.ui:register("Values", function(p) s2:values(p) end)\
    _G.GOIROLA.ui:register("Trade Calculator", function(p) s2:trade(p) end)\
    _G.GOIROLA.ui:register("Statistics", function(p) s2:statistics(p) end)\
    _G.GOIROLA.ui:register("History", function(p) s2:history(p) end)\
    _G.GOIROLA.ui:register("Settings", function(p) s2:settings(p) end)\
    _G.GOIROLA.screens2 = s2\
    print("[GOIROLA] screens batch 2 cargados")\
else\
    warn("[GOIROLA] ui no encontrada. pega primero el bloque ui core.")\
end-- ============================================================\
-- INTEGRATION \'97 FINAL BLOCK\
-- ============================================================\
if not _G.GOIROLA then\
    warn("[GOIROLA] sin base. pega primero el bloque base.")\
    return\
end\
\
local app = _G.GOIROLA\
\
-- ============================================================\
-- DRAG DEL PANEL\
-- ============================================================\
local function makeDraggable(panel, handle)\
    local dragging = false\
    local dragStart, startPos\
    handle.InputBegan:Connect(function(input)\
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then\
            dragging = true\
            dragStart = input.Position\
            startPos = panel.Position\
            input.Changed:Connect(function()\
                if input.UserInputState == Enum.UserInputState.End then\
                    dragging = false\
                end\
            end)\
        end\
    end)\
    handle.InputChanged:Connect(function(input)\
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then\
            local delta = input.Position - dragStart\
            panel.Position = UDim2.new(\
                startPos.X.Scale, startPos.X.Offset + delta.X,\
                startPos.Y.Scale, startPos.Y.Offset + delta.Y\
            )\
        end\
    end)\
end\
\
if app.ui and app.ui.panel and app.ui.topbar then\
    makeDraggable(app.ui.panel, app.ui.topbar)\
end\
\
-- ============================================================\
-- HOTKEYS\
-- ============================================================\
local UserInputService = game:GetService("UserInputService")\
\
local KEYBINDS = \{\
    ToggleUI = Enum.KeyCode.RightControl,\
    Save = Enum.KeyCode.F5,\
    QuickAdd = Enum.KeyCode.F6,\
    OpenTrade = Enum.KeyCode.F7,\
\}\
\
local function toggleUI()\
    if app.ui and app.ui.panel then\
        app.ui.panel.Visible = not app.ui.panel.Visible\
    end\
end\
\
local function quickSave()\
    if app.data then\
        local ok, err = app.data:save()\
        if app.ui then\
            app.ui:notify(ok and "guardado" or ("fall\'f3: " .. tostring(err)), ok and "ok" or "error")\
        end\
    end\
end\
\
UserInputService.InputBegan:Connect(function(input, processed)\
    if processed then return end\
    if input.KeyCode == KEYBINDS.ToggleUI then\
        toggleUI()\
    elseif input.KeyCode == KEYBINDS.Save then\
        quickSave()\
    elseif input.KeyCode == KEYBINDS.QuickAdd then\
        if app.ui then app.ui:open("Fruits") end\
    elseif input.KeyCode == KEYBINDS.OpenTrade then\
        if app.ui then app.ui:open("Trade Calculator") end\
    end\
end)\
\
-- ============================================================\
-- TEMA DIN\'c1MICO (aplica transparencia/escala)\
-- ============================================================\
if app.settings and app.ui and app.ui.panel then\
    app.settings:subscribe(function(key)\
        if key == "transparency" or key == "reset" then\
            app.ui.panel.BackgroundTransparency = app.settings:get("transparency")\
        elseif key == "uiScale" then\
            local s = app.settings:get("uiScale")\
            local base = UDim2.new(0, 720, 0, 460)\
            app.ui.panel.Size = UDim2.new(0, math.floor(720 * s), 0, math.floor(460 * s))\
            app.ui.panel.Position = UDim2.new(0.5, -math.floor(720 * s / 2), 0.5, -math.floor(460 * s / 2))\
        end\
    end)\
end\
\
-- ============================================================\
-- WIRING DE DATOS (auto-guardado en cambios del inventario)\
-- ============================================================\
if app.fruitManager and app.data then\
    app.fruitManager:subscribe(function()\
        pcall(function() app.data:save() end)\
    end)\
end\
\
-- ============================================================\
-- SANITY CHECKS\
-- ============================================================\
local function sanity()\
    local missing = \{\}\
    local expected = \{\
        "catalog", "fruitManager", "inventory", "favorites",\
        "statistics", "search", "valueAnalyzer", "trade",\
        "history", "data", "settings", "ui",\
    \}\
    for _, name in ipairs(expected) do\
        if app[name] == nil then\
            table.insert(missing, name)\
        end\
    end\
    if #missing > 0 then\
        warn("[GOIROLA] m\'f3dulos faltantes: " .. table.concat(missing, ", "))\
        return false\
    end\
    local ok1 = pcall(function()\
        local _ = app.statistics:compute()\
        local _ = app.trade:evaluate()\
        local _ = app.search:apply(\{\})\
        local _ = app.inventory:results()\
        local _ = app.favorites:list()\
    end)\
    if not ok1 then\
        warn("[GOIROLA] fall\'f3 smoke test")\
        return false\
    end\
    print("[GOIROLA] sanity ok: " .. tostring(#app.catalog:all()) .. " frutas, " .. tostring(#app.fruitManager:list()) .. " entradas")\
    return true\
end\
\
local bootOk = sanity()\
if bootOk and app.ui then\
    app.ui:notify("GOIROLA listo \'97 Ctrl derecho para abrir", "ok")\
end\
\
-- ============================================================\
-- STARTUP\
-- ============================================================\
if app.data then\
    task.spawn(function()\
        local ok, err = app.data:load()\
        if ok then\
            print("[GOIROLA] data cargada")\
        else\
            warn("[GOIROLA] load fall\'f3: " .. tostring(err))\
        end\
    end)\
end\
\
if app.ui then\
    app.ui:open("Dashboard")\
end\
\
-- ============================================================\
-- DEBUG HANDLE\
-- ============================================================\
_G.GOIROLA.api = \{\
    catalog = app.catalog,\
    inventory = app.inventory,\
    favorites = app.favorites,\
    statistics = app.statistics,\
    search = app.search,\
    values = app.valueAnalyzer,\
    trade = app.trade,\
    history = app.history,\
    data = app.data,\
    settings = app.settings,\
    ui = app.ui,\
    save = function() return app.data:save() end,\
    load = function() return app.data:load() end,\
    notify = function(text, kind) app.ui:notify(text, kind) end,\
\}\
\
print("[GOIROLA] integraci\'f3n final completa. v" .. CONFIG.version)}
