import SwiftUI

/// Hedeflerim — **zaman hedefleri**.
///
/// Buradaki hedef, zikrin kendi `hedef` alanından farklıdır: oradaki bir
/// *oturumun* hedefidir (33 çek, sayaç başa dönsün), buradaki *dönem*
/// hedefidir — "günde 100", "haftada 500".
///
/// Hedefler ayrı bir sayaç tutmaz: ilerleme, uygulamanın zaten kaydettiği
/// günlük toplamlardan hesaplanır. Zikri nereden çekersen çek — sayaç, vird,
/// zen ya da otomatik — hedefe işler.
///
/// Klasör katmanı kaldırıldı; hedefler tek düz liste. Eski klasörlü kayıtlar
/// yüklenirken düzleştiriliyor (bkz. `ZikirDepo.uygula`).
struct HedeflerGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @EnvironmentObject private var yonlendirme: Yonlendirme

    @State private var hedefEkleAcik = false
    @State private var yeniZikirAcik = false
    @State private var yeniZikirBekliyor = false
    @State private var duzenlenen: Hedef?

    var body: some View {
        NavigationStack {
            List {
                Group {
                    if depo.hedefler.isEmpty {
                        bosDurum
                    } else {
                        Section {
                            ForEach(depo.hedefler) { hedef in
                                hedefSatiri(hedef)
                                    .swipeActions(edge: .trailing) {
                                        Button(role: .destructive) {
                                            depo.hedefSil(hedef.id)
                                        } label: {
                                            Label("Sil", systemImage: "trash")
                                        }
                                        Button {
                                            duzenlenen = hedef
                                        } label: {
                                            Label("Düzenle", systemImage: "slider.horizontal.3")
                                        }
                                        .tint(tema.vurgu)
                                    }
                            }
                            .onDelete { depo.hedefSil(indeksler: $0) }
                        } footer: {
                            Text("İlerleme günlük toplamlardan hesaplanır; zikri "
                                 + "sayaçtan, virdden ya da zenden çekmen fark etmez.")
                        }
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle("Hedeflerim")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        hedefEkleAcik = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Hedef ekle")
                }
            }
            .sheet(isPresented: $hedefEkleAcik, onDismiss: {
                // Sayfa kapanma canlandırması bitmeden ikincisini açmak iOS'ta
                // ikinci sayfanın hiç açılmamasına yol açıyor; bu yüzden
                // gerçek kapanışı (onDismiss) beklenir, sabit gecikme değil.
                if yeniZikirBekliyor {
                    yeniZikirBekliyor = false
                    yeniZikirAcik = true
                }
            }) {
                HedefEkleGorunum(yeniZikirIstendi: {
                    yeniZikirBekliyor = true
                    hedefEkleAcik = false
                })
                .environmentObject(depo)
                .environment(\.tema, depo.ayarlar.tema)
            }
            .sheet(isPresented: $yeniZikirAcik, onDismiss: {
                // Yeni zikir eklendikten sonra hedef sayfası geri açılıyor ki
                // kullanıcı az önce yazdığı zikri hemen seçebilsin.
                hedefEkleAcik = true
            }) {
                YeniZikirGorunum()
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
            }
            .sheet(item: $duzenlenen) { hedef in
                HedefEkleGorunum(duzenlenen: hedef, yeniZikirIstendi: {})
                    .environmentObject(depo)
                    .environment(\.tema, depo.ayarlar.tema)
            }
        }
    }

    // MARK: Boş durum

    private var bosDurum: some View {
        VStack(spacing: 10) {
            Image(systemName: "target")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(tema.ucuncuMetin)
            Text("Henüz hedef yok")
                .font(.headline)
                .foregroundStyle(tema.metin)
            Text("Bir zikir için dönem hedefi koy: günde 100, haftada 500 gibi. "
                 + "Bu, zikrin kendi hedefinden ayrıdır — oradaki bir oturumun "
                 + "hedefi, buradaki dönemin.")
                .font(.callout)
                .multilineTextAlignment(.center)
                .foregroundStyle(tema.ikincilMetin)

            Button {
                hedefEkleAcik = true
            } label: {
                Label("Hedef ekle", systemImage: "plus")
                    .font(.callout.weight(.medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(tema.vurgu.opacity(0.16), in: Capsule())
                    .foregroundStyle(tema.vurgu)
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .listRowBackground(Color.clear)
    }

    // MARK: Satır

    private func hedefSatiri(_ hedef: Hedef) -> some View {
        let zikir = depo.zikir(hedef.zikirID)
        let toplam = depo.donemToplami(hedef.zikirID, hedef.duzen)
        let oran = hedef.adet > 0 ? min(1, Double(toplam) / Double(hedef.adet)) : 0
        let tamam = hedef.adet > 0 && toplam >= hedef.adet

        return Button {
            depo.acikOturumlariKapat()
            depo.seciliZikirID = hedef.zikirID
            yonlendirme.sekme = .sayac
            Haptik.paylasilan.secim()
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(zikir?.okunus ?? "Silinmiş zikir")
                        .font(.body.weight(.medium))
                        .foregroundStyle(tema.metin)
                        .lineLimit(1)

                    Spacer(minLength: 6)

                    Text("\(toplam) / \(hedef.adet)")
                        .font(.callout.monospacedDigit())
                        .foregroundStyle(tamam ? .green : tema.vurgu)
                }

                GeometryReader { olcu in
                    ZStack(alignment: .leading) {
                        Capsule().fill(tema.dolgu)
                        Capsule()
                            .fill(tamam ? Color.green : tema.vurgu)
                            .frame(width: olcu.size.width * oran)
                    }
                }
                .frame(height: 5)

                HStack(spacing: 6) {
                    Text(hedef.duzen.baslik)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(tema.ikincilMetin)
                    if tamam {
                        Label("tamam", systemImage: "checkmark.seal.fill")
                            .font(.caption2)
                            .foregroundStyle(.green)
                    } else if hedef.adet > toplam {
                        Text("· \(hedef.adet - toplam) kaldı")
                            .font(.caption2.monospacedDigit())
                            .foregroundStyle(tema.ucuncuMetin)
                    }
                }
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Hedef ekleme / düzenleme

/// Zikri mevcutlardan seç (ya da oradan yeni zikir yazmaya git), adet ve
/// dönem ver.
///
/// Düzenlemede zikir değiştirilemez: ilerleme o zikrin geçmiş toplamlarından
/// okunduğu için zikri değiştirmek, sayıyı sessizce başka bir şeyin sayısı
/// hâline getirirdi. Zikri değiştirmek isteyen hedefi silip yenisini kurar.
struct HedefEkleGorunum: View {
    @Environment(\.tema) private var tema
    @Environment(\.dismiss) private var kapat
    @EnvironmentObject private var depo: ZikirDepo

    var duzenlenen: Hedef? = nil
    /// "Listede yoksa yeni zikir yaz" — sayfayı kapatıp yeni zikir ekranını
    /// açmak çağıranın işi; iki sayfanın sırası orada yönetiliyor.
    var yeniZikirIstendi: () -> Void

    @State private var secilenZikir: Zikir?
    @State private var adet = 100
    /// Adet alanında yazılan metin. Ayrı tutuluyor ki alan silinip yeniden
    /// yazılırken araya "1" girmesin; geçerli her sayı `adet`e işlenir.
    @State private var adetYazisi = "100"
    @State private var duzen: HedefDuzeni = .gun
    @State private var seciciAcik = false

    private static let hazirAdetler = [33, 100, 313, 500, 1000, 5000]

    private var duzenlemeMi: Bool { duzenlenen != nil }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    Section("Zikir") {
                        if duzenlemeMi {
                            HStack {
                                Text(secilenZikir?.okunus ?? duzenlenen?.zikirID ?? "—")
                                    .foregroundStyle(tema.ikincilMetin)
                                    .lineLimit(2)
                                Spacer()
                            }
                        } else {
                            Button {
                                seciciAcik = true
                            } label: {
                                HStack {
                                    Text(secilenZikir?.okunus ?? "Zikir seç")
                                        .foregroundStyle(secilenZikir == nil ? tema.ikincilMetin : tema.metin)
                                        .lineLimit(2)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(tema.ucuncuMetin)
                                }
                            }
                            .buttonStyle(.plain)

                            Button {
                                yeniZikirIstendi()
                            } label: {
                                Label("Listede yoksa yeni zikir yaz", systemImage: "square.and.pencil")
                                    .font(.callout)
                                    .foregroundStyle(tema.vurgu)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Section {
                        Picker("Dönem", selection: $duzen) {
                            ForEach(HedefDuzeni.allCases) { d in
                                Text(d.baslik).tag(d)
                            }
                        }
                        .pickerStyle(.segmented)

                        Stepper(value: $adet, in: 1...Self.enFazlaAdet, step: adetAdimi) {
                            HStack {
                                Text("Adet")
                                Spacer()
                                // Elle yazılabilir; artı/eksi büyük sayılarda adımı büyütür.
                                TextField("Adet", text: $adetYazisi)
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.trailing)
                                    .font(.body.monospacedDigit().weight(.medium))
                                    .foregroundStyle(tema.vurgu)
                                    .frame(maxWidth: 150)
                            }
                        }
                        .onChange(of: adetYazisi) { _, yeni in adetYazildi(yeni) }
                        .onChange(of: adet) { _, yeni in
                            if Int(adetYazisi) != yeni { adetYazisi = "\(yeni)" }
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Self.hazirAdetler, id: \.self) { sayi in
                                    Button {
                                        adet = sayi
                                        Haptik.paylasilan.secim()
                                    } label: {
                                        Text("\(sayi)")
                                            .font(.caption.monospacedDigit())
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(adet == sayi ? tema.vurgu.opacity(0.18) : tema.dolgu,
                                                        in: Capsule())
                                            .foregroundStyle(adet == sayi ? tema.vurgu : tema.ikincilMetin)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    } header: {
                        Text("Ne kadar")
                    } footer: {
                        Text("Dönem hedefi. Zikrin kendi devri (bir turda kaç çekilecek) "
                             + "sayaç ekranından ayarlanır.")
                    }
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle(duzenlemeMi ? "Hedefi düzenle" : "Hedef ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Vazgeç") { kapat() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(duzenlemeMi ? "Kaydet" : "Ekle") { kaydet() }
                        .disabled(!duzenlemeMi && secilenZikir == nil)
                }
            }
            .sheet(isPresented: $seciciAcik) {
                ZikirSeciciGorunum { secilen in
                    secilenZikir = secilen
                    if secilen.hedef > 0 { adet = secilen.hedef }
                }
                .environmentObject(depo)
                .environment(\.tema, depo.ayarlar.tema)
            }
            .onAppear {
                guard let d = duzenlenen else { return }
                secilenZikir = depo.zikir(d.zikirID)
                adet = d.adet
                duzen = d.duzen
            }
        }
    }

    /// Bir dönem hedefinin üst sınırı: bir milyar.
    private static let enFazlaAdet = 1_000_000_000

    /// Yazılan metni `adet`e işler: yalnızca rakam, en fazla bir milyar.
    /// Boşken ya da 0 iken `adet` son geçerli değerinde kalır.
    private func adetYazildi(_ yeni: String) {
        let rakamlar = String(yeni.filter(\.isNumber).prefix(10))
        if rakamlar != yeni { adetYazisi = rakamlar; return }
        guard let sayi = Int(rakamlar), sayi > 0 else { return }
        if sayi > Self.enFazlaAdet {
            adetYazisi = "\(Self.enFazlaAdet)"
            return
        }
        adet = sayi
    }

    /// Büyük sayılarda tek tek artırmak eziyet olur.
    private var adetAdimi: Int {
        switch adet {
        case ..<100:         return 1
        case ..<1000:        return 10
        case ..<10000:       return 100
        case ..<100_000:     return 1000
        case ..<1_000_000:   return 10_000
        case ..<10_000_000:  return 100_000
        default:             return 1_000_000
        }
    }

    private func kaydet() {
        if let d = duzenlenen {
            depo.hedefGuncelle(d.id, adet: adet, duzen: duzen)
        } else {
            guard let zikir = secilenZikir else { return }
            depo.hedefEkle(zikirID: zikir.id, adet: adet, duzen: duzen)
        }
        Haptik.paylasilan.hedefTamamlandi()
        kapat()
    }
}

#Preview {
    HedeflerGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
        .environmentObject(Yonlendirme())
}
