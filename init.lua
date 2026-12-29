-- Lua also searches the current directory by default, so a cloned repo could
-- run its own code in place of a missing module.
local function absolute_only(search_path)
    return vim.iter(vim.split(search_path, ";", { plain = true }))
        :filter(function(entry)
            return vim.startswith(entry, "/")
        end)
        :join(";")
end
package.path = absolute_only(package.path)
package.cpath = absolute_only(package.cpath)

require("me.pre-init")
require("me.core")
require("me.lsp")
require("plugins")
