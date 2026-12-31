// WeatherStore.qml
// Loads the weather from open-meteo.com (free, no account). The place is chosen
// in the panel (Config.weather) or estimated from the public IP address with
// geojs.io. Requests are only made while the bar, which shows the temperature,
// or a page with the weather is open.

// ---------- Imports ----------
pragma Singleton

import QtQuick
import Quickshell
import qs.config
// ---------- Imports ----------

Singleton {
    // ---------- Properties ----------
    id: store
    // ---------- Properties ----------

    // ---------- Options ----------
    readonly property int maxAge: 15 * 60 * 1000
    readonly property int timeout: 10 * 1000
    // ---------- Options ----------

    // ---------- State ----------
    readonly property bool automatic: !Config.weather.place?.name
    property var place: null            // { name, latitude, longitude }
    // Answer of open-meteo.com. "hourly" are the next 24 hours, "week" all hours
    // of the seven days, beginning today at midnight. "all" are the daily values
    // including the past days of the week, "daily" begins today. "allHours"
    // goes with "all".
    property var weather: null
    property date updated: new Date(0)
    property bool loading: false
    property string error
    property var matches: []            // results of the place search
    property string searchError
    // Date (2026-12-24) and hour at the place, from the clock: "current.time" of
    // the answer is up to "maxAge" old and would still say 23 just after midnight.
    readonly property string now: weather
        ? new Date(clock.date.getTime() + weather.utc_offset_seconds * 1000).toISOString() : ""
    readonly property string date: now.slice(0, 10)
    readonly property int hour: now ? Number(now.slice(11, 13)) : -1
    // Answers to outdated requests are ignored.
    property int run: 0
    property int searchRun: 0

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
    // ---------- State ----------

    // ---------- Requests ----------
    function request(url, onDone, onError) {
        const http = new XMLHttpRequest();
        const timer = timeoutTimer.createObject(store);
        let finished = false;
        function finish(callback, value) {
            if (finished)
                return;
            finished = true;
            timer.destroy();
            callback(value);
        }
        timer.triggered.connect(() => {
            finish(onError);
            http.abort();
        });
        http.onreadystatechange = () => {
            if (http.readyState !== XMLHttpRequest.DONE)
                return;
            let answer = null;
            try {
                answer = http.status === 200 ? JSON.parse(http.responseText) : null;
            } catch (problem) {
                // handled as an error below
            }
            if (answer)
                finish(onDone, answer);
            else
                finish(onError);
        };
        http.open("GET", url);
        http.send();
    }

    Component {
        id: timeoutTimer
        Timer {
            interval: store.timeout
            running: true
        }
    }

    // 24 hours beginning with the current one. Times look like 2026-12-24T18:15.
    function nextHours(week, now) {
        const start = Math.max(0, week.time.indexOf(now.slice(0, 13) + ":00"));
        const part = {};
        for (const name in week)
            part[name] = week[name].slice(start, start + 24);
        return part;
    }
    // ---------- Requests ----------

    // ---------- Weather ----------
    function refresh(force) {
        if (!force && (loading || Date.now() - updated.getTime() < maxAge))
            return;
        const current = ++run;
        loading = true;
        error = "";
        function fail(message) {
            if (current !== run)
                return;
            loading = false;
            error = message;
        }
        function load(found) {
            if (current !== run)
                return;
            // Two decimals are about one kilometer, more is not needed.
            request("https://api.open-meteo.com/v1/forecast"
                + "?latitude=" + found.latitude.toFixed(2) + "&longitude=" + found.longitude.toFixed(2)
                + "&current=temperature_2m,apparent_temperature,relative_humidity_2m,is_day,weather_code,wind_speed_10m"
                + "&hourly=temperature_2m,weather_code,precipitation_probability,is_day"
                + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset"
                + "&timezone=auto&forecast_days=7&past_days=6",
                answer => {
                    if (current !== run)
                        return;
                    if (!answer.current || !answer.hourly || !answer.daily)
                        return fail("The weather service sent an unexpected answer");
                    place = found;
                    // The past days are only for "all".
                    const today = Math.max(0, answer.daily.time.indexOf(answer.current.time.slice(0, 10)));
                    answer.all = answer.daily;
                    answer.daily = {};
                    for (const name in answer.all)
                        answer.daily[name] = answer.all[name].slice(today);
                    answer.allHours = answer.hourly;
                    answer.week = {};
                    for (const name in answer.hourly)
                        answer.week[name] = answer.hourly[name].slice(today * 24);
                    answer.hourly = nextHours(answer.week, answer.current.time);
                    weather = answer;
                    updated = new Date();
                    loading = false;
                }, () => fail("The weather service cannot be reached"));
        }

        if (Config.weather.place?.name) {
            load(Config.weather.place);
            return;
        }
        request("https://get.geojs.io/v1/ip/geo.json", answer => {
            const latitude = Number(answer.latitude), longitude = Number(answer.longitude);
            if (!answer.latitude || !answer.longitude || isNaN(latitude) || isNaN(longitude))
                return fail("Your location could not be estimated, please choose a place");
            load({ name: answer.city || answer.region || answer.country || "Unknown place",
                latitude: latitude, longitude: longitude });
        }, () => fail("Your location could not be estimated, please choose a place"));
    }
    // ---------- Weather ----------

    // ---------- Place ----------
    function search(text) {
        const current = ++searchRun;
        searchError = "";
        matches = [];
        if (text.trim().length < 2)
            return;
        request("https://geocoding-api.open-meteo.com/v1/search?count=5&language=en&format=json&name="
            + encodeURIComponent(text.trim()), answer => {
            if (current !== searchRun)
                return;
            matches = answer.results ?? [];
            if (matches.length === 0)
                searchError = "No place found";
        }, () => {
            if (current === searchRun)
                searchError = "The search cannot be reached";
        });
    }

    function choose(match) {
        Config.weather.place = { name: match.name, latitude: match.latitude, longitude: match.longitude };
        changePlace();
    }

    function useAutomatic() {
        Config.weather.place = null;
        changePlace();
    }

    // Never shows the weather of the previous place under the new choice.
    function changePlace() {
        clearSearch();
        place = Config.weather.place;
        weather = null;
        refresh(true);
    }

    function clearSearch() {
        searchRun++;
        matches = [];
        searchError = "";
    }
    // ---------- Place ----------

    // ---------- Icons and Names ----------
    // WMO weather codes, see open-meteo.com/en/docs
    function describe(code) {
        if (code === 0) return "Clear sky";
        if (code === 1) return "Mostly clear";
        if (code === 2) return "Partly cloudy";
        if (code === 3) return "Overcast";
        if (code === 45 || code === 48) return "Fog";
        if (code >= 51 && code <= 57) return "Drizzle";
        if (code === 66 || code === 67) return "Freezing rain";
        if (code === 65) return "Heavy rain";
        if (code >= 61 && code <= 63) return "Rain";
        if (code >= 71 && code <= 77) return "Snow";
        if (code >= 80 && code <= 82) return "Rain showers";
        if (code === 85 || code === 86) return "Snow showers";
        if (code === 95) return "Thunderstorm";
        if (code === 96 || code === 99) return "Thunderstorm with hail";
        return "Unknown";
    }

    function icon(code, isDay) {
        const glyph = code <= 1 ? (isDay ? 0xf0599 : 0xf0594)       // sun, moon
            : code === 2 ? (isDay ? 0xf0595 : 0xf0f31)              // sun or moon with cloud
            : code === 3 ? 0xf0590                                  // cloud
            : code <= 48 ? 0xf0591                                  // fog
            : code === 65 || code === 82 ? 0xf0596                  // heavy rain
            : code === 66 || code === 67 ? 0xf067f                  // freezing rain
            : code <= 63 || code === 80 || code === 81 ? 0xf0597    // rain
            : code <= 77 || code === 85 || code === 86 ? 0xf0598    // snow
            : code === 95 ? 0xf067e                                 // thunderstorm
            : 0xf0592;                                              // hail
        return String.fromCodePoint(glyph);
    }
    // ---------- Icons and Names ----------
}
