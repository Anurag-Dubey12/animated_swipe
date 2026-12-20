import json, sys
OUT = sys.argv[1]
P = []
def add(id, title, titleHi, type, deityIds, lyrics, meaning="", transliteration="", audioUrl=""):
    P.append(dict(id=id, title=title, titleHi=titleHi, type=type, deityIds=deityIds, lyrics=lyrics.strip(), transliteration=transliteration.strip(), meaning=meaning.strip(), audioUrl=audioUrl, order=len(P)))

add("hanuman-chalisa", "Hanuman Chalisa", "श्री हनुमान चालीसा", "chalisa", ["hanuman","rama"], """
॥ दोहा ॥
श्रीगुरु चरन सरोज रज, निज मनु मुकुरु सुधारि।
बरनउँ रघुबर बिमल जसु, जो दायकु फल चारि॥
बुद्धिहीन तनु जानिके, सुमिरौं पवन-कुमार।
बल बुधि बिद्या देहु मोहिं, हरहु कलेस बिकार॥

॥ चौपाई ॥
जय हनुमान ज्ञान गुन सागर। जय कपीस तिहुँ लोक उजागर॥
राम दूत अतुलित बल धामा। अंजनि-पुत्र पवनसुत नामा॥
महाबीर बिक्रम बजरंगी। कुमति निवार सुमति के संगी॥
कंचन बरन बिराज सुबेसा। कानन कुंडल कुंचित केसा॥
हाथ बज्र औ ध्वजा बिराजै। काँधे मूँज जनेऊ साजै॥
संकर सुवन केसरीनंदन। तेज प्रताप महा जग बन्दन॥
बिद्यावान गुनी अति चातुर। राम काज करिबे को आतुर॥
प्रभु चरित्र सुनिबे को रसिया। राम लखन सीता मन बसिया॥
सूक्ष्म रूप धरि सियहिं दिखावा। बिकट रूप धरि लंक जरावा॥
भीम रूप धरि असुर सँहारे। रामचंद्र के काज सँवारे॥
लाय सजीवन लखन जियाये। श्रीरघुबीर हरषि उर लाये॥
रघुपति कीन्ही बहुत बड़ाई। तुम मम प्रिय भरतहि सम भाई॥
सहस बदन तुम्हरो जस गावैं। अस कहि श्रीपति कंठ लगावैं॥
सनकादिक ब्रह्मादि मुनीसा। नारद सारद सहित अहीसा॥
जम कुबेर दिगपाल जहाँ ते। कबि कोबिद कहि सके कहाँ ते॥
तुम उपकार सुग्रीवहिं कीन्हा। राम मिलाय राज पद दीन्हा॥
तुम्हरो मंत्र बिभीषन माना। लंकेस्वर भए सब जग जाना॥
जुग सहस्र जोजन पर भानू। लील्यो ताहि मधुर फल जानू॥
प्रभु मुद्रिका मेलि मुख माहीं। जलधि लाँघि गये अचरज नाहीं॥
दुर्गम काज जगत के जेते। सुगम अनुग्रह तुम्हरे तेते॥
राम दुआरे तुम रखवारे। होत न आज्ञा बिनु पैसारे॥
सब सुख लहै तुम्हारी सरना। तुम रच्छक काहू को डर ना॥
आपन तेज सम्हारो आपै। तीनों लोक हाँक तें काँपै॥
भूत पिसाच निकट नहिं आवै। महाबीर जब नाम सुनावै॥
नासै रोग हरै सब पीरा। जपत निरंतर हनुमत बीरा॥
संकट तें हनुमान छुड़ावै। मन क्रम बचन ध्यान जो लावै॥
सब पर राम तपस्वी राजा। तिन के काज सकल तुम साजा॥
और मनोरथ जो कोई लावै। सोइ अमित जीवन फल पावै॥
चारों जुग परताप तुम्हारा। है परसिद्ध जगत उजियारा॥
साधु संत के तुम रखवारे। असुर निकंदन राम दुलारे॥
अष्ट सिद्धि नौ निधि के दाता। अस बर दीन जानकी माता॥
राम रसायन तुम्हरे पासा। सदा रहो रघुपति के दासा॥
तुम्हरे भजन राम को पावै। जनम जनम के दुख बिसरावै॥
अन्तकाल रघुबर पुर जाई। जहाँ जन्म हरि-भक्त कहाई॥
और देवता चित्त न धरई। हनुमत सेइ सर्ब सुख करई॥
संकट कटै मिटै सब पीरा। जो सुमिरै हनुमत बलबीरा॥
जै जै जै हनुमान गोसाईं। कृपा करहु गुरुदेव की नाईं॥
जो सत बार पाठ कर कोई। छूटहि बंदि महा सुख होई॥
जो यह पढ़ै हनुमान चालीसा। होय सिद्धि साखी गौरीसा॥
तुलसीदास सदा हरि चेरा। कीजै नाथ हृदय महँ डेरा॥

॥ दोहा ॥
पवन तनय संकट हरन, मंगल मूरति रूप।
राम लखन सीता सहित, हृदय बसहु सुर भूप॥
""", meaning="Composed by Goswami Tulsidas in Awadhi, the forty verses praise Hanuman's strength, wisdom and devotion to Shri Rama, and ask him to remove fear, illness and obstacles.")

