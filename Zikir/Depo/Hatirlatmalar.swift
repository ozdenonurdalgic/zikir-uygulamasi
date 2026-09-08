import Foundation
import UserNotifications

/// Yerel bildirimleri kuran ve söken küçük servis.
///
/// ## Neden metin sabittir
///
/// iOS, ileri tarihli bir bildirimin metnini **zamanlanırken** alır; çalma
/// ânında yeniden hesaplatmaz. Yani "günlük hedefine 40 kaldı" gibi o âna ait
/// bir sayı yazılamaz: yazılsa bile bildirim çaldığında çoktan eskimiş olur.
/// (Bunu doğru yapmanın yolu ayrı bir bildirim servis uzantısı hedefi açmak,
/// o da başka bir iş.) Bu yüzden metinler bilerek sayısızdır.
///
/// ## Neden vird tamamlanınca susmuyor
///
/// Tekrarlayan takvim tetikleyicisinin tek bir gününü atlamak mümkün değil.
/// "Bugün virdi bitirdiysen yarına kadar sus" davranışı için her gün yeniden
/// kurmak gerekir; uygulama o gün hiç açılmazsa da bu yapılamaz. Şimdilik
/// hatırlatma her seçili günde çalar.
///
/// ## Sınır
///
/// iOS'ta aynı anda en fazla **64** bekleyen bildirim tutulabilir. Her
/// hatırlatıcı, seçili her gün için bir kayıt açar (her gün seçiliyse tek bir
/// günlük kayıt). Sınır aşılırsa iOS fazlasını sessizce atar; bu yüzden
/// kurarken sayı gözetilir ve aşan kayıtlar kurulmaz.
@MainActor
final class Hatirlatmalar: ObservableObject {

    static let paylasilan = Hatirlatmalar()

    /// iOS'un bekleyen bildirim sınırı.
    static let enFazlaKayit = 60

    enum Izin: Equatable {
        case sorulmadi
        case verildi
        case reddedildi
        /// Geçici izin (kullanıcı "sessizce gönder" dediyse).
        case sessiz
    }

    @Published private(set) var izin: Izin = .sorulmadi
    /// Kurulamayan (sınırı aşan) hatırlatma sayısı; ekranda uyarı için.
    @Published private(set) var kurulamayan = 0

    private let merkez = UNUserNotificationCenter.current()

    private init() {}

    // MARK: - İzin

    func izniOku() async {
        let ayar = await merkez.notificationSettings()
        izin = Self.izne(ayar.authorizationStatus)
    }

    /// İzin ister. Daha önce reddedilmişse tekrar sormaz (iOS zaten sormaz),
    /// `false` döner; ekran kullanıcıyı Ayarlar'a yönlendirir.
    @discardableResult
    func izinIste() async -> Bool {
        let ayar = await merkez.notificationSettings()
        switch ayar.authorizationStatus {
        case .notDetermined:
            let verildi = (try? await merkez.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
            izin = verildi ? .verildi : .reddedildi
            return verildi
        case .denied:
            izin = .reddedildi
            return false
        default:
            izin = Self.izne(ayar.authorizationStatus)
            return true
        }
    }

    private static func izne(_ durum: UNAuthorizationStatus) -> Izin {
        switch durum {
        case .notDetermined:              return .sorulmadi
        case .denied:                     return .reddedildi
        case .provisional:                return .sessiz
        case .authorized, .ephemeral:     return .verildi
        @unknown default:                 return .sorulmadi
        }
    }

    // MARK: - Kurma

    /// Bütün hatırlatmaları siler ve listeyi baştan kurar.
    ///
    /// - Parameter zikirAdi: `.zikir` türündeki hatırlatıcının metnini
    ///   yazabilmek için kimlikten okunuşa çeviren kapanış. Depo'ya doğrudan
    ///   bağlanmamak için dışarıdan verilir.
    func yenidenKur(_ hatirlaticilar: [Hatirlatici], zikirAdi: (String) -> String?) {
        merkez.removeAllPendingNotificationRequests()
        kurulamayan = 0

        guard izin == .verildi || izin == .sessiz else { return }

        var kurulan = 0
        for hatirlatici in hatirlaticilar where hatirlatici.acik {
            let govde = hatirlatici.govde(zikirAdi: hatirlatici.zikirID.flatMap(zikirAdi))
            let icerik = UNMutableNotificationContent()
            icerik.title = hatirlatici.tur.varsayilanBaslik
            icerik.body = govde
            icerik.sound = .default

            // Her gün seçiliyse tek kayıt yeter: gün belirtilmeyen takvim
            // tetikleyicisi her gün aynı saatte çalar.
            let gunler: [Int?] = hatirlatici.herGun ? [nil] : hatirlatici.gunler.sorted().map { $0 }

            for gun in gunler {
                guard kurulan < Self.enFazlaKayit else {
                    kurulamayan += 1
                    continue
                }
                var parca = DateComponents()
                parca.hour = hatirlatici.saat
                parca.minute = hatirlatici.dakika
                if let gun { parca.weekday = gun }

                let tetik = UNCalendarNotificationTrigger(dateMatching: parca, repeats: true)
                let kimlik = "\(hatirlatici.kimlikOneki)-\(gun.map(String.init) ?? "hergun")"
                merkez.add(UNNotificationRequest(identifier: kimlik, content: icerik, trigger: tetik))
                kurulan += 1
            }
        }
    }

    /// Hepsini söker (izin kalkarsa ya da kullanıcı hepsini kapatırsa).
    func hepsiniSil() {
        merkez.removeAllPendingNotificationRequests()
        kurulamayan = 0
    }

    /// Ayarlar ekranında "şu an kaç bildirim bekliyor" satırı için.
    func bekleyenSayisi() async -> Int {
        await merkez.pendingNotificationRequests().count
    }
}
