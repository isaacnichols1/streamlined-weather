#!/bin/bash
# Initial - Allow user to get today's weather info for a specific location.
# Command format - streamlinedweather today [city] [state] [-tags]

#Declares the abbreviation for states so that the state abbreviation can be used
declare -A STATES=(
    [AL]="Alabama"
    [AK]="Alaska"
    [AZ]="Arizona"
    [AR]="Arkansas"
    [CA]="California"
    [CO]="Colorado"
    [CT]="Connecticut"
    [DE]="Delaware"
    [FL]="Florida"
    [GA]="Georgia"
    [HI]="Hawaii"
    [ID]="Idaho"
    [IL]="Illinois"
    [IN]="Indiana"
    [IA]="Iowa"
    [KS]="Kansas"
    [KY]="Kentucky"
    [LA]="Louisiana"
    [ME]="Maine"
    [MD]="Maryland"
    [MA]="Massachusetts"
    [MI]="Michigan"
    [MN]="Minnesota"
    [MS]="Mississippi"
    [MO]="Missouri"
    [MT]="Montana"
    [NE]="Nebraska"
    [NV]="Nevada"
    [NH]="New Hampshire"
    [NJ]="New Jersey"
    [NM]="New Mexico"
    [NY]="New York"
    [NC]="North Carolina"
    [ND]="North Dakota"
    [OH]="Ohio"
    [OK]="Oklahoma"
    [OR]="Oregon"
    [PA]="Pennsylvania"
    [RI]="Rhode Island"
    [SC]="South Carolina"
    [SD]="South Dakota"
    [TN]="Tennessee"
    [TX]="Texas"
    [UT]="Utah"
    [VT]="Vermont"
    [VA]="Virginia"
    [WA]="Washington"
    [WV]="West Virginia"
    [WI]="Wisconsin"
    [WY]="Wyoming"
)

if [[ "$1" == "today" ]]; then
    if [[ -z "$2" ]]; then #Checks if empty
        echo "Usage: streamlinedweather today [city] [state]" #Change this later so that it will accept the "default" value if these are empty
        exit 1
    fi
    CITY="$2"
    STATE="${3:-}"
    STATE_UPPER="${STATE^^}"
    if [[ -n "$STATE" ]]; then
        STATE_UPPER="${STATE^^}"
        if [[ -n "${STATES[$STATE_UPPER]}" ]]; then
            STATE="${STATES[$STATE_UPPER]}"
        fi
    fi
    QUERY="${CITY// /%20}"
    GEOLOCATION=$(curl -s "https://geocoding-api.open-meteo.com/v1/search?name=${QUERY}&count=100&format=json")
    if [[ -n "$STATE" ]]; then
        LOCATION=$(echo "$GEOLOCATION" | jq -c \
            --arg state "$STATE" \
            '[.results[]? | select(
                (.admin1 // "" | ascii_downcase) == ($state | ascii_downcase)
                or (.admin1_code // "" | ascii_downcase) == ($state | ascii_downcase)
            )][0] // empty')
    else
        LOCATION=$(echo "$GEOLOCATION" | jq -c '.results[0] // empty')
    fi

    LAT=$(echo "$LOCATION" | jq -r '.latitude // empty')
    LON=$(echo "$LOCATION" | jq -r '.longitude // empty')
    NAME=$(echo "$LOCATION" | jq -r '.name // empty')
    STATE_NAME=$(echo "$LOCATION" | jq -r '.admin1 // empty')

    if [[ -z "$LAT" || -z "$LON" ]]; then
        echo "City not found."
        exit 1
    fi
    WEATHER=$(curl -s "https://api.open-meteo.com/v1/forecast?latitude=${LAT}&longitude=${LON}&current=temperature_2m,wind_speed_10m,weather_code")

    echo "Weather for $NAME, $STATE_NAME today:"
    echo "$WEATHER" | jq -r '"Current Temperature: \(.current.temperature_2m) °C\nCurrent Wind Speed: \(.current.wind_speed_10m) KM/H"'
else
    echo -e "Usage: streamlinedweather [command] [args]\nFor today's weather, use streamlinedweather today [city] [state]"
fi

