local commands = {
    { "build" },
    { "flake", "check" },
    { "fmt" },
    { "run" },
}

---@type overseer.TemplateFileProvider
return {
    generator = function(opts)
        local root = vim.fs.root(opts.dir, "flake.nix")
        if not root then
            return "No flake.nix found"
        end

        return vim.tbl_map(function(args)
            return {
                name = "nix " .. table.concat(args, " "),
                builder = function()
                    return {
                        cmd = vim.list_extend({ "nix" }, args),
                        cwd = root,
                        -- no quickfix list: a flake's errors point at its copy in the store
                        components = { "on_exit_set_status", "on_complete_notify", "on_complete_dispose" },
                    }
                end,
            }
        end, commands)
    end,
}
