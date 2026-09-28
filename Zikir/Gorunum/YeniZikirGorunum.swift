import SwiftUI

struct YeniZikirGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo
    @Environment(\.dismiss) private var kapat

    /// Var olan bir kullanıcı zikri düzenleniyorsa dolu gelir.
    var duzenlenen: Zikir? = nil
    /// Ebced ekranından "bu sayıyı hedef yap" ile gelindiğinde ön dolgu.
    var hazirArapca: String = ""
    var hazirHedef: Int = 0

    @State private var arapca = ""
    @State private var okunus = ""
    @State private var anlam = ""
    @State private var kaynak = ""
    @State private var etiket = ""
    @State private var icsellestirme = ""
    @State private var okunusTam = ""
    @State private var meal = ""
    @State private var hedefMetni = "33"
    @State private var hedefiEbcedeBagla = false

    private var hedef: Int {
        hedefiEbcedeBagla ? Ebced.kokKebir(arapca) : (Int(hedefMetni) ?? 0)
    }

    private var kaydedilebilir: Bool {
        !okunus.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Group {
                    if let duzenlenen, !duzenlenen.kullaniciZikri {
                        Section {
                            Text("Bu yerleşik bir zikir. Değişikliklerin yalnızca bu cihazda geçerli olur; istersen sonradan aslına döndürebilirsin.")
                                .font(.caption)
                                .foregroundStyle(tema.ikincilMetin)
                        }
                    }

                    Section("Zikir") {
                        TextField("Okunuş (ör. Yâ Latîf)", text: $okunus)
                            .textInputAutocapitalization(.words)

                        TextField("Arapça yazım", text: $arapca)
                            .font(.system(size: 22))
                            .environment(\.layoutDirection, .rightToLeft)

                        TextField("Anlamı", text: $anlam, axis: .vertical)
                            .lineLimit(1...3)

                        TextField("Kaynak (isteğe bağlı)", text: $kaynak)

                        TextField("Etiket (isteğe bağlı)", text: $etiket)
                    }

                    Section {
                        TextField("İçselleştirme önerisi (isteğe bağlı)", text: $icsellestirme, axis: .vertical)
                            .lineLimit(1...4)
                    } footer: {
                        Text("Zen ekranında ampul düğmesiyle açılan öneri. Boşsa düğme çıkmaz.")
                    }

                    Section {
                        TextField("Tam okunuş (isteğe bağlı)", text: $okunusTam, axis: .vertical)
                            .lineLimit(1...4)
                        TextField("Tam meal (isteğe bağlı)", text: $meal, axis: .vertical)
                            .lineLimit(1...4)
                    } footer: {
                        Text("Doluysa ekranlarda kısa okunuş/anlam yerine bu gösterilir (uzun âyet/sûre metinleri gibi).")
                    }

                    Section {
                        Toggle(isOn: $hedefiEbcedeBagla) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Devir = ebced değeri")
                                if Ebced.gecerliMi(arapca) {
                                    Text("Ebced-i kebîr: \(Ebced.kokKebir(arapca))")
                                        .font(.caption)
                                        .foregroundStyle(tema.ikincilMetin)
                                } else {
                                    Text("Arapça yazımı gir ki ebced hesaplanabilsin.")
                                        .font(.caption)
                                        .foregroundStyle(tema.ikincilMetin)
                                }
                            }
                        }
                        .disabled(!Ebced.gecerliMi(arapca))

                        if !hedefiEbcedeBagla {
                            HStack {
                                Text("Devir")
                                Spacer()
                                TextField("0", text: $hedefMetni)
                                    .keyboardType(.numberPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 90)
                            }
                            HStack(spacing: 8) {
                                ForEach([33, 99, 100, 313, 500, 1000], id: \.self) { sayi in
                                    Button("\(sayi)") { hedefMetni = "\(sayi)" }
                                        .buttonStyle(.bordered)
                                        .font(.caption)
                                }
                            }
                        }
                    } header: {
                        Text("Devir")
                    } footer: {
                        Text(hedef > 0 ? "Bir devir \(hedef) zikir; her devir sonunda halka baştan dolar. 0 girersen devirsiz (serbest) sayar." : "Devirsiz — sayaç sınırsız artar.")
                    }
            
                }
                .temaliSatir(tema)
            }
            .temaliListe(tema)
            .navigationTitle(duzenlenen == nil ? "Yeni Zikir" : "Zikri Düzenle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Vazgeç") { kapat() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") { kaydet() }
                        .disabled(!kaydedilebilir)
                }
            }
            .onAppear(perform: doldur)
        }
    }

    private func doldur() {
        if let duzenlenen {
            arapca = duzenlenen.arapca
            okunus = duzenlenen.okunus
            anlam = duzenlenen.anlam
            kaynak = duzenlenen.kaynak
            etiket = duzenlenen.etiket
            icsellestirme = duzenlenen.icsellestirme
            okunusTam = duzenlenen.okunusTam
            meal = duzenlenen.meal
            hedefMetni = "\(duzenlenen.hedef)"
        } else {
            if !hazirArapca.isEmpty { arapca = hazirArapca }
            if hazirHedef > 0 { hedefMetni = "\(hazirHedef)" }
        }
    }

    private func kaydet() {
        let temizOkunus = okunus.trimmingCharacters(in: .whitespacesAndNewlines)
        let temizArapca = arapca.trimmingCharacters(in: .whitespacesAndNewlines)

        if var mevcut = duzenlenen {
            mevcut.arapca = temizArapca
            mevcut.okunus = temizOkunus
            mevcut.anlam = anlam.trimmingCharacters(in: .whitespacesAndNewlines)
            mevcut.kaynak = kaynak.trimmingCharacters(in: .whitespacesAndNewlines)
            mevcut.etiket = etiket.trimmingCharacters(in: .whitespacesAndNewlines)
            mevcut.icsellestirme = icsellestirme.trimmingCharacters(in: .whitespacesAndNewlines)
            mevcut.okunusTam = okunusTam.trimmingCharacters(in: .whitespacesAndNewlines)
            mevcut.meal = meal.trimmingCharacters(in: .whitespacesAndNewlines)
            mevcut.hedef = hedef
            depo.guncelle(mevcut)
        } else {
            var yeni = Zikir.yeni(arapca: temizArapca, okunus: temizOkunus,
                                  anlam: anlam.trimmingCharacters(in: .whitespacesAndNewlines),
                                  hedef: hedef)
            yeni.kaynak = kaynak.trimmingCharacters(in: .whitespacesAndNewlines)
            depo.ekle(yeni)
            depo.seciliZikirID = yeni.id
        }
        Haptik.paylasilan.secim()
        kapat()
    }
}
