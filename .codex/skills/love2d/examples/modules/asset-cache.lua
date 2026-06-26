local AssetCache = {
  images = {},
  fonts = {},
  sounds = {},
  activeSounds = {},
}

function AssetCache.image(path)
  if not AssetCache.images[path] then
    AssetCache.images[path] = love.graphics.newImage(path)
  end
  return AssetCache.images[path]
end

function AssetCache.font(path, size)
  local key = path .. ":" .. tostring(size)
  if not AssetCache.fonts[key] then
    AssetCache.fonts[key] = love.graphics.newFont(path, size)
  end
  return AssetCache.fonts[key]
end

function AssetCache.sound(path)
  if not AssetCache.sounds[path] then
    AssetCache.sounds[path] = love.audio.newSource(path, "static")
  end
  return AssetCache.sounds[path]
end

function AssetCache.playSound(path)
  local source = AssetCache.sound(path):clone()
  source:play()
  table.insert(AssetCache.activeSounds, source)
  return source
end

function AssetCache.updateSounds()
  for i = #AssetCache.activeSounds, 1, -1 do
    if not AssetCache.activeSounds[i]:isPlaying() then
      table.remove(AssetCache.activeSounds, i)
    end
  end
end

return AssetCache