add("om-jai-jagdish-hare", "Om Jai Jagdish Hare", "ॐ जय जगदीश हरे", "aarti", ["vishnu","krishna","rama"], """
ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे।
भक्त जनों के संकट, दास जनों के संकट, क्षण में दूर करे॥
॥ ॐ जय जगदीश हरे ॥

जो ध्यावे फल पावे, दुःख बिनसे मन का। स्वामी दुःख बिनसे मन का।
सुख सम्पति घर आवे, कष्ट मिटे तन का॥

मात पिता तुम मेरे, शरण गहूँ मैं किसकी। स्वामी शरण गहूँ मैं किसकी।
तुम बिन और न दूजा, आस करूँ मैं जिसकी॥

तुम पूरण परमात्मा, तुम अन्तर्यामी। स्वामी तुम अन्तर्यामी।
पारब्रह्म परमेश्वर, तुम सब के स्वामी॥

तुम करुणा के सागर, तुम पालनकर्ता। स्वामी तुम पालनकर्ता।
मैं सेवक तुम स्वामी, कृपा करो भर्ता॥

तुम हो एक अगोचर, सबके प्राणपति। स्वामी सबके प्राणपति।
किस विधि मिलूँ दयामय, तुमको मैं कुमति॥

दीनबन्धु दुखहर्ता, तुम रक्षक मेरे। स्वामी तुम रक्षक मेरे।
अपने हाथ उठाओ, द्वार पड़ा तेरे॥

विषय विकार मिटाओ, पाप हरो देवा। स्वामी पाप हरो देवा।
श्रद्धा भक्ति बढ़ाओ, सन्तन की सेवा॥
॥ ॐ जय जगदीश हरे ॥
""", meaning="The most widely sung aarti, written by Pandit Shardha Ram Phillauri in the 19th century. It praises the Lord as mother, father and refuge, and asks for devotion and freedom from sorrow.")

add("jai-ganesh-deva", "Jai Ganesh Jai Ganesh Deva", "जय गणेश जय गणेश देवा", "aarti", ["ganesha"], """
जय गणेश जय गणेश, जय गणेश देवा।
माता जाकी पार्वती, पिता महादेवा॥

एक दन्त दयावन्त, चार भुजा धारी।
माथे सिन्दूर सोहे, मूसे की सवारी॥

पान चढ़े फल चढ़े, और चढ़े मेवा।
लड्डुअन का भोग लगे, सन्त करें सेवा॥

अन्धन को आँख देत, कोढ़िन को काया।
बाँझन को पुत्र देत, निर्धन को माया॥

दीनन की लाज रखो, शम्भु सुतकारी।
कामना को पूर्ण करो, जाऊँ बलिहारी॥

'सूर' श्याम शरण आए, सफल कीजे सेवा।
माता जाकी पार्वती, पिता महादेवा॥
""", meaning="The beloved aarti of Shri Ganesha, sung at the start of every puja and especially during Ganesh Chaturthi.")

