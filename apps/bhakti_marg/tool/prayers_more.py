"""Appends prayers of regional languages and other traditions to prayers.json.

Run from the app folder after prayers_base.py:  python3 tool/prayers_more.py
All texts are traditional and in the public domain.
"""
import json, os
APP = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
path = os.path.join(APP, "assets/data/prayers.json")
P = json.load(open(path))
for p in P:
    p.setdefault("language", "sa" if p["type"] in ("mantra", "stotra") else "hi")
NEW = []
def add(id, title, titleHi, type, deityIds, language, lyrics, transliteration="", meaning=""):
    NEW.append(dict(id=id, title=title, titleHi=titleHi, type=type, deityIds=deityIds, language=language,
                    lyrics=lyrics.strip(), transliteration=transliteration.strip(), meaning=meaning.strip(), audioUrl=""))

add("mool-mantar", "Mool Mantar", "ਮੂਲ ਮੰਤਰ", "gurbani", ["waheguru", "guru_nanak"], "pa", """
ੴ ਸਤਿ ਨਾਮੁ ਕਰਤਾ ਪੁਰਖੁ ਨਿਰਭਉ ਨਿਰਵੈਰੁ
ਅਕਾਲ ਮੂਰਤਿ ਅਜੂਨੀ ਸੈਭੰ ਗੁਰ ਪ੍ਰਸਾਦਿ ॥
॥ ਜਪੁ ॥
ਆਦਿ ਸਚੁ ਜੁਗਾਦਿ ਸਚੁ ॥
ਹੈ ਭੀ ਸਚੁ ਨਾਨਕ ਹੋਸੀ ਭੀ ਸਚੁ ॥੧॥
""", """
Ik Onkar, Sat Naam, Karta Purakh, Nirbhau, Nirvair,
Akaal Moorat, Ajooni, Saibhang, Gur Prasaad.
Jap.
Aad sach, jugaad sach,
Hai bhi sach, Nanak hosi bhi sach.
""", "One Creator. Truth is the Name. The creative being, without fear, without hate, of timeless form, beyond birth, self-existent, realised by the Guru's grace. Meditate: true in the beginning, true through the ages, true now, and, says Nanak, forever true.")

add("deh-shiva-bar-mohe", "Deh Shiva Bar Mohe Ehai", "ਦੇਹ ਸਿਵਾ ਬਰੁ ਮੋਹਿ ਇਹੈ", "gurbani", ["guru_gobind_singh", "waheguru"], "pa", """
ਦੇਹ ਸਿਵਾ ਬਰੁ ਮੋਹਿ ਇਹੈ ਸੁਭ ਕਰਮਨ ਤੇ ਕਬਹੂੰ ਨ ਟਰੋਂ ॥
ਨ ਡਰੋਂ ਅਰਿ ਸੋ ਜਬ ਜਾਇ ਲਰੋਂ ਨਿਸਚੈ ਕਰਿ ਅਪੁਨੀ ਜੀਤ ਕਰੋਂ ॥
ਅਰੁ ਸਿਖ ਹੌਂ ਆਪਨੇ ਹੀ ਮਨ ਕੌ ਇਹ ਲਾਲਚ ਹਉ ਗੁਨ ਤਉ ਉਚਰੋਂ ॥
ਜਬ ਆਵ ਕੀ ਅਉਧ ਨਿਦਾਨ ਬਨੈ ਅਤਿ ਹੀ ਰਨ ਮੈ ਤਬ ਜੂਝ ਮਰੋਂ ॥
""", """
Deh Shiva bar mohe ehai, shubh karman te kabhoon na taron.
Na daron ar so jab jaye laron, nischai kar apuni jeet karon.
Ar Sikh haun apne hi man ko, ih laalach hau gun tau ucharon.
Jab aav ki audh nidaan banai, at hi ran mai tab joojh maron.
""", "Grant me this boon, O Lord: may I never turn away from righteous deeds; may I never fear the enemy in battle and win with certainty; may my mind be taught only to sing Your praises; and when the end of life comes, may I die fighting bravely. By Guru Gobind Singh Ji.")

add("navkar-mantra", "Navkar Mantra", "णमोकार मंत्र", "mantra", ["mahavir", "parshvanath", "rishabhdev"], "pra", """
णमो अरिहंताणं।
णमो सिद्धाणं।
णमो आयरियाणं।
णमो उवज्झायाणं।
णमो लोए सव्वसाहूणं।
एसो पंच णमोक्कारो, सव्व पावप्पणासणो।
मंगलाणं च सव्वेसिं, पढमं हवइ मंगलं॥
""", """
Namo Arihantanam. Namo Siddhanam. Namo Ayariyanam.
Namo Uvajjhayanam. Namo Loe Savva Sahunam.
Eso pancha namokkaro, savva pavappanasano,
Mangalanam cha savvesim, padhamam havai mangalam.
""", "I bow to the Arihantas, to the Siddhas, to the Acharyas, to the Upadhyayas and to all the sadhus of the world. This fivefold salutation destroys all sins and is the first and foremost of all that is auspicious.")

