import SwiftUI

/// Uygulamanın niyetini, sınırlarını ve iletişim yolunu anlatan sayfa.
///
/// Geliştiricinin adı bilerek yazılmaz.
struct HakkindaGorunum: View {
    @Environment(\.tema) private var tema

    /// Kaynak kodun adresi. Depo yayına alınınca burası doldurulacak;
    /// boş kaldığı sürece sayfada "yakında" yazar.
    private static let kaynakKoduAdresi = ""

    private static let eposta = "ucbesyedi@icloud.com"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                selam
                bolum("Ücretsiz", """
                Bu uygulama tamamen ücretsizdir ve Allah nasip ettiği sürece bakımı \
                yapılacaktır.
                """)

                bolum("Bağış yok", """
                Hiçbir şekilde bağış kabul edilmiyor. Bağış yapmak isteyen, çevresinde \
                ihtiyaç sahibi birine infak etsin. Tek istediğimiz hayır duasıdır.
                """)

                acikKaynak
                tesekkur
                iletisim
                ayet
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .padding(.bottom, 40)
        }
        .background(tema.zemin.ignoresSafeArea())
        .navigationTitle("Hakkında")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Parçalar

    private var selam: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Selâmün aleyküm")
                .font(.title3.weight(.semibold))
                .foregroundStyle(tema.metin)
            Text("Tesbih · Sayısal Maneviyat")
                .font(.subheadline)
                .foregroundStyle(tema.vurgu)
        }
        .padding(.top, 6)
    }

    private func bolum(_ baslik: String, _ metin: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(baslik)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tema.metin)
            Text(metin)
                .font(.footnote)
                .foregroundStyle(tema.ikincilMetin)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var acikKaynak: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Açık kaynak")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tema.metin)
            Text("""
            Uygulamanın tamamı açık kaynak olacaktır. Gelir elde etmek amacıyla \
            kullanılmadığı sürece kodun tamamı serbestçe kullanılabilir.
            """)
            .font(.footnote)
            .foregroundStyle(tema.ikincilMetin)
            .fixedSize(horizontal: false, vertical: true)

            if let adres = URL(string: Self.kaynakKoduAdresi), !Self.kaynakKoduAdresi.isEmpty {
                Link(destination: adres) {
                    Label("Kaynak kodu", systemImage: "chevron.left.forwardslash.chevron.right")
                        .font(.footnote)
                }
            } else {
                Label("Kaynak kodu yakında yayımlanacak", systemImage: "chevron.left.forwardslash.chevron.right")
                    .font(.footnote)
                    .foregroundStyle(tema.ucuncuMetin)
            }
        }
    }

    private var tesekkur: some View {
        bolum("Teşekkür", """
        Claude'a ve ekibine teşekkür ederim; bu uygulama onların yardımı olmadan \
        ortaya çıkmazdı.
        """)
    }

    private var iletisim: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("İletişim")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(tema.metin)

            Text("""
            Görüş, hata bildirimi ve dil önerileri için yazabilirsiniz. Kazanç amacı \
            gütmeyen her yaratıcı, eğitici ve öğretici uygulama ya da web uygulaması \
            fikrine açığım; elimden geldiğince zaman ayırmaktan çekinmem.
            """)
            .font(.footnote)
            .foregroundStyle(tema.ikincilMetin)
            .fixedSize(horizontal: false, vertical: true)

            if let posta = URL(string: "mailto:\(Self.eposta)") {
                Link(destination: posta) {
                    Label(Self.eposta, systemImage: "envelope")
                        .font(.footnote)
                }
            }
        }
    }

    private var ayet: some View {
        VStack(spacing: 12) {
            Divider()
                .padding(.vertical, 4)

            ArapcaMetin(
                metin: "أَلَا بِذِكْرِ ٱللَّهِ تَطْمَئِنُّ ٱلْقُلُوبُ",
                boyut: 26
            )

            Text("Bilesiniz ki kalpler ancak Allah'ı anmakla huzur bulur.")
                .font(.footnote)
                .foregroundStyle(tema.ikincilMetin)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("Ra'd 13/28")
                .font(.caption2)
                .foregroundStyle(tema.ucuncuMetin)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }
}

#Preview {
    NavigationStack { HakkindaGorunum() }
}
