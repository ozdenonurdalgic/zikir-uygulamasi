import SwiftUI
import UIKit

// MARK: - Arapça metin

/// Arapça metni sistem yazı tipiyle, sağdan sola ve okunaklı satır aralığıyla gösterir.
struct ArapcaMetin: View {
    @Environment(\.tema) private var tema
    let metin: String
    var boyut: CGFloat = 34
    var agirlik: Font.Weight = .regular
    var renk: Color? = nil

    var body: some View {
        Text(metin)
            .font(.system(size: boyut, weight: agirlik))
            .foregroundStyle(renk ?? tema.metin)
            .multilineTextAlignment(.center)
            .lineSpacing(boyut * 0.42)
            .environment(\.layoutDirection, .rightToLeft)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Ebced rozeti

struct EbcedRozeti: View {
    @Environment(\.tema) private var tema
    let deger: Int
    var baslik: String = "ebced"

    var body: some View {
        HStack(spacing: 4) {
            Text(baslik)
                .font(.caption2.weight(.medium))
                .foregroundStyle(tema.ikincilMetin)
            Text("\(deger)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .foregroundStyle(tema.metin)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(tema.dolgu, in: Capsule())
    }
}

// MARK: - Kaynak etiketi

struct KaynakEtiketi: View {
    @Environment(\.tema) private var tema
    let kaynak: String

    var body: some View {
        if !kaynak.isEmpty {
            HStack(spacing: 4) {
                Image(systemName: "book.closed")
                    .font(.caption2)
                Text(kaynak)
                    .font(.caption2)
            }
            .foregroundStyle(tema.ikincilMetin)
        }
    }
}

// MARK: - Liste satırı

struct ZikirSatiri: View {
    @Environment(\.tema) private var tema
    let zikir: Zikir
    var sayac: Int? = nil
    var ebcedGoster: Bool = true
    var favoriMi: Bool = false

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(zikir.baslik)
                        .font(.body.weight(.medium))
                        .foregroundStyle(tema.metin)
                        .lineLimit(1)
                    if favoriMi {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.yellow)
                    }
                }

                if !zikir.arapca.isEmpty {
                    Text(zikir.arapca)
                        .font(.system(size: 17))
                        .foregroundStyle(tema.ikincilMetin)
                        .lineLimit(1)
                        .environment(\.layoutDirection, .rightToLeft)
                }

                if !zikir.anlam.isEmpty {
                    Text(zikir.anlam)
                        .font(.caption)
                        .foregroundStyle(tema.ikincilMetin)
                        .lineLimit(2)
                }
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 5) {
                if let sayac, sayac > 0 {
                    Text("\(sayac)")
                        .font(.callout.monospacedDigit().weight(.semibold))
                        .foregroundStyle(tema.vurgu)
                } else if zikir.hedef > 0 {
                    Text("\(zikir.hedef)")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }
                if ebcedGoster, zikir.ebced > 0 {
                    EbcedRozeti(deger: zikir.ebced)
                }
            }
        }
        .padding(.vertical, 3)
    }
}

// MARK: - Bilgi kartı

struct BilgiKarti: View {
    @Environment(\.tema) private var tema
    let metin: String
    var simge: String = "info.circle"

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: simge)
                .font(.footnote)
                .foregroundStyle(tema.ikincilMetin)
            Text(metin)
                .font(.footnote)
                .foregroundStyle(tema.ikincilMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - İstatistik kutusu

struct IstatistikKutusu: View {
    @Environment(\.tema) private var tema
    let baslik: String
    let deger: String
    var altBaslik: String? = nil
    var simge: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                if let simge {
                    Image(systemName: simge)
                        .font(.caption)
                        .foregroundStyle(tema.vurgu)
                }
                Text(baslik)
                    .font(.caption)
                    .foregroundStyle(tema.ikincilMetin)
            }
            Text(deger)
                .font(.title2.monospacedDigit().weight(.semibold))
                .foregroundStyle(tema.metin)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
            if let altBaslik {
                Text(altBaslik)
                    .font(.caption2)
                    .foregroundStyle(tema.ucuncuMetin)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

// MARK: - İki eksenli pad (XY)

/// Tek dokunuşla iki değeri aynı anda ayarlayan kare bir sürükleme alanı.
/// `x` yatayda, `y` dikeyde 0…1 aralığında tutulur (yukarısı 1). Ses tasarımı
/// ekranında perde × tokluk gibi iki eksenli parametreler için kullanılır;
/// başka bir yerde de aynı amaçla kullanılabilir.
struct XYPed: View {
    @Environment(\.tema) private var tema

    @Binding var x: Double
    @Binding var y: Double

    /// (sol, sağ) — x ekseni uçlarında gösterilecek kısa etiketler.
    var xEtiketleri: (String, String) = ("", "")
    /// (alt, üst) — y ekseni uçlarında gösterilecek kısa etiketler.
    var yEtiketleri: (String, String) = ("", "")
    var renk: Color? = nil
    /// Sürükleme her güncellendiğinde çağrılır (önizleme sesi çalmak için).
    var degisti: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                Text(yEtiketleri.1).font(.caption2).foregroundStyle(tema.ucuncuMetin)
                Spacer()
            }

            GeometryReader { olcu in
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(tema.dolgu)

                    Path { yol in
                        yol.move(to: CGPoint(x: olcu.size.width / 2, y: 0))
                        yol.addLine(to: CGPoint(x: olcu.size.width / 2, y: olcu.size.height))
                        yol.move(to: CGPoint(x: 0, y: olcu.size.height / 2))
                        yol.addLine(to: CGPoint(x: olcu.size.width, y: olcu.size.height / 2))
                    }
                    .stroke(tema.ucuncuMetin.opacity(0.3), lineWidth: 1)

                    Circle()
                        .fill(renk ?? tema.vurgu)
                        .frame(width: 26, height: 26)
                        .shadow(color: .black.opacity(0.15), radius: 3, y: 1)
                        .position(
                            x: konum(x, olcu.size.width),
                            y: olcu.size.height - konum(y, olcu.size.height)
                        )
                        .allowsHitTesting(false)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { deger in
                            x = oran(deger.location.x, olcu.size.width)
                            y = 1 - oran(deger.location.y, olcu.size.height)
                            degisti?()
                        }
                )
            }
            .frame(height: 170)

            HStack {
                Text(yEtiketleri.0).font(.caption2).foregroundStyle(tema.ucuncuMetin)
                Spacer()
            }

            HStack {
                Text(xEtiketleri.0).font(.caption2).foregroundStyle(tema.ucuncuMetin)
                Spacer()
                Text(xEtiketleri.1).font(.caption2).foregroundStyle(tema.ucuncuMetin)
            }
        }
    }

    private func oran(_ konum: CGFloat, _ boyut: CGFloat) -> Double {
        guard boyut > 0 else { return 0 }
        return min(1, max(0, Double(konum / boyut)))
    }

    private func konum(_ oran: Double, _ boyut: CGFloat) -> CGFloat {
        CGFloat(min(1, max(0, oran))) * boyut
    }
}

