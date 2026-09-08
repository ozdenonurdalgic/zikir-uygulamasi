import SwiftUI
import UIKit

/// Otomatik zikir — kişi elle çekmez, ritim motoru belirlenen tempoda sesi ve
/// titreşimi verir, sayaç kendiliğinden ilerler.
///
/// Gözü kapalı, karanlıkta ya da elin meşgulken zikir sürdürmek için. Tempo
/// elle ayarlanabildiği gibi, istenen ritim ekrana vurularak da tanıtılabilir.
/// "Hızlanma" açıkken tempo yavaştan başlayıp hedefe doğru açılır.
struct OtomatikGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @Environment(\.scenePhase) private var asama
    @EnvironmentObject private var depo: ZikirDepo
    @StateObject private var ritim = Ritim()

    @State private var vurusVakitleri: [Date] = []
    @State private var nabiz: CGFloat = 1

    private var zikir: Zikir { depo.seciliZikir }
    private var sayi: Int { depo.sayac(zikir.id) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    baslik
                    halka
                    tempoBolumu
                    hizlanmaBolumu
                    anahtarlar
                    baslatDugmesi
                    bilgiNotu
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
            .background(tema.zemin.ignoresSafeArea())
            .navigationTitle("Otomatik Zikir")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") {
                        ritim.durdur()
                        kapat()
                    }
                }
            }
        }
        .onAppear {
            Haptik.paylasilan.hazirla()
            TespihSesi.gerekirseHazirla(depo.ayarlar, zorla: depo.ayarlar.otomatikSes)
            UIApplication.shared.isIdleTimerDisabled = true
            // Kapanış yalnızca depoyu yakalar; görünümün kendisi yakalanırsa
            // ritim ile görünüm birbirini tutar ve ikisi de serbest kalmaz.
            ritim.vurus = { [depo] in Self.vurusIsle(depo) }
        }
        .onDisappear {
            ritim.durdur()
            UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
            depo.acikOturumlariKapat()
            depo.kaydetHemen()
        }
        .onChange(of: asama) { _, yeni in
            // Arka planda titreşim zaten çalmaz; sessizce kaymak yerine dur.
            if yeni != .active { ritim.durdur() }
        }
        .onChange(of: ritim.vurusSayisi) { _, _ in
            nabizAt()
        }
        .onChange(of: depo.ayarlar.otomatikSes) { _, acik in
            TespihSesi.gerekirseHazirla(depo.ayarlar, zorla: acik)
        }
    }

    // MARK: - Başlık ve halka

    private var baslik: some View {
        VStack(spacing: 8) {
            if depo.ayarlar.arapcaGoster, !zikir.arapca.isEmpty {
                ArapcaMetin(metin: zikir.arapca, boyut: arapcaBoyutu)
                    .lineLimit(2)
            }
            Text(zikir.okunus)
                .font(.headline)
                .foregroundStyle(tema.metin)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 4)
    }

    private var arapcaBoyutu: CGFloat {
        switch zikir.arapca.count {
        case 0...18:  return 34
        case 19...45: return 26
        default:      return 20
        }
    }

    private var halka: some View {
        let hedef = zikir.hedef
        let oran = hedef > 0 ? min(1, Double(sayi) / Double(hedef)) : 0

        return ZStack {
            Circle().stroke(tema.dolgu, lineWidth: 12)

            if hedef > 0 {
                Circle()
                    .trim(from: 0, to: oran)
                    .stroke(tema.vurgu, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.2), value: oran)
            }

            VStack(spacing: 2) {
                Text("\(sayi)")
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(tema.metin)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                if hedef > 0 {
                    Text("hedef \(hedef)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }
                if ritim.calisiyor {
                    Text("\(Int(ritim.anlikTempo.rounded())) / dk")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.vurgu)
                }
            }
            .padding(24)
        }
        .frame(width: 190, height: 190)
        .scaleEffect(nabiz)
    }

    // MARK: - Tempo

    private var tempoBolumu: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Tempo")
                    .foregroundStyle(tema.metin)
                Spacer()
                Text("\(Int(depo.ayarlar.otomatikTempo.rounded())) / dk")
                    .font(.callout.monospacedDigit().weight(.medium))
                    .foregroundStyle(tema.vurgu)
            }

            Slider(
                value: $depo.ayarlar.otomatikTempo,
                in: Ritim.enDusukTempo...Ritim.enYuksekTempo,
                step: 1
            ) { duzenleniyor in
                if !duzenleniyor { ritim.tempoDegistir(depo.ayarlar.otomatikTempo) }
            }

            Button {
                ritmiVur()
            } label: {
                Label(
                    vurusVakitleri.count >= 2 ? "Ritmi vurmaya devam et" : "Ritmi vurarak ayarla",
                    systemImage: "hand.tap"
                )
                .font(.subheadline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.bordered)

            Text("İstediğin hızda üç dört kez dokun; tempo dokunuşlarının arasından hesaplanır.")
                .font(.caption2)
                .foregroundStyle(tema.ucuncuMetin)
        }
        .padding(14)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Hızlanma

    private var hizlanmaBolumu: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $depo.ayarlar.otomatikHizlanma) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Kademeli hızlanma")
                        .foregroundStyle(tema.metin)
                    Text("Yavaştan başlar, tempo zamanla açılır.")
                        .font(.caption)
                        .foregroundStyle(tema.ikincilMetin)
                }
            }

            if depo.ayarlar.otomatikHizlanma {
                HStack {
                    Text("Varış temposu")
                        .font(.subheadline)
                        .foregroundStyle(tema.metin)
                    Spacer()
                    Text("\(Int(depo.ayarlar.otomatikVarisTempo.rounded())) / dk")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }
                Slider(
                    value: $depo.ayarlar.otomatikVarisTempo,
                    in: Ritim.enDusukTempo...Ritim.enYuksekTempo,
                    step: 1
                )

                HStack {
                    Text("Süre")
                        .font(.subheadline)
                        .foregroundStyle(tema.metin)
                    Spacer()
                    Text("\(Int(depo.ayarlar.otomatikHizlanmaDakika.rounded())) dk")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }
                Slider(value: $depo.ayarlar.otomatikHizlanmaDakika, in: 1...20, step: 1)
            }
        }
        .padding(14)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Ses ve titreşim

    private var anahtarlar: some View {
        VStack(spacing: 10) {
            Toggle(isOn: $depo.ayarlar.otomatikSes) {
                Label("Ses", systemImage: "speaker.wave.2")
                    .foregroundStyle(tema.metin)
            }
            Toggle(isOn: $depo.ayarlar.otomatikTitresim) {
                Label("Titreşim", systemImage: "waveform")
                    .foregroundStyle(tema.metin)
            }
        }
        .padding(14)
        .background(tema.kart, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Başlat / durdur

    private var baslatDugmesi: some View {
        Button {
            baslatDurdur()
        } label: {
            Label(
                ritim.calisiyor ? "Durdur" : "Başlat",
                systemImage: ritim.calisiyor ? "stop.fill" : "play.fill"
            )
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .tint(ritim.calisiyor ? .red : tema.vurgu)
    }

    private var bilgiNotu: some View {
        Text("Çalışırken ekran kapanmaz. Uygulamadan çıkarsan ritim durur: titreşim arka planda çalışmaz. Kimse durdurmazsa 45 dakika sonra kendiliğinden durur.")
            .font(.caption2)
            .foregroundStyle(tema.ucuncuMetin)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 8)
            .padding(.bottom, 20)
    }

    // MARK: - Davranış

    /// Bir vuruş: sayacı artırır, sesi ve titreşimi verir. Hedefe varıldıysa
    /// `false` döner ve ritim durur.
    ///
    /// `static` olması bilerek: ritmin tuttuğu kapanış görünümü yakalamasın.
    @MainActor
    private static func vurusIsle(_ depo: ZikirDepo) -> Bool {
        let sonuc = depo.artir(depo.seciliZikir)

        if depo.ayarlar.otomatikSes {
            TespihSesi.paylasilan.cal()
        }

        if depo.ayarlar.otomatikTitresim {
            switch sonuc {
            case .normal: Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
            case .doruk:  Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            case .hedef:  Haptik.paylasilan.hedefTamamlandi()
            }
        }

        return sonuc != .hedef
    }

    private func baslatDurdur() {
        Haptik.paylasilan.secim()
        if ritim.calisiyor {
            ritim.durdur()
            return
        }
        let hizlanma = depo.ayarlar.otomatikHizlanma
        ritim.baslat(
            tempo: depo.ayarlar.otomatikTempo,
            varis: hizlanma ? depo.ayarlar.otomatikVarisTempo : nil,
            hizlanmaSuresi: hizlanma ? depo.ayarlar.otomatikHizlanmaDakika * 60 : 0
        )
    }

    /// Ekrana vurulan ritmi tempoya çevirir: son dokunuşların arasındaki
    /// ortalama süre alınır.
    private func ritmiVur() {
        let simdi = Date()
        if let son = vurusVakitleri.last, simdi.timeIntervalSince(son) > 3 {
            vurusVakitleri.removeAll()
        }
        vurusVakitleri.append(simdi)
        if vurusVakitleri.count > 5 { vurusVakitleri.removeFirst() }
        Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)

        guard vurusVakitleri.count >= 2 else { return }
        var toplam: TimeInterval = 0
        for i in 1..<vurusVakitleri.count {
            toplam += vurusVakitleri[i].timeIntervalSince(vurusVakitleri[i - 1])
        }
        let ortalama = toplam / Double(vurusVakitleri.count - 1)
        guard ortalama > 0.2 else { return }

        let tempo = min(Ritim.enYuksekTempo, max(Ritim.enDusukTempo, 60 / ortalama))
        depo.ayarlar.otomatikTempo = tempo.rounded()
        ritim.tempoDegistir(tempo)
    }

    private func nabizAt() {
        withAnimation(.easeOut(duration: 0.07)) { nabiz = 1.03 }
        withAnimation(.easeOut(duration: 0.16).delay(0.07)) { nabiz = 1 }
    }
}

#Preview {
    OtomatikGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
}
