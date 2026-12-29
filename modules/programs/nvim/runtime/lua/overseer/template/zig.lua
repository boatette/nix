local steps = {
    { "build" },
    { "build", "run" },
    { "build", "test" },
}

---@type overseer.TemplateFileProvider
return {
    generator = function(opts)
        local root = vim.fs.root(opts.dir, "build.zig")
        if not root then
            return "No build.zig found"
        end
        if vim.fn.executable("zig") == 0 then
            return 'Command "zig" not found'
        end

        return vim.tbl_map(function(args)
            return {
                name = "zig " .. table.concat(args, " "),
                builder = function()
                    return {
                        cmd = vim.list_extend({ "zig" }, args),
                        cwd = root,
                        default_component_params = {
                            errorformat = "%E%f:%l:%c: error: %m,%I%f:%l:%c: note: %m",
                        },
                    }
                end,
            }
        end, steps)
    end,
}
