#!/usr/bin/bash

CONFIG_FILE="$HOME/.config/f1tz"
CONFIG_DIR="$HOME/.config"

TZ_LIST=(
    "America/Argentina/Buenos_Aires:Argentina (UTC-3)"
    "America/Sao_Paulo:Brasil (UTC-3)"
    "America/Santiago:Chile (UTC-3)"
    "America/Asuncion:Paraguay (UTC-4)"
    "America/Montevideo:Uruguay (UTC-3)"
    "America/La_Paz:Bolivia (UTC-4)"
    "America/Bogota:Colombia (UTC-5)"
    "America/Lima:Peru (UTC-5)"
    "America/Guayaquil:Ecuador (UTC-5)"
    "America/Caracas:Venezuela (UTC-4)"
    "America/Mexico_City:Mexico (UTC-6)"
    "America/Costa_Rica:Costa Rica (UTC-6)"
    "America/Panama:Panama (UTC-5)"
    "America/New_York:USA/Canada East (UTC-5)"
    "America/Chicago:USA/Canada Central (UTC-6)"
    "America/Denver:USA Mountain (UTC-7)"
    "America/Los_Angeles:USA/Canada West (UTC-8)"
    "America/St_Johns:Canada Terranova (UTC-3:30)"
    "Europe/London:UK/Portugal (UTC+0)"
    "Europe/Madrid:Espana (UTC+1)"
    "Europe/Paris:Francia/Alemania/Italia (UTC+1)"
    "Europe/Berlin:Alemania (UTC+1)"
    "Europe/Rome:Italia (UTC+1)"
    "Europe/Amsterdam:Netherlands (UTC+1)"
    "Europe/Brussels:Belgica (UTC+1)"
    "Europe/Vienna:Austria (UTC+1)"
    "Europe/Stockholm:Suecia (UTC+1)"
    "Europe/Helsinki:Finlandia (UTC+2)"
    "Europe/Athens:Grecia (UTC+2)"
    "Europe/Bucharest:Rumania (UTC+2)"
    "Europe/Istanbul:Turquia (UTC+3)"
    "Europe/Moscow:Rusia (UTC+3)"
    "Asia/Dubai:UAE (UTC+4)"
    "Asia/Qatar:Qatar (UTC+3)"
    "Asia/Bahrain:Bahrain (UTC+3)"
    "Asia/Kolkata:India (UTC+5:30)"
    "Asia/Shanghai:China (UTC+8)"
    "Asia/Singapore:Singapur (UTC+8)"
    "Asia/Tokyo:Japon (UTC+9)"
    "Asia/Bangkok:Tailandia (UTC+7)"
    "Australia/Sydney:Australia Este (UTC+10)"
    "Australia/Perth:Australia Oeste (UTC+8)"
    "Pacific/Auckland:Nueva Zelanda (UTC+12)"
    "Africa/Johannesburg:Sudafrica (UTC+2)"
    "Africa/Casablanca:Marruecos (UTC+0)"
)

fetch_data() {
    curl -s "https://f1exposure.com/f1exposure/countdown?mode=0" \
        -H "Accept: application/json, text/plain, */*" \
        -H 'Accept-Language: en-US,en;q=0.8' \
        -H 'Client: 36aed15c-f2ca-40a0-ae6d-96d82091df99' \
        -H 'Connection: keep-alive' \
        -H 'Content-Type: application/json' \
        -H 'Cookie: _ga=GA1.1.185284743.1738591811; _ga_7SC6WMLXPL=GS1.1.1738591810.1.1.1738592298.0.0.0' \
        -H 'Sec-Fetch-Dest: empty' \
        -H 'Sec-Fetch-Mode: cors' \
        -H 'Sec-Fetch-Site: same-origin' \
        -H 'User-Agent: Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) QtWebEngine/6.8.1 Chrome/122.0.6261.171 Safari/537.36' \
        -H 'sec-ch-ua: "Not(A:Brand";v="24", "Chromium";v="122"' \
        -H 'sec-ch-ua-mobile: ?0' \
        -H 'sec-ch-ua-platform: "Linux"'
}

