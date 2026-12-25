return {
    {
        "olimorris/codecompanion.nvim",
        version = "v20.5.0",

        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-treesitter/nvim-treesitter",
        },

        opts = {
            -- OpenCode como agente padrão
            interactions = {
                chat = {
                    adapter = "opencode",
                },
                inline = {
                    adapter = "opencode",
                },
            },

            -- Chat em split horizontal inferior
            display = {
                chat = {
                    window = {
                        layout = "horizontal",
                        position = "bottom",
                        height = 0.35,
                        buflisted = false,
                    },
                },
            },
        },

        keys = {
            {
                "<leader>ac",
                "<cmd>CodeCompanionChat Toggle<CR>",
                desc = "toggle ai chat",
            },
            {
                "<leader>aa",
                "<cmd>CodeCompanionActions<CR>",
                mode = { "n", "x" },
                desc = "ai actions",
            },
            {
                "<leader>ai",
                "<cmd>CodeCompanion<CR>", mode = { "n", "x" },
                desc = "inline ai",
            },
        },
    },
}
