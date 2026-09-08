import SwiftUI

/// Vird sekmesinin kökü: bütün vird programları burada listelenir, günün virdi
/// de altında bir bölüm olarak durur.
///
/// Eskiden virde ulaşmanın tek yolu, vird ekranındaki menüden aktif virdi
/// değiştirmekti; hangi virdlerin bulunduğu görünmüyordu. Artık liste açık:
/// bir virde dokunmak onu aktif yapar ve kaldığı yerden açar.
struct VirdlerGorunum: View {
    @Environment(\.tema) private var tema
    @EnvironmentObject private var depo: ZikirDepo

    @State private var acilanVird: String?

    var body: some View {
        NavigationStack {
            List {
                Group {
                    Section {
                        ForEach(depo.virdListesi) { vird in
                            Button {
                                depo.virdSec(vird.id)
                                Haptik.paylasilan.secim()
                                acilanVird = vird.id
                            } label: {
                                satir(vird)
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        Text("Virdler")
                    } footer: {
                        Text("Vird, tek tek çekilen zikirlerden farklı olarak sıralı bir programdır: adımlar belirli adetlerle art arda okunur, kaldığın yer ertesi güne kadar saklanır.")
                    }

                    Section {
                        NavigationLink {
                            GunGorunum()
                        } label: {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Günün Virdi")
                                        .foregroundStyle(tema.metin)
                                    Text("Haftanın gününe göre esmâ tertibi")
                                        .font(.caption)
                                        .foregroundStyle(tema.ikincilMetin)
                                }
                            } icon: {
                                Image(systemName: "calendar")
                                    .foregroundStyle(tema.vurgu)
                            }
                        }
                    }
                }
                .temaliSatir(tema)
            }
            .listStyle(.insetGrouped)
            .temaliListe(tema)
            .navigationTitle("Vird")
            .navigationDestination(item: $acilanVird) { _ in
                VirdGorunum()
            }
        }
    }

    private func satir(_ vird: Vird) -> some View {
        let aktif = vird.id == depo.virdDurumu.virdID
        let tamam = depo.virdTamamMi(vird.id)

        return HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(vird.baslik)
                        .font(.body.weight(.medium))
                        .foregroundStyle(tema.metin)
                    if aktif {
                        Text("açık")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(tema.vurgu)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(tema.dolgu, in: Capsule())
                    }
                }

                Text(vird.ozet)
                    .font(.caption)
                    .foregroundStyle(tema.ikincilMetin)
                    .lineLimit(1)

                Text("\(vird.adimSayisi) adım · \(vird.toplamAdet) zikir")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(tema.ucuncuMetin)
            }

            Spacer(minLength: 6)

            if tamam {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(.green)
            }

            Image(systemName: "chevron.right")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(tema.ucuncuMetin)
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }
}

#Preview {
    VirdlerGorunum().environmentObject(ZikirDepo(diskeYaz: false))
}
