"""Adds regional and other-tradition festivals to assets/data/festivals.json.

Dates for 2027 were computed with the app's own AstroCalculator (tool/festival_dates.dart,
Delhi sunrise) from each festival's tithi / nakshatra / solar-month rule, and are
flagged tentative where regional panchangs commonly differ by a day.
Run from the app folder: python3 tool/gen_festivals.py (idempotent).
"""
import json, os

ROOT = os.path.join(os.path.dirname(__file__), "..")
PATH = os.path.join(ROOT, "assets", "data", "festivals.json")

# Tradition/regions for the original pan-Indian entries.
BASE_META = {
    "chhath-2027": ("hindu", ["bihar", "up"]),
    "rath-yatra-2027": ("hindu", ["odisha"]),
    "karwa-chauth-2027": ("hindu", ["punjab", "haryana", "rajasthan", "up"]),
    "buddha-purnima-2027": ("buddhist", []),
}

def f(id, date, name, nameHi, desc, rituals, deities=(), tradition="hindu", regions=(), names=None, tentative=True):
    return {"id": id, "name": name, "nameHi": nameHi, "date": date, "deityIds": list(deities),
            "isTentative": tentative, "description": desc, "rituals": list(rituals),
            "tradition": tradition, "regions": list(regions), "names": names or {}}