add("om-jai-shiv-omkara", "Om Jai Shiv Omkara", "ॐ जय शिव ओंकारा", "aarti", ["shiva"], """
ॐ जय शिव ओंकारा, स्वामी जय शिव ओंकारा।
ब्रह्मा विष्णु सदाशिव, अर्द्धांगी धारा॥

एकानन चतुरानन पञ्चानन राजे।
हंसासन गरूड़ासन वृषवाहन साजे॥

दो भुज चार चतुर्भुज दसभुज अति सोहे।
त्रिगुण रूप निरखते त्रिभुवन जन मोहे॥

अक्षमाला वनमाला मुण्डमाला धारी।
चन्दन मृगमद सोहै भाले शशिधारी॥

श्वेताम्बर पीताम्बर बाघम्बर अंगे।
सनकादिक गरुणादिक भूतादिक संगे॥

कर के मध्य कमण्डलु चक्र त्रिशूलधारी।
सुखकारी दुखहारी जगपालन कारी॥

ब्रह्मा विष्णु सदाशिव जानत अविवेका।
प्रणवाक्षर में शोभित ये तीनों एका॥

त्रिगुणस्वामी जी की आरती जो कोइ नर गावे।
कहत शिवानन्द स्वामी सुख संपति पावे॥
""", meaning="Aarti of Lord Shiva as Omkara, the sacred sound Om, in whom Brahma, Vishnu and Shiva are one.")

add("om-jai-lakshmi-mata", "Om Jai Lakshmi Mata", "ॐ जय लक्ष्मी माता", "aarti", ["lakshmi"], """
ॐ जय लक्ष्मी माता, मैया जय लक्ष्मी माता।
तुमको निशदिन सेवत, हरि विष्णु विधाता॥

उमा रमा ब्रह्माणी, तुम ही जग-माता।
सूर्य-चन्द्रमा ध्यावत, नारद ऋषि गाता॥

दुर्गा रूप निरंजनी, सुख सम्पत्ति दाता।
जो कोई तुमको ध्यावत, ऋद्धि-सिद्धि धन पाता॥

तुम पाताल-निवासिनि, तुम ही शुभदाता।
कर्म-प्रभाव-प्रकाशिनी, भवनिधि की त्राता॥

जिस घर में तुम रहतीं, सब सद्गुण आता।
सब सम्भव हो जाता, मन नहीं घबराता॥

तुम बिन यज्ञ न होते, वस्त्र न कोई पाता।
खान-पान का वैभव, सब तुमसे आता॥

शुभ-गुण मन्दिर सुन्दर, क्षीरोदधि-जाता।
रत्न चतुर्दश तुम बिन, कोई नहीं पाता॥

महालक्ष्मीजी की आरती, जो कोई जन गाता।
उर आनन्द समाता, पाप उतर जाता॥
""", meaning="Aarti of Mahalakshmi, sung on Fridays and on Diwali night for prosperity and well-being.")

