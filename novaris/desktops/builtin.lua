-- Novaris Builtin Desktop session
return {
  name = "Novaris Builtin Desktop",
  version = "1.0",
  run = function(account, ui)
    return ui.desktopLoop(account, {name="NOVARIS DESKTOP"})
  end
}
