import SwiftUI
import UIKit

/// Virdi baştan sona sırayla götüren ekran.
///
/// Sayaç ekranından farkı: burada hedef sabittir ve hedefe varınca bir sonraki
/// adıma geçilir. Sayma etkileşimi ve titreşim ayarları aynı yerden okunur.
struct VirdGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo

    @State private var fonSesiAcik = false
    @State private var notlarAcik = false
    @State private var sifirlaSorusu = false
    @State private var adimListesiAcik = false
    @State private var zenAcik = false
    @State private var otomatikAcik = false
    @State private var carkAcik = false

    // Sürükleme
    @State private var flickSayildi = false
    @State private var suruklemeTabani: CGFloat = 0
    @State private var nabiz: CGFloat = 1

    private var vird: Vird { depo.aktifVird }
    private var adim: VirdAdimi? { depo.virdAdimi }
    private var sayi: Int { depo.virdDurumu.adimSayaci }
    private var bolum: VirdBolumu? { vird.bolum(adimIndeksi: depo.virdDurumu.adimIndeksi) }

    /// Adımın bağlı olduğu zikir (varsa). Sûre adımlarında tam okunuş ve meal
    /// oradan gelir; vird adımının kendi metni kısa addır.
    private var adimZikri: Zikir? { adim?.zikirID.flatMap { depo.zikir($0) } }

    private var adimOkunus: String {
        if let tam = adimZikri?.okunusTam, !tam.isEmpty { return tam }
        return adim?.okunus ?? ""
    }

    private var adimMeal: String {
        if let m = adimZikri?.meal, !m.isEmpty { return m }
        return adim?.anlam ?? ""
    }

    /// Virde başlanmış mı — ilk adımın ilk zikri çekildiği andan itibaren.
    private var basladi: Bool {
        depo.virdDurumu.adimIndeksi > 0 || depo.virdDurumu.adimSayaci > 0
    }

    private var adimTamam: Bool { sayi >= (adim?.adet ?? 0) }
    private var sonAdimMi: Bool { depo.virdDurumu.adimIndeksi >= vird.adimSayisi - 1 }

    var body: some View {
        Group {
            if depo.virdDurumu.tamamlandi {
                tamamlandiEkrani
            } else {
                calismaEkrani
            }
        }
        .background(tema.zemin.ignoresSafeArea())
        .navigationTitle(vird.baslik)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    fonSesiAcik = true
                    Haptik.paylasilan.secim()
                } label: {
                    Image(systemName: depo.ayarlar.zenArkaSes == .kapali ? "speaker.slash" : "speaker.wave.2")
                }
                .accessibilityLabel("Fon sesi")
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    otomatikAcik = true
                    Haptik.paylasilan.secim()
                } label: {
                    Image(systemName: "metronome")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    carkAcik = true
                    Haptik.paylasilan.secim()
                } label: {
                    Image(systemName: "gearshape.2")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    zenAcik = true
                    Haptik.paylasilan.secim()
                } label: {
                    Image(systemName: "water.waves")
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if depo.virdListesi.count > 1 {
                        Menu {
                            ForEach(depo.virdListesi) { secenek in
                                Button {
                                    depo.virdSec(secenek.id)
                                    Haptik.paylasilan.secim()
                                } label: {
                                    if secenek.id == vird.id {
                                        Label(secenek.baslik, systemImage: "checkmark")
                                    } else {
                                        Text(secenek.baslik)
                                    }
                                }
                            }
                        } label: {
                            Label("Vird değiştir", systemImage: "arrow.left.arrow.right")
                        }
                        Divider()
                    }
                    Button { adimListesiAcik = true } label: {
                        Label("Adımlar", systemImage: "list.number")
                    }
                    Button { notlarAcik = true } label: {
                        Label("Ölçü ve vakit", systemImage: "info.circle")
                    }
                    Divider()
                    Button(role: .destructive) { sifirlaSorusu = true } label: {
                        Label("Bugünü baştan al", systemImage: "arrow.counterclockwise")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .fullScreenCover(isPresented: $carkAcik) {
            CarkGorunum(kaynak: .vird)
        }
        .fullScreenCover(isPresented: $otomatikAcik) {
            OtomatikGorunum(kaynak: .vird)
        }
        .fullScreenCover(isPresented: $zenAcik) {
            ZenGorunum(kaynak: .vird)
                .environmentObject(depo)
                .environment(\.tema, depo.ayarlar.tema)
                .preferredColorScheme(depo.ayarlar.tema.renkSemasi)
        }
        .sheet(isPresented: $notlarAcik) { notlarSayfasi }
        .sheet(isPresented: $adimListesiAcik) { adimListesi }
        .alert("Bugünü baştan al", isPresented: $sifirlaSorusu) {
            Button("Vazgeç", role: .cancel) {}
            Button("Baştan al", role: .destructive) {
                depo.virdSifirla()
                Haptik.paylasilan.sifirlandi()
            }
        } message: {
            Text("Bugünkü ilerleme sıfırlanır. Çekilen zikirler istatistiklerde kalır.")
        }
        .fonSesi()
        .sheet(isPresented: $fonSesiAcik) { FonSesiSayfasi() }
        .onAppear {
            depo.virdiHazirla()
            Haptik.paylasilan.hazirla()
            StokSesCalar.gerekirseHazirla(depo.ayarlar)
            UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            depo.kaydetHemen()
        }
        .onChange(of: depo.ayarlar) { _, yeni in
            StokSesCalar.gerekirseHazirla(yeni)
        }
    }

    // MARK: - Çalışma ekranı

    private var calismaEkrani: some View {
        VStack(spacing: 0) {
            baslik
            saymaBolgesi
            altCubuk
        }
    }

    private var baslik: some View {
        VStack(spacing: 8) {
            // kapı adı + adım sırası
            HStack(spacing: 8) {
                if let bolum {
                    Label(bolum.baslik, systemImage: bolum.simge)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(tema.vurgu)
                }
                Text("adım \(depo.virdDurumu.adimIndeksi + 1)/\(vird.adimSayisi)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(tema.ucuncuMetin)

                // Vird başlar başlamaz görünür: menüyü açmadan baştan alınabilsin.
                // İlerleme yokken gizli durur, çünkü başta basacak bir şey yok.
                if basladi {
                    Button {
                        sifirlaSorusu = true
                    } label: {
                        Label("Baştan", systemImage: "arrow.counterclockwise")
                            .font(.caption2.weight(.medium))
                            .labelStyle(.titleAndIcon)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .tint(tema.ikincilMetin)
                }
            }

            // genel ilerleme
            GeometryReader { olcu in
                ZStack(alignment: .leading) {
                    Capsule().fill(tema.dolgu)
                    Capsule().fill(tema.vurgu)
                        .frame(width: olcu.size.width * depo.virdIlerlemeOrani)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 24)
            .animation(.easeOut(duration: 0.25), value: depo.virdIlerlemeOrani)

            if let adim {
                // Arapça, okunuş ve meal tek blok hâlinde birlikte kayar.
                ZikirMetni(
                    arapca: adim.arapca,
                    okunus: adimOkunus,
                    meal: adimMeal,
                    arapcaGoster: depo.ayarlar.arapcaGoster,
                    mealGoster: depo.ayarlar.anlamGoster,
                    enFazlaYukseklik: 210
                )

                KaynakEtiketi(kaynak: adim.kaynak)
            }
        }
        .padding(.top, 8)
    }

    private func arapcaBoyutu(_ metin: String) -> CGFloat {
        switch metin.count {
        case 0...18:   return 38
        case 19...45:  return 29
        case 46...110: return 22
        default:       return 18
        }
    }

    /// Dokunma ve sürüklemenin ortak hedefi.
    private var saymaAlani: some View {
        ZStack {
            tema.zemin
            halka
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private var saymaBolgesi: some View {
        Group {
            if depo.ayarlar.saymaModu == .dokunma {
                saymaAlani.onTapGesture { yukariHareket() }
            } else {
                saymaAlani.gesture(suruklemeHareketi)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var halka: some View {
        let hedef = max(1, adim?.adet ?? 1)
        let oran = min(1, Double(sayi) / Double(hedef))

        return ZStack {
            Circle().stroke(tema.dolgu, lineWidth: 14)
            Circle()
                .trim(from: 0, to: oran)
                .stroke(adimTamam ? Color.green : tema.vurgu,
                        style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.18), value: oran)

            VStack(spacing: 4) {
                Text("\(sayi)")
                    .font(.system(size: 64, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(tema.metin)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text("/ \(adim?.adet ?? 0)")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(tema.ikincilMetin)
            }
            .padding(28)
        }
        .frame(width: 240, height: 240)
        .scaleEffect(nabiz)
        .overlay(alignment: .bottom) {
            if adimTamam {
                Label("adım tamam", systemImage: "checkmark.seal.fill")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.green)
                    .offset(y: 26)
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: adimTamam)
    }

    private var altCubuk: some View {
        VStack(spacing: 10) {
            if let adim, !adim.not.isEmpty {
                Text(adim.not)
                    .font(.caption)
                    .foregroundStyle(tema.ikincilMetin)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Button {
                    depo.virdOnceki()
                    Haptik.paylasilan.secim()
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.bordered)
                .disabled(depo.virdDurumu.adimIndeksi == 0)

                Picker("Sayma modu", selection: modBaglantisi) {
                    ForEach(SaymaModu.allCases) { mod in
                        Image(systemName: mod.simge).tag(mod)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 96)

                Button {
                    depo.virdSonraki()
                    if sonAdimMi {
                        Haptik.paylasilan.hedefTamamlandi()
                    } else {
                        Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
                    }
                } label: {
                    HStack {
                        Text(sonAdimMi ? "Virdi bitir" : "Sonraki adım")
                        Image(systemName: sonAdimMi ? "checkmark" : "chevron.right")
                    }
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(adimTamam ? .green : tema.vurgu)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
    }

    // MARK: - Tamamlandı

    private var tamamlandiEkrani: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.green)
                    .padding(.top, 40)

                Text("Vird tamam")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(tema.metin)

                Text("\(vird.toplamAdet) zikir, \(vird.adimSayisi) adım.")
                    .font(.subheadline)
                    .foregroundStyle(tema.ikincilMetin)

                VStack(spacing: 6) {
                    Text("\(depo.virdSerisi)")
                        .font(.system(size: 40, weight: .light, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(tema.vurgu)
                    Text(depo.virdSerisi == 1 ? "gün" : "gün üst üste")
                        .font(.caption)
                        .foregroundStyle(tema.ikincilMetin)
                }
                .padding(.vertical, 12)

                // son 30 gün şeridi
                HStack(spacing: 3) {
                    ForEach(Array(depo.virdSonGunler().enumerated()), id: \.offset) { _, gun in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(gun.tamam ? tema.vurgu : tema.dolgu)
                            .frame(height: 22)
                    }
                }
                .padding(.horizontal, 24)

                Text(vird.devamNotu)
                    .font(.footnote)
                    .foregroundStyle(tema.ikincilMetin)
                    .padding(16)
                    .background(tema.kart, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .padding(.horizontal, 16)

                Button {
                    depo.virdSifirla()
                    Haptik.paylasilan.secim()
                } label: {
                    Label("Baştan başla", systemImage: "arrow.counterclockwise")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
    }

    // MARK: - Sayfalar

    private var notlarSayfasi: some View {
        NavigationStack {
            List {
                Section("Ölçü") {
                    Text(vird.olcuNotu).font(.footnote).foregroundStyle(tema.ikincilMetin)
                }
                Section("Vakit") {
                    Text(vird.vakitNotu).font(.footnote).foregroundStyle(tema.ikincilMetin)
                }
                Section("Devam") {
                    Text(vird.devamNotu).font(.footnote).foregroundStyle(tema.ikincilMetin)
                }
                ForEach(vird.bolumler) { bolum in
                    Section(bolum.baslik) {
                        Text(bolum.aciklama).font(.footnote).foregroundStyle(tema.ikincilMetin)
                    }
                }
            }
            .temaliListe(tema)
            .navigationTitle("Ölçü ve vakit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { notlarAcik = false }
                }
            }
        }
    }

    private var adimListesi: some View {
        NavigationStack {
            List {
                ForEach(vird.bolumler) { bolum in
                    Section {
                        ForEach(bolum.adimlar) { adim in
                            let indeks = vird.adimlar.firstIndex(of: adim) ?? 0
                            Button {
                                depo.virdAdimaGit(indeks)
                                adimListesiAcik = false
                                Haptik.paylasilan.secim()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(adim.okunus)
                                            .font(.subheadline)
                                            .foregroundStyle(tema.metin)
                                        if !adim.anlam.isEmpty {
                                            Text(adim.anlam)
                                                .font(.caption2)
                                                .foregroundStyle(tema.ikincilMetin)
                                                .lineLimit(1)
                                        }
                                    }
                                    Spacer()
                                    Text("\(adim.adet)")
                                        .font(.callout.monospacedDigit())
                                        .foregroundStyle(
                                            indeks < depo.virdDurumu.adimIndeksi ? .green : tema.ikincilMetin
                                        )
                                    if indeks == depo.virdDurumu.adimIndeksi {
                                        Image(systemName: "arrow.right.circle.fill")
                                            .foregroundStyle(tema.vurgu)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        HStack {
                            Text(bolum.baslik)
                            Spacer()
                            Text("\(bolum.toplamAdet)")
                                .font(.caption.monospacedDigit())
                        }
                    }
                }
            }
            .temaliListe(tema)
            .navigationTitle("Adımlar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Kapat") { adimListesiAcik = false }
                }
            }
        }
    }

    private var modBaglantisi: Binding<SaymaModu> {
        Binding(
            get: { depo.ayarlar.saymaModu },
            set: { depo.ayarlar.saymaModu = $0; Haptik.paylasilan.secim() }
        )
    }

    // MARK: - Hareketler

    private var suruklemeHareketi: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { deger in
                let esik = max(12, depo.ayarlar.suruklemeEsigi)

                guard depo.ayarlar.suruklemeCoklu else {
                    guard !flickSayildi else { return }
                    let yer = deger.translation.height
                    if yer <= -esik { flickSayildi = true; yukariHareket() }
                    else if yer >= esik { flickSayildi = true; asagiHareket() }
                    return
                }

                var yer = deger.translation.height - suruklemeTabani
                var guvenlik = 0
                while yer <= -esik, guvenlik < 40 {
                    yukariHareket(); suruklemeTabani -= esik; yer += esik; guvenlik += 1
                }
                while yer >= esik, guvenlik < 40 {
                    asagiHareket(); suruklemeTabani += esik; yer -= esik; guvenlik += 1
                }
            }
            .onEnded { _ in
                suruklemeTabani = 0
                flickSayildi = false
            }
    }

    private func yukariHareket() {
        if depo.ayarlar.saymaModu == .surukleme, depo.ayarlar.suruklemeTersCevir { geri() } else { ileri() }
    }

    private func asagiHareket() {
        if depo.ayarlar.suruklemeTersCevir { ileri() } else { geri() }
    }

    private func ileri() {
        guard let adim, sayi < adim.adet else { return }
        let sonuc = depo.virdArtir()
        nabizAt()
        StokSesCalar.vurusCal(depo.ayarlar)
        switch sonuc {
        case .normal:
            Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
        case .doruk:
            Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
        case .hedef:
            if depo.ayarlar.hedefteTitresim {
                Haptik.paylasilan.hedefTamamlandi()
            } else {
                Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            }
        }
    }

    private func geri() {
        guard depo.virdAzalt() else { return }
        nabizAt(kucult: true)
        StokSesCalar.vurusCal(depo.ayarlar)
        if depo.ayarlar.geriSayimTitresimi {
            Haptik.paylasilan.geriVurus(depo.ayarlar.vurusTitresimi)
        }
    }

    private func nabizAt(kucult: Bool = false) {
        withAnimation(.easeOut(duration: 0.07)) { nabiz = kucult ? 0.975 : 1.025 }
        withAnimation(.easeOut(duration: 0.14).delay(0.07)) { nabiz = 1 }
    }
}

#Preview {
    NavigationStack { VirdGorunum() }
        .environmentObject(ZikirDepo(diskeYaz: false))
}
