# -*- coding: utf-8 -*-
"""Kısa sureleri (okunma süresi 2 dakikanın altı) Swift veri dosyası olarak üretir.

Üç kaynak da kullanıcının kendi verisi:
  Arapça  → kuran-not-uygulamasi/data/kuran_arapca.rds (Uthmânî)
  Okunuş  → mealler/tr.transliteration.txt
  Meal    → mealler/tr.diyanet.txt
"""
import pyreadr, csv, collections, sys

UP = "/mnt/user-data/uploads/islami ogrenme"
df = list(pyreadr.read_r(f"{UP}/kuran-not-uygulamasi/data/kuran_arapca.rds").values())[0]

def oku(dosya):
    d = {}
    for satir in open(dosya, encoding="utf-8"):
        p = satir.rstrip("\n").split("|", 2)
        if len(p) == 3: d[(int(p[0]), int(p[1]))] = p[2].strip()
    return d

okunus = oku(f"{UP}/mealler/tr.transliteration.txt")
meal   = oku(f"{UP}/mealler/tr.diyanet.txt")

bilgi = {}
for r in csv.DictReader(open(f"{UP}/kuran-not-uygulamasi/data/surah_list.csv", encoding="utf-8")):
    bilgi[int(r["no"])] = (r["name_tr"], r["meaning_tr"], int(r["ayah_count"]), r["inis_yeri"])

ATIL = set(range(0x0610,0x061B))|set(range(0x064B,0x0660))|set(range(0x06D6,0x06EE))|{0x0640,0x0670}
def harf(s): return sum(1 for c in s if ord(c) not in ATIL and not c.isspace())

arapca = collections.defaultdict(list)
harfler = collections.Counter()
for _, r in df.iterrows():
    s, a, m = int(r["sure"]), int(r["ayet"]), str(r["metin"])
    arapca[s].append((a, m)); harfler[s] += harf(m)

HIZ = 325386 / (27*3600)   # Kur'ân'ın tamamı murattal ~27 saat

# Uygulamada zaten bulunanlar (tekrar eklenmesin)
VAR = {112: "vakit-ihlas", 113: "vakit-felak", 114: "vakit-nas"}

KIMLIK = {1:"fatiha",82:"infitar",86:"tarik",87:"ala",88:"gasiye",90:"beled",91:"sems",
 92:"leyl",93:"duha",94:"insirah",95:"tin",96:"alak",97:"kadir",98:"beyyine",99:"zilzal",
 100:"adiyat",101:"karia",102:"tekasur",103:"asr",104:"humeze",105:"fil",106:"kureys",
 107:"maun",108:"kevser",109:"kafirun",110:"nasr",111:"tebbet"}

def kacir(s): return s.replace("\\", "\\\\").replace('"', '\\"')

secili = sorted(s for s in harfler if harfler[s]/HIZ <= 120 and s not in VAR)

kayitlar = []
for s in secili:
    ad, mana, sayi, yer = bilgi[s]
    ayetler = sorted(arapca[s])
    # Fatiha'da besmele 1. âyettir; diğer surelerde metne dâhil değildir.
    ar = " ".join(m for _, m in ayetler)
    ok = " ".join(okunus.get((s, a), "") for a, _ in ayetler).strip()
    me = " ".join(meal.get((s, a), "") for a, _ in ayetler).strip()
    assert ok and me, f"{s} eksik"
    sure_str = f"{harfler[s]/HIZ:.0f}"
    kayitlar.append(f'''        Zikir(
            id: "sure-{KIMLIK[s]}",
            arapca: "{kacir(ar)}",
            okunus: "{kacir(ad)} sûresi",
            anlam: "{kacir(mana)} · {sayi} âyet · {kacir(yer)}",
            hedef: 1,
            kategori: .sure,
            kaynak: "{s}. sûre",
            etiket: "≈{sure_str} sn",
            okunusTam: "{kacir(ok)}",
            meal: "{kacir(me)}"
        )''')

govde = ",\n".join(kayitlar)
cikti = f'''import Foundation

/// Kısa sureler — murattal okunuşu **iki dakikanın altında** kalanlar.
///
/// Seçim elle yapılmadı: her sûrenin harekesiz harf sayısı kullanıcının kendi
/// `kuran_arapca.rds` dosyasından sayıldı ve Kur'ân'ın tamamının murattal
/// okunuşu ~27 saat kabul edilerek süreye çevrildi (~{HIZ:.2f} harf/sn).
/// Bu ölçüyle Fâtiha ≈ 42 sn, Kevser ≈ 13 sn çıkıyor — makul.
///
/// Üç metin de kullanıcının kendi dosyalarından üretildi, elle yazılmadı:
/// Arapça `kuran_arapca.rds` (Uthmânî), okunuş `mealler/tr.transliteration.txt`,
/// meal `mealler/tr.diyanet.txt`. Üretici: `arac/sure_uret.py`.
///
/// İhlâs, Felak ve Nâs bu listede yok; onlar `HazirZikirler.vakit` içinde
/// zaten duruyor.
enum Sureler {{

    static let hepsi: [Zikir] = [
{govde}
    ]
}}
'''
open("Sureler.swift","w",encoding="utf-8").write(cikti)
print(f"{len(kayitlar)} sûre | {len(cikti)} bayt")