add("jai-ambe-gauri", "Jai Ambe Gauri", "जय अम्बे गौरी", "aarti", ["durga","parvati"], """
जय अम्बे गौरी, मैया जय श्यामा गौरी।
तुमको निशदिन ध्यावत, हरि ब्रह्मा शिवरी॥

मांग सिंदूर विराजत, टीको मृगमद को।
उज्ज्वल से दोउ नैना, चंद्रवदन नीको॥

कनक समान कलेवर, रक्ताम्बर राजै।
रक्तपुष्प गल माला, कंठन पर साजै॥

केहरि वाहन राजत, खड्ग खप्पर धारी।
सुर-नर-मुनिजन सेवत, तिनके दुखहारी॥

कानन कुण्डल शोभित, नासाग्रे मोती।
कोटिक चंद्र दिवाकर, सम राजत ज्योती॥
""", meaning="Aarti of Maa Durga (Ambe), sung especially during the nine nights of Navratri.")

add("aarti-kunj-bihari", "Aarti Kunj Bihari Ki", "आरती कुंजबिहारी की", "aarti", ["krishna"], """
आरती कुंजबिहारी की, श्री गिरिधर कृष्णमुरारी की॥

गले में बैजंती माला, बजावै मुरली मधुर बाला।
श्रवण में कुण्डल झलकाला, नंद के आनंद नंदलाला।
गगन सम अंग कांति काली, राधिका चमक रही आली।
लतन में ठाढ़े बनमाली॥

आरती कुंजबिहारी की, श्री गिरिधर कृष्णमुरारी की॥
""", meaning="Aarti of Krishna as Kunj Bihari, the one who wanders the groves of Vrindavan. Opening stanza and refrain.")

