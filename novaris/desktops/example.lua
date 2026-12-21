-- Example Desktop v1.6.7 session
return {
  name = "Example Desktop v1.6.7",
  version = "1.6.7",
  run = function(account, ui)
    return ui.desktopLoop(account, {name="EXAMPLE DESKTOP 1.6.7"})
  end
}
