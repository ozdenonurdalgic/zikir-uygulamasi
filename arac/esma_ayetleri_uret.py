# -*- coding: utf-8 -*-
"""99 ismin Kur'ân'da geçtiği yerleri kullanıcının kendi verisinde arar.

Yöntem (uydurma yok, hepsi metinden çıkar):
  1. Âyet metni iki ayrı biçimde sadeleştirilir. Uthmânî imlâda uzun "â"
     çoğu yerde küçük elif (U+0670) ile yazılır: ٱلسَّلَٰمُ. Bu işaret bazen
     modern imlâdaki elifin yerini tutar (السلام), bazen tutmaz (الرحمن).
     Bu yüzden hem atılmış hem de elife çevrilmiş biçim üretilir; ikisinden
     biri tutarsa eşleşme sayılır.
  2. Eşleşme kelime bazındadır (alt dize değil): "ولي" kelimesi "وليس"in
     içinde geçtiği için alt dize araması yanlış sonuç verir.
  3. Elif-i maksûre (ى) yâ'ya çevrilmez; yoksa "علىٰ" edatı "علي" ismiyle
     karışıyor ve 651 yanlış eşleşme çıkıyordu.
"""
import pyreadr, json, csv, sys

UP = "/mnt/user-data/uploads/islami ogrenme"

r = pyreadr.read_r(f"{UP}/kuran-not-uygulamasi/data/kuran_arapca.rds")
df = list(r.values())[0]

meal = {}
with open(f"{UP}/mealler/tr.diyanet.txt", encoding="utf-8") as f:
    for satir in f:
        p = satir.rstrip("\n").split("|", 2)
        if len(p) == 3:
            meal[(int(p[0]), int(p[1]))] = p[2]

sure_adi = {}
with open(f"{UP}/kuran-not-uygulamasi/data/surah_list.csv", encoding="utf-8") as f:
    for satir in csv.DictReader(f):
        sure_adi[int(satir["no"])] = satir["name_tr"]

ATILACAK = set(range(0x0610, 0x061B)) | set(range(0x064B, 0x0660)) | set(range(0x06D6, 0x06EE)) | {0x0640}
ESLESTIR = {"ٱ": "ا", "أ": "ا", "إ": "ا", "آ": "ا", "ؤ": "و", "ئ": "ي", "ة": "ه", "ء": ""}
KUCUK_ELIF = "ٰ"

def sadelestir(metin: str, kucuk_elif_elif_olsun: bool) -> str:
    cikti = []
    for ch in metin:
        if ch == KUCUK_ELIF:
            if kucuk_elif_elif_olsun:
                cikti.append("ا")
            continue
        if ord(ch) in ATILACAK:
            continue
        cikti.append(ESLESTIR.get(ch, ch))
    return "".join(cikti)

ONEKLER = ["", "و", "ف", "ب", "ل", "ك", "فب", "ول", "وب", "فل"]

def bicimler(isim: str) -> set:
    """İsmin âyette görünebileceği bütün tek kelimelik biçimleri."""
    kume = set()
    for kucuk in (False, True):
        n = sadelestir(isim, kucuk)
        govde = n[2:] if n.startswith("ال") else n
        for on in ONEKLER:
            kume.add(on + govde)
            kume.add(on + "ال" + govde)
        kume.add("لل" + govde)
        kume.add("ولل" + govde)
        # Sonu yâ ile biten isimler. Uthmânî imlâda bu yâ çoğu yerde düşer
        # (ٱلْمُتَعَالِ = المتعال, بَاقٍ = باق) ya da elif-i maksûreye döner.
        if govde.endswith("ي"):
            for alt in (govde[:-1] + "ى", govde[:-1]):
                for on in ONEKLER:
                    kume.add(on + alt)
                    kume.add(on + "ال" + alt)
    return kume

ayetler = []
for _, satir in df.iterrows():
    s, a, m = int(satir["sure"]), int(satir["ayet"]), str(satir["metin"])
    d0 = sadelestir(m, False)
    d1 = sadelestir(m, True)
    kelimeler = set(d0.split()) | set(d1.split())
    # Tenvin elifi ("حَسِيبًا" → "حسيبا"): sonundaki elif düşürülmüş biçim de eklenir,
    # yoksa mansûb-münekker geçişler (Nisâ 4/6 حَسِيبًا) kaçıyor.
    kelimeler |= {k[:-1] for k in list(kelimeler) if len(k) > 3 and k.endswith("ا")}
    ayetler.append((s, a, m, kelimeler, d0, d1))

LAFZA = {"الله", "اللهم", "لله", "بالله", "والله", "فالله", "تالله", "الله."}
ZAMIR = {"هو", "وهو", "فهو", "انه", "وانه", "ربك", "ربكم", "ربنا", "ربي", "رب"}

isimler = json.load(open(sys.argv[1], encoding="utf-8"))
sonuc = {}

for kayit in isimler:
    sira, arapca, okunus = kayit["sira"], kayit["arapca"], kayit["okunus"]
    coklu = " " in arapca.strip()
    if coklu:
        # Terkip hâlindeki isimler (مالك الملك, ذو الجلال والإكرام): ifade araması.
        parcalar = [sadelestir(arapca, k) for k in (False, True)]
        # "ذو" ayrıca "ذي/ذا" olarak da çekimlenir
        ekler = []
        for p in parcalar:
            ekler += [p, p.replace("ذو ", "ذي "), p.replace("ذو ", "ذا "),
                      p.replace("مالك ", "مالك "), p.replace("مالك", "ملك")]
        hedefler = set(ekler)
    else:
        hedefler = bicimler(arapca)

    bulunan = []
    for s, a, m, kelimeler, d0, d1 in ayetler:
        if coklu:
            tuttu = any(h and (h in d0 or h in d1) for h in hedefler)
        else:
            tuttu = bool(kelimeler & hedefler)
        if not tuttu:
            continue
        # Hangi güçte bir geçiş: âyette lafza-i celâl var mı, isim marife mi
        marife = any(k.startswith("ال") or k.startswith("لل") for k in (kelimeler & hedefler)) if not coklu else True
        lafza = bool(kelimeler & LAFZA)
        zamir = bool(kelimeler & ZAMIR)
        kademe = 4
        if lafza and marife: kademe = 1
        elif lafza: kademe = 2
        elif (zamir and marife): kademe = 2
        elif marife: kademe = 3
        bulunan.append({"sure": s, "ayet": a, "sureAdi": sure_adi.get(s, ""),
                        "meal": meal.get((s, a), ""), "kademe": kademe, "uzunluk": len(m)})

    # Gösterilecek örnekler: en güçlü kademeden, mushaf sırasında, en fazla 3
    secili = []
    for k in (1, 2, 3, 4):
        aday = [b for b in bulunan if b["kademe"] == k]
        if aday:
            aday.sort(key=lambda b: b["uzunluk"])   # kısa ve net olan önce
            secili = sorted(aday[:3], key=lambda b: (b["sure"], b["ayet"]))
            break

    sonuc[sira] = {"okunus": okunus, "arapca": arapca, "toplam": len(bulunan),
                   "secili": [{kk: b[kk] for kk in ("sure", "ayet", "sureAdi", "meal")} for b in secili]}

json.dump(sonuc, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
yok = [v["okunus"] for v in sonuc.values() if v["toplam"] == 0]
print("toplam geçiş:", sum(v["toplam"] for v in sonuc.values()))
print("hiç geçmeyen:", len(yok), yok)
