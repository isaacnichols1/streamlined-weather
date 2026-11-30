#!/bin/bash
#Command format - ./streamlinedweather today [city] [state] [-tags]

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
#Grabs the script directory and settings file name
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
file="$SCRIPT_DIR/settings.txt"
#Gets weather for today
if [[ "$1" == "today" ]]; then
    #settings order is tempunit, windunit, default city, default state
    DEFAULT_CITY=$(awk "NR==3" "$file")
    DEFAULT_STATE=$(awk "NR==4" "$file")
    TEMPPULL=$(awk "NR==1" "$file")
    if [[ "$TEMPPULL" == "F" ]]; then
	TEMPUNIT="fahrenheit"
    else
	TEMPUNIT="celsius"
    fi
    WINDUNIT=$(awk "NR==2" "$file")

    CITY="${2:-$DEFAULT_CITY}"
    if [[ -n $2 && -z $3 ]]; then
	STATE="${3:-}"
    else
	STATE="${3:-$DEFAULT_STATE}"
    fi
    #State name is formatted
    STATE_UPPER="${STATE^^}"
    if [[ -n "$STATE" ]]; then
        STATE_UPPER="${STATE^^}"
        if [[ -n "${STATES[$STATE_UPPER]}" ]]; then
            STATE="${STATES[$STATE_UPPER]}"
        fi
    fi
    #Formats cityname for usage
    QUERY="${CITY// /%20}"
    GEOLOCATION=$(curl -s "https://geocoding-api.open-meteo.com/v1/search?name=${QUERY}&count=100&format=json")
    if [[ -n "$STATE" ]]; then
	#Parses location data
        LOCATION=$(echo "$GEOLOCATION" | jq -c \
            --arg state "$STATE" \
            '[.results[]? | select(
                (.admin1 // "" | ascii_downcase) == ($state | ascii_downcase)
                or (.admin1_code // "" | ascii_downcase) == ($state | ascii_downcase)
            )][0] // empty')
    else
        LOCATION=$(echo "$GEOLOCATION" | jq -c '.results[0] // empty')
    fi
#Lat and Lon are used for the api call
    LAT=$(echo "$LOCATION" | jq -r '.latitude // empty')
    LON=$(echo "$LOCATION" | jq -r '.longitude // empty')
    NAME=$(echo "$LOCATION" | jq -r '.name // empty')
    STATE_NAME=$(echo "$LOCATION" | jq -r '.admin1 // empty')

    if [[ -z "$LAT" || -z "$LON" ]]; then
        echo -e "City not found.\nIf the city or state has multiple words in its name, put it in parenthesis"
        exit 1
    fi
    #Grabs weather data from OpenMeteo API
    WEATHER=$(curl -s "https://api.open-meteo.com/v1/forecast?latitude=${LAT}&longitude=${LON}&current=temperature_2m,wind_speed_10m&temperature_unit=$TEMPUNIT&wind_speed_unit=$WINDUNIT")

    echo "Weather for $NAME, $STATE_NAME today:"
    echo "$WEATHER" | jq -r \
        --arg temp "$TEMPPULL" \
        --arg wind "$WINDUNIT" \
        '"Current Temperature: \(.current.temperature_2m) °\($temp)\nCurrent Wind Speed: \(.current.wind_speed_10m) \($wind)"'
elif [[ "$1" == "set"  ]]; then #usage: ./streamlinedweather set [setting] [choice]
    if [[ "$2" == "tempunits" ]]; then
	if [[ "$3" == "C" || "$3" == "F" ]]; then
	    sed -i "1s/.*/$3/" "$file"
	else
	    echo -e "Usage: ./streamlinedweather set tempunits [units]\nUse either C or F"
	    exit 1
	fi
    elif [[ "$2" == "windunits" ]]; then 
	if [[ "$3" == "kmh" || "$3" == "mph" ]]; then
	    sed -i "2s/.*/$3/" "$file"
	else
	    echo -e "Usage: ./streamlinedweather set windunits [units]\nUse either kmh or mph"
	    exit 1
	fi
    elif [[ "$2" == "city" ]]; then
	sed -i "3s/.*/$3/" "$file"
    elif [[ "$2" == "state" ]]; then
	sed -i "4s/.*/$3/" "$file"
    else
        echo -e "Usage: ./streamlinedweather set [setting] [choice]\nOptions: tempunits windunits city state"
    fi
elif [[ "$1" == "help" ]]; then
    echo "Streamlined Weather is a helpful script that will quickly get you weather data for a specific location, anywhere in the world."
	echo ""
	echo "Streamlined Weather currently has two features:"
	echo ""
	echo "./streamlinedweather.sh today [city] [state]"
	echo "This command gets the weather for a specific location."
	echo "The city and state parameters are optional. If no city or state parameters are entered, the defaults set in settings are used:"
	echo ""
	echo "./streamlinedweather today"
	echo ""
	echo "If a city and state are entered, the location will be used for that city and state."
	echo ""
	echo "./streamlinedweather today 'West Lafayette' Indiana"
	echo ""
	echo "Make sure to put multiple word places in single quotes."
	echo ""
	echo "If just a city is entered, the first found state will be used:"
	echo ""
	echo "./streamlinedweather today Lafayette -> gets Lafayette, LA"
	echo ""
	echo "./streamlinedweather set [setting] [choice]"
	echo "This command allows you to change the defaults for location and display."
	echo ""
	echo "Temperature Units: tempunits [F or C]"
	echo "Wind Speed Units: windunits [kmh or mph]"
	echo "Default City: city [name]"
	echo "Default State: state [name]"
	echo ""
	echo "Make sure to update both the City and State, otherwise data will be pulled from the new city in the old state."
	echo ""
	echo "This information is stored in settings.txt."
	echo ""
	echo "Thanks for using Streamlined Weather!"
#User usage guide and helpful tips
elif [[ "$1" == "help" ]]; then
    echo -e ""

else
    echo -e "Usage: ./streamlinedweather [command] [args]\nUse ./streamlinedweather.sh help for a list of commands and usages"
fi

