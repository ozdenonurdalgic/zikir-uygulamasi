# -*- coding: utf-8 -*-
"""Tesbih uygulamasının stok seslerini çevrimdışı sentezler.

Gerçek zamanlı motordan farkı: burada hesap bütçesi yok. Her ses tek tek,
fizikî modeline uygun biçimde üretilip .wav olarak yazılır.

Kullanılan modeller
-------------------
* **Tespih tanesi / oltu taşı / zippo** — kip (modal) sentezi: katı bir cisme
  vurulduğunda cisim birbirine uyumsuz frekanslarda ve farklı hızlarda sönen
  kiplerde titreşir. Malzeme farkı bu kiplerin dağılımında ve sönüm hızındadır:
  ahşap/kehribar yuvarlak ve çabuk söner, oltu taşı daha tok ve biraz daha uzun,
  metal (zippo) parlak, uyumsuz ve uzun çınlar.
* **Bendir / darbuka / davul** — dairesel membranın gerçek Bessel kip oranları
  (1,000 · 1,594 · 2,136 · 2,296 · 2,653 · 2,918 · 3,156 · 3,501). Davulu
  davul yapan ikinci şey **perde düşüşü**: vuruş ânında deri gerilir, perde
  yüksek başlayıp hızla oturur. Bu olmadan ses "bip" gibi çıkar.
* **Ud / kanun** — Karplus-Strong: gecikme hattında dolaşan gürültü, her turda
  alçak geçiren süzgeçten geçerek tizini kaybeder — gerçek telin davranışı.
  Ud naylon/bağırsak tel: karanlık, çabuk sönen tiz. Kanun üç telli koro:
  hafifçe akortsuz üç kopya, o metalik parıltıyı veren şey bu.
* **Yağmur** — süzülmüş gürültü zemini + rastgele damla darbeleri; döngü
  dikişsiz olsun diye baş ve son çapraz geçişle birleştirilir.
"""
import numpy as np
from scipy import signal
from scipy.io import wavfile
import os, sys

SR = 44100
rng = np.random.default_rng(20260914)


# ---------------------------------------------------------------- yardımcılar

def zarf_us(n, tau):
    """Üstel sönüm."""
    return np.exp(-np.arange(n) / (tau * SR))


def kipler(sure, frekanslar, genlikler, sonumler, perde_kaymasi=None):
    """Kip toplamı. `perde_kaymasi` verilirse her kipe zamanla düşen bir çarpan
    uygulanır (membranlar için)."""
    n = int(sure * SR)
    t = np.arange(n) / SR
    cikti = np.zeros(n)
    for f, g, tau in zip(frekanslar, genlikler, sonumler):
        if perde_kaymasi is None:
            faz = 2 * np.pi * f * t
        else:
            oran, hiz = perde_kaymasi
            # anlık frekans: f * (1 + oran*exp(-t/hiz)) → fazı integralinden
            faz = 2 * np.pi * f * (t + oran * hiz * (1 - np.exp(-t / hiz)))
        cikti += g * np.sin(faz + rng.uniform(0, 2 * np.pi)) * zarf_us(n, tau)
    return cikti


def gurultu_darbesi(sure, merkez, q, tau):
    """Bant geçiren süzgeçten geçmiş kısa gürültü — vuruşun "çat"ı."""
    n = int(sure * SR)
    x = rng.standard_normal(n)
    sos = signal.butter(2, [max(20, merkez / q), min(SR / 2 - 100, merkez * q)],
                        btype="band", fs=SR, output="sos")
    return signal.sosfilt(sos, x) * zarf_us(n, tau)


def dogrula(x):
    """Yumuşak sınırlayıcı + tepe normalizasyonu."""
    x = np.tanh(x * 1.15)
    tepe = np.max(np.abs(x))
    return x / tepe * 0.92 if tepe > 0 else x


def stereo(sol, sag=None, genislik=0.25):
    if sag is None:
        # Aynı sinyalin çok küçük gecikmeli ve süzülmüş kopyası → doğal genişlik
        gecikme = int(0.0009 * SR)
        sag = np.concatenate([np.zeros(gecikme), sol[:-gecikme]]) if gecikme else sol.copy()
        sag = sag * (1 - genislik) + sol * genislik
    n = max(len(sol), len(sag))
    s = np.zeros((n, 2))
    s[:len(sol), 0] = sol
    s[:len(sag), 1] = sag
    return s


