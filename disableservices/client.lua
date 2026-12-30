local config = lib.load('disableservices.config')

SetMaxWantedLevel(config.maxWantedLevel)

for key, value in ipairs(config.enabledServices) do
    EnableDispatchService(key, value)
    BlockDispatchServiceResourceCreation(key, not value)
end
