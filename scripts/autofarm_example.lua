-- Advanced Autofarm Script for GTProxy (Auto Punch, Auto Place & Auto Break)
-- Commands:
--   /autofarm [item_id] [delay_ms] -> Auto Place (item_id) + Auto Break
--   /autofarm                      -> Auto Break / Punch only (180ms)
--   /autobreak [delay_ms]          -> Auto Break / Punch only
--   /autoplace [item_id] [delay_ms]-> Auto Place only

local is_farming = false
local farm_task_id = nil
local DEFAULT_DELAY = 180 -- ms
local HITS_PER_BLOCK = 4   -- Number of punches per placed block before placing again

local state = {
    mode = "punch_only", -- "punch_only", "place_and_break", "place_only"
    place_item_id = 2,    -- default item to place (e.g. 2 = Dirt)
    delay = DEFAULT_DELAY,
    hit_counter = 0
}

local function get_target_tile()
    local local_player = world:get_local_player()
    if not local_player then
        return nil, nil
    end

    local pos_x = local_player.position.x
    local pos_y = local_player.position.y
    local tile_x = math.floor((pos_x + 10) / 32)
    local tile_y = math.floor((pos_y + 15) / 32)
    return tile_x, tile_y
end

local function send_tile_action(x, y, item_id)
    local pkt = TileChangeRequestPacket.new()
    pkt.int_x = x
    pkt.int_y = y
    pkt.item_id = item_id
    send.to_server(pkt)
end

local function do_farm_step()
    local x, y = get_target_tile()
    if not x or not y or x <= 0 or y <= 0 then return end

    if state.mode == "punch_only" then
        send_tile_action(x, y, 18) -- 18 = Punch/Fist
    elseif state.mode == "place_only" then
        send_tile_action(x, y, state.place_item_id)
    elseif state.mode == "place_and_break" then
        if state.hit_counter == 0 then
            send_tile_action(x, y, state.place_item_id) -- Place block/seed
            state.hit_counter = 1
        else
            send_tile_action(x, y, 18) -- Punch/Break block
            state.hit_counter = state.hit_counter + 1
            if state.hit_counter > HITS_PER_BLOCK then
                state.hit_counter = 0 -- Loop back to place
            end
        end
    end
end

local function stop_autofarm(ctx)
    if farm_task_id ~= nil and scheduler.is_pending(farm_task_id) then
        scheduler.cancel(farm_task_id)
        farm_task_id = nil
    end
    is_farming = false
    if ctx then
        ctx:reply("`4Autofarm stopped.")
    end
end

local function start_autofarm(ctx, mode, item_id, delay_ms)
    stop_autofarm(nil)

    state.mode = mode
    state.place_item_id = item_id or 2
    state.delay = delay_ms or DEFAULT_DELAY
    state.hit_counter = 0

    farm_task_id = scheduler.schedule(state.delay, function()
        if not is_farming then return false end
        do_farm_step()
        return true
    end)

    is_farming = true

    if mode == "place_and_break" then
        ctx:reply(string.format("`2Auto Place & Break started! ``(Item ID: %d, Delay: %dms)", state.place_item_id, state.delay))
    elseif mode == "place_only" then
        ctx:reply(string.format("`2Auto Place started! ``(Item ID: %d, Delay: %dms)", state.place_item_id, state.delay))
    else
        ctx:reply(string.format("`2Auto Break started! ``(Delay: %dms)", state.delay))
    end
end

command.register("autofarm", "Toggle Auto Place & Break or Punch", function(ctx)
    local net_id = world:get_local_net_id()
    if net_id < 0 then
        ctx:reply("`4Error: ``Harus berada di dalam world!")
        return false
    end

    if is_farming then
        stop_autofarm(ctx)
        return true
    end

    local item_id = nil
    local delay = DEFAULT_DELAY

    if #ctx.args >= 1 then
        item_id = tonumber(ctx.args[1])
    end
    if #ctx.args >= 2 then
        local user_delay = tonumber(ctx.args[2])
        if user_delay and user_delay >= 50 then
            delay = user_delay
        end
    end

    local mode = "punch_only"
    if item_id and item_id > 0 and item_id ~= 18 then
        mode = "place_and_break"
    end

    start_autofarm(ctx, mode, item_id, delay)
    return true
end)

command.register("autoplace", "Auto Place block/seed", function(ctx)
    if is_farming then
        stop_autofarm(ctx)
        return true
    end

    local item_id = 2 -- Default Dirt
    local delay = DEFAULT_DELAY

    if #ctx.args >= 1 and tonumber(ctx.args[1]) then
        item_id = tonumber(ctx.args[1])
    end
    if #ctx.args >= 2 and tonumber(ctx.args[2]) then
        delay = math.max(50, tonumber(ctx.args[2]))
    end

    start_autofarm(ctx, "place_only", item_id, delay)
    return true
end)

command.register("autobreak", "Auto Break / Punch block", function(ctx)
    if is_farming then
        stop_autofarm(ctx)
        return true
    end

    local delay = DEFAULT_DELAY
    if #ctx.args >= 1 and tonumber(ctx.args[1]) then
        delay = math.max(50, tonumber(ctx.args[1]))
    end

    start_autofarm(ctx, "punch_only", nil, delay)
    return true
end)

logger.info("Advanced Autofarm script loaded")
