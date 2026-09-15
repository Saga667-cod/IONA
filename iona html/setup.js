document.addEventListener("DOMContentLoaded", () => {
    const viewport = document.getElementById("ruler-viewport");
    const tape = document.getElementById("ruler-tape");
    const hoursVal = document.getElementById("hours-val");

    // Настройки шкалы
    const MIN_HOURS = 1;
    const MAX_HOURS = 24;
    const DEFAULT_HOURS = 11;
    const TICK_STEP = 20; // пикселей между рисками

    let currentHours = DEFAULT_HOURS;
    let targetX = -(DEFAULT_HOURS - 1) * TICK_STEP;
    let currentX = targetX;
    let isDragging = false;
    let startPointerX = 0;
    let startTapeX = 0;

    // 1. Генерация делений линейки
    for (let h = MIN_HOURS; h <= MAX_HOURS; h++) {
        const tick = document.createElement("div");
        tick.className = "r-tick" + (h % 2 === 0 ? " tall" : "");
        tape.appendChild(tick);
    }

    // 2. Плавный рендер через requestAnimationFrame (Spring Physics)
    function renderRuler() {
        if (!isDragging) {
            // Мягкий довод до центра риски (Snapping)
            currentX += (targetX - currentX) * 0.18;
        } else {
            currentX += (targetX - currentX) * 0.45;
        }

        tape.style.transform = `translate3d(${currentX}px, -50%, 0)`;

        // Определение текущего часа по смещению
        const calcHour = Math.round(-currentX / TICK_STEP) + 1;
        const boundedHour = Math.max(MIN_HOURS, Math.min(MAX_HOURS, calcHour));

        if (boundedHour !== currentHours) {
            currentHours = boundedHour;
            hoursVal.textContent = currentHours;
            hoursVal.classList.remove("tick-bump");
            void hoursVal.offsetWidth;
            hoursVal.classList.add("tick-bump");
        }

        requestAnimationFrame(renderRuler);
    }
    requestAnimationFrame(renderRuler);

    // 3. Тач и мышь события
    viewport.addEventListener("pointerdown", (e) => {
        isDragging = true;
        viewport.setPointerCapture(e.pointerId);
        startPointerX = e.clientX;
        startTapeX = targetX;
    });

    viewport.addEventListener("pointermove", (e) => {
        if (!isDragging) return;
        const delta = e.clientX - startPointerX;
        let newX = startTapeX + delta;

        // Эластичный упор по краям
        const minX = -(MAX_HOURS - 1) * TICK_STEP;
        const maxX = 0;
        if (newX > maxX) newX = maxX + (newX - maxX) * 0.2;
        if (newX < minX) newX = minX + (newX - minX) * 0.2;

        targetX = newX;
    });

    const stopDrag = (e) => {
        if (!isDragging) return;
        isDragging = false;
        try { viewport.releasePointerCapture(e.pointerId); } catch (_) {}

        // Магнитное прилипание к ближайшей риске
        const snappedHour = Math.max(MIN_HOURS, Math.min(MAX_HOURS, Math.round(-targetX / TICK_STEP) + 1));
        targetX = -(snappedHour - 1) * TICK_STEP;
    };

    viewport.addEventListener("pointerup", stopDrag);
    viewport.addEventListener("pointercancel", stopDrag);
});