-- Custom Dialog Command Example for GTProxy
-- Usage: /dialog [title] [message]

local function send_dialog(title, text)
    local dialog_str = "set_default_color|`o\n" ..
                       "add_label_with_icon|big|`2" .. title .. "``|left|18|\n" ..
                       "add_spacer|small|\n" ..
                       "add_textbox|`w" .. text .. "``|left|\n" ..
                       "add_spacer|small|\n" ..
                       "add_textbox|`9Created using GTProxy Lua Script Engine!``|left|\n" ..
                       "add_spacer|medium|\n" ..
                       "end_dialog|gtproxy_custom_dialog|Tutup|OK|\n"

    local var_pkt = GenericVariantPacket.new()
    var_pkt.variant:add_string("OnDialogRequest")
    var_pkt.variant:add_string(dialog_str)

    send.to_client(var_pkt)
end

command.register("dialog", "Show a custom dialog popup", function(ctx)
    local title = "GTProxy Custom Dialog"
    local message = "Halo! Ini adalah contoh dialog kustom di Growtopia."

    if #ctx.args >= 1 then
        title = ctx.args[1]
    end
    if #ctx.args >= 2 then
        local msg_args = {}
        for i = 2, #ctx.args do
            table.insert(msg_args, ctx.args[i])
        end
        message = table.concat(msg_args, " ")
    end

    send_dialog(title, message)
    ctx:reply("`2Dialog berhasil ditampilkan di layar!")
    return true
end)

command.register("dialog_info", "Show proxy information dialog", function(ctx)
    local dialog_str = "set_default_color|`o\n" ..
                       "add_label_with_icon|big|`4GTProxy Info Box``|left|32|\n" ..
                       "add_spacer|small|\n" ..
                       "add_textbox|`wSelamat datang di GTProxy!``|left|\n" ..
                       "add_textbox|Status: `2Connected & Active``|left|\n" ..
                       "add_textbox|Lua Engine: `9sol2 / Lua 5.4``|left|\n" ..
                       "add_spacer|medium|\n" ..
                       "end_dialog|gtproxy_info_dialog|Batal|Mantap!|\n"

    local var_pkt = GenericVariantPacket.new()
    var_pkt.variant:add_string("OnDialogRequest")
    var_pkt.variant:add_string(dialog_str)

    send.to_client(var_pkt)
    return true
end)

logger.info("Dialog example script loaded")
