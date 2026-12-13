return {
    {
        "nickjvandyke/opencode.nvim",

        config = function()
            vim.g.opencode_opts = {
                server = {
                    start = function()
                        vim.cmd("botright 12split term://opencode | wincmd p")
                    end,
                },
            }
        end,

        keys = {
            {
                "<leader>oa",
                function()
                    require("opencode").ask("@this: ")
                end,
                mode = { "n", "x" },
                desc = "ask opencode",
            },

            {
                "<leader>os",
                function()
                    require("opencode").select()
                end,
                mode = { "n", "x" },
                desc = "select opencode action",
            },

            {
                "go",
                function()
                    return require("opencode").operator("@this")
                end,
                mode = { "n", "x" },
                expr = true,
                desc = "send range to opencode",
            },

            {
                "goo",
                function()
                    return require("opencode").operator("@this") .. "_"
                end,
                mode = "n",
                expr = true,
                desc = "send line to opencode",
            },
        },
    },
}
