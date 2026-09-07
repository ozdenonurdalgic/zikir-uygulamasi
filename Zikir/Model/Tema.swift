import SwiftUI

/// Uygulama teması.
///
/// `sistem`, `acik` ve `koyu` iOS'un kendi uyarlanabilir renklerini kullanır —
/// yani tamamen yerli görünür. Diğerleri kendi paletini getirir; her biri en
/// yakın renk şemasını zorlar ki klavye, uyarı kutusu ve menü gibi sistem
/// parçaları da temayla uyumlu çıksın.
enum Tema: String, Codable, CaseIterable, Identifiable {
    case sistem
    case acik
    case koyu
    case gece
    case kagit
    case zumrut
    case lacivert

    var id: String { rawValue }

    var baslik: String {
        switch self {
        case .sistem:   return "Sistem"
        case .acik:     return "Açık"
        case .koyu:     return "Koyu"
        case .gece:     return "Gece"
        case .kagit:    return "Kâğıt"
        case .zumrut:   return "Zümrüt"
        case .lacivert: return "Lacivert"
        }
    }

    var aciklama: String {
        switch self {
        case .sistem:   return "iOS'un açık/koyu ayarını takip eder."
        case .acik:     return "Her zaman açık."
        case .koyu:     return "Her zaman koyu."
        case .gece:     return "Saf siyah zemin, sıcak altın vurgu. Gece ve OLED ekran için."
        case .kagit:    return "Krem zemin, kahve-altın vurgu. Kâğıt hissi."
        case .zumrut:   return "Derin yeşil zemin, zümrüt vurgu."
        case .lacivert: return "Derin lacivert zemin, gök mavisi vurgu."
        }
    }

    /// Zorlanan renk şeması. `nil` ise cihaz ayarı geçerlidir.
    var renkSemasi: ColorScheme? {
        switch self {
        case .sistem:                      return nil
        case .acik, .kagit:                return .light
        case .koyu, .gece, .zumrut, .lacivert: return .dark
        }
    }

    /// Kendi paletini getiren temalar; sistem renkleri yerine sabit renk kullanılır.
    var ozelPalet: Bool {
        switch self {
        case .sistem, .acik, .koyu: return false
        default: return true
        }
    }

    // MARK: - Palet

    /// Ana zemin.
    var zemin: Color {
        switch self {
        case .sistem, .acik, .koyu: return Color(.systemBackground)
        case .gece:     return Color(hex: 0x000000)
        case .kagit:    return Color(hex: 0xF3EDE1)
        case .zumrut:   return Color(hex: 0x061A13)
        case .lacivert: return Color(hex: 0x080E1C)
        }
    }

    /// Liste ve form zemini (satırların arkası).
    var listeZemini: Color {
        switch self {
        case .sistem, .acik, .koyu: return Color(.systemGroupedBackground)
        case .gece:     return Color(hex: 0x000000)
        case .kagit:    return Color(hex: 0xEFE8D9)
        case .zumrut:   return Color(hex: 0x04140F)
        case .lacivert: return Color(hex: 0x060B16)
        }
    }

    /// Kart, satır ve panel zemini.
    var kart: Color {
        switch self {
        case .sistem, .acik, .koyu: return Color(.secondarySystemBackground)
        case .gece:     return Color(hex: 0x131315)
        case .kagit:    return Color(hex: 0xFCF9F2)
        case .zumrut:   return Color(hex: 0x0F2C22)
        case .lacivert: return Color(hex: 0x141D33)
        }
    }

    /// Liste satırı zemini — `kart` ile aynı olabilir ama gruplu listede ayrı token gerekir.
    var satirZemini: Color {
        switch self {
        case .sistem, .acik, .koyu: return Color(.secondarySystemGroupedBackground)
        case .gece:     return Color(hex: 0x131315)
        case .kagit:    return Color(hex: 0xFCF9F2)
        case .zumrut:   return Color(hex: 0x0F2C22)
        case .lacivert: return Color(hex: 0x141D33)
        }
    }

    /// Rozet, çip ve ilerleme yolu gibi ince dolgular.
    var dolgu: Color {
        switch self {
        case .sistem, .acik, .koyu: return Color(.tertiarySystemFill)
        case .gece:     return Color(hex: 0x24242A)
        case .kagit:    return Color(hex: 0xE2D8C4)
        case .zumrut:   return Color(hex: 0x1B4436)
        case .lacivert: return Color(hex: 0x22304F)
        }
    }

    /// Vurgu rengi — düğmeler, halka, seçili durumlar.
    var vurgu: Color {
        switch self {
        case .sistem, .acik, .koyu: return Color.accentColor
        case .gece:     return Color(hex: 0xD8B26A)
        case .kagit:    return Color(hex: 0x8A6634)
        case .zumrut:   return Color(hex: 0x4FC79A)
        case .lacivert: return Color(hex: 0x74A4F5)
        }
    }

    /// Ana metin. Renk şeması zorlandığı için sistem temalarında `.primary` doğru çözülür.
    var metin: Color {
        switch self {
        case .kagit:    return Color(hex: 0x2B2620)
        case .zumrut:   return Color(hex: 0xE8F4EE)
        case .lacivert: return Color(hex: 0xE6ECF8)
        case .gece:     return Color(hex: 0xF0EFEC)
        default:        return .primary
        }
    }

    var ikincilMetin: Color {
        switch self {
        case .kagit:    return Color(hex: 0x6B5F4E)
        case .zumrut:   return Color(hex: 0x94B5A8)
        case .lacivert: return Color(hex: 0x93A2C0)
        case .gece:     return Color(hex: 0x9A968E)
        default:        return .secondary
        }
    }

    var ucuncuMetin: Color {
        switch self {
        case .kagit:    return Color(hex: 0x9C9080)
        case .zumrut:   return Color(hex: 0x5F8375)
        case .lacivert: return Color(hex: 0x63718C)
        case .gece:     return Color(hex: 0x66635D)
        default:        return Color.primary.opacity(0.35)
        }
    }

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
