local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({ _listeners = {} }, Signal)
end

function Signal:Connect(listener)
    table.insert(self._listeners, listener)
    return function()
        for index, current in ipairs(self._listeners) do
            if current == listener then
                table.remove(self._listeners, index)
                break
            end
        end
    end
end

function Signal:Fire(...)
    for _, listener in ipairs(table.clone(self._listeners)) do
        task.spawn(listener, ...)
    end
end

return Signal
