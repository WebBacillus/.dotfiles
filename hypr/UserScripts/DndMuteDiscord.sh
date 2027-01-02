#!/usr/bin/env bash
# Mute Discord audio streams while swaync Do Not Disturb is on.
# swaync's DND only hides popups; Discord/Vesktop plays its own notification
# sound, so this watcher mirrors the DND state onto Discord's sink inputs.
#
# Started from UserConfigs/Startup_Apps.lua. Single instance via flock.

APPS_RE='^(discord|vesktop|webcord|armcord|legcord)$'

exec 9>"${XDG_RUNTIME_DIR:-/tmp}/dnd-mute-discord.lock"
flock -n 9 || exit 0

# Print sink-input ids whose app name or binary matches APPS_RE.
discord_inputs() {
	pactl list sink-inputs 2>/dev/null | awk -v re="$APPS_RE" '
		/^Sink Input #/ { id = substr($3, 2) }
		/application\.(name|process\.binary) = / {
			v = $0; sub(/.*= "/, "", v); sub(/"$/, "", v)
			if (tolower(v) ~ re) print id
		}' | sort -u
}

set_mute() { # $1 = 1|0, $2.. = optional ids (default: all Discord inputs)
	local state=$1; shift
	local ids=("$@")
	((${#ids[@]})) || mapfile -t ids < <(discord_inputs)
	for id in "${ids[@]}"; do
		pactl set-sink-input-mute "$id" "$state" 2>/dev/null
	done
}

dnd_now() { [[ $(swaync-client -D -sw 2>/dev/null) == true ]]; }

last=""
while true; do
	{
		swaync-client -s 2>/dev/null &
		pactl subscribe 2>/dev/null &
		wait -n
		kill $(jobs -p) 2>/dev/null
	} | while IFS= read -r line; do
		case $line in
		*'"dnd":'*)
			[[ $line == *'"dnd": true'* || $line == *'"dnd":true'* ]] && cur=1 || cur=0
			if [[ $cur != "$last" ]]; then
				set_mute "$cur"
				last=$cur
			fi
			;;
		*"'new' on sink-input #"*)
			# Discord can open a fresh stream for a sound; mute it if DND is on.
			id=${line##*#}
			if dnd_now && discord_inputs | grep -qx "$id"; then
				set_mute 1 "$id"
			fi
			;;
		esac
	done
	# swaync or pulse restarted; resubscribe.
	sleep 2
done