add("tisarana", "Tisarana · Three Refuges", "त्रिशरण", "mantra", ["buddha"], "pi", """
नमो तस्स भगवतो अरहतो सम्मासम्बुद्धस्स॥ (३)

बुद्धं सरणं गच्छामि।
धम्मं सरणं गच्छामि।
संघं सरणं गच्छामि।
""", """
Namo tassa bhagavato arahato samma sambuddhassa (3)
Buddham saranam gacchami.
Dhammam saranam gacchami.
Sangham saranam gacchami.
""", "Homage to the Blessed One, the Worthy One, the Fully Enlightened One. I go for refuge to the Buddha. I go for refuge to the Dhamma. I go for refuge to the Sangha.")

add("sukhkarta-dukhharta", "Sukhkarta Dukhharta", "सुखकर्ता दुःखहर्ता", "aarti", ["ganesha"], "mr", """
सुखकर्ता दुःखहर्ता वार्ता विघ्नाची।
नुरवी पुरवी प्रेम कृपा जयाची।
सर्वांगी सुंदर उटी शेंदुराची।
कंठी झळके माळ मुक्ताफळांची॥
जय देव जय देव जय मंगलमूर्ती।
दर्शनमात्रे मन कामना पुरती॥ जय देव जय देव॥

रत्नखचित फरा तुज गौरीकुमरा।
चंदनाची उटी कुंकुमकेशरा।
हिरेजडित मुकुट शोभतो बरा।
रुणझुणती नूपुरे चरणी घागरिया॥ जय देव जय देव॥

लंबोदर पीतांबर फणिवरबंधना।
सरळ सोंड वक्रतुंड त्रिनयना।
दास रामाचा वाट पाहे सदना।
संकटी पावावे निर्वाणी रक्षावे सुरवरवंदना॥ जय देव जय देव॥
""", "", "The Marathi aarti of Ganpati Bappa by Samarth Ramdas, sung in every home and pandal during Ganeshotsav. Ganesha brings joy, removes sorrow and ends the very mention of obstacles; just his darshan fulfils the heart's wishes.")

add("yuge-atthavis", "Yuge Atthavis Vitevari Ubha", "युगे अठ्ठावीस विटेवरी उभा", "aarti", ["vitthal", "tukaram", "dnyaneshwar"], "mr", """
युगे अठ्ठावीस विटेवरी उभा।
वामांगी रखुमाई दिसे दिव्य शोभा।
पुंडलिकाचे भेटी परब्रह्म आले गा।
चरणी वाहे भीमा उद्धरी जगा॥
जय देव जय देव जय पांडुरंगा।
रखुमाईवल्लभा राईच्या वल्लभा पावे जिवलगा॥ जय देव जय देव॥

तुळसीमाळा गळा कर ठेवुनी कटी।
कासे पीतांबर कस्तुरी लल्लाटी।
देव सुरवर नित्य येती भेटी।
गरुड हनुमंत पुढे उभे राहती॥ जय देव जय देव॥
""", "", "The aarti of Vitthal of Pandharpur by Sant Namdev (opening stanzas). For twenty-eight yugas the Lord has stood on the brick, with Rakhumai at his left, having come to meet his devotee Pundalik on the banks of the Bhima.")

add("vaishnav-jan-to", "Vaishnav Jan To", "વૈષ્ણવ જન તો", "bhajan", ["krishna", "vishnu", "shrinathji", "dwarkadhish"], "gu", """
વૈષ્ણવ જન તો તેને કહીએ, જે પીડ પરાઈ જાણે રે,
પર દુઃખે ઉપકાર કરે તો યે, મન અભિમાન ન આણે રે.

સકળ લોકમાં સહુને વંદે, નિંદા ન કરે કેની રે,
વાચ કાછ મન નિશ્ચળ રાખે, ધન ધન જનની તેની રે.

સમદૃષ્ટિ ને તૃષ્ણા ત્યાગી, પરસ્ત્રી જેને માત રે,
જિહ્વા થકી અસત્ય ન બોલે, પરધન નવ ઝાલે હાથ રે.

મોહ માયા વ્યાપે નહિ જેને, દૃઢ વૈરાગ્ય જેના મનમાં રે,
રામ નામ શુ તાળી રે લાગી, સકળ તીરથ તેના તનમાં રે.

વણલોભી ને કપટરહિત છે, કામ ક્રોધ નિવાર્યાં રે,
ભણે નરસૈયો તેનું દર્શન કરતાં, કુળ એકોતેર તાર્યાં રે.
""", """
Vaishnav jan to tene kahiye je peed paraayi jaane re,
Par dukhe upkaar kare to ye man abhimaan na aane re.
""", "By the 15th-century Gujarati saint Narsinh Mehta: a true devotee is one who feels the pain of others, helps them without pride, respects everyone, keeps speech and mind pure, and is absorbed in the name of Ram.")

