import SwiftUI

/// Zen ekranının zemininde yavaşça akan, üç boyutlu görünen ışık dalgaları —
/// Siri / Gemini'nin arka plan ışığına benzer. Hesap `IsikDalgasi.metal`'de,
/// GPU'da yapılıyor.
///
/// `tetik` her değiştiğinde (her sayılan zikirde) yüzey bir an aydınlanıp
/// söner. Şiddet ve hız kullanıcı ayarı (`DalgaAyarSayfasi`); şiddet 0 ise
/// shader hiç çalışmaz. Düşük Güç Modu'nda ya da "Hareketi Azalt" açıkken düz zemin kalır;
/// ekran uzun süre açık kalacağı için kare hızı 30'la sınırlı.
struct IsikDalgalari: View {
    @Environment(\.tema) private var tema
    @Environment(\.accessibilityReduceMotion) private var hareketiAzalt

    var tetik: Int
    var siddet: Double = 1
    var hiz: Double = 1

    @State private var baslangic = Date()
    @State private var sonVurus = Date.distantPast
    @State private var dusukGuc = ProcessInfo.processInfo.isLowPowerModeEnabled

    var body: some View {
        Group {
            if hareketiAzalt || dusukGuc || siddet <= 0.01 {
                tema.zemin
            } else {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { baglam in
                    let simdi = baglam.date
                    let zaman = Float(simdi.timeIntervalSince(baslangic) * hiz)
                    let nabiz = Float(exp(-max(0, simdi.timeIntervalSince(sonVurus)) * 2.8))
                    GeometryReader { olcu in
                        Rectangle()
                            .colorEffect(ShaderLibrary.bundle(Bundle(for: ZikirDepo.self)).isikDalgasi(
                                .float2(olcu.size),
                                .float(zaman),
                                .float(nabiz),
                                .float(Float(siddet)),
                                .color(tema.zemin),
                                .color(tema.vurgu)
                            ))
                    }
                }
            }
        }
        .onChange(of: tetik) { _, _ in sonVurus = Date() }
        // Hız değişince dalgalar yerinden sıçramasın: başlangıç, o anki evre
        // aynı kalacak şekilde kaydırılıyor.
        .onChange(of: hiz) { eski, yeni in
            guard yeni > 0 else { return }
            let simdi = Date()
            let evre = simdi.timeIntervalSince(baslangic) * eski
            baslangic = simdi.addingTimeInterval(-evre / yeni)
        }
        .onReceive(NotificationCenter.default.publisher(
            for: .NSProcessInfoPowerStateDidChange)) { _ in
            dusukGuc = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
    }
}

/// Işık dalgalarının şiddet ve hız ayarı. Zen ve metronom ekranlarındaki
/// soluk düğmeden açılır; sayfa alçak tutuluyor ki arkadaki dalgalar görünsün
/// ve kaydırıcı oynatılırken değişiklik canlı izlenebilsin.
struct DalgaAyarSayfasi: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("Işık dalgaları")
                    .font(.headline)
                    .foregroundStyle(tema.metin)
                Spacer()
                Button("Kapat") { kapat() }
            }

            satir("Şiddet", deger: $depo.ayarlar.zenDalgaSiddeti, aralik: 0...2,
                  sol: "circle.dotted", sag: "sun.max")
            satir("Hız", deger: $depo.ayarlar.zenDalgaHizi, aralik: 0.25...2.5,
                  sol: "tortoise", sag: "hare")

            Text("Şiddeti en sola çekersen dalgalar kapanır.")
                .font(.caption)
                .foregroundStyle(tema.ucuncuMetin)
        }
        .padding(20)
        .presentationDetents([.height(250)])
        .presentationBackground(.ultraThinMaterial)
    }

    private func satir(_ baslik: String, deger: Binding<Double>, aralik: ClosedRange<Double>,
                       sol: String, sag: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(baslik)
                .font(.subheadline)
                .foregroundStyle(tema.ikincilMetin)
            HStack(spacing: 10) {
                Image(systemName: sol).foregroundStyle(tema.ucuncuMetin)
                Slider(value: deger, in: aralik)
                    .tint(tema.vurgu)
                Image(systemName: sag).foregroundStyle(tema.ucuncuMetin)
            }
        }
    }
}

/// Zen ve metronomun üst köşesindeki soluk dalga düğmesi.
struct DalgaAyarDugmesi: View {
    @Environment(\.tema) private var tema
    @Binding var acik: Bool

    var body: some View {
        Button {
            acik = true
        } label: {
            Image(systemName: "water.waves")
                .font(.system(size: 15))
                .foregroundStyle(tema.ucuncuMetin)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("Işık dalgaları")
    }
}
