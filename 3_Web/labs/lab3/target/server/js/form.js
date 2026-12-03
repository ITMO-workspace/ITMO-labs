import { showError } from './warning.js';

$("#main-form").on("submit", (e) => {
    const xStr = $("select[name='x']").val();
    const yStr = $("input[name='y']").val().trim();
    const rStr = $("input[name='r']").val().trim();

    if (checkFormData(xStr, yStr, rStr) === false) {
        e.preventDefault();
        return;
    }
});

export function checkRanges(x, y, r) {
    if (!(Number.isInteger(x) && x >= -4 && x <= 4)) {
        console.log(x);
        showError("X должен быть целым числом в диапазоне от -4 до 4.");
        return false;
    }
    if (y <= -3 || y >= 5) {
        showError("Y должен быть в диапазоне от -3 до 5.");
        return false;
    }
    if (r < 1 || r > 4) {
        showError("R должен быть в диапазоне от 1 до 4.");
        return false;
    }
    return true
}

function checkFormData(xStr, yStr, rStr) {
    if (!xStr || !yStr || !rStr) {
        showError("Пожалуйста, заполните все поля (X, Y, R).");
        return false;
    }

    const x = parseInt(xStr);
    const y = parseFloat(yStr.replace(',', '.'));
    const r = parseFloat(rStr.replace(',', '.'));
    
    if (isNaN(y) || isNaN(r)) {
        showError("Y и R должны быть числами.");
        return false;
    }
    if (!checkRanges(x, y, r)) {
        return false
    }
    return true;
}