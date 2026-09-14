# -*- coding: utf-8 -*-
"""Kayıtlardaki tek tek vuruşları bulup ayrı dosyalara böler.

Yöntem: kısa pencereli enerji zarfı → zarfın yükseliş noktaları (darbe başı).
Bir darbe, bir sonraki darbeye kadar ya da enerji tepe değerinin belli bir
oranına inene kadar sürer; sonuna kısa bir sönüm rampası konur ki kesikte
"tık" duyulmasın.
"""
import numpy as np, os, sys, glob
from scipy.io import wavfile
from scipy import signal

SR = 44100

def zarf(m, pencere=256):
    e = np.sqrt(np.convolve(m**2, np.ones(pencere)/pencere, mode="same"))
    return e

def darbeler(m, esik_orani=0.16, en_az_ara=0.070, tirmanma=2.2):
    e = zarf(m)
    esik = e.max() * esik_orani
    ara = int(en_az_ara * SR)
    bulunan = []
    i = int(0.001*SR)
    while i < len(e) - 10:
        if e[i] > esik and e[i] > e[max(0, i - int(0.004*SR))] * tirmanma:
            bulunan.append(i)
            i += ara
        else:
            i += 64
    return bulunan, e

def kes(m, bas, son, once=0.004, kuyruk_esigi=0.06):
    b = max(0, bas - int(once*SR))
    e = zarf(m)
    tepe = e[bas:son].max() if son > bas else e[bas]
    # enerji tepe değerinin %6'sına inince bitir
    bitis = son
    for j in range(bas + int(0.01*SR), son):
        if e[j] < tepe * kuyruk_esigi:
            bitis = j + int(0.02*SR)
            break
    bitis = min(len(m), max(bitis, bas + int(0.04*SR)))
    parca = m[b:bitis].copy()
    if len(parca) < 200: return None
    ramp = int(min(0.012*SR, len(parca)*0.25))
    parca[-ramp:] *= np.linspace(1, 0, ramp)
    parca[:int(0.0008*SR)] *= np.linspace(0, 1, int(0.0008*SR))
    tepe = np.abs(parca).max()
    return parca / tepe * 0.94 if tepe > 0 else None

def isle(yol, esik=0.16, ara=0.070):
    sr, d = wavfile.read(yol)
    x = d.astype(float)/32768
    m = x.mean(axis=1) if x.ndim > 1 else x
    if sr != SR:
        m = signal.resample(m, int(len(m)*SR/sr))
    noktalar, _ = darbeler(m, esik_orani=esik, en_az_ara=ara)
    ad = os.path.basename(yol)[:-4]
    cikti = []
    for k, bas in enumerate(noktalar):
        son = noktalar[k+1] if k+1 < len(noktalar) else len(m)
        p = kes(m, bas, son)
        if p is None: continue
        cikti.append((k, len(p)/SR, p))
    return ad, cikti

if __name__ == "__main__":
    os.makedirs(sys.argv[2], exist_ok=True)
    for yol in sorted(glob.glob(os.path.join(sys.argv[1], "*.wav"))):
        ad, parcalar = isle(yol)
        print(f"{ad[:46]:<48} {len(parcalar):>3} darbe  " +
              " ".join(f"{s:.2f}" for _,s,_ in parcalar[:8]))
        for k, sure, p in parcalar:
            st = np.stack([p, p], axis=1)
            wavfile.write(os.path.join(sys.argv[2], f"{ad}__{k:02d}.wav"),
                          SR, (np.clip(st,-1,1)*32767).astype(np.int16))