M = [
 ("gayatri-mantra","Gayatri Mantra","गायत्री मंत्र",["surya"],"ॐ भूर्भुवः स्वः।\nतत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि।\nधियो यो नः प्रचोदयात्॥","Om bhur bhuvah svah, tat savitur varenyam, bhargo devasya dhimahi, dhiyo yo nah prachodayat.","We meditate on the glorious radiance of the divine Savitr; may it illuminate our intellect. (Rig Veda 3.62.10)"),
 ("mahamrityunjaya","Mahamrityunjaya Mantra","महामृत्युंजय मंत्र",["shiva"],"ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।\nउर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात्॥","Om tryambakam yajamahe sugandhim pushtivardhanam, urvarukamiva bandhanan mrityor mukshiya maamritat.","We worship the three-eyed Lord who is fragrant and nourishes all. As the ripe cucumber is freed from the vine, may he free us from death, not from immortality. (Rig Veda 7.59.12)"),
 ("vakratunda","Vakratunda Mahakaya","वक्रतुण्ड महाकाय",["ganesha"],"वक्रतुण्ड महाकाय सूर्यकोटि समप्रभ।\nनिर्विघ्नं कुरु मे देव सर्वकार्येषु सर्वदा॥","Vakratunda mahakaya suryakoti samaprabha, nirvighnam kuru me deva sarva-karyeshu sarvada.","O Lord of the curved trunk and mighty form, radiant as a million suns, make all my works free of obstacles, always."),
 ("karpur-gauram","Karpur Gauram","कर्पूरगौरं",["shiva"],"कर्पूरगौरं करुणावतारं संसारसारं भुजगेन्द्रहारम्।\nसदा वसन्तं हृदयारविन्दे भवं भवानीसहितं नमामि॥","Karpura-gauram karunavataram, samsara-saram bhujagendra-haram, sada vasantam hridayaravinde, bhavam bhavani-sahitam namami.","I bow to Shiva, white as camphor, compassion incarnate, the essence of existence, garlanded by the serpent king, ever dwelling in the lotus of the heart, together with Bhavani."),
 ("manojavam","Manojavam Marutatulyavegam","मनोजवं मारुततुल्यवेगं",["hanuman"],"मनोजवं मारुततुल्यवेगं जितेन्द्रियं बुद्धिमतां वरिष्ठम्।\nवातात्मजं वानरयूथमुख्यं श्रीरामदूतं शरणं प्रपद्ये॥","Manojavam maruta-tulya-vegam jitendriyam buddhimatam varishtham, vatatmajam vanara-yutha-mukhyam shri-rama-dutam sharanam prapadye.","I take refuge in the messenger of Shri Rama, swift as the mind and the wind, master of the senses, foremost of the wise, son of Vayu and leader of the vanaras."),
 ("sarva-mangala","Sarva Mangala Mangalye","सर्वमङ्गलमाङ्गल्ये",["durga","parvati"],"सर्वमङ्गलमाङ्गल्ये शिवे सर्वार्थसाधिके।\nशरण्ये त्र्यम्बके गौरि नारायणि नमोऽस्तु ते॥","Sarva-mangala-mangalye shive sarvartha-sadhike, sharanye tryambake gauri narayani namo'stu te.","Salutations to you, O Narayani, the auspiciousness of all that is auspicious, giver of every aim, the refuge, the three-eyed Gauri. (Devi Mahatmya)"),
 ("ya-kundendu","Ya Kundendu (Saraswati Vandana)","या कुन्देन्दु",["saraswati"],"या कुन्देन्दुतुषारहारधवला या शुभ्रवस्त्रावृता।\nया वीणावरदण्डमण्डितकरा या श्वेतपद्मासना॥\nया ब्रह्माच्युतशङ्करप्रभृतिभिर्देवैः सदा वन्दिता।\nसा मां पातु सरस्वती भगवती निःशेषजाड्यापहा॥","","May goddess Saraswati, white as the jasmine, the moon and snow, clad in white, holding the veena, seated on a white lotus, ever worshipped by Brahma, Vishnu and Shiva, protect me and remove all dullness."),
 ("hare-krishna-mahamantra","Hare Krishna Mahamantra","हरे कृष्ण महामंत्र",["krishna","rama"],"हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे।\nहरे राम हरे राम राम राम हरे हरे॥","Hare Krishna Hare Krishna Krishna Krishna Hare Hare, Hare Rama Hare Rama Rama Rama Hare Hare.","The great mantra of sixteen names from the Kali-Santarana Upanishad, chanted for devotion and inner peace."),
 ("shanti-mantra","Om Saha Navavatu (Shanti Mantra)","ॐ सह नाववतु",["saraswati"],"ॐ सह नाववतु। सह नौ भुनक्तु।\nसह वीर्यं करवावहै।\nतेजस्वि नावधीतमस्तु मा विद्विषावहै॥\nॐ शान्तिः शान्तिः शान्तिः॥","Om saha navavatu, saha nau bhunaktu, saha viryam karavavahai, tejasvi navadhitamastu ma vidvishavahai, om shantih shantih shantih.","May we be protected together, nourished together, may we work with vigour together; may our study be illuminating and may we not quarrel. Om peace, peace, peace. (Katha / Taittiriya Upanishad)"),
 ("shantakaram","Shantakaram Bhujagashayanam","शान्ताकारं भुजगशयनं",["vishnu"],"शान्ताकारं भुजगशयनं पद्मनाभं सुरेशं\nविश्वाधारं गगनसदृशं मेघवर्णं शुभाङ्गम्।\nलक्ष्मीकान्तं कमलनयनं योगिभिर्ध्यानगम्यं\nवन्दे विष्णुं भवभयहरं सर्वलोकैकनाथम्॥","","I bow to Vishnu, the peaceful one resting on the serpent, lotus-naveled lord of the gods, support of the universe, vast as the sky, dark as the cloud, beloved of Lakshmi, lotus-eyed, reached by yogis in meditation, remover of the fear of worldly existence, the one lord of all worlds."),
 ("vasudeva-sutam","Vasudeva Sutam Devam","वसुदेवसुतं देवं",["krishna"],"वसुदेवसुतं देवं कंसचाणूरमर्दनम्।\nदेवकीपरमानन्दं कृष्णं वन्दे जगद्गुरुम्॥","Vasudeva-sutam devam kamsa-chanura-mardanam, devaki-paramanandam krishnam vande jagadgurum.","I bow to Krishna, the divine son of Vasudeva, destroyer of Kamsa and Chanura, the supreme joy of Devaki, the teacher of the world."),
 ("guru-brahma","Gurur Brahma","गुरुर्ब्रह्मा",["vishnu","shiva"],"गुरुर्ब्रह्मा गुरुर्विष्णुः गुरुर्देवो महेश्वरः।\nगुरुः साक्षात् परब्रह्म तस्मै श्री गुरवे नमः॥","Gurur brahma gurur vishnuh gurur devo maheshvarah, guruh sakshat parabrahma tasmai shri gurave namah.","The guru is Brahma, Vishnu and Maheshvara; the guru is the supreme Brahman itself. Salutations to that revered guru."),
 ("shani-stotra","Neelanjana Samabhasam","नीलाञ्जनसमाभासं",["shani"],"नीलाञ्जनसमाभासं रविपुत्रं यमाग्रजम्।\nछायामार्तण्डसम्भूतं तं नमामि शनैश्चरम्॥","Nilanjana-samabhasam ravi-putram yamagrajam, chhaya-martanda-sambhutam tam namami shanaishcharam.","I bow to Shanaishchara, dark as blue collyrium, son of the Sun and elder brother of Yama, born of Chhaya and Surya."),
 ("aditya-japakusuma","Japakusuma Sankasham","जपाकुसुमसङ्काशं",["surya"],"जपाकुसुमसङ्काशं काश्यपेयं महाद्युतिम्।\nतमोऽरिं सर्वपापघ्नं प्रणतोऽस्मि दिवाकरम्॥","Japakusuma-sankasham kashyapeyam mahadyutim, tamo'rim sarva-papaghnam pranato'smi divakaram.","I bow to the Sun, red as the hibiscus flower, son of Kashyapa, of great radiance, the enemy of darkness and destroyer of all sins."),
 ("ram-dhun","Shri Ram Jai Ram","श्री राम जय राम",["rama","hanuman"],"श्री राम जय राम जय जय राम।\nश्री राम जय राम जय जय राम॥","Shri Ram Jai Ram Jai Jai Ram.","The thirteen-syllable Rama taraka mantra, chanted for peace and protection."),
 ("jagannath-ashtakam","Jagannathashtakam (Verse 1)","जगन्नाथाष्टकम्",["jagannath"],"कदाचित् कालिन्दीतटविपिनसङ्गीततरलो\nमुदाभीरीनारीवदनकमलास्वादमधुपः।\nरमाशम्भुब्रह्मामरपतिगणेशार्चितपदो\nजगन्नाथः स्वामी नयनपथगामी भवतु मे॥","","May Jagannath Swami, who sometimes sings joyfully in the forests on the banks of the Kalindi, whose feet are worshipped by Lakshmi, Shiva, Brahma, Indra and Ganesha, become visible to my eyes. (Adi Shankaracharya)"),
]
for id, t, th, deities, lyr, tr, mean in M:
    stype = "stotra" if id in ("ya-kundendu","shantakaram","jagannath-ashtakam","karpur-gauram","manojavam","shani-stotra","aditya-japakusuma","vasudeva-sutam","guru-brahma") else "mantra"
    add(id, t, th, stype, deities, lyr, mean, tr)