secs_to_dhms() {
    local s=$1 d h m sec
    d=$(( s / 86400 ))
    h=$(( (s % 86400) / 3600 ))
    m=$(( (s % 3600) / 60 ))
    sec=$(( s % 60 ))
    if [ "$d" -gt 0 ]; then
        printf "%dd %02dh %02dm %02ds" "$d" "$h" "$m" "$sec"
    elif [ "$h" -gt 0 ]; then
        printf "%dh %02dm %02ds" "$h" "$m" "$sec"
    elif [ "$m" -gt 0 ]; then
        printf "%dm %02ds" "$m" "$sec"
    else
        printf "%ds" "$sec"
    fi
}

get_tz_label() {
    local tz=$1
    for entry in "${TZ_LIST[@]}"; do
        if [[ "$entry" == "$tz:"* ]]; then
            echo "${entry#*:}"
            return
        fi
    done
    echo "$tz"
}

show_menu() {
    clear
    printf "\n  \033[1mSelecciona tu pais / zona horaria\033[0m\n"
    printf -- "  -----------------------------------------\n"
    local i=1
    for entry in "${TZ_LIST[@]}"; do
        label="${entry#*:}"
        printf "  %2d)  %s\n" "$i" "$label"
        i=$((i + 1))
    done
    printf -- "  -----------------------------------------\n"
    printf "  Elige (1-%d): " "${#TZ_LIST[@]}"
}

if [ "$1" = "--config" ] || [ ! -f "$CONFIG_FILE" ]; then
    show_menu
    read -r choice

    if [[ "$choice" =~ ^[0-9]+$ ]] && [ "$choice" -ge 1 ] && [ "$choice" -le "${#TZ_LIST[@]}" ]; then
        idx=$((choice - 1))
        entry="${TZ_LIST[$idx]}"
        selected_tz="${entry%%:*}"
        selected_label="${entry#*:}"

        mkdir -p "$CONFIG_DIR"
        echo "$selected_tz" > "$CONFIG_FILE"
        printf "\n  \033[32mGuardado: %s\033[0m\n" "$selected_label"
    else
        printf "\n  \033[31mOpcion invalida\033[0m\n"
        exit 1
    fi
fi

if [ -f "$CONFIG_FILE" ]; then
    TZ_SEL=$(cat "$CONFIG_FILE")
else
    TZ_SEL="America/Argentina/Buenos_Aires"
fi

label=$(get_tz_label "$TZ_SEL")
offset=$(TZ="$TZ_SEL" date +%z 2>/dev/null | sed 's/\([+-]\)\(..\)\(..\)/\1\2:\3/')

data=$(fetch_data)
race_name=$(echo "$data" | jq -r '.f1Calendar.ergastName')
location=$(echo "$data" | jq -r '.f1Calendar.location')

printf "\n  \033[1m%s \342\200\224 %s\033[0m\n" "$race_name" "$location"
printf "  \033[2mZona: %s (UTC%s)\033[0m\n" "${label%% (*}" "$offset"
printf "  %-20s %-17s %s\n" "Sesion" "Hora local" "Falta"
printf -- "  -----------------------------------------\n"

sessions=(
    "practice1:Free Practice 1:FP1Seconds"
    "practice2:Sprint Qualifying:FP2Seconds"
    "sprint:Sprint:sprintSeconds"
    "qualifying:Qualifying:qualifyingSeconds"
    "race:Grand Prix:raceSeconds"
)

for s in "${sessions[@]}"; do
    IFS=: read -r key display sec_key <<< "$s"
    utc_iso=$(echo "$data" | jq -r ".f1Calendar.$key")
    [ "$utc_iso" = "null" ] && continue

    seconds=$(echo "$data" | jq -r ".countdownData.$sec_key // 0")
    local_time=$(TZ="$TZ_SEL" date -d "$utc_iso UTC" "+%a %d %H:%M" 2>/dev/null)
    falta=$(secs_to_dhms "$seconds")

    printf "  %-20s %-17s %s\n" "$display" "$local_time" "$falta"
done
printf "\n"
