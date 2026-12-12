local function build_bridge(path, sync)
  local cmd = { "make", "build" }
  if sync then
    local res = vim.system(cmd, { cwd = path }):wait()
    if res.code ~= 0 then
      vim.notify(
        "whatsapp.nvim: failed to build bridge:\n" .. (res.stderr or res.stdout or ""),
        vim.log.levels.ERROR
      )
    end
    return
  end

  vim.notify("whatsapp.nvim: building bridge...", vim.log.levels.INFO)
  vim.system(cmd, { cwd = path }, function(res)
    vim.schedule(function()
      if res.code == 0 then
        vim.notify("whatsapp.nvim: bridge built", vim.log.levels.INFO)
      else
        vim.notify(
          "whatsapp.nvim: failed to build bridge:\n" .. (res.stderr or res.stdout or ""),
          vim.log.levels.ERROR
        )
      end
    end)
  end)
end

vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "whatsapp.nvim" and (kind == "install" or kind == "update") then
      build_bridge(ev.data.path, kind == "install")
    end
  end,
})

vim.pack.add({
  "https://github.com/dwmkerr/whatsapp.nvim",
}, {
  load = function(plug_data)
    local dist = plug_data.path .. "/dist"
    if vim.fn.executable(dist .. "/bin/wa-bridge") ~= 1 then
      build_bridge(plug_data.path, true)
    end
    vim.opt.rtp:append(dist)
    if vim.v.vim_did_init == 1 then
      vim.cmd.source({ dist .. "/plugin/whatsapp.lua", magic = { file = false } })
    end
  end,
})

require("whatsapp").setup()