def yaz(ad, x, klasor):
    if x.ndim == 1:
        x = stereo(x)
    # kuyrukta tık olmasın
    kuyruk = int(0.006 * SR)
    x[-kuyruk:] *= np.linspace(1, 0, kuyruk)[:, None]
    veri = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    yol = os.path.join(klasor, ad + ".wav")
    wavfile.write(yol, SR, veri)
    print(f"  {ad:<22} {len(x)/SR:>5.2f} sn  {os.path.getsize(yol)/1024:>7.0f} KB")


# ------------------------------------------------------------------- tespihler

def tespih_tanesi():
    """Standart tespih: sıkıştırılmış kehribar/plastik tane. Orta tiz, kısa."""
    g = gurultu_darbesi(0.05, 3200, 2.2, 0.0035) * 0.9
    k = kipler(0.30,
               [1180, 2090, 3260, 4510, 6120],
               [1.0, 0.55, 0.32, 0.18, 0.09],
               [0.055, 0.040, 0.028, 0.020, 0.014])
    n = int(0.30 * SR)
    x = np.zeros(n)
    x[:len(g)] += g
    x += k
    # Tane sekip ikinci kez değer: kısık, biraz gecikmeli bir kopya.
    sek = int(0.021 * SR)
    x[sek:] += x[:n - sek] * 0.30
    return dogrula(x)


def oltu_tasi():
    """Oltu taşı (siyah kehribar): yoğun, tok, biraz daha uzun çınlayan."""
    g = gurultu_darbesi(0.05, 2100, 2.6, 0.0045) * 0.8
    k = kipler(0.40,
               [760, 1390, 2180, 3040, 4260, 5600],
               [1.0, 0.62, 0.38, 0.24, 0.13, 0.07],
               [0.090, 0.068, 0.050, 0.036, 0.024, 0.016])
    n = int(0.40 * SR)
    x = np.zeros(n)
    x[:len(g)] += g
    x += k
    sek = int(0.026 * SR)
    x[sek:] += x[:n - sek] * 0.26
    return dogrula(x)


def zippo():
    """Zippo kapağı: ince çelik, uyumsuz kipler, parlak ve uzun çınlayan.

    Karakteri veren iki şey: çok kısa ama çok parlak bir metal sürtünme
    gürültüsü ve ardından tam sayı katı **olmayan** kiplerin çınlaması.
    """
    cat = gurultu_darbesi(0.03, 7800, 1.9, 0.0016) * 1.0
    cat += gurultu_darbesi(0.03, 12500, 1.6, 0.0009) * 0.7
    k = kipler(0.55,
               [2740, 3910, 5180, 6470, 7930, 9640, 11200, 13300],
               [1.0, 0.78, 0.55, 0.44, 0.30, 0.20, 0.13, 0.08],
               [0.150, 0.120, 0.100, 0.085, 0.065, 0.048, 0.035, 0.025])
    n = int(0.55 * SR)
    x = np.zeros(n)
    x[:len(cat)] += cat
    x += k * 0.85
    # Kapak yayının "klik"i: hemen ardından gelen ikinci, kısık darbe
    ikinci = int(0.012 * SR)
    g2 = gurultu_darbesi(0.02, 5200, 2.0, 0.0012) * 0.55
    x[ikinci:ikinci + len(g2)] += g2
    return dogrula(x)


# ---------------------------------------------------------------------- davullar

# Dairesel membranın gerçek kip oranları (Bessel sıfırları)
MEMBRAN = np.array([1.000, 1.594, 2.136, 2.296, 2.653, 2.918, 3.156, 3.501])


def membran(temel, sure, sonum, parlaklik, perde_orani, perde_hizi, gurultu_hz, gurultu_tau):
    g = MEMBRAN
    genlik = parlaklik ** np.arange(len(g))
    sonumler = sonum * (0.82 ** np.arange(len(g)))
    x = kipler(sure, temel * g, genlik, sonumler, perde_kaymasi=(perde_orani, perde_hizi))
    vurus = gurultu_darbesi(min(sure, 0.06), gurultu_hz, 2.2, gurultu_tau)
    x[:len(vurus)] += vurus * 0.8
    return x


