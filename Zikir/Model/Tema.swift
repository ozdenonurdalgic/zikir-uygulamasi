import SwiftUI

/// Uygulama teması.
///
/// `sistem`, `acik` ve `koyu` iOS'un kendi uyarlanabilir renklerini kullanır —
/// yani tamamen yerli görünür. Diğerleri kendi paletini getirir; her biri en
/// yakın renk şemasını zorlar ki klavye, uyarı kutusu ve menü gibi sistem
/// parçaları da temayla uyumlu çıksın. Paletler Android'deki `Tema.kt` ile
/// birebir aynı.
enum Tema: String, Codable, CaseIterable, Identifiable {
    case sistem
    case acik
    case koyu
    case gece
    case kagit
    case zumrut
    case lacivert
    case kahve
    case murdum
    case antrasit
    case kum
    case nane
    case gul
    case ravza
    case iznik
    case lale

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .sistem: return "Sistem"
        case .acik:   return "Açık"
        case .koyu:   return "Koyu"
        case .gece: return "Gece"
        case .kagit: return "Kâğıt"
        case .zumrut: return "Zümrüt"
        case .lacivert: return "Lacivert"
        case .kahve: return "Kahve"
        case .murdum: return "Mürdüm"
        case .antrasit: return "Antrasit"
        case .kum: return "Kum"
        case .nane: return "Nane"
        case .gul: return "Gül"
        case .ravza: return "Ravza"
        case .iznik: return "İznik"
        case .lale: return "Lale"
        }
    }

    var aciklama: String {
        switch self {
        case .sistem: return "iOS'un açık/koyu ayarını takip eder."
        case .acik:   return "Her zaman açık."
        case .koyu:   return "Her zaman koyu."
        case .gece: return "Saf siyah zemin, sıcak altın vurgu. Gece ve OLED ekran için."
        case .kagit: return "Krem zemin, kahve-altın vurgu. Kâğıt hissi."
        case .zumrut: return "Derin yeşil zemin, zümrüt vurgu."
        case .lacivert: return "Derin lacivert zemin, gök mavisi vurgu."
        case .kahve: return "Koyu kahve zemin, bal rengi vurgu. Sıcak ve yumuşak."
        case .murdum: return "Koyu mor zemin, leylak vurgu."
        case .antrasit: return "Füme zemin, çelik mavisi vurgu. Sade ve serin."
        case .kum: return "Kum rengi zemin, tarçın vurgu."
        case .nane: return "Açık nane yeşili zemin, yaprak yeşili vurgu."
        case .gul: return "Gül kurusu zemin, koyu gül vurgu."
        case .ravza: return "Yeşil, altın ve krem: Ravza'nın renkleri."
        case .iznik: return "Kobalt, turkuaz ve beyaz: İznik çinisi."
        case .lale: return "Beyaz zemin, lale kırmızısı ve yaprak yeşili."
        }
    }

    /// Zorlanan renk şeması. `nil` ise cihaz ayarı geçerlidir.
    var renkSemasi: ColorScheme? {
        switch self {
        case .sistem: return nil
        case .acik:   return .light
        case .koyu:   return .dark
        default:      return (ozel?.koyu ?? false) ? .dark : .light
        }
    }

    /// Kendi paletini getiren temalar; sistem renkleri yerine sabit renk kullanılır.
    var ozelPalet: Bool { ozel != nil }

    /// Özel temaların sabit paleti; sistem temalarında `nil`.
    private var ozel: OzelPalet? {
        switch self {
        case .sistem, .acik, .koyu: return nil
        case .gece: return OzelPalet(koyu: true, zemin: 0x000000, listeZemini: 0x000000, kart: 0x131315, satirZemini: 0x131315, dolgu: 0x24242A, vurgu: 0xD8B26A, metin: 0xF0EFEC, ikincilMetin: 0x9A968E, ucuncuMetin: 0x66635D)
        case .kagit: return OzelPalet(koyu: false, zemin: 0xF3EDE1, listeZemini: 0xEFE8D9, kart: 0xFCF9F2, satirZemini: 0xFCF9F2, dolgu: 0xE2D8C4, vurgu: 0x8A6634, metin: 0x2B2620, ikincilMetin: 0x6B5F4E, ucuncuMetin: 0x9C9080)
        case .zumrut: return OzelPalet(koyu: true, zemin: 0x061A13, listeZemini: 0x04140F, kart: 0x0F2C22, satirZemini: 0x0F2C22, dolgu: 0x1B4436, vurgu: 0x4FC79A, metin: 0xE8F4EE, ikincilMetin: 0x94B5A8, ucuncuMetin: 0x5F8375)
        case .lacivert: return OzelPalet(koyu: true, zemin: 0x080E1C, listeZemini: 0x060B16, kart: 0x141D33, satirZemini: 0x141D33, dolgu: 0x22304F, vurgu: 0x74A4F5, metin: 0xE6ECF8, ikincilMetin: 0x93A2C0, ucuncuMetin: 0x63718C)
        case .kahve: return OzelPalet(koyu: true, zemin: 0x1A1410, listeZemini: 0x15100C, kart: 0x2A2019, satirZemini: 0x2A2019, dolgu: 0x3B2E24, vurgu: 0xD9A066, metin: 0xF3E9DF, ikincilMetin: 0xB39E8A, ucuncuMetin: 0x7A6A5B)
        case .murdum: return OzelPalet(koyu: true, zemin: 0x1A0F1C, listeZemini: 0x150B17, kart: 0x2A1A2D, satirZemini: 0x2A1A2D, dolgu: 0x3D2742, vurgu: 0xD59BE0, metin: 0xF4ECF5, ikincilMetin: 0xB39CB8, ucuncuMetin: 0x7C6881)
        case .antrasit: return OzelPalet(koyu: true, zemin: 0x16181B, listeZemini: 0x121417, kart: 0x23262B, satirZemini: 0x23262B, dolgu: 0x33373D, vurgu: 0x9FB4C8, metin: 0xECEFF2, ikincilMetin: 0x9AA2AB, ucuncuMetin: 0x666E77)
        case .kum: return OzelPalet(koyu: false, zemin: 0xF6EFE3, listeZemini: 0xF1E8D8, kart: 0xFFFBF4, satirZemini: 0xFFFBF4, dolgu: 0xE6D9C2, vurgu: 0xB0703A, metin: 0x2E251B, ikincilMetin: 0x72624F, ucuncuMetin: 0xA39480)
        case .nane: return OzelPalet(koyu: false, zemin: 0xEEF6F1, listeZemini: 0xE6F0EA, kart: 0xFAFDFB, satirZemini: 0xFAFDFB, dolgu: 0xD4E6DB, vurgu: 0x2E8B67, metin: 0x17261F, ikincilMetin: 0x55695F, ucuncuMetin: 0x8FA197)
        case .gul: return OzelPalet(koyu: false, zemin: 0xF8EEEE, listeZemini: 0xF3E6E6, kart: 0xFFFAFA, satirZemini: 0xFFFAFA, dolgu: 0xEBD5D5, vurgu: 0xB2555F, metin: 0x2E1F21, ikincilMetin: 0x735B5E, ucuncuMetin: 0xA69092)
        case .ravza: return OzelPalet(koyu: true, zemin: 0x0E2A20, listeZemini: 0x0B2219, kart: 0x17392C, satirZemini: 0x17392C, dolgu: 0x23493A, vurgu: 0xE0B654, metin: 0xF6EFD9, ikincilMetin: 0xC2B791, ucuncuMetin: 0x7F8C6E)
        case .iznik: return OzelPalet(koyu: true, zemin: 0x0D1E4A, listeZemini: 0x0A1840, kart: 0x16306A, satirZemini: 0x16306A, dolgu: 0x21407F, vurgu: 0x3FC1C9, metin: 0xF2F6FF, ikincilMetin: 0xA9BCE0, ucuncuMetin: 0x6F84B3)
        case .lale: return OzelPalet(koyu: false, zemin: 0xFBF7F4, listeZemini: 0xF5EFEA, kart: 0xEEF6EE, satirZemini: 0xFFFFFF, dolgu: 0xDCEBDD, vurgu: 0xC8323C, metin: 0x1F1A1A, ikincilMetin: 0x5E5656, ucuncuMetin: 0x9A9090)
        }
    }

    // MARK: - Palet

    /// Ana zemin.
    var zemin: Color { ozel.map { Color(hex: $0.zemin) } ?? Color(.systemBackground) }

    /// Liste ve form zemini (satırların arkası).
    var listeZemini: Color { ozel.map { Color(hex: $0.listeZemini) } ?? Color(.systemGroupedBackground) }

    /// Kart, satır ve panel zemini.
    var kart: Color { ozel.map { Color(hex: $0.kart) } ?? Color(.secondarySystemBackground) }

    /// Liste satırı zemini — `kart` ile aynı olabilir ama gruplu listede ayrı token gerekir.
    var satirZemini: Color { ozel.map { Color(hex: $0.satirZemini) } ?? Color(.secondarySystemGroupedBackground) }

    /// Rozet, çip ve ilerleme yolu gibi ince dolgular.
    var dolgu: Color { ozel.map { Color(hex: $0.dolgu) } ?? Color(.tertiarySystemFill) }

    /// Vurgu rengi — düğmeler, halka, seçili durumlar.
    var vurgu: Color { ozel.map { Color(hex: $0.vurgu) } ?? Color.accentColor }

    /// Ana metin. Renk şeması zorlandığı için sistem temalarında `.primary` doğru çözülür.
    var metin: Color { ozel.map { Color(hex: $0.metin) } ?? .primary }

    var ikincilMetin: Color { ozel.map { Color(hex: $0.ikincilMetin) } ?? .secondary }

    var ucuncuMetin: Color { ozel.map { Color(hex: $0.ucuncuMetin) } ?? Color.primary.opacity(0.35) }

    /// Ayarlar ekranındaki küçük önizleme noktaları.
    var onizleme: [Color] { [zemin, kart, vurgu] }

    /// Tema seçicideki yuvarlak örnek: zeminden vurguya geçen çapraz gradyan.
    var onizlemeGradyani: LinearGradient {
        LinearGradient(
            colors: [zemin, kart, vurgu],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

/// Özel bir temanın sabit renkleri (0xRRGGBB).
private struct OzelPalet {
    let koyu: Bool
    let zemin, listeZemini, kart, satirZemini, dolgu, vurgu, metin, ikincilMetin, ucuncuMetin: UInt32
}

// MARK: - Ortam anahtarı

private struct TemaAnahtari: EnvironmentKey {
    static let defaultValue: Tema = .sistem
}

extension EnvironmentValues {
    /// Aktif tema. Kök görünüm `.environment(\.tema, ...)` ile yerleştirir;
    /// bütün alt görünümler (sayfalar dâhil) buradan okur.
    var tema: Tema {
        get { self[TemaAnahtari.self] }
        set { self[TemaAnahtari.self] = newValue }
    }
}

// MARK: - Renk yardımcısı

extension Color {
    /// 0xRRGGBB biçiminde renk.
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8)  & 0xFF) / 255,
            blue:  Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

// MARK: - Görünüm eklentileri

private struct TemaliListe: ViewModifier {
    let tema: Tema

    func body(content: Content) -> some View {
        if tema.ozelPalet {
            content
                .scrollContentBackground(.hidden)
                .background(tema.listeZemini.ignoresSafeArea())
        } else {
            content
        }
    }
}

private struct TemaliSatir: ViewModifier {
    let tema: Tema

    func body(content: Content) -> some View {
        if tema.ozelPalet {
            content.listRowBackground(tema.satirZemini)
        } else {
            content
        }
    }
}

extension View {
    /// List / Form zeminini temaya bağlar. Sistem temalarında hiçbir şey değiştirmez.
    func temaliListe(_ tema: Tema) -> some View { modifier(TemaliListe(tema: tema)) }

    /// Bir Section'ın (ya da satır grubunun) zeminini temaya bağlar.
    /// `Group`'a uygulandığında modifier her çocuğa ayrı ayrı dağıtılır.
    func temaliSatir(_ tema: Tema) -> some View { modifier(TemaliSatir(tema: tema)) }
}
