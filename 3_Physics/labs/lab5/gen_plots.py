#!/usr/bin/env python3
"""
Генерация графиков для л/р 1.04 (Маятник Обербека).
Новые данные: m_к = 47.0 г, m_ш = 220.0 г, g = 9.8 м/с².
Сохранение в docs/assets/
"""
import numpy as np
import matplotlib.pyplot as plt
import os

os.makedirs('docs/assets', exist_ok=True)
plt.rcParams['font.family'] = 'DejaVu Sans'
plt.rcParams['font.size'] = 11

# ============================================================
# КОНСТАНТЫ СТЕНДА (НОВЫЕ)
# ============================================================
g      = 9.8            # м/с²
h      = 0.700          # м
d      = 0.0460         # м — диаметр ступицы
m_k    = 0.0470         # кг — масса каретки
m_sh   = 0.2200         # кг — масса одной шайбы
l1     = 0.0570         # м — расстояние до 1-й риски
l0     = 0.0250         # м — расстояние между рисками
b_gr   = 0.0400         # м — высота груза вдоль спицы

# ============================================================
# РЕЗУЛЬТАТЫ ИЗМЕРЕНИЙ (среднее время падения, с)
# ============================================================
t_mean = {
    1: [4.597, 3.133, 2.550, 2.223],
    2: [5.203, 4.110, 3.363, 2.667],
    3: [5.693, 4.260, 3.470, 3.187],
    4: [6.543, 5.247, 4.020, 3.507],
}

# ============================================================
# РАСЧЁТ a, ε, M ПО НОВЫМ ПАРАМЕТРАМ
# ============================================================
def compute_a_eps_M(t, N_sh):
    m_total = m_k + N_sh * m_sh
    a = 2 * h / t**2
    eps = 2 * a / d
    M = (m_total * d / 2) * (g - a)
    return a, eps, M

data = {}
for risk, times in t_mean.items():
    a_list, eps_list, M_list = [], [], []
    for i, t in enumerate(times, start=1):
        a, eps, M = compute_a_eps_M(t, i)
        a_list.append(a)
        eps_list.append(eps)
        M_list.append(M)
    data[risk] = {
        'a':   np.array(a_list),
        'eps': np.array(eps_list),
        'M':   np.array(M_list),
    }

# ============================================================
# ГРАФИК 1: M = f(ε) для 4 рисок
# ============================================================
colors  = {1: 'tab:blue', 2: 'tab:green', 3: 'tab:orange', 4: 'tab:red'}
markers = {1: 'o', 2: 's', 3: '^', 4: 'D'}

R_vals = {risk: l1 + (risk - 1) * l0 + b_gr / 2 for risk in range(1, 5)}

fig, ax = plt.subplots(figsize=(9, 6))
lines_info = []

for risk in range(1, 5):
    eps = data[risk]['eps']
    M   = data[risk]['M']
    c   = colors[risk]
    mk  = markers[risk]

    ax.scatter(eps, M, color=c, marker=mk, s=55, zorder=3,
               label=f'Риска {risk} ($R = {R_vals[risk]:.3f}$ м)')

    coeffs = np.polyfit(eps, M, 1)
    I_fit, M_tr_fit = coeffs[0], coeffs[1]
    lines_info.append((risk, I_fit, M_tr_fit))

    eps_line = np.linspace(0, eps.max() * 1.1, 100)
    ax.plot(eps_line, I_fit * eps_line + M_tr_fit, color=c, lw=1.2)

# Погрешность для первой точки
eps1 = data[1]['eps'][0]
M1   = data[1]['M'][0]
d_eps1 = 0.13
d_M1   = 0.0007
ax.errorbar(eps1, M1, xerr=d_eps1, yerr=d_M1, fmt='none',
            ecolor='black', capsize=4, zorder=4)

ax.set_xlabel(r'Угловое ускорение $\varepsilon$, рад/с$^2$')
ax.set_ylabel(r'Момент силы $M$, Н$\cdot$м')
ax.set_title('Зависимость момента силы натяжения от углового ускорения')
ax.set_xlim(0, 14)
ax.set_ylim(0, 0.23)
ax.grid(True, linestyle='--', alpha=0.6)
ax.legend(loc='upper left', fontsize=10)

fig.tight_layout()
fig.savefig('docs/assets/graph1.png', dpi=150)
plt.close(fig)
print('Сохранён docs/assets/graph1.png')

# Вывод коэффициентов
print('\nМНК параметры M(ε):')
for risk, I, M_tr in lines_info:
    print(f'  Риска {risk}: I = {I:.4f} кг·м², M_тр = {M_tr:+.4f} Н·м')

# ============================================================
# ГРАФИК 2: I = f(R²) — теорема Штейнера
# ============================================================
R_sq = np.array([R_vals[r]**2 for r in range(1, 5)])
I_vals = np.array([lines_info[r-1][1] for r in range(1, 5)])

fig, ax = plt.subplots(figsize=(9, 6))

ax.scatter(R_sq, I_vals, color='tab:red', s=60, zorder=3,
           label='Экспериментальные значения $I(R^2)$')

coeffs = np.polyfit(R_sq, I_vals, 1)
b_fit, I0_fit = coeffs[0], coeffs[1]
m_gr_exp = b_fit / 4

x_fit = np.linspace(0, R_sq.max() * 1.05, 100)
y_fit = b_fit * x_fit + I0_fit

ax.plot(x_fit, y_fit, color='tab:red', lw=1.5,
        label=(f'МНК: $I = {b_fit:.2f}\\,R^2 + {I0_fit*1e3:.1f}\\cdot 10^{{-3}}$'))

ax.ticklabel_format(axis='both', style='sci', scilimits=(-2, -2))

ax.set_xlabel(r'Квадрат расстояния $R^2$, м$^2$')
ax.set_ylabel(r'Момент инерции $I$, кг$\cdot$м$^2$')
ax.set_title('Зависимость момента инерции от квадрата расстояния $R^2$')
ax.set_xlim(0, 0.025)
ax.set_ylim(0, 0.045)
ax.grid(True, linestyle='--', alpha=0.6)
ax.legend(loc='upper left', fontsize=10)

fig.tight_layout()
fig.savefig('docs/assets/graph2.png', dpi=150)
plt.close(fig)
print('\nСохранён docs/assets/graph2.png')

print(f'\nПараметры теоремы Штейнера:')
print(f'  b (наклон)          = {b_fit:.3f} кг')
print(f'  I_0 (смещение)      = {I0_fit:.4e} кг·м²')
print(f'  m_гр = b/4          = {m_gr_exp:.3f} кг')