add("kabir-dohe", "Kabir ke Dohe", "कबीर के दोहे", "bhajan", ["kabir"], "hi", """
दुःख में सुमिरन सब करे, सुख में करे न कोय।
जो सुख में सुमिरन करे, दुःख काहे को होय॥

बुरा जो देखन मैं चला, बुरा न मिलिया कोय।
जो दिल खोजा आपना, मुझसा बुरा न कोय॥

पोथी पढ़ि पढ़ि जग मुआ, पंडित भया न कोय।
ढाई आखर प्रेम का, पढ़े सो पंडित होय॥

माला फेरत जुग भया, फिरा न मन का फेर।
कर का मनका डार दे, मन का मनका फेर॥

काल करे सो आज कर, आज करे सो अब।
पल में परलय होएगी, बहुरि करेगा कब॥
""", "", "Timeless couplets of Sant Kabir: remember God in joy as in sorrow; look for fault in yourself before others; the two and a half letters of 'prem' (love) make one truly learned; turn the beads of the mind, not only of the mala.")

add("payo-ji-maine", "Payo Ji Maine Ram Ratan Dhan Payo", "पायो जी मैंने राम रतन धन पायो", "bhajan", ["mirabai", "krishna", "rama"], "hi", """
पायो जी मैंने राम रतन धन पायो।
वस्तु अमोलक दी मेरे सतगुरु, किरपा कर अपनायो॥

जनम जनम की पूँजी पाई, जग में सभी खोवायो।
खरच न खूटे, चोर न लूटे, दिन दिन बढ़त सवायो॥

सत की नाव खेवटिया सतगुरु, भवसागर तर आयो।
मीरा के प्रभु गिरधर नागर, हरख हरख जस गायो॥
""", "", "Meerabai sings of finding the priceless jewel of Ram's name, given by her true Guru: a treasure that never runs out, cannot be stolen and grows every day.")

add("jaya-radha-madhava", "Jaya Radha Madhava", "जय राधा माधव", "bhajan", ["radha", "krishna", "chaitanya"], "hi", """
जय राधा-माधव कुञ्जबिहारी।
गोपीजनवल्लभ गिरिवरधारी॥
यशोदानन्दन व्रजजनरंजन।
यामुनतीर-वनचारी॥
""", """
Jaya Radha-Madhava Kunja-bihari,
Gopi-jana-vallabha Giri-vara-dhari,
Yashoda-nandana Vraja-jana-ranjana,
Yamuna-tira-vana-chari.
""", "Glory to Radha and Madhava who play in the groves of Vrindavan; beloved of the gopis, lifter of Govardhan, darling of Yashoda, delight of Braj, who wanders the forests on the Yamuna's banks.")

add("ya-devi-bangla", "Ya Devi Sarvabhuteshu (Bangla)", "যা দেবী সর্বভূতেষু", "stotra", ["durga", "kali", "kamakhya"], "bn", """
যা দেবী সর্বভূতেষু মাতৃরূপেণ সংস্থিতা।
নমস্তস্যৈ নমস্তস্যৈ নমস্তস্যৈ নমো নমঃ॥

যা দেবী সর্বভূতেষু শক্তিরূপেণ সংস্থিতা।
নমস্তস্যৈ নমস্তস্যৈ নমস্তস্যৈ নমো নমঃ॥

যা দেবী সর্বভূতেষু শান্তিরূপেণ সংস্থিতা।
নমস্তস্যৈ নমস্তস্যৈ নমস্তস্যৈ নমো নমঃ॥
""", """
Ya Devi sarvabhuteshu matrirupena samsthita,
Namastasyai namastasyai namastasyai namo namah.
""", "From the Devi Mahatmya (Chandi Path), recited at Durga Puja: salutations again and again to the Goddess who dwells in all beings as the Mother, as Power and as Peace.")

add("saravana-bhava", "Om Saravana Bhava", "ஓம் சரவண பவ", "mantra", ["kartikeya"], "ta", """
ஓம் சரவண பவ
முருகா சரணம்
""", "Om Saravana Bhava. Muruga Saranam.", "The six-syllable mantra of Lord Murugan, born in the Saravana pond. Chanted especially on Sashti, Krittikai and Thaipusam.")

add("swamiye-saranam", "Swamiye Saranam Ayyappa", "சுவாமியே சரணம் ஐயப்பா", "mantra", ["ayyappa"], "ta", """
சுவாமியே சரணம் ஐயப்பா
ஹரிஹர சுதனே சரணம் ஐயப்பா
""", "Swamiye Saranam Ayyappa. Harihara Sudhane Saranam Ayyappa.", "The sharanam ghosham chanted by Sabarimala pilgrims during their 41-day vratam and the climb of the eighteen holy steps.")

ids = {p["id"] for p in NEW}
P = [p for p in P if p["id"] not in ids] + NEW
for i, p in enumerate(P): p["order"] = i
json.dump(P, open(path, "w"), ensure_ascii=False, indent=1)
print(len(P), "prayers")