# Bundled ambient tracks (original, synthesised) - "bhajan" slot used for meditation audio
add("om-meditation", "Om Meditation Drone", "ॐ ध्यान", "meditation", ["shiva"], "ॐ\n\nSit comfortably, close your eyes and let the steady drone carry each breath. Chant Om softly on every exhale.", "A continuous drone tuned to 136.1 Hz, the traditional 'Om' frequency, for meditation and japa.", audioUrl="asset:assets/audio/om_drone.wav")
add("temple-ambience", "Temple Ambience", "मंदिर ध्वनि", "meditation", ["ganesha"], "Temple bells rising over a calm drone. Use it as a background for puja, reading or jaap.", "Original temple-bell ambience for focus and prayer.", audioUrl="asset:assets/audio/temple_ambience.wav")
add("shankh-naad", "Shankh Naad", "शंख नाद", "meditation", ["vishnu"], "The sound of the conch purifies the space and marks the beginning of worship.", "A single conch call, traditionally blown at the start and end of aarti.", audioUrl="asset:assets/audio/shankh.wav")

json.dump(P, open(f"{OUT}/prayers.json","w"), ensure_ascii=False, indent=1)

verses = [
 ("bg-2-47","Bhagavad Gita 2.47","कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥","You have a right to your actions alone, never to their fruits. Let not the fruits of action be your motive, nor let your attachment be to inaction."),
 ("bg-4-7","Bhagavad Gita 4.7","यदा यदा हि धर्मस्य ग्लानिर्भवति भारत।\nअभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥","Whenever there is a decline of righteousness and a rise of unrighteousness, O Bharata, then I manifest myself."),
 ("bg-4-8","Bhagavad Gita 4.8","परित्राणाय साधूनां विनाशाय च दुष्कृताम्।\nधर्मसंस्थापनार्थाय सम्भवामि युगे युगे॥","To protect the good, to destroy the wicked and to establish righteousness, I am born age after age."),
 ("bg-2-20","Bhagavad Gita 2.20","न जायते म्रियते वा कदाचि-\nन्नायं भूत्वा भविता वा न भूयः।\nअजो नित्यः शाश्वतोऽयं पुराणो\nन हन्यते हन्यमाने शरीरे॥","The soul is never born and never dies. Unborn, eternal, ever-existing and primeval, it is not slain when the body is slain."),
 ("bg-18-66","Bhagavad Gita 18.66","सर्वधर्मान्परित्यज्य मामेकं शरणं व्रज।\nअहं त्वा सर्वपापेभ्यो मोक्षयिष्यामि मा शुचः॥","Abandon all varieties of dharma and simply surrender unto me. I shall free you from all sins; do not grieve."),
 ("bg-9-22","Bhagavad Gita 9.22","अनन्याश्चिन्तयन्तो मां ये जनाः पर्युपासते।\nतेषां नित्याभियुक्तानां योगक्षेमं वहाम्यहम्॥","To those who worship me with undivided devotion, ever united with me, I carry what they lack and preserve what they have."),
 ("bg-9-26","Bhagavad Gita 9.26","पत्रं पुष्पं फलं तोयं यो मे भक्त्या प्रयच्छति।\nतदहं भक्त्युपहृतमश्नामि प्रयतात्मनः॥","Whoever offers me with devotion a leaf, a flower, a fruit or water, that offering of love from a pure heart I accept."),
 ("bg-6-5","Bhagavad Gita 6.5","उद्धरेदात्मनात्मानं नात्मानमवसादयेत्।\nआत्मैव ह्यात्मनो बन्धुरात्मैव रिपुरात्मनः॥","Lift yourself by your own self; do not degrade yourself. The mind alone is the friend of the self, and the mind alone is its enemy."),
 ("bg-2-14","Bhagavad Gita 2.14","मात्रास्पर्शास्तु कौन्तेय शीतोष्णसुखदुःखदाः।\nआगमापायिनोऽनित्यास्तांस्तितिक्षस्व भारत॥","Contacts of the senses with their objects bring cold and heat, pleasure and pain. They come and go and are impermanent; endure them bravely, O Bharata."),
 ("bg-3-21","Bhagavad Gita 3.21","यद्यदाचरति श्रेष्ठस्तत्तदेवेतरो जनः।\nस यत्प्रमाणं कुरुते लोकस्तदनुवर्तते॥","Whatever a great person does, others follow. Whatever standard they set, the world pursues."),
 ("bg-6-35","Bhagavad Gita 6.35","असंशयं महाबाहो मनो दुर्निग्रहं चलम्।\nअभ्यासेन तु कौन्तेय वैराग्येण च गृह्यते॥","Undoubtedly the mind is restless and hard to control, O mighty-armed one. But it can be restrained by practice and detachment."),
 ("bg-12-13","Bhagavad Gita 12.13","अद्वेष्टा सर्वभूतानां मैत्रः करुण एव च।\nनिर्ममो निरहङ्कारः समदुःखसुखः क्षमी॥","One who bears no ill will to any being, who is friendly and compassionate, free from possessiveness and ego, equal in pain and pleasure, and forgiving, is dear to me."),
 ("bg-2-48","Bhagavad Gita 2.48","योगस्थः कुरु कर्माणि सङ्गं त्यक्त्वा धनञ्जय।\nसिद्ध्यसिद्ध्योः समो भूत्वा समत्वं योग उच्यते॥","Established in yoga, perform your duties, abandoning attachment and remaining even-minded in success and failure. Such equanimity is called yoga."),
 ("bg-18-78","Bhagavad Gita 18.78","यत्र योगेश्वरः कृष्णो यत्र पार्थो धनुर्धरः।\nतत्र श्रीर्विजयो भूतिर्ध्रुवा नीतिर्मतिर्मम॥","Wherever there is Krishna, the lord of yoga, and Arjuna, the archer, there will surely be fortune, victory, prosperity and righteousness."),
]
json.dump([dict(id=i, source=s, sanskrit=sa, translation=t) for i,s,sa,t in verses], open(f"{OUT}/verses.json","w"), ensure_ascii=False, indent=1)

