# streamlined-weather
Streamlined Weather info, right on your desktop
## The Problem
Most weather apps are clunky, with bloated User Interfaces.
I wanted an easy to use, quick weather tool that gives you info you need
## How It Works
Streamlined Weather intends to simplify user experience
Get the info you want, instantly
Get info in a single command
## Roadmap
MVP goal - allow user to access weather info of their choosing for a location they enter
Future plans - more user customizability, scheduling of info sending
## Tech Stack
Utilizes:
-Bash scripting
-curl
-awk
-OpenMeteo API (https://open-meteo.com/)
-jq
## Setup
After installing the repository:
Ensure that the jq package is installed (linux install: sudo apt install jq)
Open the file containing streamlinedweather.sh
To run: use ./streamlinedweather.sh [args]
Example: 
./streamlinedweather.sh today
Output:
Today's weather for West Lafayette, Indiana:
Current Temperature: 68.0 F
Current Wind Speed: 10 mph
Example:
./streamlinedweather.sh set city 'West Lafayette'
This will update the default city to 'West Lafayette'
./streamlinedweather.sh set state 'Indiana'
Ensure the state is also updated
./streamlinedweather.sh today
Will display info for West Lafayette, Indiana
##Roadmap
- [x] fetch the weather data and have it display
- [x] make weather data display cleanly
- [x] allow user to set default location
- [x] allow user to set default units
- [x] implement usage guide
##Link to video walkthrough
ADD ME!
