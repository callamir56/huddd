var user_settings = {}

var user_license;
display_alco = true
def_settings = {}

var speedo = null;
var speedoback = null;
var fuel = null;
var fuelback = null;

function seatbeltState(state) {
    if (state === false) {
        $('#seatbelt-off').hide()
        $('#seatbelt-on').hide()
    }
}

function loadHud() {
    speedo = SpeedProgBar();
    speedoback = SpeedProgBarBack();
    fuel = FuelProgBar();
    fuelback = FuelProgBarBack();

    fuelback.set(-0.14)
    fuel.animate(-0.07)
    speedoback.animate(-0.5)

    Engine(false)
    DoorLock(false)
    SeatBelt(false)

    setVehicleSpeed(0)
    setVehicleRPM(0.7)

    updateSpeedometerColors()
    loadUserSettings()
    translatePage()
}

function setFontAwesome(url) {
    let str = `<script src="${url}" crossorigin="anonymous"></script>`
    $('head').append(str);
}

function setLanguage(lang) {
    document.getElementById('language').src = `./locales/${lang}.js`
}

function setLicense(id) {
    user_license = id
    checkStorage(id)
}

function checkStorage(id) {
    if (localStorage) {
        let sets = localStorage.getItem(`${id}_user_settings`)
        if (!sets || sets == null || sets == undefined) {
            user_settings = {
                "status_colors": {
                    "water": def_settings.water,
                    "food": def_settings.food,
                    "health": def_settings.health,
                    "mic": def_settings.mic,
                    "armour": def_settings.armour,
                    "stamina": def_settings.staminacolor,
                    "alcohol": def_settings.alcoholcolor
                },
                "bars": {
                    "shadow": def_settings.barshadow,
                    "color": def_settings.barcolor
                },
                "currectMs": def_settings.measurement,
                "cornerDisp": def_settings.displayCorner,
                "lessDisplay": def_settings.displayLess,
            }
            localStorage.setItem(`${id}_user_settings`, JSON.stringify(user_settings));
            loadHud()
        } else {
            user_settings = localStorage.getItem(`${id}_user_settings`)
            user_settings = JSON.parse(user_settings)
            loadHud()
        }
    }
}

var audioPlayer = null;

function playAudio(name) {
    if (audioPlayer != null) {
        audioPlayer.pause();
    }

    audioPlayer = new Audio("./assetts/" + name + ".ogg");
    audioPlayer.volume = 0.3;
    audioPlayer.play();
}

var globalIds = 1;

function addNotify(type, time, text) {
    let emoji;
    if (type == "error") {
        emoji = '<i class="fa-solid fa-triangle-exclamation"></i>'
    } else if (type == "success") {
        emoji = '<i class="fa-solid fa-circle-check"></i>'
    } else if (type == "info") {
        emoji = '<i class="fa-solid fa-circle-info"></i>'
    }

    let string = `
    <div class="notify ${type}" id="ntf-${globalIds}">
        <div>
            ${emoji}
            <h1>${type}</h1>
        </div>
        <p>${text}</p>
    </div>
    `

    let actual_id = globalIds
    globalIds += 1

    $('#notifications').append(string)
    animateCSS('#ntf-' + actual_id, "fadeInRight")

    setTimeout(function () {
        animateCSS('#ntf-' + actual_id, "fadeOutRight").then((message) => {
            $('#ntf-' + actual_id).hide()
            document.getElementById('ntf-' + actual_id).remove()
        });
    }, time * 1000)
}

function loadUserSettings() {
    document.getElementById('kmh').innerHTML = user_settings.currectMs
    let state = user_settings.cornerDisp
    if (state == true) {
        $('#head').fadeOut()
    } else {
        $('#head').fadeIn()
    }
    loadSettings()
}

function Engine(state) {
    if (state == false) {
        $('#engine-on').hide()
        $('#engine-off').show()
    } else {
        $('#engine-on').show()
        $('#engine-off').hide()
    }
}

