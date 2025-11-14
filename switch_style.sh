#!/bin/bash

# These need to be filled out by user
LAT=""
LNG=""
TZID=""

sunset=
sunrise=

get_timeframe() {
    tmpf=$(mktemp)
    curl -s "https://api.sunrise-sunset.org/json?lat=$LAT&lng=$LNG&formatted=0&tzid=$TZID" > $tmpf
    if [ ! $(grep -i invalid_request $tmpf) ]; then
	sunset=$(cat $tmpf | jq -r ".results.sunset")
	sunrise=$(cat $tmpf | jq -r ".results.sunrise")
    else
	echo "[!] Error while requesting sunset/rise times; using fallback"
	sunset=$(date --iso-8601=seconds -d "17")
	sunrise=$(date --iso-8601=seconds -d "6")
    fi
    echo "[i] Set sunrise to $sunrise and sunset to $sunset"
    echo "[i] Current time $currenttime"
    rm $tmpf
}

set_theme() {
  if [[ "$1" == "dark" ]]; then
    new_gtk_theme="prefer-dark"
  elif [[ "$1" == "light" ]]; then
    new_gtk_theme="prefer-light"
  else
    echo "[!] Unsupported theme: $1"
    return
  fi

  export DBUS_SESSION_BUS_ADDRESS=$DBUS_SESSION_BUS_ADDRESS
  echo "$DBUS_SESSION_BUS_ADDRESS"
  current_gtk_theme=$(gsettings get org.gnome.desktop.interface color-scheme)
  # echo "[.] Currently using ${current_gtk_theme}"
  if [[ "${current_gtk_theme}" == "'${new_gtk_theme}'" ]]; then
    echo "[i] Already using gtk '${new_gtk_theme}' theme"
  else
    echo "[-] Setting gtk theme to ${new_gtk_theme}"
    gsettings set org.gnome.desktop.interface color-scheme ${new_gtk_theme}
    echo "[✓] gtk theme changed to ${new_gtk_theme}"
  fi
}

# If script run without argument
if [[ -z "$1" ]]; then
  currenttime=$(date --iso-8601=seconds)
  get_timeframe
  if [[ "$currenttime" > "$sunset" || "$currenttime" < "$sunrise" ]]; then
    set_theme dark
  else
    set_theme light
  fi
else
  set_theme $1
fi
