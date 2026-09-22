import math

N = 33
ADIM = 2 * math.pi / N
DT = 1.0 / 90.0

def sim(v0, viskoz, kuru, derinlik, sonum, esik):
    """CarkMotoru.ilerle() ile birebir aynı ayrık adım."""
    aci, hiz = 0.0, v0
    t, dis = 0.0, 0
    sonDis = 0
    gecisler = []          # (t, hız) her diş geçişinde
    donusYonu = 1 if v0 > 0 else -1
    for _ in range(int(30 / DT)):
        hiz -= viskoz * hiz * DT
        az = kuru * DT
        if abs(hiz) <= az:
            hiz = 0.0
        else:
            hiz -= az * (1 if hiz > 0 else -1)
        hiz -= derinlik * math.sin(N * aci) * DT
        if abs(hiz) < esik:
            oran = 1 - abs(hiz) / esik
            hiz -= sonum * oran * hiz * DT
        if hiz == 0:
            break
        aci += hiz * DT
        t += DT
        yeni = math.floor(aci / ADIM)
        while sonDis != yeni:
            sonDis += 1 if yeni > sonDis else -1
            dis += 1
            gecisler.append((t, abs(hiz)))
        # durma ölçütü: son 0,5 sn'de net ilerleme yoksa
        if t > 0.5 and abs(hiz) < 0.05 and len(gecisler) > 0 and t - gecisler[-1][0] > 0.5:
            break
    return t, dis, gecisler

def rapor(ad, viskoz, kuru, derinlik, sonum, esik):
    print(f"\n=== {ad}  (viskoz={viskoz}, kuru={kuru}, kuyu={derinlik}, sönüm={sonum}, eşik={esik}) ===")
    print(f"  yakalanma hızı 2·√(A/N) = {2*math.sqrt(derinlik/N):.2f} rad/sn "
          f"= {2*math.sqrt(derinlik/N)*N/(2*math.pi):.1f} diş/sn")
    for ad2, v0 in [("hafif savuruş", 4.0), ("orta", 10.0), ("sert", 16.0), ("var gücüyle", 20.0)]:
        t, dis, g = sim(v0, viskoz, kuru, derinlik, sonum, esik)
        print(f"  {ad2:<14} {t:5.2f} sn, {dis:4d} diş", end="")
        if g:
            # son saniyedeki diş aralıkları: duruş ani mi?
            son = [x for x in g if x[0] > g[-1][0] - 1.0]
            if len(son) > 1:
                araliklar = [son[i+1][0]-son[i][0] for i in range(len(son)-1)]
                print(f"   · son 1 sn'de {len(son)} diş, en uzun aralık {max(araliklar)*1000:.0f} ms")
            else:
                print(f"   · son 1 sn'de {len(son)} diş")
        else:
            print()

rapor("ESKİ", 1.1, 0.9, 12, 9, 3.0)
rapor("YENİ", 0.7, 0.5,  9, 20, 1.25)

print("\n\n=== Duruşun son dişleri (sert savuruş, ms cinsinden aralıklar) ===")
for ad, p in [("ESKİ", (1.1, 0.9, 12, 9, 3.0)), ("YENİ", (0.7, 0.5, 9, 20, 1.25))]:
    _, _, g = sim(16.0, *p)
    son = g[-8:]
    ar = [(son[i+1][0]-son[i][0])*1000 for i in range(len(son)-1)]
    print(f"  {ad}: " + " → ".join(f"{a:.0f}" for a in ar))
