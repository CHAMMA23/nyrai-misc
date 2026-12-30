-- Recoil is disabled server-wide, including callers that used to enable it.
-- Retain the public/debug API so mode transitions cannot turn kick back on.
exports('ToggleRecoil', function()
    return false
end)
function IsUsingDevRecoil()
    return false
end
function ToggleUsingDevRecoil()
    return false
end
function HasFreeAimRecoilIncrease()
    return false
end
function ToggleFreeAimRecoilIncrease()
    return false
end
function GetFreeAimRecoilIncreaseValue()
    return 0.0
end
function SetFreeAimRecoilIncreaseValue()
    return false
end
