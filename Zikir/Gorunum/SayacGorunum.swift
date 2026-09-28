import SwiftUI
import UIKit

struct SayacGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo

    @State private var seciciAcik = false
    @State private var sifirlaSorusu = false
    @State private var zenAcik = false
    @State private var carkAcik = false
    @State private var otomatikAcik = false
    @State private var sonradanEkleAcik = false
    @State private var ayarlarAcik = false
    @State private var fonSesiAcik = false
    @State private var manuelHedefAcik = false
    @State private var manuelHedefMetni = ""

    // Sürükleme durumu
    @State private var suruklemeTabani: CGFloat = 0
    @State private var suruklemeAktif = false
    @State private var flickSayildi = false

    // Görsel geri bildirim
    @State private var nabiz: CGFloat = 1
    @State private var parilti: Double = 0


    private var zikir: Zikir { depo.seciliZikir }
    private var sayi: Int { depo.sayac(zikir.id) }

    /// Halka her devirde baştan dolar (tespih çeker gibi).
    private var ilerleme: Double { zikir.devirIlerlemesi(sayi) }

    private var gosterilenSayi: Int {
        if depo.ayarlar.kalaniGoster, zikir.hedef > 0 {
            return zikir.devirKalani(sayi)
        }
        return sayi
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                baslik
                saymaBolgesi
                altCubuk
            }
            .background(tema.zemin)
            .navigationTitle("Tesbih")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Sonradan ekleme: istatistikteki "+" ile aynı sayfa. Sayfa
                // kapanınca bu ekrana dönülür.
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        fonSesiAcik = true
                        Haptik.paylasilan.secim()
                    } label: {
                        Image(systemName: depo.ayarlar.zenArkaSes == .kapali ? "speaker.slash" : "speaker.wave.2")
                    }
                    .accessibilityLabel("Fon sesi")
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        sonradanEkleAcik = true
                        Haptik.paylasilan.secim()
                    } label: {
                        Label("Sonradan ekle", systemImage: "plus")
                    }
                }
                // Modlar tek menüde. Ayrı ayrı dururken büyük yazı boyutunda
                // çubuğa sığmıyor, iOS fazlasını "•••" altına topluyordu ve
                // ayarlar oraya düşünce açılmıyordu.
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            otomatikAcik = true
                        } label: {
                            Label("Metronom", systemImage: "metronome")
                        }
                        Button {
                            zenAcik = true
                        } label: {
                            Label("Zen", systemImage: "water.waves")
                        }
                        Button {
                            carkAcik = true
                        } label: {
                            Label("Taş", systemImage: "gearshape.2")
                        }
                        Divider()
                        // Boş (metinsiz) sayaç. Listede "Serbest sayaç" olarak da
                        // duruyor ama orada aranması gerekiyordu.
                        Button {
                            depo.acikOturumlariKapat()
                            depo.seciliZikirID = depo.seciliZikirID == "temel-serbest"
                                ? "temel-subhanallah" : "temel-serbest"
                            Haptik.paylasilan.secim()
                        } label: {
                            Label(depo.seciliZikirID == "temel-serbest" ? "Zikre dön" : "Serbest sayaç",
                                  systemImage: depo.seciliZikirID == "temel-serbest"
                                    ? "circle.inset.filled" : "circle.dashed")
                        }
                    } label: {
                        Image(systemName: "square.stack.3d.up")
                    }
                    .accessibilityLabel("Modlar")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    // Düz düğme + navigationDestination: araç çubuğundaki
                    // NavigationLink, yanında sayfa açan başka düğmeler varken
                    // dokunuşa yanıt vermeyebiliyordu.
                    Button {
                        ayarlarAcik = true
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                    }
                    .accessibilityLabel("Ayarlar")
                }
            }
            .fonSesi()
            .navigationDestination(isPresented: $ayarlarAcik) { AyarlarGorunum() }
            .sheet(isPresented: $fonSesiAcik) { FonSesiSayfasi() }
            .fullScreenCover(isPresented: $otomatikAcik) {
                OtomatikGorunum()
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
                    .preferredColorScheme(depo.ayarlar.tema.renkSemasi)
            }
            .fullScreenCover(isPresented: $carkAcik) {
                CarkGorunum()
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
                    .preferredColorScheme(depo.ayarlar.tema.renkSemasi)
            }
            .fullScreenCover(isPresented: $zenAcik) {
                ZenGorunum()
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
                    .preferredColorScheme(depo.ayarlar.tema.renkSemasi)
            }
            .sheet(isPresented: $sonradanEkleAcik) {
                SonradanEkleGorunum(zikirID: zikir.id)
            }
            .sheet(isPresented: $seciciAcik) {
                ZikirSeciciGorunum { secilen in
                    depo.acikOturumlariKapat()
                    depo.seciliZikirID = secilen.id
                    Haptik.paylasilan.secim()
                }
            }
            .alert("Sayacı sıfırla", isPresented: $sifirlaSorusu) {
                Button("Vazgeç", role: .cancel) {}
                Button("Sıfırla", role: .destructive) {
                    depo.sifirla(zikir)
                    Haptik.paylasilan.sifirlandi()
                }
            } message: {
                Text("Çekilen \(sayi) zikir istatistiklerde kalır, sayaç sıfırdan başlar.")
            }
            .alert("Devir gir", isPresented: $manuelHedefAcik) {
                TextField("0", text: $manuelHedefMetni)
                    .keyboardType(.numberPad)
                Button("Vazgeç", role: .cancel) {}
                Button("Tamam") {
                    depo.hedefBelirle(zikir, hedef: Int(manuelHedefMetni) ?? 0)
                    Haptik.paylasilan.secim()
                }
            } message: {
                Text("Bir devrin kaç zikir olduğu. 0 girersen devirsiz (serbest) sayar.")
            }
            .onAppear {
                Haptik.paylasilan.hazirla()
                StokSesCalar.gerekirseHazirla(depo.ayarlar)
                UIApplication.shared.isIdleTimerDisabled = depo.ayarlar.ekranAcikKalsin
            }
            .onDisappear {
                UIApplication.shared.isIdleTimerDisabled = false
                depo.acikOturumlariKapat()
            }
            .onChange(of: depo.ayarlar.vurusTitresimi) { _, _ in
                Haptik.paylasilan.hazirla()
            }
            .onChange(of: depo.ayarlar.dorukDeseni) { _, _ in
                Haptik.paylasilan.hazirla()
            }
            .onChange(of: depo.ayarlar) { _, yeni in
                StokSesCalar.gerekirseHazirla(yeni)
            }
        }
    }

    // MARK: - Başlık

    private var baslik: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Button {
                    depo.favoriDegistir(zikir)
                    Haptik.paylasilan.secim()
                } label: {
                    Image(systemName: favoriMi ? "star.fill" : "star")
                        .font(.subheadline)
                        .foregroundStyle(favoriMi ? .yellow : tema.ucuncuMetin)
                        .frame(width: 34, height: 34)
                        .background(tema.kart, in: Circle())
                }
                .buttonStyle(.plain)

                Button {
                    seciciAcik = true
                } label: {
                    HStack(spacing: 5) {
                        Text(zikir.baslik)
                            .font(.headline)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                            .multilineTextAlignment(.center)
                        Image(systemName: "chevron.down")
                            .font(.caption2.weight(.semibold))
                    }
                    .foregroundStyle(tema.metin)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(tema.kart, in: Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)

            // Arapça, okunuş ve meal tek blok hâlinde birlikte kayar.
            ZikirMetni(
                arapca: zikir.arapca,
                okunus: zikir.gosterilecekOkunus,
                meal: zikir.gosterilecekAnlam,
                arapcaGoster: depo.ayarlar.arapcaGoster,
                mealGoster: depo.ayarlar.anlamGoster,
                enFazlaYukseklik: 200
            )

            if !zikir.kaynak.isEmpty || !zikir.etiket.isEmpty {
                HStack(spacing: 10) {
                    if !zikir.etiket.isEmpty {
                        Text(zikir.etiket)
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(tema.vurgu)
                    }
                    KaynakEtiketi(kaynak: zikir.kaynak)
                }
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    /// Uzun metinlerde yazıyı küçültür ki ekrana sığsın.
    private var arapcaBoyutu: CGFloat {
        switch zikir.arapca.count {
        case 0...18:   return 40
        case 19...45:  return 30
        case 46...110: return 23
        default:       return 19
        }
    }

    // MARK: - Sayma bölgesi

    /// Dokunma ve sürüklemenin ortak hedefi: ekranın orta bölümünün tamamı.
    private var saymaAlani: some View {
        ZStack {
            tema.zemin
            halka
            if suruklemeAktif { suruklemeIpucu }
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
        ZStack {
            Circle()
                .stroke(tema.dolgu, lineWidth: 14)

            Circle()
                .trim(from: 0, to: ilerleme)
                .stroke(
                    hedefTamam ? Color.green : tema.vurgu,
                    style: StrokeStyle(lineWidth: 14, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.18), value: ilerleme)

            Circle()
                .stroke(tema.vurgu, lineWidth: 14)
                .opacity(parilti)
                .blur(radius: 6)

            VStack(spacing: 4) {
                Text("\(gosterilenSayi)")
                    .font(.system(size: 68, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .contentTransition(.numericText(value: Double(gosterilenSayi)))
                    .animation(.snappy(duration: 0.16), value: gosterilenSayi)
                    .foregroundStyle(tema.metin)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                if zikir.hedef > 0, depo.ayarlar.devirGoster {
                    Text(depo.ayarlar.kalaniGoster ? "kalan · \(zikir.devirSatiri(sayi))" : zikir.devirSatiri(sayi))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(tema.ikincilMetin)
                }

                if bugunkuAdet > 0 {
                    Text("bugün \(bugunkuAdet)")
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(tema.ucuncuMetin)
                }
            }
            .padding(30)
        }
        .frame(width: 250, height: 250)
        .scaleEffect(nabiz)
        .overlay(alignment: .bottom) {
            if hedefTamam {
                Label("devir tamam", systemImage: "checkmark.seal.fill")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.green)
                    .offset(y: 26)
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: hedefTamam)
    }

    private var favoriMi: Bool { depo.favoriler.contains(zikir.id) }

    /// Devir tam bu çekişte bitti mi — sonraki çekişte halka baştan başlar.
    private var hedefTamam: Bool { zikir.devirBitti(sayi) }

    private var bugunkuAdet: Int { depo.bugunToplami(zikir.id) }

    private var hedefEtiketi: String { zikir.hedef > 0 ? "\(zikir.hedef)" : "∞" }

    private static let hazirHedefler: Set<Int> = [0, 33, 99, 100, 313, 500, 1000]

    private var suruklemeIpucu: some View {
        VStack {
            Image(systemName: depo.ayarlar.suruklemeTersCevir ? "chevron.compact.down" : "chevron.compact.up")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(tema.vurgu.opacity(0.55))
            Spacer()
            Image(systemName: depo.ayarlar.suruklemeTersCevir ? "chevron.compact.up" : "chevron.compact.down")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(tema.ucuncuMetin)
        }
        .padding(.vertical, 24)
        .allowsHitTesting(false)
        .transition(.opacity)
    }

    // MARK: - Alt çubuk

    private var altCubuk: some View {
        VStack(spacing: 12) {
            Text(depo.ayarlar.saymaModu.aciklama)
                .font(.caption2)
                .foregroundStyle(tema.ucuncuMetin)

            HStack(spacing: 10) {
                Button {
                    sifirlaSorusu = true
                } label: {
                    Label("Sıfırla", systemImage: "arrow.counterclockwise")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                }
                .buttonStyle(.bordered)
                .disabled(sayi == 0)

                Picker("Sayma modu", selection: modBaglantisi) {
                    ForEach(SaymaModu.allCases) { mod in
                        Image(systemName: mod.simge).tag(mod)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 110)

                Menu {
                    Picker("Devir", selection: hedefBaglantisi) {
                        if !Self.hazirHedefler.contains(zikir.hedef), zikir.hedef != zikir.ebced, zikir.hedef > 0 {
                            Text("Şu an · \(zikir.hedef)").tag(zikir.hedef)
                        }
                        Text("33").tag(33)
                        Text("99").tag(99)
                        Text("100").tag(100)
                        Text("313").tag(313)
                        Text("500").tag(500)
                        Text("1000").tag(1000)
                        if zikir.ebced > 0 {
                            Text("Ebced · \(zikir.ebced)").tag(zikir.ebced)
                        }
                        Text("Serbest").tag(0)
                    }
                    Divider()
                    Divider()
                    Button {
                        sonradanEkleAcik = true
                    } label: {
                        Label("Sonradan ekle…", systemImage: "plus.circle")
                    }
                    Divider()
                    Button("Manuel gir…") {
                        manuelHedefMetni = zikir.hedef > 0 ? "\(zikir.hedef)" : ""
                        manuelHedefAcik = true
                    }
                    if !zikir.kullaniciZikri {
                        Button("Varsayılan devre dön") {
                            depo.hedefiVarsayilanaDondur(zikir)
                        }
                    }
                } label: {
                    Label(hedefEtiketi, systemImage: "arrow.triangle.2.circlepath")
                        .font(.subheadline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                }
                .buttonStyle(.bordered)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    private var modBaglantisi: Binding<SaymaModu> {
        Binding(
            get: { depo.ayarlar.saymaModu },
            set: { depo.ayarlar.saymaModu = $0; Haptik.paylasilan.secim() }
        )
    }

    private var hedefBaglantisi: Binding<Int> {
        Binding(
            get: { zikir.hedef },
            set: { depo.hedefBelirle(zikir, hedef: $0); Haptik.paylasilan.secim() }
        )
    }

    // MARK: - Hareketler

    private var suruklemeHareketi: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { deger in
                if !suruklemeAktif {
                    withAnimation(.easeOut(duration: 0.15)) { suruklemeAktif = true }
                }
                let esik = max(12, depo.ayarlar.suruklemeEsigi)

                guard depo.ayarlar.suruklemeCoklu else {
                    // Varsayılan: her dokunuş+flick hareketi yalnızca bir kere sayar.
                    // Parmak kalkana kadar kilitli kalır.
                    guard !flickSayildi else { return }
                    let yer = deger.translation.height
                    if yer <= -esik {
                        yukariHareket()
                        flickSayildi = true
                    } else if yer >= esik {
                        asagiHareket()
                        flickSayildi = true
                    }
                    return
                }

                // Çoklu mod: parmak kalkmadan da her eşikte bir sayar (tespih çevirir gibi).
                var yer = deger.translation.height - suruklemeTabani
                var guvenlik = 0
                while yer <= -esik, guvenlik < 40 {
                    yukariHareket()
                    suruklemeTabani -= esik
                    yer += esik
                    guvenlik += 1
                }
                while yer >= esik, guvenlik < 40 {
                    asagiHareket()
                    suruklemeTabani += esik
                    yer -= esik
                    guvenlik += 1
                }
            }
            .onEnded { _ in
                suruklemeTabani = 0
                flickSayildi = false
                withAnimation(.easeOut(duration: 0.25)) { suruklemeAktif = false }
            }
    }

    /// Yukarı kaydırma ve dokunma. "Ters çevir" yalnızca sürükleme modunda geçerlidir;
    /// dokunma her zaman ileri sayar.
    private func yukariHareket() {
        if depo.ayarlar.saymaModu == .surukleme, depo.ayarlar.suruklemeTersCevir {
            geri()
        } else {
            ileri()
        }
    }

    private func asagiHareket() {
        if depo.ayarlar.suruklemeTersCevir { ileri() } else { geri() }
    }

    private func ileri() {
        let sonuc = depo.artir(zikir)
        nabizAt()
        StokSesCalar.vurusCal(depo.ayarlar)

        switch sonuc {
        case .normal:
            Haptik.paylasilan.vurus(depo.ayarlar.vurusTitresimi)
        case .doruk:
            Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            parildat(0.35)
        case .hedef:
            if depo.ayarlar.hedefteTitresim {
                Haptik.paylasilan.hedefTamamlandi()
            } else {
                Haptik.paylasilan.doruk(depo.ayarlar.dorukDeseni)
            }
            parildat(0.6)
        }
    }

    private func geri() {
        guard depo.azalt(zikir) else { return }
        nabizAt(kucult: true)
        StokSesCalar.vurusCal(depo.ayarlar)
        if depo.ayarlar.geriSayimTitresimi {
            Haptik.paylasilan.geriVurus(depo.ayarlar.vurusTitresimi)
        }
    }

    // MARK: - Görsel geri bildirim

    private func nabizAt(kucult: Bool = false) {
        withAnimation(.easeOut(duration: 0.07)) { nabiz = kucult ? 0.975 : 1.025 }
        withAnimation(.easeOut(duration: 0.14).delay(0.07)) { nabiz = 1 }
    }

    private func parildat(_ siddet: Double) {
        withAnimation(.easeOut(duration: 0.12)) { parilti = siddet }
        withAnimation(.easeOut(duration: 0.5).delay(0.12)) { parilti = 0 }
    }
}

#Preview {
    SayacGorunum().environmentObject(ZikirDepo(diskeYaz: false))
}
