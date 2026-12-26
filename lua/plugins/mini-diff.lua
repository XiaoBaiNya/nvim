return {
  {
    "mini.diff",
    opts = {
      source = {
        require("mini.diff").gen_source.git(),
        require("mini.diff").gen_source.save(),
      },
    },
  },
}
