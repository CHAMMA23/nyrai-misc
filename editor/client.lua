if GetConvar('r_editor_enabled', 'false') ~= 'true' then
    return
end

RegisterCommand('record', function(source, args, rawCommand)
    local type = args[1]
    if type == 'start' then
        StartRecording(1)
    end
    if type == 'stop' then
        StopRecordingAndSaveClip()
    end
    if type == 'discard' then
        StopRecordingAndDiscardClip()
    end
end, false)

RegisterCommand('rockstareditor', function()
    ActivateRockstarEditor()
end, false)

RegisterCommand('picture', function()
    BeginTakeHighQualityPhoto()
    SaveHighQualityPhoto(-1)
    FreeMemoryForHighQualityPhoto()
end, false)

RegisterKeyMapping('record start', '(Rockstar editor) Start Recording', 'keyboard', '')
RegisterKeyMapping('record stop', '(Rockstar editor) Stop Recording', 'keyboard', '')
RegisterKeyMapping('record discard', '(Rockstar editor) Discard Recording', 'keyboard', '')
RegisterKeyMapping('picture', '(Rockstar editor) Take a Picture', 'keyboard', '')

CreateThread(function()
    TriggerEvent('gamechat:addSuggestion', {
        name = '/record',
        help = 'Recording options',
        params = {
            { name = 'type', help = 'start/stop/discard' },
        },
    })

    TriggerEvent('gamechat:addSuggestion', {
        name = '/picture',
        help = 'Take a picture',
        params = {},
    })

    TriggerEvent('gamechat:addSuggestion', {
        name = '/rockstareditor',
        help = 'Opens rockstar editor',
        params = {},
    })
end)
