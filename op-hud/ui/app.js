document.addEventListener('DOMContentLoaded', function () {

}, false)

var voiceLevs = {
    "Shouting": 100,
    "Normal": 66,
    "Whisper": 33
}

var fuelDisplay = true
var vehicleHud = false

$(function () {
    window.addEventListener('message', function (event) {
        let data = event.data
        switch(event.data.action) {
            case "status_update":
                if (data.hp == -100) {
                    data.hp = 0
                }
                
                setCharacterStatusValue("health", data.hp)
                setCharacterStatusValue("water", data.water)
                setCharacterStatusValue("food", data.food)
                setCharacterStatusValue("armour", data.armour)
                setCharacterStatusValue("stamina", data.stamina)
                
                if (display_alco == true) { 
                    setCharacterStatusValue("alcohol", data.alcohol)
                }
                
                break;
            case "voice_update":
                if (data.talking == 1) {
                    talkingState(true)
                } else {
                    talkingState(false)
                }
                setCharacterStatusValue("mic", voiceLevs[data.voicelev])
                break;
            case "speed_update":
                if (vehicleHud == false) {
                    toggleVehicleHud(true)
                    vehicleHud = true
                }
                setVehicleRPM(data.rpm)
                setVehicleSpeed(data.speed)
                break;
            case "vehicle_update":
                if (vehicleHud == false) {
                    toggleVehicleHud(true)
                    vehicleHud = true
                }
                setStreet(data.street)
                Engine(data.engine)
                setFuelLevel(data.fuel)
                break;
            case "hide_vehicle":
                if (vehicleHud == true) {
                    toggleVehicleHud(false)
                    vehicleHud = false
                }
                break;
            case "hud_display":
                toggleHud(true)
                break;
            case "settings_apply":
                if (data.fuelDisp == false) {
                    hideFuel()
                    fuelDisplay == false
                }
                if (data.alcohol == false) {
                    display_alco = false
                    RemoveItem("alcohol")
                }
                def_settings = data.defSettings
                setLicense(data.id)
                setLanguage(data.language)
                setFontAwesome(data.url)
                setCorner(data.cornerTop, data.cornerDiscord, data.logo)
                seatbeltState(data.seatbelt)
                break;
            case "open_settings":
                openSettings()
                break;
            case "doorlock":
                DoorLock(data.state)
                break;
            case "seatbelt_on":
                playAudio("seatbelt-on")
                SeatBelt(true)
                break;
            case "seatbelt_off":
                playAudio("seatbelt-off")
                SeatBelt(false)
                break;
            case "start_progressbar":
                startProgressbar(data.time, data.description)
                break;
            case "stop_progressbar":
                stopProgressbar()
                break;
            case "add_notify":
                addNotify(data.type, data.time, data.text)
                break;
            case "show_oxygen":
                toggleOxygen(true)
                break;
            case "hide_oxygen":
                toggleOxygen(false)
                break;
            case "update_oxygen":
                setOxygenValue(data.value)
                break;
            case "hide_hud":
                toggleHud(false)
                break;
            case "show_hud":
                toggleHud(true)
                break;
            case "aspectRatio":
                setupAspectRatio(data.minimap)
                break;
        }
    })

})