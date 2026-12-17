-- Actions Hyprland doesn't have, used by the keybinds in hyprland.nix

local M = {}

-- Workspaces are numbered per monitor: 1-9 are on the big screen, 11-19 on the laptop.
-- Both show up as 1-9 in the bar.
local function workspace_id(n)
    local monitor = hl.get_active_monitor()
    return (monitor and monitor.name == "eDP-1" and 10 or 0) + n
end

-- The next workspace up (-1) or down (+1) on this monitor, with a new empty one at the end.
local function neighbor_workspace(step)
    local current = hl.get_active_workspace()
    if not current then
        return nil
    end

    local found
    for _, ws in ipairs(hl.get_workspaces()) do
        local same_monitor = ws.monitor and ws.monitor.name == current.monitor.name
        if same_monitor and not ws.special and (ws.id - current.id) * step > 0 then
            if not found or (found - ws.id) * step > 0 then
                found = ws.id
            end
        end
    end

    if not found and step > 0 and not current.is_empty and current.id % 10 < 9 then
        found = current.id + 1
    end
    return found
end

-- Is there another window above (-1) or below (+1) in this column?
local function has_neighbor(window, step)
    local layout = window and not window.floating and window.layout
    if not layout or not layout.column then
        return false
    end
    local index = layout.index_in_column + step
    return index >= 0 and index < #layout.column.windows
end

function M.workspace(n)
    return function()
        hl.dispatch(hl.dsp.focus({ workspace = workspace_id(n) }))
    end
end

function M.move_to_workspace(n)
    return function()
        hl.dispatch(hl.dsp.window.move({ workspace = workspace_id(n) }))
    end
end

function M.focus(direction)
    return function()
        local window = hl.get_active_window()
        if window and window.floating then
            hl.dispatch(hl.dsp.focus({ direction = direction }))
        else
            hl.dispatch(hl.dsp.layout("focus " .. direction:sub(1, 1)))
        end
    end
end

-- Through the windows in a column first, then to the next workspace.
function M.focus_or_workspace(step)
    return function()
        if has_neighbor(hl.get_active_window(), step) then
            hl.dispatch(hl.dsp.layout(step < 0 and "focus u" or "focus d"))
        else
            local id = neighbor_workspace(step)
            if id then
                hl.dispatch(hl.dsp.focus({ workspace = id }))
            end
        end
    end
end

function M.move(step)
    return function()
        if has_neighbor(hl.get_active_window(), step) then
            hl.dispatch(hl.dsp.window.move({ direction = step < 0 and "up" or "down" }))
        end
    end
end

function M.move_or_workspace(step)
    return function()
        local window = hl.get_active_window()
        if has_neighbor(window, step) then
            M.move(step)()
        elseif window then
            local id = neighbor_workspace(step)
            if id then
                hl.dispatch(hl.dsp.window.move({ workspace = id }))
            end
        end
    end
end

-- Stack the window into the column next to it.
function M.stack(side)
    return function()
        local window = hl.get_active_window()
        local layout = window and window.layout
        if layout and layout.column and #layout.column.windows > 1 then
            hl.dispatch(hl.dsp.layout("consume_or_expel " .. side)) -- out of this column first
        end
        hl.dispatch(hl.dsp.layout("consume_or_expel " .. side))
    end
end

-- Show the whole column as tabs, or stack it again.
function M.toggle_tabbed()
    local window = hl.get_active_window()
    if not window then
        return
    end

    if window.group then
        local members = window.group.members
        for i = 2, window.group.size do
            hl.dispatch(hl.dsp.focus({ window = members[i] }))
            hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
            hl.dispatch(hl.dsp.layout("consume_or_expel prev"))
        end
        hl.dispatch(hl.dsp.focus({ window = members[1] }))
        hl.dispatch(hl.dsp.group.toggle())
    else
        local column = window.layout and window.layout.column
        hl.dispatch(hl.dsp.group.toggle())
        for _, other in ipairs(column and column.windows or {}) do
            if other.address ~= window.address then
                window.group:add(other)
            end
        end
    end
    hl.dispatch(hl.dsp.focus({ window = window }))
end

-- Maximize, with or without the gaps and border. The rule below applies to maximized
-- windows only, so it's switched on just for the second kind.
local no_gaps = hl.workspace_rule({ workspace = "f[1]", gaps_in = 0, gaps_out = 0, no_border = true })
no_gaps:set_enabled(false)

function M.maximize(to_edges)
    return function()
        no_gaps:set_enabled(to_edges)
        hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))
    end
end

-- Stretch the column to the full width, or back to what it was. Hyprland's own maximize
-- hides the other windows, so they'd fade in when scrolling to them.
local old_widths = {}

function M.full_width()
    local window = hl.get_active_window()
    local column = window and not window.floating and window.layout and window.layout.column
    if not column or window.fullscreen ~= 0 then
        M.maximize(false)()
    elseif column.width < 0.99 then
        old_widths[window.address] = column.width
        hl.dispatch(hl.dsp.layout("colresize 1"))
    else
        hl.dispatch(hl.dsp.layout("colresize " .. (old_widths[window.address] or 0.5)))
    end
end

function M.restore_from_scratchpad()
    local window = hl.get_active_window()
    if window and window.workspace and window.workspace.special then
        hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_monitor().active_workspace.id }))
        hl.dispatch(hl.dsp.window.float({ action = "unset" }))
    end
end

function M.move_to_scratchpad()
    hl.dispatch(hl.dsp.window.float({ action = "set" }))
    hl.dispatch(hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))
end

-- Frees the keyboard from apps that grab every shortcut.
function M.toggle_shortcut_grabbing()
    hl.config({
        binds = { disable_keybind_grabbing = not hl.get_config("binds.disable_keybind_grabbing") },
    })
end

function M.overview(action)
    return function()
        if hl.plugin.scrolloverview then
            -- Runs right away from a keybind, but returns an action to run anywhere else
            local run = hl.plugin.scrolloverview.overview(action)
            if run then
                hl.dispatch(run)
            end
        end
    end
end

-- Open the overview after the pointer rests in the top left corner for half a second.
function M.hot_corner()
    local waited = 0
    hl.timer(function()
        local pos, monitor = hl.get_cursor_pos(), hl.get_monitor_at_cursor()
        local in_corner = pos and monitor and pos.x - monitor.x < 2 and pos.y - monitor.y < 2
        if not in_corner then
            waited = 0
            return
        end
        waited = waited + 1
        local ws = monitor.active_workspace
        if waited == 3 and not (ws and ws.has_fullscreen) then
            M.overview("open all")()
        end
    end, { timeout = 250, type = "repeat" })
end

return M
