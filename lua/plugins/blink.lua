return {
  {
    "blink.cmp",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      completion = {
        menu = {
          border = "rounded",
          scrollbar = true,
        },
        documentation = {
          window = {
            border = "rounded",
          },
        },
      },
    },
    sources = {
      providers = {
        snippets = {
          score_offset = 1000,
        },
      },
    },
  },
}
