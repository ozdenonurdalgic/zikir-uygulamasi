#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

// Zen ekranının arkasındaki ışıklı dalga yüzeyi (bkz. IsikDalgalari.swift).
//
// Üç boyut hissi bir hile: farklı yönlerde akan birkaç sinüs dalgası üst
// üste toplanıp bir yükseklik haritası çıkarılıyor, sonra bu yüzey tepeden
// gelen bir ışıkla gölgelendiriliyor. Eğimin ışığa döndüğü yerler parlıyor,
// dönmediği yerler koyulaşıyor; göz bunu kıvrılan bir yüzey diye okuyor.

static float yukseklik(float2 p, float t) {
    float h = 0.0;
    h += sin(dot(p, float2( 1.0,  0.35)) * 2.6 + t * 0.50) * 0.50;
    h += sin(dot(p, float2(-0.6,  1.0 )) * 3.7 - t * 0.37) * 0.30;
    h += sin(dot(p, float2( 0.8, -0.9 )) * 5.9 + t * 0.66) * 0.14;
    h += sin(length(p - float2(0.3, 1.4)) * 7.0 - t * 0.80) * 0.06;
    return h;
}

[[ stitchable ]] half4 isikDalgasi(float2 konum, half4 renk,
                                   float2 boyut, float zaman, float nabiz, float siddet,
                                   half4 zemin, half4 isik) {
    // Kısa kenara göre ölçekle ki dalgalar her ekranda aynı iri dursun.
    float2 p = konum / min(boyut.x, boyut.y);

    // Yüzey normali, komşu noktalarla sonlu farktan.
    const float e = 0.003;
    float h  = yukseklik(p, zaman);
    float hx = yukseklik(p + float2(e, 0.0), zaman);
    float hy = yukseklik(p + float2(0.0, e), zaman);
    float3 n = normalize(float3((h - hx) / e * 0.10, (h - hy) / e * 0.10, 1.0));

    // Işık üstten ve hafif soldan (ekranda y aşağı doğru artar).
    float3 l = normalize(float3(-0.35, -0.65, 0.70));
    float dagilma = saturate(dot(n, l));
    float parlama = pow(saturate(dot(reflect(-l, n), float3(0.0, 0.0, 1.0))), 18.0);

    // Dalga sırtlarında yumuşak ışık bantları.
    float sirt = smoothstep(0.35, 0.95, h);

    float yogunluk = 0.10 * (dagilma - 0.55) + 0.30 * parlama + 0.14 * sirt;

    // Metin ekranın üst yarısında; orası daha sakin, alt taraf daha canlı.
    float dikey = konum.y / boyut.y;
    yogunluk *= mix(0.40, 1.0, smoothstep(0.10, 0.95, dikey));

    // Her zikirde yüzey bir an aydınlanıp söner.
    yogunluk *= 1.0 + 1.3 * nabiz;
    yogunluk *= siddet;

    half k = half(clamp(yogunluk, -0.12, 0.75));
    half4 sonuc = k >= 0.0h ? mix(zemin, isik, k) : zemin * (1.0h + k);
    sonuc.a = 1.0h;
    return sonuc;
}
