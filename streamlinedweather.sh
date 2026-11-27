#!/bin/bash
# Initial - Allow user to get today's weather info for a specific location.
# Command format - streamlinedweather today [location] [-tags]

if [[ "$1" == "today" ]]; then
    if [[ -z "$2" ]]; then #Checks if empty
        echo "Please provide a location."
        exit 1
    fi

    QUERY="${2// /%20}"
    GEOLOCATION=$(curl -s "https://geocoding-api.open-meteo.com/v1/search?name=${QUERY}&count=1&format=json")
    LAT=$(echo "$GEOLOCATION" | jq -r '.results[0].latitude')
    LON=$(echo "$GEOLOCATION" | jq -r '.results[0].longitude')
    NAME=$(echo "$GEOLOCATION" | jq -r '.results[0].name')

    if [[ -z "$LAT" || -z "$LON" ]]; then
        echo "City not found."
        exit 1
    fi
    WEATHER=$(curl -s "https://api.open-meteo.com/v1/forecast?latitude=${LAT}&longitude=${LON}&current=temperature_2m,wind_speed_10m,weather_code")

    echo "Weather for $NAME today:"
    echo "$WEATHER" | jq '{temp: .current.temperature_2m, wind: .current.wind_speed_10m, code: .current.weather_code}'
else
    echo "BAD"
fi

