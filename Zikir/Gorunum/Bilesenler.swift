import SwiftUI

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