function SeatBelt(state) {
    if (state == false) {
        $('#seatbelt-off').show()
        $('#seatbelt-on').hide()
    } else {
        $('#seatbelt-off').hide()
        $('#seatbelt-on').show()
    }
}

function DoorLock(state) {
    if (state == false) {
        $('#lock-red').show()
        $('#lock-green').hide()
    } else {
        $('#lock-red').hide()
        $('#lock-green').show()
    }
}

function setVehicleRPM(value) {
    if (!speedo) return;
    let rpm = value

    if (rpm < 0.1) {
        rpm = 0.0
    }

    rpm = Number(rpm / 2)

    speedo.animate(Number(-rpm))
}

function setVehicleSpeed(value) {
    let vehspeed = Number(value)

    if (user_settings.currectMs == "KMH") {
        vehspeed = vehspeed * 3.6
    } else {
        vehspeed = vehspeed * 2.2
    }
    vehspeed = vehspeed.toFixed(0)

    if (vehspeed > 0 && vehspeed < 10) {
        document.getElementById('speed-1').style.color = "#ffffff6e"
        document.getElementById('speed-2').style.color = "#ffffff6e"
        document.getElementById('speed-3').style.color = "#fff"

        document.getElementById("speed-1").innerHTML = "0";
        document.getElementById("speed-2").innerHTML = "0";
        document.getElementById("speed-3").innerHTML = vehspeed;
    } else if (vehspeed > 10 && vehspeed < 100) {
        document.getElementById('speed-1').style.color = "#ffffff6e"
        document.getElementById('speed-2').style.color = "#fff"
        document.getElementById('speed-3').style.color = "#fff"

        document.getElementById("speed-1").innerHTML = "0";
        document.getElementById("speed-2").innerHTML = vehspeed[0];
        document.getElementById("speed-3").innerHTML = vehspeed[1];
    } else if (vehspeed == 0) {
        document.getElementById('speed-1').style.color = "#ffffff6e"
        document.getElementById('speed-2').style.color = "#ffffff6e"
        document.getElementById('speed-3').style.color = "#ffffff6e"

        document.getElementById("speed-1").innerHTML = "0";
        document.getElementById("speed-2").innerHTML = "0";
        document.getElementById("speed-3").innerHTML = "0";
    } else if (vehspeed > 100) {
        document.getElementById('speed-1').style.color = "#fff"
        document.getElementById('speed-2').style.color = "#fff"
        document.getElementById('speed-3').style.color = "#fff"

        document.getElementById("speed-1").innerHTML = vehspeed[0];
        document.getElementById("speed-2").innerHTML = vehspeed[1];
        document.getElementById("speed-3").innerHTML = vehspeed[2];
    }
}

var character_status = {
    "water": 0,
    "health": 0,
    "food": 0,
    "armour": 0,
    "mic": 0,
    "stamina": 0,
    "alcohol": 0,
}

function updateStatuses() {
    setCharacterStatusValue("health", character_status.health)
    setCharacterStatusValue("food", character_status.food)
    setCharacterStatusValue("armour", character_status.armour)
    setCharacterStatusValue("water", character_status.water)
    setCharacterStatusValue("stamina", character_status.stamina)
    if (display_alco == true) {
        setCharacterStatusValue("alcohol", character_status.alcohol)
    }

}

