// ميقات — © 0xF8D · Voidenns
//
// أقسام الأذكار (من حصن المسلم). الآيات تُقرأ من المصحف المدمج، والأدعية نصّية.
// الترجمة الإنقليزية للمعاني تظهر في وضع الإنقليزي فقط.

import Foundation

struct DhikrCategory: Identifiable {
    let id: String
    let arTitle: String
    let enTitle: String
    let arSub: String
    let enSub: String
    let icon: String        // SF Symbol
    let items: [Dhikr]

    var title: String { L(arTitle, enTitle) }       // يُحسب لحظياً حسب اللغة
    var subtitle: String { L(arSub, enSub) }
}

enum AdhkarData {

    // ترجمات المعوّذات وآية الكرسي (تتكرر)
    private static let tAyatKursi = "Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep. To Him belongs whatever is in the heavens and whatever is on the earth. Who is it that can intercede with Him except by His permission? He knows what is before them and what will be after them, and they encompass not a thing of His knowledge except for what He wills. His Kursi extends over the heavens and the earth, and their preservation tires Him not. And He is the Most High, the Most Great."
    private static let tIkhlas = "Say, He is Allah, [who is] One, Allah, the Eternal Refuge. He neither begets nor is born, nor is there to Him any equivalent."
    private static let tFalaq = "Say, I seek refuge in the Lord of daybreak, from the evil of that which He created, and from the evil of darkness when it settles, and from the evil of the blowers in knots, and from the evil of an envier when he envies."
    private static let tNas = "Say, I seek refuge in the Lord of mankind, the Sovereign of mankind, the God of mankind, from the evil of the retreating whisperer who whispers into the breasts of mankind, from among the jinn and mankind."
    private static let tFatiha = "In the name of Allah, the Most Gracious, the Most Merciful. All praise is due to Allah, Lord of the worlds, the Most Gracious, the Most Merciful, Sovereign of the Day of Recompense. It is You we worship and You we ask for help. Guide us to the straight path — the path of those upon whom You have bestowed favour, not of those who have earned Your anger or of those who are astray."

    // آيات متكررة في الصباح والمساء
    private static func quranShield(from startID: Int) -> [Dhikr] {
        [
            Dhikr(id: startID,     source: .ayah(AyahRef(surah: 2, ayah: 255)), count: 1, note: "آية الكرسي", en: tAyatKursi, enNote: "Ayat al-Kursi"),
            Dhikr(id: startID + 1, source: .surah(112), count: 3, note: "سورة الإخلاص", en: tIkhlas, enNote: "Surah Al-Ikhlas"),
            Dhikr(id: startID + 2, source: .surah(113), count: 3, note: "سورة الفلق", en: tFalaq, enNote: "Surah Al-Falaq"),
            Dhikr(id: startID + 3, source: .surah(114), count: 3, note: "سورة الناس", en: tNas, enNote: "Surah An-Nas"),
        ]
    }

