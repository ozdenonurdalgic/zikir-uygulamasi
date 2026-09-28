"""Ağır taş çarkın (CarkMotoru) fiziğini Swift dışında çalıştırıp ölçer.

`sim()` CarkMotoru.ilerle() ile aynı ayrık adımı çalıştırır; katsayılar
ağırlığa (0 hafif … 1 ağır) bağlı. Parmak sabit hızla belirli bir süre
sürükler, sonra kalkar. Çıktı: (sayılan diş, taşın durduğu diş). "Bir hamle,
bir diş" kuralı gereği sayım -1, 0 ya da 1 olmalı ve taş bir dişin ortasında
(tam sayı) durmalı. Katsayı değiştirirken önce burada dene.
"""
import math

N = 11
ADIM = 2 * math.pi / N


def sim(a, parmak_hiz, surukle_sn, toplam_sn=4, dt=1 / 90):
    yay = 60 - 42 * a
    ys = (1.0 + 0.8 * a) * math.sqrt(yay)
    kop = 0.06 + 0.30 * a
    kuru = 1.2 + 2.8 * a
    visk = 1.0 + 2.0 * a
    kuyu = 5 + 3 * a
    yak = 2 * math.sqrt(kuyu / N)

    def indeks(x):
        return math.floor(x / ADIM + 0.5)

    aci = hiz = hedef = 0.0
    durgun, t, son, sayim = 1.0, 0.0, 0, 0
    alt, ust = -ADIM, ADIM                      # kavra()
    while t < toplam_sn:
        parmakta = t < surukle_sn
        if parmakta:
            hedef += parmak_hiz * dt
            hedef = min(max(hedef, aci - kop - 0.7), aci + kop + 0.7)
        ivme, kilitli = 0.0, False
        if parmakta:
            g = hedef - aci
            if durgun > 0.15 and abs(g) < kop:
                kilitli = True
            else:
                ivme += yay * g - ys * hiz
        if not kilitli:
            ivme -= kuyu * math.sin(N * aci) + visk * hiz
            hiz += ivme * dt
            k = kuru * dt * (1 if parmakta else min(1, abs(hiz) / 0.6))
            hiz = 0.0 if abs(hiz) <= k else hiz - k * math.copysign(1, hiz)
            esik = 1.2 * yak
            if not parmakta and abs(hiz) < esik:
                hiz -= 20 * (1 - abs(hiz) / esik) * hiz * dt
            hiz = max(-9, min(9, hiz))
            if hiz:
                aci += hiz * dt
                if aci > ust:
                    aci, hiz = ust, min(hiz, 0)
                if aci < alt:
                    aci, hiz = alt, max(hiz, 0)
                y = indeks(aci)
                if y != son:
                    yon = 1 if y > son else -1
                    sayim += yon
                    son = y
                    orta = y * ADIM
                    ara = orta - yon * ADIM / 2 + yon * 0.001
                    alt, ust = min(orta, ara), max(orta, ara)
        durgun = durgun + dt if abs(hiz) < 0.05 else 0
        t += dt
    return sayim, round(aci / ADIM, 3)


if __name__ == "__main__":
    for a in (0, 0.6, 1):
        print("ağırlık", a)
        for ph, s in [(0.3, 0.5), (1, 3), (2, 0.5), (3, 1), (8, 0.4)]:
            print(f"  parmak {ph} rad/sn, {s} sn ->", sim(a, ph, s))