// MARK: - Paylaşım

/// Paylaşılacak dosya. `sheet(item:)` kimlik istediği için `URL` doğrudan
/// kullanılamıyor, ince bir sarmalayıcı gerekiyor.
struct PaylasilanDosya: Identifiable {
    let id = UUID()
    let url: URL
}

/// Sistemin paylaşım sayfası (AirDrop, Dosyalar, posta…) için sarmalayıcı.
struct PaylasimSayfasi: UIViewControllerRepresentable {
    let ogeler: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: ogeler, applicationActivities: nil)
    }

    func updateUIViewController(_ denetleyici: UIActivityViewController, context: Context) {}
}

// MARK: - Zikir metni (Arapça + okunuş + meal)

/// Bir zikrin üç metnini **tek blok** hâlinde gösterir: Arapça, Türkçe okunuş
/// ve meal birlikte kayar, ayrı ayrı değil.
///
/// ## Neden tek kaydırma alanı
///
/// Üçü ayrı kaydırılsaydı okunan âyetin Arapçası ile meâli birbirinden
/// kopardı. Burada hepsi aynı `ScrollView` içinde durur; parmak nereye
/// değerse değsin üçü birden hareket eder.
///
/// ## Sığmayınca ne olur
///
/// Önce **yazı küçülür**: punto, üç metnin toplam uzunluğuna göre kademeli
/// olarak düşer (kısa bir esmâ iri, uzun bir sûre küçük görünür). Bu da
/// yetmezse blok kendi içinde kaydırılır — dışarıdaki sayaç halkası, düğmeler
/// ve ilerleme çubuğu yerinde kalır.
struct ZikirMetni: View {
    @Environment(\.tema) private var tema

    let arapca: String
    let okunus: String
    let meal: String

    var arapcaGoster: Bool = true
    var mealGoster: Bool = true
    /// Bloğun kaplayabileceği en fazla yükseklik. Aşarsa kaydırılır.
    var enFazlaYukseklik: CGFloat = 190
    /// Zen ekranı gibi sade yerlerde okunuş daha iri durur.
    var iriOkunus: Bool = false

    /// Punto hesabında kullanılan toplam uzunluk.
    private var uzunluk: Int {
        (arapcaGoster ? arapca.count : 0) + okunus.count + (mealGoster ? meal.count : 0)
    }

    private var arapcaBoyutu: CGFloat {
        switch arapca.count {
        case 0...18:    return iriOkunus ? 40 : 34
        case 19...45:   return iriOkunus ? 30 : 27
        case 46...110:  return 22
        case 111...260: return 19
        default:        return 17
        }
    }

    private var okunusFontu: Font {
        switch uzunluk {
        case 0...120:   return iriOkunus ? .title3 : .subheadline.weight(.medium)
        case 121...400: return iriOkunus ? .body : .subheadline
        case 401...900: return .footnote
        default:        return .caption
        }
    }

    private var mealFontu: Font {
        switch uzunluk {
        case 0...400:   return .footnote
        case 401...900: return .caption
        default:        return .caption2
        }
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: iriOkunus ? 16 : 8) {
                if arapcaGoster, !arapca.isEmpty {
                    ArapcaMetin(metin: arapca, boyut: arapcaBoyutu)
                        .padding(.horizontal, 20)
                }

                if !okunus.isEmpty {
                    Text(okunus)
                        .font(okunusFontu)
                        .foregroundStyle(tema.metin)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 24)
                }

                if mealGoster, !meal.isEmpty {
                    Text(meal)
                        .font(mealFontu)
                        .foregroundStyle(tema.ikincilMetin)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 28)
                }
            }
            .padding(.vertical, 2)
            .frame(maxWidth: .infinity)
        }
        .frame(maxHeight: enFazlaYukseklik)
    }
}
