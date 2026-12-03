import { showError, showInfo } from "./warning.js";
import { checkRanges } from "./form.js";

const $canvas = $("#canvas");
const canvas = $canvas[0];
const ctx = canvas.getContext('2d');

let allPoints = [];

canvas.width = 600;
canvas.height = 600;

const width = canvas.width;
const height = canvas.height;
const centerX = width / 2;
const centerY = height / 2;
const padding = 60;
const maxR = (Math.min(width, height) - 2 * padding) / 2;
const R = maxR * 0.85;

function drawCanvas(currentR = R) {
    ctx.clearRect(0, 0, width, height);

    ctx.strokeStyle = '#eee';
    ctx.lineWidth = 1;

    for (let i = -5; i <= 5; i++) {
        const x = centerX + i * (currentR / 3);
        if (x > 0 && x < width) {
            ctx.beginPath();
            ctx.moveTo(x, 0);
            ctx.lineTo(x, height);
            ctx.stroke();
        }
        const y = centerY - i * (currentR / 3);
        if (y > 0 && y < height) {
            ctx.beginPath();
            ctx.moveTo(0, y);
            ctx.lineTo(width, y);
            ctx.stroke();
        }
    }

    ctx.fillStyle = 'rgba(49, 152, 254, 0.75)';
    ctx.strokeStyle = '#4A90D9';
    ctx.lineWidth = 2;

    ctx.fillRect(centerX, centerY, -currentR / 2, -currentR);
    ctx.strokeRect(centerX, centerY, -currentR / 2, -currentR);

    ctx.beginPath();
    ctx.moveTo(centerX, centerY);
    ctx.arc(centerX, centerY, currentR, Math.PI, Math.PI / 2, true);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(centerX, centerY);
    ctx.lineTo(centerX + currentR / 2, centerY);
    ctx.lineTo(centerX, centerY + currentR);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    ctx.strokeStyle = 'white';
    ctx.lineWidth = 2;

    ctx.beginPath();
    ctx.moveTo(0, centerY);
    ctx.lineTo(width, centerY);
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(centerX, 0);
    ctx.lineTo(centerX, height);
    ctx.stroke();

    ctx.fillStyle = 'white';

    ctx.beginPath();
    ctx.moveTo(width - 10, centerY - 5);
    ctx.lineTo(width, centerY);
    ctx.lineTo(width - 10, centerY + 5);
    ctx.fill();

    ctx.beginPath();
    ctx.moveTo(centerX - 5, 10);
    ctx.lineTo(centerX, 0);
    ctx.lineTo(centerX + 5, 10);
    ctx.fill();

    ctx.font = "26px monospace";
    ctx.fillStyle = 'white';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'top';

    ctx.fillText('X', width - 20, centerY + 10);
    ctx.fillText('Y', centerX + 10, 5);

    const labels = [
        { v: -currentR, l: '-R' },
        { v: -currentR / 2, l: '-R/2' },
        { v: currentR / 2, l: 'R/2' },
        { v: currentR, l: 'R' }
    ];

    labels.forEach(item => {
        const x = centerX + item.v;
        if (x > 0 && x < width) {
            ctx.textBaseline = 'top';
            ctx.fillStyle = 'white';
            ctx.fillText(item.l, x, centerY + 6);
            ctx.strokeStyle = 'white';
            ctx.beginPath();
            ctx.moveTo(x, centerY - 4);
            ctx.lineTo(x, centerY + 4);
            ctx.stroke();
        }
        const y = centerY - item.v;
        if (y > 0 && y < height) {
            ctx.textBaseline = 'middle';
            ctx.textAlign = 'right';
            ctx.fillStyle = 'white';
            ctx.fillText(item.l, centerX - 8, y);
            ctx.strokeStyle = 'white';
            ctx.beginPath();
            ctx.moveTo(centerX - 4, y);
            ctx.lineTo(centerX + 4, y);
            ctx.stroke();
        }
    });

    ctx.textBaseline = 'top';
    ctx.fillStyle = 'white';
    ctx.textAlign = 'center';
    ctx.fillText('0', centerX, centerY + 6);
}

$canvas.on('click', (e) => {
    if (!isNaN(canvas.dataset.x)) {
        return;
    }

    const rect = canvas.getBoundingClientRect();
    
    const canvasX = (e.clientX - rect.left) * (canvas.width / rect.width);
    const canvasY = (e.clientY - rect.top) * (canvas.height / rect.height);

    const r = Number($("input[name='r']").val().replace(',', '.'));

    if (!r || isNaN(r)) {
        showInfo("Предупреждение", "R должно быть числом.");
        return;
    }

    const plane = transformCanvasToPlane(canvasX, canvasY, r);
    const x = Math.round(plane.x)
    const y = plane.y

    console.log(`Plane coords: (${x}, ${y})`);

    if (checkRanges(x, y, r)) {
        makeRequest(x, y, r);
    }
});

function transformCanvasToPlane(clickX, clickY, r) {
    const dx = clickX - centerX;
    const dy = clickY - centerY;
    const scale = R / r; 
    
    const planeX = dx / scale;
    const planeY = -dy / scale; 
    
    return { x: planeX, y: planeY };
}

function drawPoint(x, y, r, isHit) {
    const scale = R / r; 
    const pixelX = centerX + x * scale;
    const pixelY = centerY - y * scale; 

    ctx.beginPath();
    ctx.arc(pixelX, pixelY, 7, 0, 2 * Math.PI);
    ctx.fillStyle = isHit ? "#09a53d" : "#a50909";
    ctx.fill();
    ctx.strokeStyle = 'white';
    ctx.stroke();
    
    console.log(`drawn: x=${x}, y=${y}, r=${r}, hit=${isHit}`);
}

async function makeRequest(x, y, r) {
    try {
        const form = $('<form>', {
            action: "controller",
            method: "POST"
        })
        
        const args = { 
            x: x, 
            y: y, 
            r: r
        };

        Object.entries(args).forEach(([key, value]) => {
            $('<input>').attr({
                type: "hidden",
                name: key,
                value: value
            }).appendTo(form);
        })
        form.appendTo('body').submit();
    } catch (error) {
        showError(error.message);
    };
}


$(document).ready(function () {
    drawCanvas();
    drawAllPoints();
})

function drawAllPoints() {
    const pointsScript = document.getElementById("session-points");

    if (pointsScript) {
        try {
            const rawPoints = JSON.parse(pointsScript.textContent);
            
            allPoints = rawPoints.map(p => ({
                x: p.x,
                y: p.y,
                r: p.r,
                isHit: p.isInArea
            }));
        } catch (e) {
            console.error("Ошибка парсинга точек из JSON", e);
        }
    }

    allPoints.forEach(p => drawPoint(p.x, p.y, p.r, p.isHit));
}