function setCharacterStatusValue(type, value, index) {
    if (user_settings.lessDisplay == undefined) return;
    value = Number(value).toFixed(0)
    const percentage = 100 - value;
    const offset1 = percentage - 10;
    const offset2 = percentage + 10;
    const opacity = offset1 < -9 ? 1 : 0;
    const opacity2 = value <= 0 ? 0 : 1;

    character_status[type] = value

    if (type == "alcohol" && display_alco != true) return;

    if (value < 20 && value >= 1) {
        document.getElementById(type + '-box').style.animation = "pulse 1.5s infinite"
    } else {
        document.getElementById(type + '-box').style.animation = ""
    }

    if (type == "armour" && value < 1) {
        $('#' + type + '-box').hide()
    }

    if (type != "mic" && type != "stamina" && type != "alcohol" && type != "armour") {
        if (user_settings.lessDisplay == true && value <= 20 && value >= 1) {
            $('#' + type + '-box').show()
        } else if (user_settings.lessDisplay == true && value > 20) {
            $('#' + type + '-box').hide()
        } else if (user_settings.lessDisplay == false && document.getElementById(type + '-box').style.display == "none") {
            if (type == "armour" && value < 1) {
                $('#' + type + '-box').hide()
            } else {
                $('#' + type + '-box').show()
            }
        }
    }

    if (type == "stamina") {
        if (value < 100) {
            $('#' + type + '-box').show()
        } else {
            $('#' + type + '-box').hide()
        }
    }

    if (type == "alcohol" && value < 20) {
        $('#' + type + '-box').hide()
    } else if (type == "alcohol" && value > 20) {
        $('#' + type + '-box').show()
    }

    if (value == 0) {
        $(`#gradient-${type}`).hide();
    } else {
        $(`#gradient-${type}`).show();
        $(`#gradient-${type}`).html(`
            <stop
                offset="${offset1}%"
                style="stop-color:${user_settings.status_colors[type]}; stop-opacity: ${opacity};"
            />
            <stop
                offset="${offset2}%"
                style="stop-color:${user_settings.status_colors[type]}; stop-opacity: ${opacity2};"
            />
        `)
    }
}

function SpeedProgBar() {
    var bar = new ProgressBar.SemiCircle(vehicleSpeedBar, {
        strokeWidth: 6,
        duration: 100,
        color: '#fff',
        easing: 'easeOut',
        trailColor: '#ffffff00',
        trailWidth: 4,
        svgStyle: null,
    });

    return bar;
}

function SpeedProgBarBack() {
    var bar = new ProgressBar.SemiCircle(vehicleSpeedBarBack, {
        strokeWidth: 5,
        duration: 1000,
        color: '#ffffff6e',
        easing: 'easeOut',
        trailColor: '#ffffff00',
        trailWidth: 4,
        svgStyle: null,
    });

    return bar;
}


function FuelProgBar() {
    var bar = new ProgressBar.SemiCircle(vehicleFuelBar, {
        strokeWidth: 2,
        duration: 1000,
        color: '#fff',
        easing: 'easeOut',
        trailColor: '#ffffff00',
        trailWidth: 1,
        svgStyle: null,
    });

    return bar;
}

function FuelProgBarBack() {
    var bar = new ProgressBar.SemiCircle(vehicleFuelBarBack, {
        strokeWidth: 2,
        duration: 1000,
        color: '#ffffff6e',
        easing: 'easeOut',
        trailColor: '#ffffff00',
        trailWidth: 1,
        svgStyle: null,
    });

    return bar;
}

function changeSpeed() {
    let currectMs = user_settings.currectMs
    if (currectMs == "KMH") {
        document.getElementById('m-kmh').innerHTML = "MPH"
        user_settings.currectMs = "MPH"
    } else {
        document.getElementById('m-kmh').innerHTML = "KMH"
        user_settings.currectMs = "KMH"
    }
    updateStorage()
    document.getElementById('kmh').innerHTML = user_settings.currectMs
}

