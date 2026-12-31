// Globe.qml
// Wireframe globe that is turned by dragging. Lines on the far side shine
// through faintly. Places are { name, lat, lon, label }.

// ---------- Imports ----------
import QtQuick
import qs
// ---------- Imports ----------

Item {
    // ---------- Properties ----------
    id: globe
    property var places: []
    property string selectedName
    signal placeClicked(string name)
    // ---------- Properties ----------

    // ---------- View ----------
    // Coordinates in the middle of the visible side
    property real longitude: 10
    property real latitude: 25
    readonly property real radius: Math.max(10, Math.min(width, height) / 2 - 24)

    // Turns the shorter way around.
    function turnTo(lat, lon) {
        turnLongitude.to = longitude + ((lon - longitude) % 360 + 540) % 360 - 180;
        turnLatitude.to = Math.max(-80, Math.min(80, lat));
        turn.restart();
    }

    ParallelAnimation {
        id: turn
        NumberAnimation {
            id: turnLongitude
            target: globe
            property: "longitude"
            duration: 700
            easing.type: Easing.InOutCubic
        }
        NumberAnimation {
            id: turnLatitude
            target: globe
            property: "latitude"
            duration: 700
            easing.type: Easing.InOutCubic
        }
    }
    // ---------- View ----------

    // ---------- Lines ----------
    function toVector(lat, lon) {
        const phi = lat * Math.PI / 180, lambda = lon * Math.PI / 180;
        return [Math.cos(phi) * Math.cos(lambda), Math.cos(phi) * Math.sin(lambda), Math.sin(phi)];
    }

    // Long edges get points in between, so they follow the curve of the globe.
    function smooth(points) {
        const line = [points[0]];
        for (let i = 1; i < points.length; i++) {
            const a = points[i - 1], b = points[i];
            const steps = Math.max(1, Math.ceil(Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]) / 0.09));
            for (let step = 1; step <= steps; step++) {
                const mixed = [0, 1, 2].map(axis => a[axis] + (b[axis] - a[axis]) * step / steps);
                const size = Math.hypot(...mixed);
                line.push(mixed.map(value => value / size));
            }
        }
        return line;
    }

    readonly property var coastlines: WorldMap.coastlines.map(text => {
        const points = text.split(" ").map(pair => {
            const [lon, lat] = pair.split(",").map(Number);
            return toVector(lat, lon);
        });
        return smooth([...points, points[0]]);
    })

    readonly property var grid: {
        const lines = [];
        for (let lon = 0; lon < 180; lon += 20) {
            const line = [];
            for (let angle = 0; angle <= 360; angle += 6)
                line.push(toVector(angle, lon));
            lines.push(line);
        }
        for (let lat = -60; lat <= 60; lat += 20) {
            const line = [];
            for (let lon = 0; lon <= 360; lon += 6)
                line.push(toVector(lat, lon));
            lines.push(line);
        }
        return lines;
    }

    // Position on the canvas; z > 0 is the visible side.
    function projector() {
        const phi = latitude * Math.PI / 180, lambda = longitude * Math.PI / 180;
        const sinPhi = Math.sin(phi), cosPhi = Math.cos(phi);
        const sinLambda = Math.sin(lambda), cosLambda = Math.cos(lambda);
        const centerX = width / 2, centerY = height / 2, size = radius;
        return point => {
            const depth = point[0] * cosLambda + point[1] * sinLambda;
            return [centerX + size * (point[1] * cosLambda - point[0] * sinLambda),
                centerY - size * (point[2] * cosPhi - depth * sinPhi),
                point[2] * sinPhi + depth * cosPhi];
        };
    }

    onLongitudeChanged: canvas.requestPaint()
    onLatitudeChanged: canvas.requestPaint()
    onPlacesChanged: canvas.requestPaint()
    onSelectedNameChanged: canvas.requestPaint()

    Connections {
        target: Theme
        function onAccentChanged() { canvas.requestPaint(); }
        function onTextChanged() { canvas.requestPaint(); }
    }

    Canvas {
        // ---------- Properties ----------
        id: canvas
        anchors.fill: parent
        // ---------- Properties ----------
        // ---------- Handlers ----------
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        // ---------- Handlers ----------

        // ---------- Draw Lines ----------
        function drawLines(ctx, lines, front) {
            ctx.beginPath();
            for (const line of lines) {
                let drawing = false;
                for (let i = 1; i < line.length; i++) {
                    if (line[i - 1][2] >= 0 === front && line[i][2] >= 0 === front) {
                        if (!drawing)
                            ctx.moveTo(line[i - 1][0], line[i - 1][1]);
                        ctx.lineTo(line[i][0], line[i][1]);
                        drawing = true;
                    } else {
                        drawing = false;
                    }
                }
            }
            ctx.stroke();
        }
        // ---------- Draw Lines ----------

        // ---------- On Paint ----------
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const project = globe.projector();
            const coast = globe.coastlines.map(line => line.map(project));
            const grid = globe.grid.map(line => line.map(project));

            // ---------- Far Side ----------
            ctx.lineWidth = 1;
            ctx.strokeStyle = Qt.alpha(Theme.text, 0.05);
            drawLines(ctx, grid, false);
            ctx.strokeStyle = Qt.alpha(Theme.accent, 0.16);
            drawLines(ctx, coast, false);
            // ---------- Far Side ----------

            // ---------- Near Side ----------
            ctx.strokeStyle = Qt.alpha(Theme.text, 0.13);
            drawLines(ctx, grid, true);
            ctx.lineWidth = 1.6;
            ctx.strokeStyle = Theme.accent;
            drawLines(ctx, coast, true);
            ctx.strokeStyle = Qt.alpha(Theme.text, 0.35);
            ctx.beginPath();
            ctx.arc(width / 2, height / 2, globe.radius, 0, 2 * Math.PI);
            ctx.stroke();
            // ---------- Near Side ----------

            // ---------- Places ----------
            // The selected one first, others only where their label has room.
            const taken = [];
            const visiblePlaces = globe.places
                .map(place => ({ place: place, at: project(globe.toVector(place.lat, place.lon)) }))
                .filter(entry => entry.at[2] > 0.12)
                .sort((a, b) => (b.place.name === globe.selectedName) - (a.place.name === globe.selectedName)
                    || b.at[2] - a.at[2]);
            ctx.font = "bold 12px '" + Theme.fontMono + "'";
            ctx.textBaseline = "middle";
            for (const { place, at } of visiblePlaces) {
                const selected = place.name === globe.selectedName;
                ctx.fillStyle = Theme.text;
                ctx.beginPath();
                ctx.arc(at[0], at[1], selected ? 5 : 3, 0, 2 * Math.PI);
                ctx.fill();

                // Right of the dot, or left of it at the edge
                const labelWidth = ctx.measureText(place.label).width + 12;
                const left = at[0] + 7 + labelWidth > width - 4 ? at[0] - 7 - labelWidth : at[0] + 7;
                const box = { x: left, y: at[1] - 10, w: labelWidth, h: 20 };
                if (taken.some(other => box.x < other.x + other.w && other.x < box.x + box.w
                        && box.y < other.y + other.h && other.y < box.y + box.h))
                    continue;
                taken.push(box);
                ctx.fillStyle = selected ? Theme.accent : Qt.alpha(Theme.bg, 0.8);
                ctx.beginPath();
                ctx.roundedRect(box.x, box.y, box.w, box.h, 10, 10);
                ctx.fill();
                ctx.fillStyle = selected ? Theme.accentText : Theme.text;
                ctx.fillText(place.label, box.x + 6, at[1] + 1);
            }
            // ---------- Places ----------
        }
        // ---------- On Paint ----------
    }
    // ---------- Lines ----------

    // ---------- Mouse ----------
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property real lastX: 0
        property real lastY: 0
        property real moved: 0

        onPressed: event => {
            turn.stop();
            lastX = event.x;
            lastY = event.y;
            moved = 0;
        }
        onPositionChanged: event => {
            const degrees = 180 / Math.PI / globe.radius;
            globe.longitude -= (event.x - lastX) * degrees;
            globe.latitude = Math.max(-80, Math.min(80, globe.latitude + (event.y - lastY) * degrees));
            moved += Math.abs(event.x - lastX) + Math.abs(event.y - lastY);
            lastX = event.x;
            lastY = event.y;
        }
        onClicked: event => {
            if (moved > 4)
                return;
            const project = globe.projector();
            const near = globe.places
                .map(place => ({ name: place.name, at: project(globe.toVector(place.lat, place.lon)) }))
                .filter(entry => entry.at[2] > 0)
                .map(entry => ({ name: entry.name, away: Math.hypot(entry.at[0] - event.x, entry.at[1] - event.y) }))
                .sort((a, b) => a.away - b.away)[0];
            if (near && near.away < 16)
                globe.placeClicked(near.name);
        }
    }
    // ---------- Mouse ----------
}
