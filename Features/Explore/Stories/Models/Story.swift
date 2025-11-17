import Foundation
import SwiftUI

struct Story: Equatable, Identifiable {
    let id = UUID()
    let media: Media
    let username: String
    let authorImageName: String

    static func ==(lhs: Story, rhs: Story) -> Bool {
        return lhs.username == rhs.username &&
               lhs.authorImageName == rhs.authorImageName &&
               lhs.media == rhs.media
    }
}

enum Media: Equatable {
    case image(String)
    case video(URL)
}

extension Story {
    static var sampleStories: [Story] {
        return [
            Story(media: .image("470923123_18158490016332148_6477017450217403765_n"), username: "luh_monti45", authorImageName: "472855250_1416699136402148_2912796090052603733_n"),
            Story(media: .image("466399531_2282738375443632_7939875496433451873_n"), username: "geefrm2800", authorImageName: "475835447_675201954830347_1756031358478369730_n"),
            Story(media: .image("481384467_18341497597158210_3083149182286552212_n"), username: "reformedscumbag", authorImageName: "481160706_665641712649483_7487614386252000095_n"),
            Story(media: .image("472504500_1101976318379746_2397090296561515486_n"), username: "riodayung0g", authorImageName: "472955542_1108862347600211_1464147699689809610_n"),
            Story(media: .image("471582924_1671310553792033_5742790187970581156_n"), username: "ynjay_", authorImageName: "470893866_3028638620618688_1265238229893490157_n"),
            Story(media: .image("472392893_18252867850302322_7284995541774475779_n"), username: "rmc__mike", authorImageName: "334320756_533260078924966_5316833915723430997_n"),
            Story(media: .image("472432520_18472642246031137_3508869297850106955_n"), username: "mineentertainmentllc", authorImageName: "481160706_665641712649483_7487614386252000095_n"),
            Story(media: .image("129075787_113795503889280_2510749229606017551_n"), username: "bighornetpro", authorImageName: "426685704_792648982704647_967197470146596162_n"),
            Story(media: .image("475362444_18498481846042375_7590792999184552048_n"), username: "3200tre", authorImageName: "462248242_560040823136600_3556568014350287952_n"),
            Story(media: .image("friend_post2"), username: "bopfrm2800", authorImageName: "friend_profile2"),
            Story(media: .image("TLC-My-600-Lb-Life"), username: "head_finder", authorImageName: "friend_profile4"),
            Story(media: .image("465660700_1797636381041731_4081532569943287856_n"), username: "freeemweemseeemleaveem", authorImageName: "457371595_1235198240853217_1778504049849463165_n"),
            Story(media: .image("469432783_1093903885799534_1724252623959748153_n"), username: "scatzripky6", authorImageName: "481403833_944554144430511_4402918744878259452_n"),
            Story(media: .image("414116176_18403337470029368_4671543000983622132_n"), username: "kleanupman__", authorImageName: "friend_post3"),
            Story(media: .image("479671664_18355134121123741_7935412116944760137_n"), username: "official.wayp", authorImageName: "friend_profile5"),
            // Added friends back in
            Story(media: .image("friend_post3"), username: "big_dawg_trell", authorImageName: "friend_profile5"),
            Story(media: .image("friend_post2"), username: "monti_world", authorImageName: "friend_profile2"),
            Story(media: .image("472504500_1101976318379746_2397090296561515486_n"), username: "eastside_von", authorImageName: "472955542_1108862347600211_1464147699689809610_n"),
            Story(media: .image("471582924_1671310553792033_5742790187970581156_n"), username: "jay_run_it", authorImageName: "470893866_3028638620618688_1265238229893490157_n"),
            Story(media: .image("469432783_1093903885799534_1724252623959748153_n"), username: "scotty_two3", authorImageName: "481403833_944554144430511_4402918744878259452_n"),
            Story(media: .image("129075787_113795503889280_2510749229606017551_n"), username: "hornet_media", authorImageName: "426685704_792648982704647_967197470146596162_n"),
            Story(media: .image("472432520_18472642246031137_3508869297850106955_n"), username: "mine_ent_llc", authorImageName: "481160706_665641712649483_7487614386252000095_n")
        ]
    }
}