function loadSettings() {
    document.getElementById('color-health').value = user_settings.status_colors.health
    document.getElementById('color-food').value = user_settings.status_colors.food
    document.getElementById('color-water').value = user_settings.status_colors.water
    document.getElementById('color-mic').value = user_settings.status_colors.mic
    document.getElementById('color-armour').value = user_settings.status_colors.armour
    document.getElementById('color-stamina').value = user_settings.status_colors.stamina
    if (display_alco == true) {
        document.getElementById('color-alcohol').value = user_settings.status_colors.alcohol
    }


    document.getElementById('color-shadows').value = user_settings.bars.shadow
    document.getElementById('color-bars').value = user_settings.bars.color

    document.getElementById('vehicleFuelBar').style.filter = `drop-shadow(0px 0px 2px ${user_settings.bars.shadow})`
    document.getElementById('vehicleSpeedBar').style.filter = `drop-shadow(0px 0px 2px ${user_settings.bars.shadow})`
    updateColor("shadows")

    document.getElementById('m-kmh').innerHTML = user_settings.currectMs

    if (user_settings.cornerDisp == true) {
        document.getElementById('display-watermark').checked = true
    } else {
        document.getElementById('display-watermark').checked = false
    }
    if (user_settings.lessDisplay == true) {
        document.getElementById('display-icons').checked = true
    } else {
        document.getElementById('display-icons').checked = false
    }
}

function updateColor(v) {
    let c = document.getElementById('color-' + v).value
    if (v == "bars") {
        user_settings.bars.color = c
        updateSpeedometerColors()
    } else if (v == "shadows") {
        document.getElementById('vehicleFuelBar').style.filter = `drop-shadow(0px 0px 2px ${c})`
        document.getElementById('vehicleSpeedBar').style.filter = `drop-shadow(0px 0px 2px ${c})`
        user_settings.bars.shadow = c
    } else {
        user_settings.status_colors[v] = c
    }
    updateStorage()
    updateStatuses()
}

function updateStorage() {
    localStorage.setItem(`${user_license}_user_settings`, JSON.stringify(user_settings));
}

function updateSpeedometerColors() {
    dc = document.getElementById('vehicleSpeedBar')
    var paths = dc.getElementsByTagName("path");
    for (let i = 0; i < paths.length; i++) {
        if (paths[i].style.strokeDasharray != "") {
            paths[i].style.stroke = user_settings.bars.color
        }
    }
    dc2 = document.getElementById('vehicleFuelBar')
    var paths = dc2.getElementsByTagName("path");
    for (let i = 0; i < paths.length; i++) {
        if (paths[i].style.strokeDasharray != "") {
            paths[i].style.stroke = user_settings.bars.color
        }
    }
}

function cornerTrigger() {
    let state = user_settings.cornerDisp
    if (state == true) {
        user_settings.cornerDisp = false
        $('#head').fadeIn()
    } else {
        user_settings.cornerDisp = true
        $('#head').fadeOut()
    }
    updateStorage()
}

function iconsToggle() {
    let state = user_settings.lessDisplay
    if (state == true) {
        user_settings.lessDisplay = false
    } else {
        user_settings.lessDisplay = true
    }
    updateStorage()
    updateStatuses()
}

function RemoveItem(type) {
    if (type == "alcohol") {
        document.getElementById('alcohol-box').remove()
        let d = document.getElementsByClassName('alco')
        d[0].remove()
    }
}

function resetToDef() {
    user_settings = {
        "status_colors": {
            "water": def_settings.water,
            "food": def_settings.food,
            "health": def_settings.health,
            "mic": def_settings.mic,
            "armour": def_settings.armour,
            "stamina": def_settings.staminacolor,
            "alcohol": def_settings.alcoholcolor
        },
        "bars": {
            "shadow": def_settings.barshadow,
            "color": def_settings.barcolor
        },
        "currectMs": def_settings.measurement,
        "cornerDisp": def_settings.displayCorner,
        "lessDisplay": def_settings.displayLess,
    }
    localStorage.setItem(`${user_license}_user_settings`, JSON.stringify(user_settings));
    loadSettings()
    updateSpeedometerColors()
    loadUserSettings()
    document.getElementById('m-kmh').innerHTML = user_settings.currectMs
    document.getElementById('kmh').innerHTML = user_settings.currectMs
    if (user_settings.cornerDisp == true) {
        document.getElementById('display-watermark').checked = true
    } else {
        document.getElementById('display-watermark').checked = false
    }
    if (user_settings.lessDisplay == true) {
        document.getElementById('display-icons').checked = true
    } else {
        document.getElementById('display-icons').checked = false
    }
    updateStatuses()
}

