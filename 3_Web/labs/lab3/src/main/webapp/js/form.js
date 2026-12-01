import { showError } from './warning.js';

export function bindEventListeners() {
    const $form = $("#main-form");

    $form.on("submit", (e) => {
        const x = $("select[name='x']").val();
        const yRaw = $("input[name='y']").val().trim();
        const rRaw = $("input[name='r']").val().trim();

        if (!x || !yRaw || !rRaw) {
            e.preventDefault();
            showError("Пожалуйста, заполните все поля (X, Y, R).");
            return;
        }

        const y = parseFloat(yRaw.replace(',', '.'));
        const r = parseFloat(rRaw.replace(',', '.'));

        if (isNaN(y) || isNaN(r)) {
            e.preventDefault();
            showError("Y и R должны быть числами.");
            return;
        }

        if (y <= -3 || y >= 5) {
            e.preventDefault();
            showError("Y должен быть в диапазоне от -3 до 5.");
            return;
        }
        if (r < 1 || r > 4) {
            e.preventDefault();
            showError("R должен быть в диапазоне от 1 до 4.");
            return;
        }
    });
}