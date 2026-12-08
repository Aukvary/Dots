hl.on("hyprland.start", function()
	hl.exec_cmd('dconf load /org/gnome/desktop/interface/ < "${XDG_CONFIG_HOME:-$HOME/.config}/gtk-3.0/interface.dconf"')
	hl.exec_cmd("dbus-update-activation-environment --systemd QT_QPA_PLATFORMTHEME")
	hl.exec_cmd("hyprctl setcursor Mocu-Black-Right 36")
	hl.exec_cmd("foot --server")
	if host == "aukvary-laptop" then
		hl.exec_cmd("hyprpaper")
		hl.exec_cmd("brave")
	else
		hl.exec_cmd("hyprpaper --config $HOME/.config/hypr/hyprpaper-desktop.conf")
		hl.exec_cmd("yandex-music")
	end
	hl.exec_cmd("qs")
	hl.exec_cmd("Telegram")
end)