function talkingState(state) {
    let doc = document.getElementById('mic-icon')
    if (state == true) {
        doc.style.animation = "pulse-mic 2s infinite"
    } else {
        let matrinx = window.getComputedStyle(doc).transform
        let num = matrinx[7] + matrinx[8] + matrinx[9]

        if (num >= 1.1 && num < 1.2) {
            doc.style.animation = "to-zero1 1s"
        } else if (num >= 1.2 && num < 1.3) {
            doc.style.animation = "to-zero2 1s"
        } else if (num >= 1.3) {
            doc.style.animation = "to-zero 1s"
        } else {
            doc.style.animation = ""
        }
    }
}

function openSettings() {
    loadSettings()
    $('#settings-section').show()
    animateCSS('#test', "fadeInDownBig")
}

function closeSettings() {
    animateCSS('#test', "fadeOutDownBig").then((message) => {
        $('#settings-section').hide()
    });
    $.post('https://op-hud/close_settings', JSON.stringify({}));
}


const animateCSS = (element, animation, prefix = 'animate__') =>
    new Promise((resolve, reject) => {
        const animationName = `${prefix}${animation}`;
        const node = document.querySelector(element);

        node.classList.add(`${prefix}animated`, animationName);

        function handleAnimationEnd(event) {
            event.stopPropagation();
            node.classList.remove(`${prefix}animated`, animationName);
            resolve('Animation ended');
        }

        node.addEventListener('animationend', handleAnimationEnd, { once: true });
    });

function translatePage() {
    document.getElementById('settings-head-text').innerHTML = translate.settingshead
    document.getElementById('hud-disp').innerHTML = translate.huddisp
    document.getElementById('hidecorner').innerHTML = translate.hidecorner
    document.getElementById('display-stausicons').innerHTML = translate.displstatus
    document.getElementById('hudstatus').innerHTML = translate.hudstatus
    document.getElementById('armoursetting').innerHTML = translate.arrmoursetting
    document.getElementById('healthsetting').innerHTML = translate.healthsetting
    document.getElementById('foodsetting').innerHTML = translate.foodsetting
    document.getElementById('watersetting').innerHTML = translate.watersetting
    document.getElementById('voicesetting').innerHTML = translate.voicesetting
    document.getElementById('speedometertext').innerHTML = translate.speedometertext
    document.getElementById('barscolors').innerHTML = translate.barscolors
    document.getElementById('bardsshadows').innerHTML = translate.bardsshadows
    document.getElementById('unitofspeed').innerHTML = translate.unitofspeed
    document.getElementById('reset-btn').innerHTML = translate.resetbtn
    document.getElementById("settings-desc").innerHTML = translate.sdesc
    document.getElementById("oxygen-text").innerHTML = translate.oxygen
    document.getElementById("staminasetting").innerHTML = translate.stamina
}

function toggleVehicleHud(state) {
    if (state == true) {
        $('#speedometer2').fadeIn()
        $('#streets').fadeIn()
    } else {
        $('#speedometer2').fadeOut()
        $('#streets').fadeOut()
    }
}

function setStreet(street) {
    document.getElementById('streetname').innerHTML = street
}

function hideFuel() {
    $('#vehicleFuel').hide()
    $('#vehicleFuelBack').hide()
}