def darbuka_tek():
    """Darbuka "tek": kenara vuruş — keskin, tiz, kısa."""
    x = membran(temel=340, sure=0.45, sonum=0.075, parlaklik=0.70,
                perde_orani=0.55, perde_hizi=0.010,
                gurultu_hz=4200, gurultu_tau=0.0035)
    return dogrula(x * 1.1)


def darbuka_dum():
    """Darbuka "düm": ortaya vuruş — derin, tok."""
    x = membran(temel=118, sure=0.85, sonum=0.190, parlaklik=0.45,
                perde_orani=0.75, perde_hizi=0.022,
                gurultu_hz=700, gurultu_tau=0.006)
    sos = signal.butter(2, 2200, btype="low", fs=SR, output="sos")
    return dogrula(signal.sosfilt(sos, x))


def bendir():
    """Bendir: geniş çerçeve davul. Derinin altındaki tel, o karakteristik
    vızıltıyı verir — kısa, süzülmüş bir gürültü kuyruğu olarak eklenir."""
    x = membran(temel=155, sure=0.70, sonum=0.135, parlaklik=0.58,
                perde_orani=0.50, perde_hizi=0.016,
                gurultu_hz=1600, gurultu_tau=0.005)
    n = len(x)
    tel = rng.standard_normal(n)
    sos = signal.butter(2, [1500, 4200], btype="band", fs=SR, output="sos")
    tel = signal.sosfilt(sos, tel) * zarf_us(n, 0.060) * 0.14
    sos2 = signal.butter(2, 5000, btype="low", fs=SR, output="sos")
    return dogrula(signal.sosfilt(sos2, x + tel))


def ramazan_davulu():
    """Ramazan davulu: büyük, çift yüzlü, tokmakla. Derin ve gövdeli."""
    x = membran(temel=62, sure=1.30, sonum=0.330, parlaklik=0.28,
                perde_orani=0.85, perde_hizi=0.035,
                gurultu_hz=230, gurultu_tau=0.012)
    # Tokmağın keçesi: alçak frekanslı, yumuşak ek gövde
    n = len(x)
    sos = signal.butter(2, 150, btype="low", fs=SR, output="sos")
    govde = signal.sosfilt(sos, rng.standard_normal(n)) * zarf_us(n, 0.20) * 0.9
    x = x + govde
    # Keçe tokmak tizi taşımaz; tamamı alçaktan geçirilir.
    sos2 = signal.butter(3, 700, btype="low", fs=SR, output="sos")
    return dogrula(signal.sosfilt(sos2, x))


# ------------------------------------------------------------------- tel çalgılar

def karplus(frekans, sure, sonum_kesim, parlaklik=1.0, mizrap=0.5):
    """Karplus-Strong. `sonum_kesim` döngü içindeki alçak geçiren süzgecin
    kesim frekansı: düşükse tel karanlık ve çabuk söner (ud), yüksekse parlak
    ve uzun çınlar (kanun)."""
    n = int(sure * SR)
    L = int(SR / frekans)
    # Mızrap darbesi: gürültü, ama tamamen düz değil — mızrabın sertliği
    uyarim = rng.standard_normal(L)
    sos = signal.butter(2, 400 + 6000 * mizrap, btype="low", fs=SR, output="sos")
    uyarim = signal.sosfilt(sos, uyarim)
    uyarim /= np.max(np.abs(uyarim))

    tampon = uyarim.copy()
    cikti = np.zeros(n)
    # tek kutuplu alçak geçiren katsayısı
    a = np.exp(-2 * np.pi * sonum_kesim / SR)
    onceki = 0.0
    for i in range(n):
        ornek = tampon[i % L]
        cikti[i] = ornek
        suzulmus = (1 - a) * ornek + a * onceki
        onceki = suzulmus
        tampon[i % L] = suzulmus * 0.998
    # gövde rezonansı
    sos2 = signal.butter(2, [frekans * 0.7, min(SR / 2 - 100, frekans * 8 * parlaklik)],
                         btype="band", fs=SR, output="sos")
    cikti = 0.7 * cikti + 0.3 * signal.sosfilt(sos2, cikti)
    return cikti * zarf_us(n, sure / 2.2)


