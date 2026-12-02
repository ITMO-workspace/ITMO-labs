import { showError, showInfo } from "./warning.js";
import { checkRanges } from "./form.js";

const $canvas = $("#canvas");
const canvas = $canvas[0];
const ctx = canvas.getContext('2d');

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

drawCanvas();

$canvas.on('click', (e) => {
    const el = e.currentTarget;
    const rect = canvas.getBoundingClientRect();
    const x = (e.clientX - rect.left) * (el.width  / rect.width);
    const y = (e.clientY - rect.top)  * (el.height / rect.height);

    const r = $("input[name='r']").val();

    console.log(`Clicked at: (${x}, ${y})`);
    if (r !== undefined && r !== null && r.trim() !== "") {
        if (checkRanges(x, y, r)) {
            drawPoint(x, y);
            makeRequest(x, y, r);
        }
    } else {
        showInfo("Предупреждение", "Значение R должно быть задано.");
    }
})

function drawPoint(x, y) {
    ctx.beginPath()
    ctx.arc(x, y, 6, 0, Math.PI*2);
    ctx.fillStyle = 'red';
    ctx.fill()
    ctx.closePath()
}

async function makeRequest(x, y, r) {
    try {
        const response = await fetch("/controller", {method: 'POST', body: JSON.stringify({x: x, y: y, r: r})})
        if (!response.ok) {
            throw new Error(`Response status: ${response.status}`);
        }
    } catch (error) {
        showError(error.message);
    };
}