NEW = [
 f("lohri-2027","2027-01-14","Lohri","लोहड़ी","Punjab's winter bonfire festival on the eve of Maghi, thanking Agni and the Sun for the rabi harvest.",
   ["Light the Lohri bonfire at dusk","Offer til, gur, rewri and popcorn to the fire","Sing 'Sunder mundriye' with family"],
   regions=["punjab","haryana"], names={"pa":"ਲੋਹੜੀ","hi":"लोहड़ी"}),
 f("uttarayan-2027","2027-01-14","Uttarayan","उत्तरायण","Gujarat's kite festival marking the Sun's northward journey; a day of daan and til-gur sweets.",
   ["Surya arghya at sunrise","Daan of til, grain and clothes","Fly kites with family"],
   ["surya"], regions=["gujarat","rajasthan"], names={"gu":"ઉત્તરાયણ"}),
 f("pongal-2027","2027-01-15","Thai Pongal","पोंगल","Tamil harvest thanksgiving on the first day of Thai: new rice is boiled in milk until it overflows, an omen of abundance.",
   ["Boil sakkarai pongal in a new pot facing the Sun","Draw kolam at the doorstep","Offer sugarcane and turmeric to Surya"],
   ["surya"], regions=["tamil_nadu"], names={"ta":"தைப் பொங்கல்","te":"పొంగల్","kn":"ಪೊಂಗಲ್","ml":"പൊങ്കൽ"}),
 f("magh-bihu-2027","2027-01-15","Magh Bihu","माघ बिहू","Assam's harvest feast (Bhogali Bihu): the Meji bonfire is lit at dawn after a night of community feasting.",
   ["Light the Meji at dawn","Offer pitha and laru to Agni","Share the community feast"], regions=["assam"], names={"bn":"মাঘ বিহু"}),
 f("guru-gobind-singh-jayanti-2027","2027-01-15","Prakash Purab of Guru Gobind Singh Ji","गुरु गोबिंद सिंह जयंती",
   "Birth anniversary of the tenth Guru, founder of the Khalsa (Poh Sudi 7). Gurdwaras hold Akhand Path, kirtan and langar.",
   ["Join the Nagar Kirtan","Listen to or read Jaap Sahib","Serve in langar"],
   ["guru_gobind_singh","waheguru"], tradition="sikh", regions=["punjab"], names={"pa":"ਪ੍ਰਕਾਸ਼ ਪੁਰਬ ਗੁਰੂ ਗੋਬਿੰਦ ਸਿੰਘ ਜੀ"}),
 f("thaipusam-2027","2027-01-23","Thaipusam","थैपूसम","Murugan's festival on Pushya nakshatra in Thai, when he received the Vel from Parvati. Devotees carry kavadi to his shrines.",
   ["Carry kavadi or a milk pot","Chant 'Vel Vel Muruga'","Visit a Murugan temple"],
   ["kartikeya"], regions=["tamil_nadu","kerala"], names={"ta":"தைப்பூசம்","ml":"തൈപ്പൂയം"}),
 f("hola-mohalla-2027","2027-03-23","Hola Mohalla","होला मोहल्ला","The Sikh festival begun by Guru Gobind Singh at Anandpur Sahib the day after Holi, with martial displays, kirtan and langar.",
   ["Visit Takht Sri Kesgarh Sahib or a gurdwara","Listen to Gurbani kirtan","Serve langar"],
   ["guru_gobind_singh","waheguru"], tradition="sikh", regions=["punjab"], names={"pa":"ਹੋਲਾ ਮਹੱਲਾ"}),
 f("gudi-padwa-2027","2027-04-07","Gudi Padwa / Ugadi","गुढी पाडवा / उगादि","Hindu new year on Chaitra Shukla Pratipada. Maharashtra raises the Gudi; Karnataka, Andhra and Telangana share bevu-bella (neem and jaggery).",
   ["Raise the Gudi at the doorstep (Maharashtra)","Eat neem-jaggery pachadi for life's sweet and bitter","Hear the Panchanga Shravanam"],
   ["brahma","vishnu"], regions=["maharashtra","karnataka","andhra"], names={"mr":"गुढीपाडवा","kn":"ಯುಗಾದಿ","te":"ఉగాది"}),
 f("cheti-chand-2027","2027-04-08","Cheti Chand","चेटी चंड","Sindhi new year and the appearance day of Jhulelal, guardian of the Sindhu, on Chaitra Shukla Dwitiya.",
   ["Offer the Bahrano to water","Sing Jhulelal's 'Ayo lal, jhulelal'","Share tahiri and sai bhaji"],
   ["jhulelal"], regions=["sindhi","gujarat","rajasthan"]),
 f("gangaur-2027","2027-04-09","Gangaur","गणगौर","Rajasthan's festival of Gauri, worshipped for eighteen days after Holi by women for marital happiness, ending on Chaitra Shukla Tritiya.",
   ["Worship clay idols of Gauri and Isar","Carry Gauri in procession to a lake","Sing Gangaur geet"],
   ["parvati","shiva"], regions=["rajasthan","gujarat"]),
 f("baisakhi-2027","2027-04-14","Baisakhi","बैसाखी","Harvest festival and the founding day of the Khalsa (1699) at Anandpur Sahib, on Mesha Sankranti.",
   ["Visit the gurdwara for Amrit vela kirtan","Join the Nagar Kirtan","Share langar"],
   ["waheguru","guru_gobind_singh"], tradition="sikh", regions=["punjab","haryana"], names={"pa":"ਵਿਸਾਖੀ"}),
 f("vishu-2027","2027-04-14","Vishu","विशु","Kerala's new year on Mesha Sankranti. The family wakes to the Vishukkani, an auspicious sight of Krishna, gold, grain and konna flowers.",
   ["Arrange the Vishukkani the night before","Give Vishu kaineettam to children","Visit Guruvayur or a Krishna temple"],
   ["krishna","guruvayurappan"], regions=["kerala"], names={"ml":"വിഷു"}),
 f("puthandu-2027","2027-04-14","Puthandu","पुथांडु","Tamil new year, the first day of Chithirai: homes are decorated with kolam and mango leaves and the year's panchangam is read.",
   ["Draw a kolam and hang mango leaves","Cook maanga pachadi","Visit the temple and read the panchangam"],
   regions=["tamil_nadu"], names={"ta":"புத்தாண்டு"}),
 f("bohag-bihu-2027","2027-04-14","Bohag Bihu","बोहाग बिहू","Assamese new year (Rongali Bihu), welcoming spring with bihu dance, husori songs and blessings from elders.",
   ["Bathe the cattle on Goru Bihu","Gift a gamosa to elders","Join husori singing"], regions=["assam"], names={"bn":"বহাগ বিহু"}),
 f("pohela-boishakh-2027","2027-04-15","Pohela Boishakh","पोहेला बोइशाख","Bengali new year. Traders open a new haal khata after puja to Lakshmi and Ganesha.",
   ["Puja to Lakshmi and Ganesha","Open the new haal khata","Visit Kalighat or Dakshineswar"],
   ["lakshmi","ganesha"], regions=["bengal"], names={"bn":"পয়লা বৈশাখ"}),
 f("mahavir-jayanti-2027","2027-04-19","Mahavir Jayanti","महावीर जयंती","Birth of Bhagwan Mahavir, the 24th Tirthankara, on Chaitra Shukla Trayodashi. Jain temples hold abhishek and processions.",
   ["Abhishek of the Mahavir pratima","Chant the Navkar Mantra","Give abhaydaan and food to the needy"],
   ["mahavir"], tradition="jain"),
 f("ashadhi-ekadashi-2027","2027-07-14","Ashadhi Ekadashi","आषाढ़ी एकादशी","Devshayani Ekadashi, when the Pandharpur Wari of lakhs of varkaris reaches Vitthal; Vishnu begins his four-month yoga nidra.",
   ["Ekadashi vrat","Sing abhangs of Tukaram and Dnyaneshwar","Chant 'Vitthal Vitthal Jai Hari Vitthal'"],
   ["vitthal","vishnu"], regions=["maharashtra","karnataka"], names={"mr":"आषाढी एकादशी"}),
 f("paryushan-2027","2027-08-29","Paryushan begins","पर्युषण पर्व","The eight days of Jain self-reflection, fasting and forgiveness (Shvetambar), ending with Samvatsari and 'Micchami Dukkadam'.",
   ["Pratikraman each evening","Fast or eat simply","Ask forgiveness: Micchami Dukkadam"],
   ["mahavir"], tradition="jain"),
 f("das-lakshana-2027","2027-09-05","Das Lakshana Parva","दसलक्षण पर्व","The Digambar ten days of the ten virtues, from Bhadrapada Shukla Panchami to Anant Chaturdashi.",
   ["Reflect on one virtue each day","Swadhyay of the Tattvartha Sutra","Kshamavani on the final day"],
   ["mahavir"], tradition="jain"),
 f("onam-2027","2027-09-12","Thiruvonam (Onam)","ओणम","Kerala's harvest festival welcoming King Mahabali and honouring Vamana, on Thiruvonam nakshatra in Chingam.",
   ["Lay the pookalam","Share the Onam sadya","Visit Thrikkakara Vamana temple"],
   ["vishnu"], regions=["kerala"], names={"ml":"തിരുവോണം"}),
 f("durga-puja-2027","2027-10-06","Durga Puja (Maha Saptami)","दुर्गा पूजा","Bengal's great festival of the Mother, from Saptami to Vijaya Dashami, with pandal darshan, pushpanjali and sandhi puja.",
   ["Offer pushpanjali on Ashtami morning","Attend the Sandhi puja","Sindoor khela on Dashami"],
   ["durga"], regions=["bengal","assam","odisha","bihar"], names={"bn":"দুর্গাপূজা","or":"ଦୁର୍ଗା ପୂଜା"}),
 f("bandi-chhor-divas-2027","2027-10-29","Bandi Chhor Divas","बंदी छोड़ दिवस","Sikhs light the Harmandir Sahib to mark Guru Hargobind Sahib's release from Gwalior fort with 52 princes, on Diwali.",
   ["Light deeve at home and gurdwara","Listen to Gurbani kirtan","Share langar and sweets"],
   ["waheguru"], tradition="sikh", regions=["punjab"], names={"pa":"ਬੰਦੀ ਛੋੜ ਦਿਵਸ"}, tentative=False),
 f("kali-puja-2027","2027-10-29","Kali Puja","काली पूजा","On Diwali's new-moon night Bengal, Assam and Odisha worship Ma Kali through the night.",
   ["Night-long Kali puja","Offer red hibiscus and 108 diyas","Chant the Kali mantra"],
   ["kali"], regions=["bengal","assam","odisha"], names={"bn":"কালীপূজা"}),
 f("gurpurab-2027","2027-11-14","Guru Nanak Gurpurab","गुरु नानक जयंती","Prakash Purab of Guru Nanak Dev Ji on Kartik Purnima, with Prabhat Pheris, Akhand Path and langar.",
   ["Join the Prabhat Pheri","Recite or listen to Japji Sahib","Serve in langar"],
   ["guru_nanak","waheguru"], tradition="sikh", regions=["punjab"], names={"pa":"ਗੁਰਪੁਰਬ"}),
 f("gita-jayanti-2027","2027-12-09","Gita Jayanti","गीता जयंती","Marks the day Shri Krishna spoke the Bhagavad Gita to Arjuna (Margashirsha Shukla Ekadashi).",
   ["Read or recite the Bhagavad Gita","Ekadashi vrat","Offer tulsi to Krishna"], ["krishna"]),
 f("karthigai-deepam-2027","2027-12-12","Karthigai Deepam","कार्तिगई दीपम","Lamps are lit in every Tamil home on Krittika nakshatra in Karthigai, and the Maha Deepam blazes on Arunachala.",
   ["Light rows of agal vilakku at dusk","Offer pori urundai","Circle Arunachala in mind or in person"],
   ["shiva","kartikeya"], regions=["tamil_nadu","kerala"], names={"ta":"கார்த்திகை தீபம்"}),
]

data = json.load(open(PATH, encoding="utf-8"))
new_ids = {x["id"] for x in NEW}
data = [d for d in data if d["id"] not in new_ids]
for d in data:
    t, r = BASE_META.get(d["id"], (d.get("tradition", "hindu"), d.get("regions", [])))
    d["tradition"], d["regions"] = t, r
    d.setdefault("names", {})
data += NEW
data.sort(key=lambda d: d["date"])
json.dump(data, open(PATH, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("festivals:", len(data))