def ud():
    """Ud: naylon/bağırsak tel, geniş gövde. Karanlık, sıcak, çabuk sönen tiz.
    Perdesiz olduğu için çıplak bir nota yerine hafif bir kaydırma ile."""
    x = karplus(frekans=146.8, sure=1.10, sonum_kesim=1050, parlaklik=0.55, mizrap=0.22)
    # Ahşap gövde: alçak-orta vurgusu. Udun tizini kesen de bu gövdedir.
    sos = signal.butter(2, [90, 1500], btype="band", fs=SR, output="sos")
    x = 0.35 * x + 0.65 * signal.sosfilt(sos, x)
    sos2 = signal.butter(2, 3000, btype="low", fs=SR, output="sos")
    x = signal.sosfilt(sos2, x)
    return dogrula(x)


def kanun():
    """Kanun: nota başına üç tel. Üçünü birebir aynı akorda kurmak imkânsızdır;
    aradaki birkaç sent fark o metalik parıltıyı ve canlılığı verir."""
    temel = 293.7
    x = None
    for kayma, guc in [(0.0, 1.0), (+0.0028, 0.85), (-0.0034, 0.85)]:
        tel = karplus(temel * (1 + kayma), 1.30, sonum_kesim=5200, parlaklik=1.4, mizrap=0.85)
        x = tel * guc if x is None else x + tel * guc
    # Mızrabın (tırnak) tizliği
    tirnak = gurultu_darbesi(0.02, 6500, 2.0, 0.0012) * 0.35
    x[:len(tirnak)] += tirnak
    return dogrula(x)


# ------------------------------------------------------------------------ yağmur

def yagmur(sure=12.0):
    """Yağmur: geniş bantlı zemin + rastgele damlalar. Döngü dikişsiz olsun
    diye son bir saniye başla çapraz geçiştirilir."""
    n = int(sure * SR)
    zemin = rng.standard_normal(n)
    sos = signal.butter(2, [400, 9000], btype="band", fs=SR, output="sos")
    zemin = signal.sosfilt(sos, zemin) * 0.30
    # yavaş genlik dalgalanması — rüzgâr
    t = np.arange(n) / SR
    zemin *= 1 + 0.18 * np.sin(2 * np.pi * 0.07 * t) + 0.10 * np.sin(2 * np.pi * 0.023 * t)

    damlalar = np.zeros(n)
    kac = int(sure * 42)
    for _ in range(kac):
        yer = rng.integers(0, n - 2000)
        f = rng.uniform(1400, 5200)
        uz = int(rng.uniform(0.004, 0.030) * SR)
        d = np.sin(2 * np.pi * f * np.arange(uz) / SR) * np.exp(-np.arange(uz) / (0.004 * SR))
        damlalar[yer:yer + uz] += d * rng.uniform(0.15, 0.6)

    sol = zemin + damlalar * 0.5
    sag = signal.sosfilt(sos, rng.standard_normal(n)) * 0.30
    sag *= 1 + 0.18 * np.sin(2 * np.pi * 0.061 * t + 1.1)
    sag += np.concatenate([damlalar[300:], np.zeros(300)]) * 0.45

    s = np.stack([sol, sag], axis=1)
    # dikişsiz döngü
    gecis = int(1.0 * SR)
    ramp = np.linspace(0, 1, gecis)[:, None]
    s[:gecis] = s[:gecis] * ramp + s[-gecis:] * (1 - ramp)
    s = s[:-gecis]
    tepe = np.max(np.abs(s))
    return s / tepe * 0.55


# --------------------------------------------------------------------------- ana

SESLER = {
    "tespih_tanesi":  tespih_tanesi,
    "oltu_tasi":      oltu_tasi,
    "zippo":          zippo,
    "darbuka_tek":    darbuka_tek,
    "darbuka_dum":    darbuka_dum,
    "bendir":         bendir,
    "ramazan_davulu": ramazan_davulu,
    "ud":             ud,
    "kanun":          kanun,
}

if __name__ == "__main__":
    klasor = sys.argv[1] if len(sys.argv) > 1 else "."
    os.makedirs(klasor, exist_ok=True)
    print("Vuruş sesleri:")
    for ad, fn in SESLER.items():
        yaz(ad, fn(), klasor)
    print("Arka plan:")
    yaz("yagmur", yagmur(), klasor)