function setFuelLevel(value) {
    if (!fuel) return;
    let fuelLev = value
    fuelLev = Number(fuelLev).toFixed(0)
    fuelLev = Number(fuelLev / 5)
    fuelLev = Number(fuelLev).toFixed(0)
    if (fuelLev < 10) {
        fuelLev = "-" + 0 + ".0" + fuelLev
    } else {
        fuelLev = "-" + 0 + "." + fuelLev
    }
    fuel.animate(Number(fuelLev))
}

function setCorner(name, discord, logo) {
    document.getElementById('user_id').innerHTML = name
    document.getElementById('discord_link').innerHTML = discord
    document.getElementById('server_logo').src = logo
}

var progressbar = {}

function startProgressbar(time, desc) {
    time = Number(time)
    progressbar = {}
    progressbar.time = time
    progressbar.desc = desc
    progressbar.cancel = 0

    let string = `
    <div id="progress-texts">
        <h4 id="pr-desc">${desc}</h4>
        <h5 id="pr-percentage">0%</h5>
    </div>
    <span id="progressbar-filling" style="--duration: ${time};"></span>
    `
    $('#progressbar-container').append(string)
    animateCSS('#icons_container', 'fadeOutDown').then((message) => {
        $('#icons_container').hide()
        $('#pr_main').show()
        animateCSS('#pr_main', "fadeInUp")
    })

    updatePercentage()

    setTimeout(function () {

        if (progressbar.cancel == 0) {
            animateCSS('#pr_main', 'fadeOutDown').then((message) => {
                $('#pr_main').hide()
                $('#icons_container').show()
                animateCSS('#icons_container', 'fadeInUp')
                endProgress()
            })
        }

    }, time * 1000 + 2000)
}

function stopProgressbar() {
    progressbar.cancel = 1
    animateCSS('#pr_main', 'fadeOutDown').then((message) => {
        $('#pr_main').hide()
        $('#icons_container').show()
        animateCSS('#icons_container', 'fadeInUp')
        endProgress()
    })
    endProgress()
}

function endProgress() {
    setTimeout(function () {
        document.getElementById('progressbar-container').innerHTML = "";
        if (progressbar.cancel == 0) {
            $.post('https://op-hud/progressbarFinish', JSON.stringify({}));
        }
        progressbar = {}
    }, 200)
}

function updatePercentage() {
    let el = document.getElementById('progressbar-filling')
    if (!el) return;

    let percent = el.offsetWidth
    percent = 100 * percent / 436
    percent = percent.toFixed(0)

    document.getElementById('pr-percentage').innerHTML = percent + "%"

    if (progressbar && progressbar.cancel == 0) {
        setTimeout(function () {
            updatePercentage()
        }, 100)
    }
}

function toggleOxygen(toggle) {
    if (toggle == true) {
        $('#oxygen').fadeIn()
    } else {
        $('#oxygen').fadeOut()
    }
}

var oldOxygenValue = 100
var animationInprogress = false

function setOxygenValue(value) {
    let doc = document.getElementById('oxygen-bar')
    if (value == 100 && oldOxygenValue < 99) {
        doc.style.animation = "pr-less-p 1s ease-out forwards"
        animationInprogress = true
        setTimeout(function () {
            animationInprogress = false
            doc.style.animation = ""
        }, 1000)
    } else if (value < 5) {
        document.getElementById('oxygen-bar').style.width = "0%"
    } else {
        if (animationInprogress == false) {
            document.getElementById('oxygen-bar').style.width = value + "%"
        }
    }
    oldOxygenValue = value
}

function toggleHud(state) {
    if (state == true) {
        $('body').fadeIn()
    } else {
        $('body').fadeOut()
    }
}

function setupAspectRatio(minimap) {
    let height = minimap.height.toFixed(0)
    let top = Number(minimap.y.toFixed(0)) + Number(height) - 41
    let left = minimap.x.toFixed(0)
    let width = Number(minimap.width.toFixed(0)) - 26

    $("#streets").css("width", width + "px");
    $("#streets").css("top", top + "px");
    $("#streets").css("left", left + "px");
}