mantras = [
 ("radhe-radhe","Radhe Radhe","राधे राधे","krishna",108),
 ("ram","Ram","राम","rama",108),
 ("om-namah-shivaya","Om Namah Shivaya","ॐ नमः शिवाय","shiva",108),
 ("hare-krishna","Hare Krishna Mahamantra","हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे। हरे राम हरे राम राम राम हरे हरे॥","krishna",108),
 ("jai-shri-ram","Jai Shri Ram","जय श्री राम","rama",108),
 ("om-gan-ganapataye","Om Gan Ganapataye Namah","ॐ गं गणपतये नमः","ganesha",108),
 ("om-namo-bhagavate","Om Namo Bhagavate Vasudevaya","ॐ नमो भगवते वासुदेवाय","vishnu",108),
 ("om-hanumate","Om Hanumate Namah","ॐ हनुमते नमः","hanuman",108),
 ("om-dum-durgayai","Om Dum Durgayai Namah","ॐ दुं दुर्गायै नमः","durga",108),
 ("om-shreem-lakshmi","Om Shreem Mahalakshmyai Namah","ॐ श्रीं महालक्ष्म्यै नमः","lakshmi",108),
 ("om-aim-saraswati","Om Aim Saraswatyai Namah","ॐ ऐं सरस्वत्यै नमः","saraswati",108),
 ("om-sham-shani","Om Sham Shanaishcharaya Namah","ॐ शं शनैश्चराय नमः","shani",108),
 ("om-suryaya","Om Ghrini Suryaya Namah","ॐ घृणि सूर्याय नमः","surya",108),
 ("gayatri","Gayatri Mantra","ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्","surya",108),
 ("mahamrityunjaya","Mahamrityunjaya","ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्। उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात्॥","shiva",108),
 ("om","Om (Pranava)","ॐ","shiva",108),
 ("sita-ram","Sita Ram","सीता राम","rama",108),
]
json.dump([dict(id=i, text=t, textHi=th, deityId=d, defaultTarget=n, order=k) for k,(i,t,th,d,n) in enumerate(mantras)], open(f"{OUT}/jaap_mantras.json","w"), ensure_ascii=False, indent=1)
print(len(P), len(verses), len(mantras))