    static let morning: [Dhikr] = quranShield(from: 1) + [
        Dhikr(id: 5, source: .text("أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ"), count: 1, en: "We have reached the morning and at this very time all sovereignty belongs to Allah, and all praise is to Allah. None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent. My Lord, I ask You for the good of this day and the good of what follows it, and I seek refuge in You from the evil of this day and the evil of what follows it."),
        Dhikr(id: 6, source: .text("اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ"), count: 1, en: "O Allah, by You we enter the morning and by You we enter the evening, by You we live and by You we die, and to You is the resurrection."),
        Dhikr(id: 7, source: .text("اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ"), count: 1, note: "سيد الاستغفار", en: "O Allah, You are my Lord, none has the right to be worshipped but You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me, and I acknowledge my sin, so forgive me, for none forgives sins except You.", enNote: "Sayyid al-Istighfar — the best supplication for forgiveness"),
        Dhikr(id: 8, source: .text("اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ"), count: 4, en: "O Allah, I have reached the morning and call upon You, the bearers of Your Throne, Your angels and all Your creation to witness that You are Allah, none has the right to be worshipped but You alone, without partner, and that Muhammad is Your servant and Messenger."),
        Dhikr(id: 9, source: .text("اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ"), count: 3, en: "O Allah, grant my body health, O Allah, grant my hearing health, O Allah, grant my sight health. None has the right to be worshipped but You."),
        Dhikr(id: 10, source: .text("حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ"), count: 7, en: "Allah is sufficient for me. None has the right to be worshipped but Him. Upon Him I rely, and He is the Lord of the Mighty Throne."),
        Dhikr(id: 11, source: .text("اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي"), count: 1, en: "O Allah, I ask You for pardon and well-being in this life and the next. O Allah, I ask You for pardon and well-being in my religion, my worldly affairs, my family and my wealth. O Allah, conceal my faults and keep me safe from what I fear. O Allah, guard me from before me and behind me, from my right and my left, and from above me, and I seek refuge in Your greatness from being taken unaware from beneath me."),
        Dhikr(id: 12, source: .text("اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ"), count: 1, en: "O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, Lord and Sovereign of all things, I bear witness that none has the right to be worshipped but You. I seek refuge in You from the evil of my soul and from the evil of Satan and his helpers, and from committing wrong against myself or bringing it upon any Muslim."),
        Dhikr(id: 13, source: .text("بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ"), count: 3, en: "In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, the All-Knowing."),
        Dhikr(id: 14, source: .text("رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا"), count: 3, en: "I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad ﷺ as my Prophet."),
        Dhikr(id: 15, source: .text("يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ"), count: 1, en: "O Ever-Living, O Sustainer, by Your mercy I seek help. Rectify all my affairs and do not leave me to myself even for the blink of an eye."),
        Dhikr(id: 16, source: .text("أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ: فَتْحَهُ، وَنَصْرَهُ، وَنُورَهُ، وَبَرَكَتَهُ، وَهُدَاهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهِ وَشَرِّ مَا بَعْدَهُ"), count: 1, en: "We have reached the morning and at this time all sovereignty belongs to Allah, Lord of the worlds. O Allah, I ask You for the good of this day: its triumph, its victory, its light, its blessing and its guidance; and I seek refuge in You from the evil in it and the evil that follows it."),
        Dhikr(id: 17, source: .text("أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ"), count: 3, en: "I seek refuge in the perfect words of Allah from the evil of what He has created."),
        Dhikr(id: 18, source: .text("اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ"), count: 10, en: "O Allah, send prayers and peace upon our Prophet Muhammad."),
        Dhikr(id: 19, source: .text("سُبْحَانَ اللَّهِ وَبِحَمْدِهِ"), count: 100, en: "Glory is to Allah and praise is to Him."),
        Dhikr(id: 20, source: .text("لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ"), count: 100, en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent."),
        Dhikr(id: 21, source: .text("اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا، وَرِزْقًا طَيِّبًا، وَعَمَلًا مُتَقَبَّلًا"), count: 1, en: "O Allah, I ask You for beneficial knowledge, good provision, and accepted deeds."),
        Dhikr(id: 22, source: .text("أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ"), count: 100, en: "I seek the forgiveness of Allah and turn to Him in repentance."),
    ]

    static let evening: [Dhikr] = quranShield(from: 1) + [
        Dhikr(id: 5, source: .text("أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا"), count: 1, en: "We have reached the evening and at this very time all sovereignty belongs to Allah, and all praise is to Allah. None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent. My Lord, I ask You for the good of this night and the good of what follows it, and I seek refuge in You from the evil of this night and the evil of what follows it."),
        Dhikr(id: 6, source: .text("اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ"), count: 1, en: "O Allah, by You we enter the evening and by You we enter the morning, by You we live and by You we die, and to You is the final return."),
        Dhikr(id: 7, source: .text("اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي، فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ"), count: 1, note: "سيد الاستغفار", en: "O Allah, You are my Lord, none has the right to be worshipped but You. You created me and I am Your servant, and I abide by Your covenant and promise as best I can. I seek refuge in You from the evil of what I have done. I acknowledge Your favour upon me, and I acknowledge my sin, so forgive me, for none forgives sins except You.", enNote: "Sayyid al-Istighfar — the best supplication for forgiveness"),
        Dhikr(id: 8, source: .text("اللَّهُمَّ إِنِّي أَمْسَيْتُ أُشْهِدُكَ، وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ، وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ"), count: 4, en: "O Allah, I have reached the evening and call upon You, the bearers of Your Throne, Your angels and all Your creation to witness that You are Allah, none has the right to be worshipped but You alone, without partner, and that Muhammad is Your servant and Messenger."),
        Dhikr(id: 9, source: .text("اللَّهُمَّ عَافِنِي فِي بَدَنِي، اللَّهُمَّ عَافِنِي فِي سَمْعِي، اللَّهُمَّ عَافِنِي فِي بَصَرِي، لَا إِلَهَ إِلَّا أَنْتَ"), count: 3, en: "O Allah, grant my body health, O Allah, grant my hearing health, O Allah, grant my sight health. None has the right to be worshipped but You."),
        Dhikr(id: 10, source: .text("حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ"), count: 7, en: "Allah is sufficient for me. None has the right to be worshipped but Him. Upon Him I rely, and He is the Lord of the Mighty Throne."),
        Dhikr(id: 11, source: .text("اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي الدُّنْيَا وَالْآخِرَةِ، اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي، وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ، وَمِنْ خَلْفِي، وَعَنْ يَمِينِي، وَعَنْ شِمَالِي، وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي"), count: 1, en: "O Allah, I ask You for pardon and well-being in this life and the next. O Allah, I ask You for pardon and well-being in my religion, my worldly affairs, my family and my wealth. O Allah, conceal my faults and keep me safe from what I fear. O Allah, guard me from before me and behind me, from my right and my left, and from above me, and I seek refuge in Your greatness from being taken unaware from beneath me."),
        Dhikr(id: 12, source: .text("اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ فَاطِرَ السَّمَاوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي، وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ"), count: 1, en: "O Allah, Knower of the unseen and the seen, Creator of the heavens and the earth, Lord and Sovereign of all things, I bear witness that none has the right to be worshipped but You. I seek refuge in You from the evil of my soul and from the evil of Satan and his helpers, and from committing wrong against myself or bringing it upon any Muslim."),
        Dhikr(id: 13, source: .text("بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ"), count: 3, en: "In the name of Allah, with whose name nothing on earth or in the heavens can cause harm, and He is the All-Hearing, the All-Knowing."),
        Dhikr(id: 14, source: .text("رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا"), count: 3, en: "I am pleased with Allah as my Lord, with Islam as my religion, and with Muhammad ﷺ as my Prophet."),
        Dhikr(id: 15, source: .text("يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ"), count: 1, en: "O Ever-Living, O Sustainer, by Your mercy I seek help. Rectify all my affairs and do not leave me to myself even for the blink of an eye."),
        Dhikr(id: 16, source: .text("أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ: فَتْحَهَا، وَنَصْرَهَا، وَنُورَهَا، وَبَرَكَتَهَا، وَهُدَاهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهَا وَشَرِّ مَا بَعْدَهَا"), count: 1, en: "We have reached the evening and at this time all sovereignty belongs to Allah, Lord of the worlds. O Allah, I ask You for the good of this night: its triumph, its victory, its light, its blessing and its guidance; and I seek refuge in You from the evil in it and the evil that follows it."),
        Dhikr(id: 17, source: .text("أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ"), count: 3, note: "تقال في المساء خاصة", en: "I seek refuge in the perfect words of Allah from the evil of what He has created.", enNote: "Said especially in the evening"),
        Dhikr(id: 18, source: .text("اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ"), count: 10, en: "O Allah, send prayers and peace upon our Prophet Muhammad."),
        Dhikr(id: 19, source: .text("سُبْحَانَ اللَّهِ وَبِحَمْدِهِ"), count: 100, en: "Glory is to Allah and praise is to Him."),
        Dhikr(id: 20, source: .text("لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ"), count: 100, en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent."),
        Dhikr(id: 21, source: .text("أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ"), count: 100, en: "I seek the forgiveness of Allah and turn to Him in repentance."),
    ]

    static let sleep: [Dhikr] = [
        Dhikr(id: 1, source: .ayah(AyahRef(surah: 2, ayah: 255)), count: 1, note: "آية الكرسي", en: tAyatKursi, enNote: "Ayat al-Kursi"),
        Dhikr(id: 2, source: .surah(112), count: 1, note: "الإخلاص — في الكفين ثم المسح على الجسد", en: tIkhlas, enNote: "Al-Ikhlas — recite into the palms then wipe over the body"),
        Dhikr(id: 3, source: .surah(113), count: 1, note: "الفلق", en: tFalaq, enNote: "Al-Falaq"),
        Dhikr(id: 4, source: .surah(114), count: 1, note: "الناس", en: tNas, enNote: "An-Nas"),
        Dhikr(id: 5, source: .text("بِاسْمِكَ رَبِّي وَضَعْتُ جَنْبِي، وَبِكَ أَرْفَعُهُ، إِنْ أَمْسَكْتَ نَفْسِي فَارْحَمْهَا، وَإِنْ أَرْسَلْتَهَا فَاحْفَظْهَا بِمَا تَحْفَظُ بِهِ عِبَادَكَ الصَّالِحِينَ"), count: 1, en: "In Your name, my Lord, I lay down my side, and by You I raise it. If You take my soul, have mercy upon it, and if You release it, protect it as You protect Your righteous servants."),
        Dhikr(id: 6, source: .text("اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا"), count: 1, en: "O Allah, in Your name I die and I live."),
        Dhikr(id: 7, source: .text("اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ"), count: 3, en: "O Allah, protect me from Your punishment on the Day You resurrect Your servants."),
        Dhikr(id: 8, source: .text("سُبْحَانَ اللَّهِ (٣٣)، وَالْحَمْدُ لِلَّهِ (٣٣)، وَاللَّهُ أَكْبَرُ (٣٤)"), count: 1, en: "Glory is to Allah (33), praise is to Allah (33), Allah is the Greatest (34)."),
        Dhikr(id: 9, source: .text("اللَّهُمَّ رَبَّ السَّمَاوَاتِ السَّبْعِ وَرَبَّ الْعَرْشِ الْعَظِيمِ، رَبَّنَا وَرَبَّ كُلِّ شَيْءٍ... أَعُوذُ بِكَ مِنْ شَرِّ كُلِّ شَيْءٍ أَنْتَ آخِذٌ بِنَاصِيَتِهِ"), count: 1, en: "O Allah, Lord of the seven heavens and Lord of the Mighty Throne, our Lord and the Lord of all things... I seek refuge in You from the evil of every thing whose forelock You hold."),
        Dhikr(id: 10, source: .text("الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا، وَكَفَانَا وَآوَانَا، فَكَمْ مِمَّنْ لَا كَافِيَ لَهُ وَلَا مُؤْوِيَ"), count: 1, en: "Praise is to Allah who fed us and gave us drink, sufficed us and gave us shelter; how many are there with none to suffice them or shelter them."),
        Dhikr(id: 11, source: .text("اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ، وَفَوَّضْتُ أَمْرِي إِلَيْكَ، وَوَجَّهْتُ وَجْهِي إِلَيْكَ، وَأَلْجَأْتُ ظَهْرِي إِلَيْكَ، رَغْبَةً وَرَهْبَةً إِلَيْكَ، لَا مَلْجَأَ وَلَا مَنْجَا مِنْكَ إِلَّا إِلَيْكَ، آمَنْتُ بِكِتَابِكَ الَّذِي أَنْزَلْتَ، وَبِنَبِيِّكَ الَّذِي أَرْسَلْتَ"), count: 1, en: "O Allah, I submit myself to You, entrust my affairs to You, turn my face to You, and rely totally on You, in hope and fear of You. There is no refuge or escape from You except to You. I believe in Your Book which You revealed and in Your Prophet whom You sent."),
    ]

    static let waking: [Dhikr] = [
        Dhikr(id: 1, source: .text("الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ"), count: 1, en: "Praise is to Allah who gave us life after causing us to die, and to Him is the resurrection."),
        Dhikr(id: 2, source: .text("لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، سُبْحَانَ اللَّهِ، وَالْحَمْدُ لِلَّهِ، وَلَا إِلَهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ، رَبِّ اغْفِرْ لِي"), count: 1, en: "None has the right to be worshipped but Allah alone, without partner. To Him belongs sovereignty and praise, and He is over all things omnipotent. Glory is to Allah, praise is to Allah, none has the right to be worshipped but Allah, Allah is the Greatest, and there is no might or power except with Allah. My Lord, forgive me."),
        Dhikr(id: 3, source: .text("الْحَمْدُ لِلَّهِ الَّذِي عَافَانِي فِي جَسَدِي، وَرَدَّ عَلَيَّ رُوحِي، وَأَذِنَ لِي بِذِكْرِهِ"), count: 1, en: "Praise is to Allah who restored my body's health, returned my soul to me and permitted me to remember Him."),
    ]

    static let travel: [Dhikr] = [
        Dhikr(id: 1, source: .text("اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، اللَّهُ أَكْبَرُ، سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ، وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ. اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى، وَمِنَ الْعَمَلِ مَا تَرْضَى، اللَّهُمَّ هَوِّنْ عَلَيْنَا سَفَرَنَا هَذَا وَاطْوِ عَنَّا بُعْدَهُ، اللَّهُمَّ أَنْتَ الصَّاحِبُ فِي السَّفَرِ، وَالْخَلِيفَةُ فِي الْأَهْلِ"), count: 1, note: "دعاء السفر", en: "Allah is the Greatest, Allah is the Greatest, Allah is the Greatest. Glory is to Him who has subjected this to us, and we could never have accomplished it by ourselves, and indeed to our Lord we will return. O Allah, we ask You on this journey of ours for righteousness, piety, and deeds that please You. O Allah, make this journey easy for us and fold up its distance. O Allah, You are the Companion on the journey and the Guardian of the family.", enNote: "Travel supplication"),
        Dhikr(id: 2, source: .text("أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ"), count: 3, note: "عند النزول منزلاً", en: "I seek refuge in the perfect words of Allah from the evil of what He created.", enNote: "When stopping at a place"),
        Dhikr(id: 3, source: .text("اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ وَعْثَاءِ السَّفَرِ، وَكَآبَةِ الْمَنْظَرِ، وَسُوءِ الْمُنْقَلَبِ فِي الْمَالِ وَالْأَهْلِ"), count: 1, en: "O Allah, I seek refuge in You from the hardship of travel, the gloom of ill sights, and an evil return regarding wealth and family."),
        Dhikr(id: 4, source: .text("آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ"), count: 1, note: "عند الرجوع", en: "We return, repentant, worshipping and praising our Lord.", enNote: "On returning"),
    ]

    static let ruqyah: [Dhikr] = [
        Dhikr(id: 1, source: .surah(1), count: 1, note: "الفاتحة", en: tFatiha, enNote: "Al-Fatihah"),
        Dhikr(id: 2, source: .ayah(AyahRef(surah: 2, ayah: 255)), count: 1, note: "آية الكرسي", en: tAyatKursi, enNote: "Ayat al-Kursi"),
        Dhikr(id: 3, source: .surah(112), count: 3, note: "الإخلاص", en: tIkhlas, enNote: "Al-Ikhlas"),
        Dhikr(id: 4, source: .surah(113), count: 3, note: "الفلق", en: tFalaq, enNote: "Al-Falaq"),
        Dhikr(id: 5, source: .surah(114), count: 3, note: "الناس", en: tNas, enNote: "An-Nas"),
        Dhikr(id: 6, source: .text("أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ كُلِّ شَيْطَانٍ وَهَامَّةٍ، وَمِنْ كُلِّ عَيْنٍ لَامَّةٍ"), count: 3, en: "I seek refuge in the perfect words of Allah from every devil, every poisonous creature, and every evil eye."),
        Dhikr(id: 7, source: .text("بِسْمِ اللَّهِ أَرْقِيكَ، مِنْ كُلِّ شَيْءٍ يُؤْذِيكَ، مِنْ شَرِّ كُلِّ نَفْسٍ أَوْ عَيْنٍ حَاسِدٍ، اللَّهُ يَشْفِيكَ، بِسْمِ اللَّهِ أَرْقِيكَ"), count: 3, en: "In the name of Allah I perform ruqyah over you, from everything that harms you, from the evil of every soul or envious eye. May Allah heal you. In the name of Allah I perform ruqyah over you."),
        Dhikr(id: 8, source: .text("أَسْأَلُ اللَّهَ الْعَظِيمَ رَبَّ الْعَرْشِ الْعَظِيمِ أَنْ يَشْفِيَكَ"), count: 7, note: "لعيادة المريض", en: "I ask Allah the Mighty, Lord of the Mighty Throne, to heal you.", enNote: "For visiting the sick"),
    ]

    static let food: [Dhikr] = [
        Dhikr(id: 1, source: .text("بِسْمِ اللَّهِ"), count: 1, note: "قبل الطعام (وإن نسي: بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ)", en: "In the name of Allah.", enNote: "Before eating (if forgotten: In the name of Allah, at its beginning and end)"),
        Dhikr(id: 2, source: .text("الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنِي هَذَا، وَرَزَقَنِيهِ، مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ"), count: 1, note: "بعد الطعام", en: "Praise is to Allah who fed me this and provided it for me, without any might or power on my part.", enNote: "After eating"),
        Dhikr(id: 3, source: .text("الْحَمْدُ لِلَّهِ حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ، غَيْرَ مَكْفِيٍّ وَلَا مُوَدَّعٍ، وَلَا مُسْتَغْنًى عَنْهُ رَبَّنَا"), count: 1, en: "Praise is to Allah — abundant, good and blessed praise; indispensable, never bidden farewell, ever needed, our Lord."),
        Dhikr(id: 4, source: .text("اللَّهُمَّ بَارِكْ لَنَا فِيهِ وَأَطْعِمْنَا خَيْرًا مِنْهُ"), count: 1, note: "عند شرب اللبن", en: "O Allah, bless it for us and feed us better than it.", enNote: "When drinking milk"),
    ]

    static let home: [Dhikr] = [
        Dhikr(id: 1, source: .text("بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى اللَّهِ رَبِّنَا تَوَكَّلْنَا"), count: 1, note: "دخول المنزل", en: "In the name of Allah we enter, in the name of Allah we leave, and upon Allah our Lord we rely.", enNote: "Entering the home"),
        Dhikr(id: 2, source: .text("بِسْمِ اللَّهِ، تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ"), count: 1, note: "الخروج من المنزل", en: "In the name of Allah, I rely upon Allah, and there is no might or power except with Allah.", enNote: "Leaving the home"),
        Dhikr(id: 3, source: .text("اللَّهُمَّ إِنِّي أَعُوذُ بِكَ أَنْ أَضِلَّ أَوْ أُضَلَّ، أَوْ أَزِلَّ أَوْ أُزَلَّ، أَوْ أَظْلِمَ أَوْ أُظْلَمَ، أَوْ أَجْهَلَ أَوْ يُجْهَلَ عَلَيَّ"), count: 1, note: "عند الخروج", en: "O Allah, I seek refuge in You from going astray or being led astray, from slipping or being caused to slip, from wronging or being wronged, and from behaving foolishly or being treated foolishly.", enNote: "When leaving"),
    ]

    static let mosque: [Dhikr] = [
        Dhikr(id: 1, source: .text("اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ"), count: 1, note: "دخول المسجد (ويقدّم رجله اليمنى)", en: "O Allah, open for me the gates of Your mercy.", enNote: "Entering the mosque (step in with the right foot)"),
        Dhikr(id: 2, source: .text("اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ"), count: 1, note: "الخروج من المسجد (ويقدّم رجله اليسرى)", en: "O Allah, I ask You from Your bounty.", enNote: "Leaving the mosque (step out with the left foot)"),
        Dhikr(id: 3, source: .text("أَعُوذُ بِاللَّهِ الْعَظِيمِ، وَبِوَجْهِهِ الْكَرِيمِ، وَسُلْطَانِهِ الْقَدِيمِ، مِنَ الشَّيْطَانِ الرَّجِيمِ"), count: 1, en: "I seek refuge in Allah the Supreme, in His noble Face and His eternal authority, from the accursed Satan."),
    ]

    static let wudu: [Dhikr] = [
        Dhikr(id: 1, source: .text("بِسْمِ اللَّهِ"), count: 1, note: "قبل الوضوء", en: "In the name of Allah.", enNote: "Before wudu"),
        Dhikr(id: 2, source: .text("أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ"), count: 1, note: "بعد الوضوء", en: "I bear witness that none has the right to be worshipped but Allah alone, without partner, and I bear witness that Muhammad is His servant and Messenger.", enNote: "After wudu"),
        Dhikr(id: 3, source: .text("اللَّهُمَّ اجْعَلْنِي مِنَ التَّوَّابِينَ، وَاجْعَلْنِي مِنَ الْمُتَطَهِّرِينَ"), count: 1, en: "O Allah, make me among those who repent and make me among those who purify themselves."),
    ]

    static let toilet: [Dhikr] = [
        Dhikr(id: 1, source: .text("اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ"), count: 1, note: "قبل الدخول (ويقول: بِسْمِ اللَّهِ)", en: "O Allah, I seek refuge in You from the male and female devils.", enNote: "Before entering (say: In the name of Allah)"),
        Dhikr(id: 2, source: .text("غُفْرَانَكَ"), count: 1, note: "عند الخروج", en: "I seek Your forgiveness.", enNote: "When leaving"),
    ]

    static let misc: [Dhikr] = [
        Dhikr(id: 1, source: .text("لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ"), count: 1, note: "لتفريج الهمّ (دعاء ذي النون)", en: "There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.", enNote: "To relieve distress (the supplication of Dhun-Nun)"),
        Dhikr(id: 2, source: .text("اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ، وَالْعَجْزِ وَالْكَسَلِ، وَالْبُخْلِ وَالْجُبْنِ، وَضَلَعِ الدَّيْنِ، وَغَلَبَةِ الرِّجَالِ"), count: 1, note: "للهمّ والدَّين", en: "O Allah, I seek refuge in You from worry and grief, from incapacity and laziness, from miserliness and cowardice, from being overcome by debt and overpowered by men.", enNote: "For worry and debt"),
        Dhikr(id: 3, source: .text("حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ"), count: 1, en: "Allah is sufficient for us, and He is the best Disposer of affairs."),
        Dhikr(id: 4, source: .text("لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ"), count: 1, note: "كنز من كنوز الجنة", en: "There is no might or power except with Allah.", enNote: "A treasure from the treasures of Paradise"),
        Dhikr(id: 5, source: .text("رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ"), count: 1, en: "Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire."),
        Dhikr(id: 6, source: .text("اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ، وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ، وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ، فَإِنَّكَ تَقْدِرُ وَلَا أَقْدِرُ، وَتَعْلَمُ وَلَا أَعْلَمُ، وَأَنْتَ عَلَّامُ الْغُيُوبِ..."), count: 1, note: "دعاء الاستخارة", en: "O Allah, I seek Your guidance by Your knowledge, and I seek ability by Your power, and I ask You of Your great bounty. For You are able and I am not, You know and I know not, and You are the Knower of the unseen...", enNote: "The istikhara supplication"),
        Dhikr(id: 7, source: .text("اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي، وَأَصْلِحْ لِي دُنْيَايَ الَّتِي فِيهَا مَعَاشِي، وَأَصْلِحْ لِي آخِرَتِي الَّتِي فِيهَا مَعَادِي"), count: 1, en: "O Allah, rectify for me my religion which is the safeguard of my affairs; rectify for me my worldly life in which is my livelihood; and rectify for me my Hereafter to which is my return."),
    ]

    static let categories: [DhikrCategory] = [
        DhikrCategory(id: "morning",   arTitle: "أذكار الصباح", enTitle: "Morning Adhkar", arSub: "تُقال بعد الفجر", enSub: "After Fajr",        icon: "sunrise.fill",            items: morning),
        DhikrCategory(id: "evening",   arTitle: "أذكار المساء", enTitle: "Evening Adhkar", arSub: "تُقال بعد العصر", enSub: "After Asr",        icon: "sunset.fill",             items: evening),
        DhikrCategory(id: "afterpray", arTitle: "أذكار بعد الصلاة", enTitle: "After Prayer", arSub: "بعد السلام من الفرض", enSub: "After each obligatory prayer", icon: "hands.sparkles.fill",     items: Dhikr.afterPrayer),
        DhikrCategory(id: "sleep",     arTitle: "أذكار النوم", enTitle: "Before Sleep", arSub: "قبل النوم", enSub: "Before sleeping",             icon: "moon.stars.fill",         items: sleep),
        DhikrCategory(id: "waking",    arTitle: "أذكار الاستيقاظ", enTitle: "On Waking", arSub: "عند الاستيقاظ", enSub: "When you wake up",       icon: "bed.double.fill",         items: waking),
        DhikrCategory(id: "travel",    arTitle: "أذكار السفر", enTitle: "Travel", arSub: "دعاء السفر والركوب", enSub: "Travel & riding du'a",    icon: "airplane",                items: travel),
        DhikrCategory(id: "ruqyah",    arTitle: "الرقية الشرعية", enTitle: "Ruqyah", arSub: "للشفاء والحفظ", enSub: "Healing & protection",         icon: "heart.text.square.fill",  items: ruqyah),
        DhikrCategory(id: "food",      arTitle: "أذكار الطعام", enTitle: "Food", arSub: "قبل وبعد الأكل", enSub: "Before & after eating",        icon: "fork.knife",              items: food),
        DhikrCategory(id: "home",      arTitle: "أذكار المنزل", enTitle: "Home", arSub: "دخول وخروج", enSub: "Entering & leaving",            icon: "house.fill",              items: home),
        DhikrCategory(id: "mosque",    arTitle: "أذكار المسجد", enTitle: "Mosque", arSub: "دخول وخروج", enSub: "Entering & leaving",            icon: "building.columns.fill",   items: mosque),
        DhikrCategory(id: "wudu",      arTitle: "أذكار الوضوء", enTitle: "Wudu", arSub: "قبل وبعد الوضوء", enSub: "Before & after wudu",       icon: "drop.fill",               items: wudu),
        DhikrCategory(id: "toilet",    arTitle: "أذكار الخلاء", enTitle: "Restroom", arSub: "دخول وخروج", enSub: "Entering & leaving",            icon: "toilet.fill",             items: toilet),
        DhikrCategory(id: "misc",      arTitle: "أدعية متنوعة", enTitle: "Various Du'as", arSub: "الهمّ، الدَّين، الاستخارة", enSub: "Distress, debt, istikhara", icon: "sparkles",             items: misc),
    ]
}
