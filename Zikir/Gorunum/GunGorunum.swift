import SwiftUI

struct GunGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @EnvironmentObject private var yonlendirme: Yonlendirme

    @State private var secilenGun = GunZikirleri.bugun()
    @State private var ekleAcik = false

    private var virt: GunVirdi { depo.virt(gun: secilenGun) }
    private var bugunMu: Bool { secilenGun == GunZikirleri.bugun() }

    private var zikirler: [Zikir] {
        virt.zikirIDleri.compactMap { depo.zikir($0) }
    }

    var body: some View {
        // Bu ekran artık vird listesinden itiliyor; NavigationStack'i üstteki
        // görünüm sağlıyor.
        List {
                Group {
                    virdKarti

                    gunSecici

                    if !virt.not.isEmpty {
                        Section {
                            BilgiKarti(metin: virt.not, simge: kaynakliMi ? "book.closed" : "info.circle")
                                .listRowInsets(EdgeInsets())
                                .listRowBackground(Color.clear)
                        }
                    }

                    Section {
                        if zikirler.isEmpty {
                            Text("Bu güne henüz zikir eklenmemiş.")
                                .foregroundStyle(tema.ikincilMetin)
                        } else {
                            ForEach(zikirler) { zikir in
                                NavigationLink {
                                    ZikirDetayGorunum(zikirID: zikir.id)
                                } label: {
                                    ZikirSatiri(
                                        zikir: zikir,
                                        sayac: depo.bugunToplami(zikir.id),
                                        ebcedGoster: depo.ayarlar.ebcedGoster,
                                        favoriMi: depo.favoriler.contains(zikir.id)
                                    )
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        depo.seciliZikirID = zikir.id
                                        yonlendirme.sekme = .sayac
                                        Haptik.paylasilan.secim()
                                    } label: { Label("Çek", systemImage: "play.fill") }
                                    .tint(.accentColor)
                                }
                            }
                            .onDelete { indeksler in
                                for indeks in indeksler {
                                    depo.virttenCikar(gun: secilenGun, zikirID: zikirler[indeks].id)
                                }
                            }
                            .onMove { kaynak, hedef in tasi(kaynak, hedef) }
                        }

                        Button {
                            ekleAcik = true
                        } label: {
                            Label("Bu güne zikir ekle", systemImage: "plus.circle")
                        }
                    } header: {
                        HStack {
                            Text("\(virt.gunAdi) virdi")
                            Spacer()
                            if bugunMu {
                                Text("bugün")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(tema.vurgu)
                            }
                        }
                    } footer: {
                        Text("Sağa kaydırıp doğrudan çekmeye başlayabilir, sola kaydırıp listeden çıkarabilirsin.")
                    }

                    Section {
                        BilgiKarti(metin: GunZikirleri.genelNot, simge: "exclamationmark.circle")
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }
            
                }
                .temaliSatir(tema)
            }
            .listStyle(.insetGrouped)
            .temaliListe(tema)
            .navigationTitle("Günün Virdi")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
            .sheet(isPresented: $ekleAcik) {
                ZikirSeciciGorunum { secilen in
                    depo.virdeEkle(gun: secilenGun, zikirID: secilen.id)
                }
            }
            .onAppear { secilenGun = GunZikirleri.bugun() }
    }

    /// Kaynağı âyet/hadise dayanan günler farklı simgeyle işaretlenir.
    private var kaynakliMi: Bool {
        virt.not.contains("Müslim") || virt.not.contains("Ebû Dâvûd") || virt.not.contains("Buhârî")
    }

    /// Vird programına giriş kartı. Sıralı bir program olduğu için ayrı ekranda
    /// yürür; buradan durumu görünür ve tek dokunuşla kaldığı yerden devam eder.
    private var virdKarti: some View {
        Section {
            NavigationLink {
                VirdGorunum()
            } label: {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        Image(systemName: "list.bullet.rectangle.portrait")
                            .foregroundStyle(tema.vurgu)
                        Text(depo.aktifVird.baslik)
                            .font(.headline)
                            .foregroundStyle(tema.metin)
                        Spacer()
                        if depo.virdBugunTamam {
                            Label("bugün tamam", systemImage: "checkmark.seal.fill")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.green)
                        } else if depo.virdSerisi > 0 {
                            Text("\(depo.virdSerisi) gün")
                                .font(.caption2.monospacedDigit().weight(.medium))
                                .foregroundStyle(tema.vurgu)
                        }
                    }

                    Text(depo.aktifVird.ozet)
                        .font(.footnote)
                        .foregroundStyle(tema.ikincilMetin)

                    HStack(spacing: 10) {
                        Text("\(depo.aktifVird.adimSayisi) adım")
                        Text("·")
                        Text("\(depo.aktifVird.toplamAdet) zikir")
                        if !depo.virdBugunTamam, depo.virdOkunanToplam > 0 {
                            Text("·")
                            Text("kaldığın yer: \(depo.virdDurumu.adimIndeksi + 1). adım")
                                .foregroundStyle(tema.vurgu)
                        }
                    }
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(tema.ucuncuMetin)

                    if !depo.virdBugunTamam, depo.virdIlerlemeOrani > 0 {
                        GeometryReader { olcu in
                            ZStack(alignment: .leading) {
                                Capsule().fill(tema.dolgu)
                                Capsule().fill(tema.vurgu)
                                    .frame(width: olcu.size.width * depo.virdIlerlemeOrani)
                            }
                        }
                        .frame(height: 4)
                    }
                }
                .padding(.vertical, 4)
            }
        } header: {
            Text("Vird")
        } footer: {
            Text("Sıralı program: açılış, üç kapı, kapanış. Her gün aynı vakitte tutulması adetten önemlidir.")
        }
    }

    private var gunSecici: some View {
        ScrollViewReader { kaydirici in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...7, id: \.self) { gun in
                        let secili = gun == secilenGun
                        let bugun = gun == GunZikirleri.bugun()
                        Button {
                            withAnimation(.easeOut(duration: 0.18)) { secilenGun = gun }
                            Haptik.paylasilan.secim()
                        } label: {
                            VStack(spacing: 3) {
                                Text(GunVirdi.gunAdlari[gun] ?? "")
                                    .font(.subheadline.weight(secili ? .semibold : .regular))
                                if bugun {
                                    Circle()
                                        .frame(width: 4, height: 4)
                                        .foregroundStyle(secili ? Color.white : tema.vurgu)
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                secili ? tema.vurgu : tema.kart,
                                in: Capsule()
                            )
                            .foregroundStyle(secili ? Color.white : Color.primary)
                        }
                        .buttonStyle(.plain)
                        .id(gun)
                    }
                }
                .padding(.vertical, 4)
            }
            .onAppear { kaydirici.scrollTo(GunZikirleri.bugun(), anchor: .center) }
        }
        .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
        .listRowBackground(Color.clear)
    }

    private func tasi(_ kaynak: IndexSet, _ hedef: Int) {
        guard let indeks = depo.gunVirdleri.firstIndex(where: { $0.gun == secilenGun }) else { return }
        depo.gunVirdleri[indeks].zikirIDleri.move(fromOffsets: kaynak, toOffset: hedef)
        depo.kaydetHemen()
    }
}

#Preview {
    GunGorunum()
        .environmentObject(ZikirDepo(diskeYaz: false))
        .environmentObject(Yonlendirme())
}
