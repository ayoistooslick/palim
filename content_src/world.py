"""PALIM world layer.

The syllabus is the territory. This file is the map on top of it: the five
districts, the people who live there, what they sound like, and the things a
rider can pick up along the way.

Everything here is data. tools/build_content.py merges it into the subject
packs and writes data/world.json, so the game reads it like any other content.
"""

CITY = {
    "name": "\u00ccS\u1ecc\u0300KAN",
    "subtitle": "The Nightline",
    "tagline": "nothing learned disappears",
    "premise": (
        "One river city, five wards, one night bus. The \u1ecc\u0300p\u1e63\u0301 river comes down "
        "from the ridge, splits around the old town and empties into \u1e32g\u00e0n Creek. "
        "Every ward on that water has a problem that only somebody who understands the work can fix."
    ),
    "hub": "\u00ccs\u1ecdkan Motor Park",
    "hub_blurb": (
        "The park sits under the Brass Clock at the foot of Customs Steps. Conductors call "
        "destinations that are technically true and practically a negotiation, the board with "
        "tonight\u2019s runs is always half-written, and the Nightline waits for nobody except "
        "the one rider it is waiting for."
    ),
    "lore": (
        "\u00ccs\u1ecdkan was built on trade and rebuilt on water. The old town kept the ledger, "
        "the mainland kept the presses, the ridge kept the current, the creek kept the fish and "
        "the east bank kept the works. One river ties all five, and one bad night can travel "
        "downstream faster than any bus."
    ),
    "water": "\u1ecc\u0300p\u1e63\u0301 River \u2192 \u1e32g\u00e0n Creek \u2192 the lagoon",
}

PLAYER = {
    "id": "player",
    "name": "Rider",
    "role": "final-year, night shift",
    "blurb": "You ride for the Nightline. You carry parcels, messages and, lately, other people's problems.",
    "accent": "lime",
    "fit": "jacket",
}

# x/y are normalised positions on the route map.
DISTRICTS = [
    {
        "id": "mathematics",
        "name": "\u1eccj\u00e0-\u00ccl\u00e9",
        "short": "\u1eccj\u00e0-\u00ccl\u00e9",
        "codename": "THE LEDGER YARD",
        "x": 0.24,
        "y": 0.50,
        "accent": "lime",
        "art": "market",
        "mentor": "mama_zainab",
        "crew": "tunde",
        "blurb": (
            "The old town, wrapped around the covered market and the Brass Clock. Every stall "
            "settles on tallies, every union keeps a book, and the Customs Steps remember when "
            "the whole river paid tax at the bottom of them."
        ),
        "stakes": "If the ledger is wrong tonight, half the market goes home with somebody else\u2019s money.",
        "item": "brass tally",
        "landmarks": ["the Brass Clock", "Customs Steps", "the covered market", "the tally shed"],
        "conflict": (
            "The stall-toll ledger was water-damaged in the last flood. Two unions now read the "
            "same smudged page and arrive at different totals."
        ),
        "link": "Downriver of \u00ccn\u00e0 Ridge, upstream of \u1e32g\u00e0n Creek. The Nightline\u2019s first stop.",
        "sound": "tally sticks, generator hum, a hawker counting in twos",
    },
    {
        "id": "english",
        "name": "\u00ccw\u00e9 Lane",
        "short": "\u00ccw\u00e9 Lane",
        "codename": "THE PRESS CLUB",
        "x": 0.52,
        "y": 0.20,
        "accent": "mango",
        "art": "hall",
        "mentor": "mr_adeyemi",
        "crew": "amaka",
        "blurb": (
            "Printers, proof-readers and one radio station on the same narrow street. The Daily "
            "Compass still sets type by hand; Radio \u1ecc\u0300p\u1e63\u0301 91.1 fills the gap "
            "between the presses and the roundabout where anybody can take the microphone."
        ),
        "stakes": "A notice is being printed tonight that will put forty families out by morning, and the wording is doing the evicting.",
        "item": "mic tape",
        "landmarks": ["the Daily Compass press", "Radio \u1ecc\u0300p\u1e63\u0301 91.1", "Speaker\u2019s Corner", "the proof room"],
        "conflict": (
            "A land notice uses one quiet clause to turn a repairs order into an eviction. "
            "Whoever reads it carefully can stop the presses; whoever reads it fast will print it."
        ),
        "link": "North mainland, uphill from the market. The presses are the only thing in the city that runs on words instead of current.",
        "sound": "press rollers, a needle dropping, somebody testing a microphone",
    },
    {
        "id": "physics",
        "name": "\u00ccn\u00e0 Ridge",
        "short": "\u00ccn\u00e0 Ridge",
        "codename": "THE GRID",
        "x": 0.82,
        "y": 0.32,
        "accent": "sky",
        "art": "ridge",
        "mentor": "engr_ada",
        "crew": "chidi",
        "blurb": (
            "High ground above the river: the transmission mast, the old rail workshop and the "
            "funicular that groans up the face of the ridge. From here you can see every ward "
            "that will go dark if the grid does."
        ),
        "stakes": "The ridge carries the city\u2019s current and its warnings. Lose both and the creek floods with no alarm.",
        "item": "copper wire",
        "landmarks": ["the transmission mast", "the rail workshop", "the funicular", "substation 4"],
        "conflict": (
            "Cable is disappearing from the ridge at night. Every theft shifts the load onto "
            "older lines, and the wards downstream take the brownout."
        ),
        "link": "North-east high ground. The \u1ecc\u0300p\u1e63\u0301 rises here, so every reading on the ridge reaches the creek as water.",
        "sound": "transformer hum, rain on corrugated iron, a funicular cable tightening",
    },
    {
        "id": "biology",
        "name": "\u1e32g\u00e0n Creek",
        "short": "\u1e32g\u00e0n Creek",
        "codename": "THE CREEK CLINIC",
        "x": 0.66,
        "y": 0.76,
        "accent": "mint",
        "art": "farm",
        "mentor": "dr_ify",
        "crew": "nneka",
        "blurb": (
            "Stilt houses, a mangrove boardwalk and floating farm plots where the river slows "
            "into the lagoon. The creek clinic treats people in the morning and whatever the "
            "water is doing in the afternoon."
        ),
        "stakes": "The fish are dying upstream of the drinking point, and nobody has told the fishermen why.",
        "item": "seed packet",
        "landmarks": ["the boardwalk", "the floating plots", "the creek clinic", "the fish-smoking sheds"],
        "conflict": (
            "A kill upstream has emptied the nets for three days. The clinic has cases and no "
            "cause; the works upstream has a discharge pipe and no comment."
        ),
        "link": "The delta. Everything the ridge and the works put into the \u1ecc\u0300p\u1e63\u0301 arrives here first.",
        "sound": "mangrove roots knocking, a boat paddle, the clinic generator",
    },
    {
        "id": "chemistry",
        "name": "S\u00e1b\u00e0 Works",
        "short": "S\u00e1b\u00e0 Works",
        "codename": "THE WORKS",
        "x": 0.28,
        "y": 0.72,
        "accent": "violet",
        "art": "dye",
        "mentor": "baba_sule",
        "crew": "sadiq",
        "blurb": (
            "Indigo vats, a water-treatment plant and a soap floor on the east bank, all sharing "
            "one intake pipe and one outfall. The dyers say the river remembers what you put in it; "
            "the plant manager says the river is not on the payroll."
        ),
        "stakes": "One wrong measure at the outfall and the creek drinks it before morning.",
        "item": "dye sample",
        "landmarks": ["the indigo vats", "the water works", "the soap floor", "the outfall"],
        "conflict": (
            "The outfall is running the wrong colour and the plant insists the intake is clean. "
            "Both can be true if somebody upstream is dosing the river."
        ),
        "link": "East bank, downriver of the market and upriver of the creek. The works sits exactly where the city\u2019s waste becomes somebody else\u2019s water.",
        "sound": "steam, a pump changing note, cloth slapped against a slab",
    },
]


CHARACTERS = {
    "mama_zainab": {
        "name": "Mama Zainab",
        "short": "Zainab",
        "role": "ledger keeper, \u1eccj\u00e0-\u00ccl\u00e9",
        "district": "mathematics",
        "portrait": {"skin": "deep", "hair": "gele", "outfit": "wrapper", "accent": "lime", "expression": "steady"},
        "voice": (
            "Terse, unhurried, arithmetic in the sentence. She answers with a number or a question, "
            "never a speech. Her proverbs are about weights, change and debt. She does not raise her "
            "voice; she lowers it, and the market leans in."
        ),
        "lines": {
            "open": [
                "Sit. The board is blank and the market is not.",
                "You came. Good. Sit where I can see your hand.",
                "Twenty-one years I counted this yard. Tonight it counted back wrong.",
                "Leave the bag. In here we weigh first and argue after.",
                "Come closer. What I am about to show you fits in one palm.",
            ],
            "brief": [
                "Bring me a number with a base and I will show you who is stealing.",
                "A trader who cannot show the working is only guessing with confidence.",
                "Two answers, one page, same ink. Find the step one of them skipped.",
                "Do not rush. The answer will still be there when your hand stops shaking.",
                "If the total is right, the parts must agree. Make them agree.",
            ],
            "close": [
                "Good. Write it where the next person can check it without trusting you.",
                "The board agrees with itself now. That is all I asked for.",
                "You did not just get the answer. You can defend it. Different thing.",
                "Keep the tally. A number you can prove outlives the person who shouted it.",
                "Go and eat. Even a ledger keeper knows when counting is finished.",
            ],
        },
    },
    "mr_adeyemi": {
        "name": "Mr Adeyemi",
        "short": "Adeyemi",
        "role": "night editor, \u00ccw\u00e9 Lane",
        "district": "english",
        "portrait": {"skin": "brown", "hair": "cap", "outfit": "blazer", "accent": "mango", "expression": "amused"},
        "voice": (
            "Theatrical and exact. He builds sentences like arguments and pauses where the "
            "punctuation goes. He uses one deliberate Pidgin line when he wants the room to sit "
            "up, and never as decoration. He corrects meaning before grammar."
        ),
        "lines": {
            "open": [
                "Come in. The press is running and the front page is still a rumour.",
                "You are late, which is useful: the first edition is always the honest one.",
                "Read this notice aloud. No \u2014 exactly as written. That is the test.",
                "Sit. Tonight the comma is the most dangerous object on this street.",
                "The microphone is live. That is not a warning, it is an invitation.",
            ],
            "brief": [
                "Say it plainly first. Style can sit down after the meaning has arrived.",
                "A word is only wrong when it is doing the wrong job in that sentence.",
                "Read for what the writer wants you to assume, not for what they wrote.",
                "If the person at the back cannot follow you, you have not finished thinking.",
                "The clause is small. The clause is also the eviction. Read the clause.",
            ],
            "close": [
                "Now the sentence belongs to the reader, not to your nerves.",
                "That is the work. The applause is a different department.",
                "Keep the line. Use it the next time somebody tries to talk over you.",
                "You found the word, and you found the reason it was hiding.",
                "Hold the front page. Then hold your pen steady and rewrite it better.",
            ],
        },
    },
    "engr_ada": {
        "name": "Engr. Ada",
        "short": "Ada",
        "role": "grid engineer, \u00ccn\u00e0 Ridge",
        "district": "physics",
        "portrait": {"skin": "deep", "hair": "braids", "outfit": "overalls", "accent": "sky", "expression": "focused"},
        "voice": (
            "Clipped and technical. She states readings, not feelings, and drops the subject of a "
            "sentence when it is obvious. Dry humour arrives without a change of tone. She says "
            "\u2018we\u2019 only when she means the equipment and herself."
        ),
        "lines": {
            "open": [
                "Gloves. The mast has been up since morning and it is still angry.",
                "Reading first. Opinion after.",
                "You are four minutes late. The fault arrived on time.",
                "Stand there. If that needle moves, do not touch anything.",
                "Substation four is holding. That is the sentence I want to keep saying.",
            ],
            "brief": [
                "Measure it twice. One reading is a rumour.",
                "If the number is impossible, check the instrument before the physics.",
                "Current takes the path of least resistance. So do people. Know which you have.",
                "The valley will tell us if we are wrong. It is not shy about it.",
                "Work it in order. Skipping a step is how you blow a fuse and a night.",
            ],
            "close": [
                "Reading holds. Transmit.",
                "Good. Label it so the next engineer does not have to guess.",
                "Fault cleared. Log the time and the weather.",
                "You kept your head. That is most of the job and none of the credit.",
                "Power is back. Do not celebrate on the mast.",
            ],
        },
    },
    "dr_ify": {
        "name": "Dr Ify",
        "short": "Ify",
        "role": "creek clinic and creek ecology, \u1e32g\u00e0n Creek",
        "district": "biology",
        "portrait": {"skin": "brown", "hair": "locs", "outfit": "labcoat", "accent": "mint", "expression": "warm"},
        "voice": (
            "Warm, quick and inquisitive. She answers a question with a better question and "
            "notices small details out loud. Igbo-English cadence, no lecturing: she explains with "
            "whatever is already in the room. She teases gently when you guess."
        ),
        "lines": {
            "open": [
                "Come and see. Don't touch yet.",
                "The leaf was fine on Tuesday. On Wednesday it had an opinion.",
                "Put the bag down. The water has been waiting longer than you.",
                "Look at this one, then the one beside it. What changed?",
                "Nneka said you were careful. I am checking for myself.",
            ],
            "brief": [
                "A symptom is not a diagnosis. It is a question wearing a costume.",
                "Check the roots before you blame the leaves.",
                "Living things respond. Find what they are responding to.",
                "One sample proves nothing. Two start an argument. Three start science.",
                "Write what you see, not what you expected to see.",
            ],
            "close": [
                "There. Now the row has a chance.",
                "You looked properly. Most people only glance and then have a theory.",
                "Keep the notebook. In two weeks it will be worth more than your memory.",
                "The fish did the work. You stopped interrupting it long enough to notice.",
                "Wash your hands, then tell Nneka before she tells you.",
            ],
        },
    },
    "baba_sule": {
        "name": "Baba Sule",
        "short": "Sule",
        "role": "master dyer, S\u00e1b\u00e0 Works",
        "district": "chemistry",
        "portrait": {"skin": "deep", "hair": "grey", "outfit": "agbada", "accent": "violet", "expression": "knowing"},
        "voice": (
            "Unhurried and proverbial, always through cloth, water or hands. Light Yoruba-English "
            "cadence with occasional Pidgin. He lets a silence teach. He never argues with the vat; "
            "he asks it questions."
        ),
        "lines": {
            "open": [
                "Cloth no dey lie. Na the hand wey dye am dey talk.",
                "Come. The vat has been breathing since dawn.",
                "You see this colour? It did not arrive by prayer.",
                "Sit small. A vat will not hurry because you are standing.",
                "Two things went in. Something else came out. That is the whole matter.",
            ],
            "brief": [
                "Measure before you pour. Regret is not an ingredient.",
                "Water remembers what you put in it. So does cloth, and so does the creek.",
                "If the colour is wrong, ask what changed, not who to blame.",
                "A reaction has a temper. Heat it too fast and it will answer you.",
                "The recipe is old. The river is not the same river. Check both.",
            ],
            "close": [
                "The cloth has accepted it. Hang it where the wind can see.",
                "Good. Now write the measure in the book, not in your head.",
                "You listened to the vat. It rewarded you.",
                "That colour will still be here when your children ask how.",
                "Wash your hands. Then we eat, and then we talk about the pipe.",
            ],
        },
    },
    "tunde": {
        "name": "Tunde",
        "short": "Tunde",
        "role": "conductor, Nightline \u1eccj\u00e0-\u00ccl\u00e9 loop",
        "district": "mathematics",
        "portrait": {"skin": "brown", "hair": "fade", "outfit": "vest", "accent": "lime", "expression": "grin"},
        "voice": (
            "Loud, fast, funny, allergic to silence. He turns every number into a fare and every "
            "delay into a story. Calls the player \u2018Chairman\u2019 when impressed and by name "
            "when serious. He exaggerates first and does the maths quietly after."
        ),
        "lines": {
            "open": [
                "Chairman! You reach. I was about to start counting without you.",
                "See this crowd? Every single person owes me a fare and none of them agree.",
                "No be so? We solve this one, we chop tonight.",
                "Relax. If the answer no show, we go trek. Simple.",
                "I don tell them say you dey come. Make me no look like liar.",
            ],
            "brief": [
                "Six passengers, three stops, one fare list wey nobody agree on. Your turn.",
                "If the change is wrong by two naira, forty people will hear about it.",
                "Count am two times. The first time na excitement, the second na money.",
                "Boss, I no sabi book like that, but I sabi when person dey guess.",
                "You take the figures, I take the shouting. We both work.",
            ],
            "close": [
                "Ah! You too sabi. Give me the pen before I forget the sweet part.",
                "Chairman, if WAEC see this one, dem go ask you question.",
                "We move. Next stop na food, and this time I dey pay.",
                "You see? Pressure no kill person, but e dey charge extra.",
                "Okay, okay. I admit it. You were right and I was loud.",
            ],
        },
    },
    "amaka": {
        "name": "Amaka",
        "short": "Amaka",
        "role": "radio intern, Radio \u1ecc\u0300p\u1e63\u0301 91.1",
        "district": "english",
        "portrait": {"skin": "deep", "hair": "braids_up", "outfit": "hoodie", "accent": "mango", "expression": "bright"},
        "voice": (
            "Broadcast-clean English that slides into Pidgin when she is excited or annoyed, then "
            "catches itself and laughs. Precise about meaning, impatient with showing off. She "
            "corrects grammar instinctively and apologises for it."
        ),
        "lines": {
            "open": [
                "Okay. Quick one. The mic is live and the street is already murmuring.",
                "I read your line twice. The second time it sounded like somebody else wrote it.",
                "You're on in five. Please don't say 'basically'.",
                "This is the part where everybody suddenly remembers they have a voice.",
                "I'm not nervous. I'm just aware of the microphone in a very calm way.",
            ],
            "brief": [
                "Say it so a trader and a judge can both follow you. That's the whole brief.",
                "If you have to explain the joke, the joke is now a lecture.",
                "That notice has two meanings. Pick the one the writer is hiding.",
                "We have forty seconds of air. Give me the sentence that survives a rewind.",
                "No, don't 'elevate' it. Elevate means you left the meaning downstairs.",
            ],
            "close": [
                "That landed. I'm not even going to pretend I expected it to land that well.",
                "See? Plain words. Nobody had to decode you.",
                "Okay, that was steeze. Controlled steeze, not the loud kind.",
                "I'm stealing that line for the notice board. You'll get credit, probably.",
                "We should go before Adeyemi starts a second debate about the first one.",
            ],
        },
    },
    "chidi": {
        "name": "Chidi",
        "short": "Chidi",
        "role": "workshop apprentice, \u00ccn\u00e0 Ridge",
        "district": "physics",
        "portrait": {"skin": "brown", "hair": "cap_back", "outfit": "overalls", "accent": "sky", "expression": "grin"},
        "voice": (
            "Playful and practical. He narrates what his hands are doing, jokes about power cuts, "
            "and knows the generator by sound. Light Pidgin, one sentence at a time, never stacked "
            "for effect."
        ),
        "lines": {
            "open": [
                "Up NEPA! ...Okay, NEPA has left. We're on generator.",
                "I heard the mast hum from the road. That's either good or very bad.",
                "Mind the cable. It bites when it's tired.",
                "If the light flickers, don't scream. Screaming doesn't stabilise voltage.",
                "Engine sounds healthy. The reading is the one with the attitude.",
            ],
            "brief": [
                "I've set the meter. You read, I write. If I write first I start guessing.",
                "The cable thief knows the route better than the map. So use the map.",
                "Every joint we loosen adds resistance. Resistance adds heat. Heat adds fire.",
                "Small current, big story. That's the ridge for you.",
                "Ada will ask for the number, not the excuse. Give her a number.",
            ],
            "close": [
                "We dey live! Signal strong, generator happy, Chidi happy.",
                "You fixed it? Sharp sharp. I was already planning my escape route.",
                "Log it before Ada asks. She will ask.",
                "Next time, I'm holding the torch and you're doing the climbing.",
                "Okay. I owe you a cold drink. Room temperature, but still.",
            ],
        },
    },
    "nneka": {
        "name": "Nneka",
        "short": "Nneka",
        "role": "creek farm student, \u1e32g\u00e0n Creek",
        "district": "biology",
        "portrait": {"skin": "deep", "hair": "afro", "outfit": "farm", "accent": "mint", "expression": "amused"},
        "voice": (
            "Teasing, competitive, unimpressed by drama. She turns everything into a small bet and "
            "keeps score out loud. Pidgin arrives naturally, usually when she thinks you are "
            "overthinking. She is the first to admit when the water proves her wrong."
        ),
        "lines": {
            "open": [
                "You dey fear leaf? It's a leaf. Come closer.",
                "I've been in this row since six. The plants are tired of my face.",
                "Put on the boots. The mud has opinions.",
                "Dr Ify said wait. I waited ten minutes. That's basically forever.",
                "If you guess, I'm telling everybody. Look first.",
            ],
            "brief": [
                "The nets came up empty three mornings straight. Explain that without blaming the fish.",
                "One dead fish is sad. Forty dead fish is data. Count them.",
                "If the water is the problem, the clinic and the farm have the same problem.",
                "I bet you the answer is upstream. I bet you a cold zobo.",
                "Write it down before you start feeling like a scientist.",
            ],
            "close": [
                "See? Not magic. Just looking properly.",
                "Okay, you pass. Small pass. I'm still watching you.",
                "The row looks better already. Don't let it hear you celebrating.",
                "You won the bet. I'll pay, but I'm complaining while I pay.",
                "Come, let's check the far rows before the light goes.",
            ],
        },
    },
    "sadiq": {
        "name": "Sadiq",
        "short": "Sadiq",
        "role": "works apprentice, S\u00e1b\u00e0 Works",
        "district": "chemistry",
        "portrait": {"skin": "brown", "hair": "short", "outfit": "apron", "accent": "violet", "expression": "dry"},
        "voice": (
            "Dry, quiet, exact. Answers with the smallest true sentence. His jokes arrive straight "
            "and he waits for you to notice. He keeps the logbook because somebody has to, and he "
            "distrusts any result he did not write down himself."
        ),
        "lines": {
            "open": [
                "E go work. Maybe.",
                "The vat is at sixty. I checked. Twice. Baba Sule checked once and looked at me.",
                "I wrote the time down. Then I wrote it again because the first one was ugly.",
                "Colour's off. Could be the water. Could be the measure. Could be both being dramatic.",
                "If it spills, don't wipe it with your hand. That's how you become part of the experiment.",
            ],
            "brief": [
                "The log says the outfall changed at 21:40. The plant says nothing changed.",
                "Two reagents. One clean result. Choose before the buyer chooses for us.",
                "I don't argue with the reading. I argue with the person reading it.",
                "Filter it first. Then we can argue about what is left.",
                "Baba Sule wants the measure in the book. I want it in the book and on the pipe.",
            ],
            "close": [
                "It worked. I'm as surprised as the cloth.",
                "Good. Now the buyer can stop breathing on the gate.",
                "I'll label it. You go and pretend you weren't worried.",
                "Logged. Time, temperature, and the face you made when it turned.",
                "The creek will not thank us. It will just be less angry.",
            ],
        },
    },
}


LOOKS = {
    "accents": [
        {"id": "lime", "name": "Ledger Lime", "color": "C8F751", "level": 1},
        {"id": "mango", "name": "Mango Mic", "color": "FFB347", "level": 2},
        {"id": "sky", "name": "Ridge Sky", "color": "7CC7FF", "level": 3},
        {"id": "violet", "name": "Indigo Vat", "color": "9B8CFF", "level": 4},
        {"id": "mint", "name": "Farm Mint", "color": "6EE7B7", "level": 5},
    ],
    "fits": [
        {"id": "jacket", "name": "Night Bus Jacket", "note": "Reflective strip, three pockets, one pen that works.", "level": 1},
        {"id": "hoodie", "name": "Notice Board Hoodie", "note": "For halls with microphones and people who correct you.", "level": 3},
        {"id": "overalls", "name": "Ridge Overalls", "note": "Oil on the knee, torch in the chest pocket.", "level": 5},
        {"id": "agbada", "name": "Dye Works Agbada", "note": "Indigo at the cuff. Smells faintly of the river.", "level": 7},
        {"id": "farm", "name": "Creek Field Fit", "note": "Boots that have seen mud and made peace with it.", "level": 9},
    ],
}

SKILLS = [
    {"id": "second_look", "name": "Second Look", "level": 2,
     "note": "One extra hint on every guided answer."},
    {"id": "sharp_eye", "name": "Sharp Eye", "level": 3,
     "note": "Ten more seconds in every recall rush."},
    {"id": "street_cred", "name": "Street Cred", "level": 4,
     "note": "Ten percent more XP when a mission is recorded."},
    {"id": "crew_link", "name": "Crew Link", "level": 5,
     "note": "Crew bond shows on the crew board and in debriefs."},
]

ITEMS = {
    "mathematics": ["chalk stub", "brass tally", "ledger pen", "market ruler"],
    "english": ["mic tape", "debate card", "printed lyric sheet", "red pen"],
    "physics": ["copper wire", "fuse", "torch battery", "insulation tape"],
    "biology": ["seed packet", "lab slide", "field notebook", "hand lens"],
    "chemistry": ["indicator strip", "glass stirrer", "dye sample", "recipe card"],
}

# Three approaches per district. Effects are real: focus gives an extra hint,
# xp is paid on top of the mission reward, bond is stored against the crew.
DECISIONS = {
    "mathematics": [
        {
            "prompt": "The traders are arguing loud enough to wake the goats. What is your move?",
            "options": [
                {"id": "check", "label": "Take the ledger and check every line yourself",
                 "line": "Make I check am myself. If the number no balance, I go talk.",
                 "effect": {"xp": 15, "focus": 0, "bond": 0},
                 "reply": {"who": "mama_zainab", "line": "Good. A number you did not check is just somebody's opinion."}},
                {"id": "ask", "label": "Ask Mama Zainab to walk you through her count",
                 "line": "Mama, show me how you counted am.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "mama_zainab", "line": "Watch my hand, not my mouth. The hand is where the mistake hides."}},
                {"id": "delegate", "label": "Let Tunde hold the crowd while you work",
                 "line": "Tunde, hold them. I dey come.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "tunde", "line": "Chairman, I dey hold. But make e no reach fight o."}},
            ],
        },
        {
            "prompt": "The market closes in twenty minutes and the answer is still moving. Pick a lane.",
            "options": [
                {"id": "small", "label": "Start from the smallest number and build up",
                 "line": "Start small. Big numbers hide their mistakes in the middle.",
                 "effect": {"xp": 15, "focus": 0, "bond": 0},
                 "reply": {"who": "mama_zainab", "line": "Yes. Start where you can see your own hand."}},
                {"id": "board", "label": "Draw the whole thing on the board first",
                 "line": "Give me chalk. If I can see am, I can catch am.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "tunde", "line": "Chalk dey. Make sure say your handwriting no confuse the witness."}},
                {"id": "split", "label": "Split the work with Tunde",
                 "line": "You take the top half. I take the bottom. We meet in the middle.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "tunde", "line": "Deal. If we disagree, we count again. No shouting."}},
            ],
        },
        {
            "prompt": "Two answers agree and one refuses. Who do you trust?",
            "options": [
                {"id": "fresh", "label": "Test the odd answer against a fresh case",
                 "line": "Leave am. Let me test this one with a different number.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "mama_zainab", "line": "A rule that only works once is not a rule. It is luck."}},
                {"id": "elder", "label": "Ask the oldest trader what she remembers",
                 "line": "Mama, before this year, how did the board look?",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "mama_zainab", "line": "Now you are asking properly. Memory is a witness, not a judge."}},
                {"id": "crew", "label": "Call the crew to check it together",
                 "line": "Make all of us look. Four eyes better than one lie.",
                 "effect": {"xp": 0, "focus": 0, "bond": 2},
                 "reply": {"who": "tunde", "line": "I dey look. But if I find am first, you owe me suya."}},
            ],
        },
    ],
    "english": [
        {
            "prompt": "The debate is about to start and the microphone is live.",
            "options": [
                {"id": "rehearse", "label": "Read your opening line once more, quietly",
                 "line": "One minute. I want to hear how it sounds before the room hears it.",
                 "effect": {"xp": 15, "focus": 0, "bond": 0},
                 "reply": {"who": "mr_adeyemi", "line": "Good. A sentence rehearsed is a sentence that knows its job."}},
                {"id": "audience", "label": "Watch the audience, not your paper",
                 "line": "I'll start with them, not with my notes.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "mr_adeyemi", "line": "Then you have already begun. Read the room before you read the page."}},
                {"id": "handoff", "label": "Hand Amaka the counter-argument",
                 "line": "Amaka, you take the reply. I'll set it up for you.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "amaka", "line": "Okay. Just don't leave me a sentence that ends in the middle."}},
            ],
        },
        {
            "prompt": "A sentence lands wrong and the hall laughs. Not the good laugh.",
            "options": [
                {"id": "name", "label": "Name the error out loud and fix it",
                 "line": "That came out wrong. Let me say exactly what I meant.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "mr_adeyemi", "line": "Courage. The room respects a speaker who can hear themselves."}},
                {"id": "slow", "label": "Slow down and say it plainly",
                 "line": "One more time. Plain words, no decoration.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "amaka", "line": "Yes. Plain. Like you're telling somebody which bus to enter."}},
                {"id": "pass", "label": "Let Amaka take the next point",
                 "line": "Amaka, take it. I'll come back with the evidence.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "amaka", "line": "I've got it. Go and find the part that actually matters."}},
            ],
        },
        {
            "prompt": "Two words mean almost the same thing. Almost.",
            "options": [
                {"id": "sentence", "label": "Put both words in a sentence and compare",
                 "line": "Let me test them. A word shows its true face in a sentence.",
                 "effect": {"xp": 15, "focus": 0, "bond": 0},
                 "reply": {"who": "mr_adeyemi", "line": "Exactly. Dictionaries list words. Sentences employ them."}},
                {"id": "register", "label": "Check which one fits the register of the room",
                 "line": "Which one belongs in this hall, with these people, tonight?",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "amaka", "line": "Register first. A correct word in the wrong room still sounds wrong."}},
                {"id": "sound", "label": "Ask the crew which one sounds like you",
                 "line": "Which one sounds like something I would actually say?",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "amaka", "line": "The second one. The first one sounds like a form you're filling."}},
            ],
        },
    ],
    "physics": [
        {
            "prompt": "The transmitter is live and the reading is jumping.",
            "options": [
                {"id": "three", "label": "Take three readings and compare them",
                 "line": "Give me a minute. One reading is a rumour.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "engr_ada", "line": "Good. Now you are measuring instead of hoping."}},
                {"id": "circuit", "label": "Check the circuit before touching anything",
                 "line": "Let me trace it first. I'm not shaking hands with a live wire.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "engr_ada", "line": "Correct. The fault can wait. Your heart cannot."}},
                {"id": "mast", "label": "Send Chidi up the mast with the torch",
                 "line": "Chidi, take the torch. I'll watch the meter from here.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "chidi", "line": "I'm going. If I shout, it's either the view or the voltage."}},
            ],
        },
        {
            "prompt": "Power cuts and the room goes dark mid-measurement.",
            "options": [
                {"id": "paper", "label": "Work it out on paper before the light returns",
                 "line": "Torch on the page. Let me finish the calculation while I can still see it.",
                 "effect": {"xp": 15, "focus": 0, "bond": 0},
                 "reply": {"who": "engr_ada", "line": "Good. Darkness does not suspend the mathematics."}},
                {"id": "fault", "label": "Find the fault with a torch",
                 "line": "Where did it go? Hand me the torch, I'll trace the line.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "chidi", "line": "Line dey behind the panel. Mind your elbow."}},
                {"id": "calm", "label": "Keep Chidi talking so nobody panics",
                 "line": "Chidi, talk to me. What do you hear?",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "chidi", "line": "Generator still humming. Somebody just forgot to pay attention."}},
            ],
        },
        {
            "prompt": "The needle settles on two different values. Again.",
            "options": [
                {"id": "repeat", "label": "Repeat the measurement from the start",
                 "line": "From the top. Same steps, same order, clean page.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "engr_ada", "line": "That is how a reading earns trust. Repetition, not confidence."}},
                {"id": "zero", "label": "Check the instrument's zero first",
                 "line": "Before we blame the physics, let's blame the screwdriver.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "engr_ada", "line": "Finally, somebody checks the instrument before the universe."}},
                {"id": "trust", "label": "Ask Ada which reading she trusts",
                 "line": "Which one would you sign your name under?",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "engr_ada", "line": "Neither yet. But I trust the one we can reproduce."}},
            ],
        },
    ],
    "biology": [
        {
            "prompt": "A row of seedlings is wilting and nobody knows why.",
            "options": [
                {"id": "leaves", "label": "Check the leaves, then the soil",
                 "line": "Leaves first, then the soil under them. Top to bottom.",
                 "effect": {"xp": 15, "focus": 0, "bond": 0},
                 "reply": {"who": "dr_ify", "line": "Good order. Symptoms above, causes below. Usually."}},
                {"id": "ask", "label": "Ask Dr Ify what she sees",
                 "line": "What am I missing? You looked at it before I did.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "dr_ify", "line": "The middle row is fine. That is the clue nobody is looking at."}},
                {"id": "far", "label": "Send Nneka to the far rows",
                 "line": "Nneka, take the far rows. Compare them with these.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "nneka", "line": "On it. If I find the problem first, you're buying me a cold one."}},
            ],
        },
        {
            "prompt": "The lab results disagree with what the farm is showing.",
            "options": [
                {"id": "sample", "label": "Test a second sample from a different row",
                 "line": "One sample is a story. Let's see if the next one tells the same story.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "dr_ify", "line": "Yes. Two samples turn a story into evidence."}},
                {"id": "method", "label": "Read the method again, line by line",
                 "line": "Before we doubt the plant, let's doubt our own method.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "dr_ify", "line": "That is not doubt. That is care wearing a lab coat."}},
                {"id": "notes", "label": "Let Nneka walk you through the field notes",
                 "line": "Nneka, read me what you wrote on Tuesday.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "nneka", "line": "I wrote it down because somebody said I wouldn't. Listen."}},
            ],
        },
        {
            "prompt": "Something is eating the crop at night.",
            "options": [
                {"id": "trap", "label": "Set a trap and wait for it",
                 "line": "We wait tonight. Whatever it is, it has a routine.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "dr_ify", "line": "Patience is a field method. Few people write that down."}},
                {"id": "tracks", "label": "Look for tracks and droppings first",
                 "line": "Before the trap, let's see who left their signature.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "nneka", "line": "Small footprints. Very confident footprints."}},
                {"id": "watch", "label": "Split the night watch with the crew",
                 "line": "We take shifts. Nobody watches alone.",
                 "effect": {"xp": 0, "focus": 0, "bond": 2},
                 "reply": {"who": "nneka", "line": "Fine. But if you sleep, I'm drawing on your face."}},
            ],
        },
    ],
    "chemistry": [
        {
            "prompt": "The dye vat turns the wrong colour.",
            "options": [
                {"id": "measure", "label": "Measure everything again, including the water",
                 "line": "Same recipe, different result. Then something in the room changed.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "baba_sule", "line": "You hear the vat. Good. Most people only hear the buyer."}},
                {"id": "look", "label": "Look and smell before adding anything",
                 "line": "Let me see it first. Adding more is how small problems become expensive.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "sadiq", "line": "It smells like the last batch. That's the problem. The last batch was also wrong."}},
                {"id": "ask", "label": "Ask Baba Sule what changed since morning",
                 "line": "Baba, what is different today? Not the recipe. The day.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "baba_sule", "line": "The river is low. Same water, more of what it carries."}},
            ],
        },
        {
            "prompt": "A reaction is too slow and the buyer is waiting at the gate.",
            "options": [
                {"id": "heat", "label": "Raise the temperature in small steps",
                 "line": "Small steps. If we rush the heat, we lose the batch.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "baba_sule", "line": "Yes. A reaction has a temper. Ask nicely, then ask again."}},
                {"id": "conc", "label": "Check the concentration before changing anything",
                 "line": "Maybe it's not slow. Maybe there's too little of what should be reacting.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "sadiq", "line": "I checked. Then I checked the label on what I checked."}},
                {"id": "record", "label": "Let Sadiq keep the record while you work",
                 "line": "Sadiq, write the time and the temperature. Every change.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "sadiq", "line": "Already writing. My handwriting is ugly but the numbers are not."}},
            ],
        },
        {
            "prompt": "Two jars look identical. One of them is not what it says.",
            "options": [
                {"id": "test", "label": "Label both and test them properly",
                 "line": "No guessing. Label them, test them, then trust the result.",
                 "effect": {"xp": 18, "focus": 0, "bond": 0},
                 "reply": {"who": "baba_sule", "line": "The jar that talks loudest is usually the one lying."}},
                {"id": "read", "label": "Read the label twice, then check the seal",
                 "line": "Before the test, let's see whether somebody already answered this on the jar.",
                 "effect": {"xp": 0, "focus": 1, "bond": 0},
                 "reply": {"who": "sadiq", "line": "Seal's broken. That narrows it down to everything."}},
                {"id": "double", "label": "Ask the crew to double-check with you",
                 "line": "Two of us, two jars. Nobody works alone with unknown chemicals.",
                 "effect": {"xp": 0, "focus": 0, "bond": 1},
                 "reply": {"who": "sadiq", "line": "Good. If it goes wrong, we can both describe the smell."}},
            ],
        },
    ],
}

OPS = {
    "mathematics": {
        "Number and Numeration": "LEDGER",
        "Algebraic Processes": "ALGEBRA",
        "Mensuration": "MEASURE",
        "Plane Geometry": "ANGLES",
        "Coordinate Geometry": "GRID",
        "Trigonometry": "BEARING",
        "Introductory Calculus": "RATE",
        "Statistics and Probability": "DATA",
        "Vectors and Transformation": "VECTOR",
    },
    "english": {
        "Lexis": "WORD",
        "Structure": "STRUCTURE",
        "Comprehension and Summary": "READ",
        "Continuous Writing": "WRITE",
        "Oral English": "SOUND",
    },
    "physics": {
        "Mechanics": "MOTION",
        "Thermal Physics": "HEAT",
        "Waves": "WAVE",
        "Electricity and Magnetism": "CURRENT",
        "Modern Physics": "ATOM",
    },
    "biology": {
        "Cell Biology": "CELL",
        "Nutrition": "FUEL",
        "Transport": "FLOW",
        "Respiration and Excretion": "BREATHE",
        "Coordination and Control": "SIGNAL",
        "Reproduction": "LIFE",
        "Genetics and Evolution": "GENE",
        "Ecology": "WEB",
        "Health and Microbiology": "GERM",
    },
    "chemistry": {
        "Atomic Structure and Bonding": "MATTER",
        "Stoichiometry and States of Matter": "MOLE",
        "Acids, Bases and Salts": "ACID",
        "Redox and Electrochemistry": "ELECTRON",
        "Energetics and Kinetics": "REACTION",
        "Organic Chemistry": "CARBON",
        "Metals and Environmental Chemistry": "METAL",
    },
}

CODENAMES = {
    "math.number_bases": "THE BOARD THAT LIED",
    "math.logarithms": "ELEVEN DIGITS",
    "math.probability": "ODDS AT THE PARK",
    "math.moments": "THE LEANING STALL",
    "phys.motion": "THE 6:40 BUS",
    "phys.pressure": "TYRE PRESSURE",
    "phys.current_ohms_law": "UP NEPA",
    "phys.work_energy": "CARRY YOUR OWN LOAD",
    "phys.wave_properties": "THE HUMMING MAST",
    "chem.equilibrium": "THE VAT THAT WOULD NOT SETTLE",
    "chem.bonding": "TWO THAT HOLD",
    "chem.rates": "THE BUYER IS WAITING",
    "bio.photosynthesis": "THE LEAF AT MIDNIGHT",
    "bio.membrane_transport": "SMELL ACROSS THE FENCE",
    "engl.figurative_language": "TALK SWEET",
    "engl.concord": "WHO DEY FOLLOW WHO",
    "engl.summary_writing": "CUT THE NOISE",
}

# Each metaphor is a five-step teaching device: street meaning, concept reveal,
# accurate science, an application choice, then a test that never asks for the
# definition back. matches = keywords in the title/section; topics = exact ids.
METAPHORS = [
    {
        "id": "motion",
        "name": "Motion",
        "matches": ["motion", "projectile", "newton", "momentum", "circular"],
        "topics": ["phys.motion", "phys.projectiles", "phys.newton_laws", "phys.momentum", "phys.circular_motion"],
        "street": "Motion is the difference between 'we go soon' and the bus actually leaving the park. Everybody talks about movement; motion is the thing you can measure.",
        "science": "In physics, motion is a change of position measured against a reference point. Speed is distance divided by time. Velocity is speed with a direction. Acceleration is the rate at which velocity changes, so a bus can move fast and still have zero acceleration if its velocity is steady.",
        "apply": {
            "prompt": "The 6:40 bus leaves the park at a steady 60 km/h. A keke follows the same road at 45 km/h. What does the difference in their speeds actually tell you?",
            "options": [
                "The bus accelerates faster than the keke",
                "The bus covers more distance in the same time",
                "The bus has more momentum because it is bigger",
            ],
            "answer": 1,
            "why": "Speed compares distance to time. At 60 km/h the bus covers 60 km in an hour; the keke covers 45 km. Nothing here says which one accelerates faster, and momentum also needs mass.",
        },
        "test": {
            "prompt": "A bus covers 120 km in 2 hours, waits at a park for 1 hour, then covers another 60 km in 1 hour. What is its average speed for the whole trip?",
            "options": ["60 km/h", "45 km/h", "54 km/h"],
            "answer": 1,
            "why": "Average speed uses total distance over total time: 180 km divided by 4 hours = 45 km/h. The waiting hour counts, so the answer is lower than the moving speed.",
        },
    },
    {
        "id": "pressure",
        "name": "Pressure",
        "matches": ["pressure", "gas", "upthrust", "flotation", "osmosis"],
        "topics": ["phys.pressure", "phys.archimedes", "phys.gas_laws", "chem.gas_laws_chem", "bio.membrane_transport"],
        "street": "Pressure is what a whole street puts on one person to sort something out by Friday. Same force, smaller space, heavier weight.",
        "science": "Pressure is force spread over area, P = F/A, measured in pascals. The same force over a smaller area gives a larger pressure, which is why a sharp heel sinks into soft ground. In a fluid, pressure also increases with depth because the fluid above adds weight.",
        "apply": {
            "prompt": "A bus tyre is low on air, so more of the tyre touches the road. If the bus's weight stays the same, what happens to the pressure the tyre puts on the road?",
            "options": [
                "It increases, because the tyre is flatter",
                "It decreases, because the same force is spread over a larger area",
                "It stays the same, because the weight did not change",
            ],
            "answer": 1,
            "why": "P = F/A. The weight is unchanged but the contact area grows, so the pressure falls. That is also why wide tyres are used on soft ground.",
        },
        "test": {
            "prompt": "A crate pushes down on the floor with 600 N. It stands on a face of 0.3 m². The crate is turned onto a face of 0.15 m². What happens to the pressure on the floor?",
            "options": ["It halves", "It doubles", "It stays the same"],
            "answer": 1,
            "why": "First pressure is 600 / 0.3 = 2000 Pa. Second is 600 / 0.15 = 4000 Pa. Halving the area doubles the pressure when the force is fixed.",
        },
    },
    {
        "id": "current",
        "name": "Current",
        "matches": ["current", "circuit", "resistor", "electrical", "electrolysis", "electrochemical"],
        "topics": ["phys.electrical_power", "chem.electrolysis", "chem.electrochemical_cells"],
        "street": "Current is the thing that makes the whole compound behave differently when it leaves. When light goes, everybody's plans change at once.",
        "science": "Electric current is the rate at which charge flows past a point, I = Q/t, measured in amperes. In a series circuit the current is the same through every component because there is only one path. In a parallel circuit the current splits between branches, and the total current is the sum of the branch currents.",
        "apply": {
            "prompt": "Two bulbs are connected in series and one bulb burns out. What happens to the other bulb?",
            "options": [
                "It stays lit, because its own filament is fine",
                "It goes off, because the single path is broken",
                "It gets brighter, because it now has all the current",
            ],
            "answer": 1,
            "why": "A series circuit has one path. Breaking it anywhere stops the current everywhere. In a parallel circuit the other branch would keep working.",
        },
        "test": {
            "prompt": "A charge of 12 C passes a point in 4 s. What is the current?",
            "options": ["3 A", "48 A", "0.33 A"],
            "answer": 0,
            "why": "I = Q/t = 12/4 = 3 A. Dividing by time is the whole idea: current is charge per second, not charge multiplied by time.",
        },
    },
    {
        "id": "resistance",
        "name": "Resistance",
        "matches": ["resistance", "resistor", "ohms", "friction"],
        "topics": ["phys.resistor_networks", "phys.current_ohms_law"],
        "street": "Resistance is the friend who asks 'are you sure?' before every decision. It slows the flow, and sometimes that is exactly what keeps you alive.",
        "science": "Electrical resistance is how strongly a component opposes current, R = V/I, measured in ohms. A longer wire has more resistance; a thicker wire has less. Resistance also rises with temperature in metals. Ohm's law, V = IR, holds for components that behave ohmicly at a steady temperature.",
        "apply": {
            "prompt": "You need a wire for a long run to the generator and you can choose a thicker wire. Why would you?",
            "options": [
                "Thicker wire has more resistance, so it wastes more energy as heat",
                "Thicker wire has less resistance, so less voltage is lost along the run",
                "Thickness does not affect resistance, only length does",
            ],
            "answer": 1,
            "why": "Resistance falls as cross-sectional area rises. A thicker conductor loses less voltage and produces less heating for the same current.",
        },
        "test": {
            "prompt": "A wire is replaced with another of the same material and thickness but twice the length. What happens to its resistance?",
            "options": ["It halves", "It doubles", "It stays the same"],
            "answer": 1,
            "why": "Resistance is proportional to length. Twice the length means twice the resistance, assuming temperature is unchanged.",
        },
    },
    {
        "id": "potential",
        "name": "Potential",
        "matches": ["potential", "electrostatics", "energy", "photoelectric"],
        "topics": ["phys.work_energy", "phys.electrostatics", "phys.photoelectric", "chem.enthalpy"],
        "street": "Potential is the ability that has not moved yet: the friend who can sing but has never touched a microphone. It is real, but it is not the same as doing the thing.",
        "science": "Potential energy is stored energy due to position or state. Near the Earth it is mgh for a mass raised through a height h. Electric potential is potential energy per unit charge at a point in a field. Potential difference, measured in volts, is the work done per unit charge moving between two points.",
        "apply": {
            "prompt": "A ball sits at the top of a ramp. Which statement is accurate?",
            "options": [
                "It has kinetic energy because it will move soon",
                "It has gravitational potential energy because of its height",
                "It has no energy until somebody pushes it",
            ],
            "answer": 1,
            "why": "Height in a gravitational field gives it stored energy, mgh. It has no kinetic energy while at rest, but that does not mean it has no energy.",
        },
        "test": {
            "prompt": "A 2 kg bag is lifted 3 m. Taking g = 10 m/s², how much gravitational potential energy does it gain?",
            "options": ["6 J", "60 J", "20 J"],
            "answer": 1,
            "why": "mgh = 2 × 10 × 3 = 60 J. The gain is the work done against gravity, not the weight alone.",
        },
    },
    {
        "id": "work",
        "name": "Work",
        "matches": ["work", "machines", "moments", "equilibrium"],
        "topics": ["phys.work_energy", "phys.machines", "phys.moments"],
        "street": "Work is not 'I was busy all day'. Work is moving something against a force. Carrying a load on your head across a flat road feels hard, but physics is strict about what counts.",
        "science": "Work is done when a force moves an object through a distance in the direction of the force: W = Fs cos θ. If the force is perpendicular to the motion, no work is done by that force. Work is measured in joules, and power is the rate of doing work.",
        "apply": {
            "prompt": "You carry a bag horizontally at a steady height across a flat market. How much work does gravity do on the bag?",
            "options": [
                "A lot, because the bag is heavy",
                "Zero, because the motion is horizontal and gravity acts vertically",
                "It depends on how fast you walk",
            ],
            "answer": 1,
            "why": "W = Fs cos θ. Gravity points down, the displacement is horizontal, so the angle is 90° and cos 90° = 0. Your muscles still use energy, but gravity does no work on the bag.",
        },
        "test": {
            "prompt": "A force of 10 N moves a box 3 m in the direction of the force. How much work is done?",
            "options": ["30 J", "13 J", "3.3 J"],
            "answer": 0,
            "why": "W = Fs = 10 × 3 = 30 J. The force and displacement are in the same direction, so the full product counts.",
        },
    },
    {
        "id": "power",
        "name": "Power",
        "matches": ["power", "electrical", "machines"],
        "topics": ["phys.electrical_power", "phys.work_energy", "phys.machines"],
        "street": "Power is not how loud you are. It is how much you can move, and how fast. The quiet person who finishes the job before noon has more of it than the one still shouting at 6 p.m.",
        "science": "Power is the rate of transferring energy or doing work: P = W/t, measured in watts. One watt is one joule per second. Electrical power is P = VI, and energy used is power multiplied by time, which is why electricity bills use kilowatt-hours.",
        "apply": {
            "prompt": "Two generators lift the same load through the same height. Generator A takes 5 s; generator B takes 10 s. Which one delivers more power?",
            "options": [
                "A, because it does the same work in less time",
                "B, because it runs for longer",
                "They deliver the same power because the work is the same",
            ],
            "answer": 0,
            "why": "Power is work divided by time. Same work, half the time, double the power. Running longer does not add power.",
        },
        "test": {
            "prompt": "A motor does 600 J of work in 4 s. What is its power output?",
            "options": ["150 W", "2400 W", "0.0067 W"],
            "answer": 0,
            "why": "P = W/t = 600/4 = 150 W. Multiplying would give energy, not power.",
        },
    },
    {
        "id": "reaction",
        "name": "Reaction",
        "matches": ["reaction", "enthalpy", "energetics", "rates", "equilibrium"],
        "topics": ["chem.rates", "chem.enthalpy", "chem.equilibrium", "bio.enzymes"],
        "street": "A reaction is what happens after somebody says the thing nobody expected. The room does not stay the same; something new is in it now.",
        "science": "A chemical reaction rearranges atoms to form new substances. Bonds in the reactants break and new bonds form in the products. Reactions can release energy (exothermic) or absorb it (endothermic), and their rate depends on temperature, concentration, surface area and catalysts.",
        "apply": {
            "prompt": "The dye vat is reacting too slowly and the buyer is waiting. Which change is most likely to speed up the reaction without changing the recipe?",
            "options": [
                "Cool the vat and leave it overnight",
                "Raise the temperature in small, controlled steps",
                "Add more of the product once it starts forming",
            ],
            "answer": 1,
            "why": "Particles move faster at higher temperature, so collisions are more frequent and more energetic. Adding product would push the equilibrium backwards, and cooling slows it down.",
        },
        "test": {
            "prompt": "A reaction gives out heat to the surroundings. Which description is correct?",
            "options": [
                "It is endothermic, and the products have more energy than the reactants",
                "It is exothermic, and the products have less energy than the reactants",
                "It is neutral, because heat is not a chemical",
            ],
            "answer": 1,
            "why": "Exothermic reactions release energy to the surroundings. The products end at a lower energy level than the reactants, and the difference leaves as heat.",
        },
    },
    {
        "id": "bond",
        "name": "Bond",
        "matches": ["bond"],
        "topics": ["chem.bonding"],
        "street": "A bond is what makes two people answer for each other. Some bonds share everything; some are held together by the fact that one has what the other needs.",
        "science": "A chemical bond holds atoms together. Covalent bonds share electron pairs, usually between non-metals. Ionic bonds transfer electrons and hold oppositely charged ions in a lattice, usually between metals and non-metals. Metallic bonds involve delocalised electrons shared across metal cations.",
        "apply": {
            "prompt": "Sodium chloride conducts electricity when molten but not when solid. Which explanation fits?",
            "options": [
                "It has covalent bonds that break when heated",
                "Its ions are fixed in the solid lattice but free to move when molten",
                "It contains free electrons that only appear when hot",
            ],
            "answer": 1,
            "why": "Sodium chloride is ionic. In the solid, ions are locked in the lattice. Melting frees them to carry charge, which is why the molten salt conducts.",
        },
        "test": {
            "prompt": "Two non-metal atoms each need one more electron to complete an outer shell. What kind of bond is most likely between them?",
            "options": [
                "Ionic, because they both need an electron",
                "Covalent, because they can share a pair of electrons",
                "Metallic, because non-metals delocalise electrons",
            ],
            "answer": 1,
            "why": "Two non-metals generally share rather than transfer electrons, forming a covalent bond. An ionic bond needs a transfer, usually from a metal to a non-metal.",
        },
    },
    {
        "id": "frequency",
        "name": "Frequency",
        "matches": ["frequency", "waves", "sound", "stress", "intonation"],
        "topics": ["phys.wave_properties", "phys.sound", "engl.stress_intonation"],
        "street": "Frequency is how often you show up. Once is a coincidence; every week is a pattern people can build on.",
        "science": "Frequency is the number of complete cycles per second, measured in hertz, f = 1/T where T is the period. Higher frequency means a shorter period. For a wave, speed equals frequency times wavelength, v = fλ.",
        "apply": {
            "prompt": "A radio signal has a period of 0.01 s. What is its frequency?",
            "options": ["10 Hz", "100 Hz", "0.01 Hz"],
            "answer": 1,
            "why": "f = 1/T = 1/0.01 = 100 Hz. The period is the time for one cycle, so the frequency is how many fit into a second.",
        },
        "test": {
            "prompt": "Two waves travel at the same speed. Wave A has twice the frequency of wave B. What does that mean for their wavelengths?",
            "options": [
                "Wave A has twice the wavelength of B",
                "Wave A has half the wavelength of B",
                "They have the same wavelength because speed is the same",
            ],
            "answer": 1,
            "why": "v = fλ. At fixed speed, doubling frequency halves wavelength. The two quantities trade off.",
        },
    },
    {
        "id": "diffusion",
        "name": "Diffusion",
        "matches": ["diffusion", "transport", "membrane", "circulation", "plant_transport"],
        "topics": ["bio.membrane_transport", "bio.plant_transport", "bio.circulation"],
        "street": "Diffusion is how news moves through a compound without anybody announcing it. One person tells two, those two tell four, and soon everybody knows.",
        "science": "Diffusion is the net movement of particles from a region of higher concentration to a region of lower concentration, driven by random motion. It continues until the concentration is even, unless a membrane or a pump maintains a difference. Higher temperature means faster diffusion.",
        "apply": {
            "prompt": "A pot of stew is opened at one end of the compound. Soon everybody is talking about it. Which process is the closest physical match?",
            "options": [
                "Osmosis, because water is moving",
                "Diffusion, because the smell spreads from high to low concentration",
                "Active transport, because the smell is being pushed",
            ],
            "answer": 1,
            "why": "The smell particles spread from where there are many to where there are few, which is diffusion. Osmosis is specifically the movement of water across a membrane, and active transport needs energy.",
        },
        "test": {
            "prompt": "A drop of ink is placed in cold water and another in hot water. What is observed, and why?",
            "options": [
                "The cold water spreads faster because particles are packed together",
                "The hot water spreads faster because its particles move faster",
                "Both spread at the same rate because the ink is the same",
            ],
            "answer": 1,
            "why": "Higher temperature gives particles more kinetic energy, so they move and mix faster. Diffusion rate rises with temperature.",
        },
    },
    {
        "id": "balance",
        "name": "Balance",
        "matches": ["equilibrium", "moments", "equation", "inequalit", "variation"],
        "topics": ["chem.equilibrium", "phys.moments", "math.simple_equations", "math.simultaneous_equations", "math.inequalities", "math.variation"],
        "street": "Balance is not standing still. It is two pressures meeting and cancelling out while everything underneath keeps working.",
        "science": "In chemistry, dynamic equilibrium is reached when the forward and reverse reactions happen at equal rates, so concentrations stay constant even though both reactions continue. For moments, balance means total clockwise moment equals total anticlockwise moment about a pivot.",
        "apply": {
            "prompt": "A stall has a heavy sack on one side and a lighter sack further out on the other. It stays level. What must be true?",
            "options": [
                "The two weights are equal",
                "The moments on both sides of the pivot are equal",
                "The heavier sack is closer to the ground",
            ],
            "answer": 1,
            "why": "Moment is force times perpendicular distance from the pivot. A smaller weight further out can balance a larger weight closer in when the moments match.",
        },
        "test": {
            "prompt": "At equilibrium, the forward and reverse reactions have equal rates. What happens to the concentrations of reactants and products?",
            "options": [
                "They become equal to each other",
                "They stay constant, though not necessarily equal",
                "They fall to zero as the reaction stops",
            ],
            "answer": 1,
            "why": "Dynamic equilibrium means constant concentrations, not equal ones, and both reactions continue. The reaction has not stopped.",
        },
    },
    {
        "id": "catalyst",
        "name": "Catalyst",
        "matches": ["catalyst", "enzyme", "rates"],
        "topics": ["bio.enzymes", "chem.rates", "chem.equilibrium"],
        "street": "A catalyst is the person who introduces two people who needed to meet. They do not join the relationship, and they are still there when it ends.",
        "science": "A catalyst increases the rate of a reaction by providing an alternative pathway with lower activation energy. It is not consumed by the reaction and does not change the position of equilibrium or the overall energy change. Enzymes are biological catalysts, usually proteins, and many are specific to one substrate.",
        "apply": {
            "prompt": "A reaction is slow at room temperature. Adding a catalyst speeds it up. What has the catalyst actually changed?",
            "options": [
                "The activation energy needed for the reaction to proceed",
                "The overall energy released by the reaction",
                "The amount of product the reaction can eventually make",
            ],
            "answer": 0,
            "why": "A catalyst lowers the activation energy, so more collisions succeed. It does not change the energy difference between reactants and products, nor the final equilibrium position.",
        },
        "test": {
            "prompt": "An enzyme is heated far above its optimum temperature. Why does its rate often fall sharply?",
            "options": [
                "The substrate becomes too concentrated",
                "The enzyme's active site changes shape and no longer fits the substrate",
                "The enzyme is used up in the reaction",
            ],
            "answer": 1,
            "why": "High heat denatures the enzyme, changing the shape of its active site. Enzymes are not used up, and higher substrate concentration usually increases rate.",
        },
    },
    {
        "id": "momentum",
        "name": "Momentum",
        "matches": ["momentum", "impulse", "circular"],
        "topics": ["phys.momentum", "phys.circular_motion", "phys.newton_laws"],
        "street": "Momentum is how hard it is to stop something once it is already moving. A small thing moving fast can be harder to stop than a big thing moving slowly.",
        "science": "Linear momentum is mass times velocity, p = mv, and it is a vector. Impulse is the change in momentum caused by a force acting over time, Ft = Δp. In a closed system with no external resultant force, total momentum is conserved.",
        "apply": {
            "prompt": "A loaded bus and a keke are moving at the same speed. Which is harder to stop, and why?",
            "options": [
                "The keke, because it is lighter and can turn faster",
                "The bus, because it has more mass and therefore more momentum at that speed",
                "Neither, because they have the same speed",
            ],
            "answer": 1,
            "why": "Momentum is mass times velocity. At equal speed, the larger mass has more momentum and needs a larger impulse to stop.",
        },
        "test": {
            "prompt": "A 0.5 kg ball moves at 8 m/s. A force stops it in 0.2 s. What is the magnitude of the stopping force?",
            "options": ["20 N", "4 N", "0.8 N"],
            "answer": 0,
            "why": "Momentum is 0.5 × 8 = 4 kg m/s. Impulse Ft = Δp, so F = 4 / 0.2 = 20 N. Dividing by time, not multiplying, is the key step.",
        },
    },
    {
        "id": "heat",
        "name": "Heat",
        "matches": ["heat", "temperature", "thermal", "expansion", "latent"],
        "topics": ["phys.temperature_heat", "phys.expansion", "phys.heat_capacity", "phys.heat_transfer"],
        "street": "Heat is not the same as hotness. A bucket of warm water carries more heat than a spoon of boiling water, because there is simply more of it.",
        "science": "Heat is energy transferred because of a temperature difference. Temperature measures the average kinetic energy of particles. Specific heat capacity is the energy needed to raise 1 kg by 1 K. During a change of state, energy goes into breaking or forming bonds, so temperature can stay constant.",
        "apply": {
            "prompt": "A metal spoon and a plastic spoon sit in the same pot of hot soup. The metal one feels hotter. Why?",
            "options": [
                "The metal is at a higher temperature than the soup",
                "The metal conducts heat to your hand faster",
                "The plastic has no heat in it at all",
            ],
            "answer": 1,
            "why": "Both are at the soup's temperature, but metals conduct heat quickly to your skin. Feeling hot is about the rate of energy transfer, not just temperature.",
        },
        "test": {
            "prompt": "Water has a very high specific heat capacity. What does that explain?",
            "options": [
                "Water boils at a low temperature",
                "Water needs a lot of energy to warm up, so it heats and cools slowly",
                "Water cannot transfer heat at all",
            ],
            "answer": 1,
            "why": "High specific heat capacity means more energy per kilogram per degree. That is why water is slow to heat and slow to cool, which matters for engines and for the climate.",
        },
    },
    {
        "id": "field",
        "name": "Field",
        "matches": ["field", "magnet", "induction", "electrostatic"],
        "topics": ["phys.electrostatics", "phys.magnetism", "phys.induction"],
        "street": "A field is the space where somebody's influence reaches without them touching you. You can feel it before you can explain it.",
        "science": "A field is a region where a force acts on a suitable object. Electric field lines point from positive to negative charge, and magnetic field lines run from north to south outside a magnet. A changing magnetic field can induce an emf in a conductor, which is the basis of transformers and generators.",
        "apply": {
            "prompt": "A magnet is moved through a coil and a small current appears. Which change would increase the induced emf?",
            "options": [
                "Moving the magnet more slowly",
                "Using fewer turns of wire",
                "Moving the magnet faster through more turns",
            ],
            "answer": 2,
            "why": "Induced emf rises with the rate of change of magnetic flux and with the number of turns. Faster motion and more turns both increase it.",
        },
        "test": {
          "prompt": "A transformer steps 240 V down to 12 V. If the primary has 600 turns, how many turns does the secondary have?",
          "options": ["30", "300", "1200"],
          "answer": 0,
          "why": "For an ideal transformer, Vp/Vs = Np/Ns. So 240/12 = 20, and 600/20 = 30 turns. A step-down voltage needs fewer secondary turns.",
        },
    },
    {
        "id": "chance",
        "name": "Chance",
        "matches": ["probability", "statistic", "data", "dispersion", "tendency"],
        "topics": ["math.probability", "math.data_presentation", "math.central_tendency", "math.dispersion"],
        "street": "Chance is what you say when you know the possibilities but not the outcome. 'E fit happen' is not a plan; probability is how you put a number on it.",
        "science": "Probability measures how likely an event is, from 0 to 1, as favourable outcomes divided by equally likely outcomes. For independent events, multiply the probabilities. For mutually exclusive events, add them. Averages describe the centre of data, while dispersion describes how spread out it is.",
        "apply": {
            "prompt": "You toss two fair coins. What is the probability both land heads?",
            "options": ["1/2", "1/4", "1/3"],
            "answer": 1,
          "why": "The coins are independent, so multiply: 1/2 × 1/2 = 1/4. There are four equally likely outcomes: HH, HT, TH, TT.",
        },
        "test": {
            "prompt": "A bag has 3 red and 2 blue balls. One ball is taken at random. What is the probability it is blue?",
            "options": ["2/5", "2/3", "1/2"],
            "answer": 0,
            "why": "There are 5 equally likely balls and 2 are blue, so the probability is 2/5. Dividing blue by red would compare the wrong things.",
        },
    },
    {
        "id": "trend",
        "name": "Trend",
        "matches": ["graph", "function", "differenti", "integrat", "straight_line", "rate"],
        "topics": ["math.graphs_functions", "math.differentiation", "math.integration", "math.straight_line", "math.ratio_rates"],
        "street": "A trend is the direction a thing is going when you stop looking at one bad day and look at the whole month.",
        "science": "On a graph, the gradient measures how fast the dependent variable changes with the independent variable. Differentiation gives the instantaneous rate of change, while integration accumulates small changes into a total. A straight line has constant gradient; a curve's gradient changes from point to point.",
        "apply": {
            "prompt": "A bus's distance-time graph is a straight line that gets steeper. What does the increasing steepness mean?",
            "options": [
                "The bus is accelerating",
                "The bus is moving at constant speed",
                "The bus has stopped",
            ],
            "answer": 0,
            "why": "The gradient of a distance-time graph is speed. If the gradient is increasing, the speed is increasing, which is acceleration. A straight line with constant slope would mean constant speed.",
        },
        "test": {
            "prompt": "A function's graph is flat at a particular point. What is the gradient there?",
            "options": ["Zero", "Undefined", "Equal to the y-value"],
            "answer": 0,
            "why": "A flat tangent is horizontal, and a horizontal line has zero gradient. That is also where a smooth function can have a turning point.",
        },
    },
    {
        "id": "scale",
        "name": "Scale",
        "matches": ["measurement", "unit", "plane shapes", "solids", "arcs", "sector", "similarity", "congruence"],
        "topics": ["phys.measurement", "math.plane_shapes", "math.solids", "math.arcs_sectors", "math.similarity_congruence"],
        "street": "Scale is why a small paper map can carry a whole town. Change the size, keep the proportions, and the thing still tells the truth.",
        "science": "Scale compares a drawing or model to the real object using a ratio. In similar shapes, corresponding lengths are in the same ratio, areas are in the square of that ratio, and volumes are in its cube. Measurement is only meaningful when the unit is stated.",
        "apply": {
            "prompt": "A market map uses a scale of 1 cm to 5 m. Two stalls are 4 cm apart on the map. How far apart are they in the market?",
            "options": ["9 m", "20 m", "2 m"],
            "answer": 1,
            "why": "Each centimetre represents 5 m, so 4 cm represents 4 × 5 = 20 m. Adding the numbers instead of multiplying would treat the scale as a difference.",
        },
        "test": {
            "prompt": "Two similar rectangles have corresponding sides in the ratio 1:3. What is the ratio of their areas?",
            "options": ["1:3", "1:6", "1:9"],
            "answer": 2,
            "why": "Area scales with the square of the length ratio: (1:3)² = 1:9. The volume ratio of similar solids would be 1:27.",
        },
    },
    {
        "id": "angle",
        "name": "Angle",
        "matches": ["angle", "polygon", "circle theorem", "trig", "sine", "cosine", "elevation", "depression", "bearing", "distance", "midpoint"],
        "topics": ["math.angles_polygons", "math.circle_theorems", "math.trig_ratios", "math.sine_cosine_rules", "math.elevation_depression", "math.bearings"],
        "street": "An angle is how much somebody has turned, not how far they have travelled. Two people can walk the same distance and end up facing completely different directions.",
        "science": "An angle measures the turn between two lines meeting at a point, in degrees or radians. Angles on a straight line add to 180°, angles at a point add to 360°, and the interior angles of a triangle add to 180°. Bearings are measured clockwise from north.",
        "apply": {
            "prompt": "A mast stands 20 m from you and rises vertically. You look up at its top. Which trigonometric ratio connects the height, the distance and the angle of elevation?",
            "options": ["Sine, because it uses the hypotenuse", "Tangent, because it compares opposite and adjacent sides", "Cosine, because it compares adjacent and hypotenuse"],
            "answer": 1,
            "why": "The height is opposite the angle and the ground distance is adjacent, so tan θ = opposite/adjacent. Sine would need the sloping line of sight.",
        },
        "test": {
            "prompt": "A triangle has angles of 48° and 67°. What is the third angle?",
            "options": ["65°", "75°", "115°"],
            "answer": 0,
            "why": "Angles in a triangle add to 180°. 180 − 48 − 67 = 65°. Subtracting from 360 would be for angles at a point.",
        },
    },
    {
        "id": "base",
        "name": "Base",
        "matches": ["number base", "binary", "base ten", "base two"],
        "topics": ["math.number_bases"],
        "street": "One trader counts the same money as two hundred notes, five tens and no ones. Another counts it in market bundles of five. Same money, different writing. If nobody says which bundle, the figures start lying.",
        "science": "A base is how many different digits a positional system uses before it carries into the next place. Base ten uses 0-9; base two uses 0 and 1. The same quantity has different numerals in different bases, so a numeral without its base is ambiguous. Each place is worth the base raised to its position from the right.",
        "apply": {
            "prompt": "Mama Zainab's board reads 101101. She reads it as one hundred and one thousand, one hundred and one. Tunde says it is forty-five. Which reading can be defended?",
            "options": [
                "Tunde's, if the board is base two: 32 + 8 + 4 + 1 = 45",
                "Mama Zainab's, because digits always mean what they look like",
                "Neither; 101101 is not a valid numeral",
            ],
            "answer": 0,
            "why": "Without a base, 101101 is only symbols. In base two it is 32 + 8 + 4 + 1 = 45; in base ten it is one hundred and one thousand, one hundred and one. The base is part of the claim, not a detail added later.",
        },
        "test": {
            "prompt": "A customer converts 45 to base two and writes 101101. A friend reads 101101 in base ten and gets a different number. What does that show?",
            "options": [
                "One of them must be wrong because a number has one true form",
                "Both can be right: the base changes the value of the same digits",
                "The friend used a faulty calculator",
            ],
            "answer": 1,
            "why": "45 in base two is 101101. The same digits in base ten are a much larger quantity. Conversion preserves the amount, not the digit string, so the base has to travel with the numeral.",
        },
    },
    {
        "id": "cycle",
        "name": "Cycle",
        "matches": ["modular", "remainder", "clock"],
        "topics": ["math.modular_arithmetic"],
        "street": "The danfo clock on the wall has no thirteen. Eight plus nine hours later reads five, not seventeen. The wall keeps a cycle of twelve and throws the full turns away.",
        "science": "Modular arithmetic works on a fixed cycle of size n. Two integers are congruent mod n when their difference is a multiple of n, and the remainder is the position on that cycle. In mod 12, 8 + 9 = 17, which is congruent to 5 because one full turn of 12 has passed.",
        "apply": {
            "prompt": "A bus leaves every 7 minutes, starting at 6:00. It is 6:45. How long until the next bus, and what are you calculating?",
            "options": [
                "4 minutes: 45 leaves remainder 3, so 4 minutes remain in the cycle",
                "3 minutes: the remainder is the waiting time",
                "7 minutes: every cycle starts again from zero",
            ],
            "answer": 0,
            "why": "Buses at 6:42 and 6:49. 45 mod 7 = 3, meaning 3 minutes have passed since the last bus, so 7 - 3 = 4 minutes remain. The remainder is the position on the cycle, not always the waiting time.",
        },
        "test": {
            "prompt": "It is 10:00 on a 12-hour clock. What time is it 27 hours later?",
            "options": ["1:00", "2:00", "3:00"],
            "answer": 0,
            "why": "27 mod 12 = 3, so the clock moves three hours on from 10:00 to 1:00. The two full turns of twelve disappear because the clock only keeps the remainder.",
        },
    },
    {
        "id": "set",
        "name": "Set",
        "matches": ["sets", "venn", "union", "intersection"],
        "topics": ["math.sets"],
        "street": "A crew list is a set: names in, names out, and nobody counted twice. If Tunde rides with two crews, he is still one person; the overlap is where the two lists meet.",
        "science": "A set is a collection of distinct objects. The union joins the members of both sets, the intersection keeps only the members they share, and the complement is everything outside the set. Listing a member twice does not change membership.",
        "apply": {
            "prompt": "Crew A = {Tunde, Zainab, Ifeoma}. Crew B = {Tunde, Sani}. Who is in the intersection, and what does it mean for the run?",
            "options": [
                "Tunde; the only rider on both crews",
                "Tunde, Zainab, Ifeoma and Sani; everybody on either list",
                "Nobody; two crews cannot share a rider",
            ],
            "answer": 0,
            "why": "The intersection keeps shared members only, which is Tunde. Everyone on either list is the union, and shared membership is allowed, so the other two options misread the operation.",
        },
        "test": {
            "prompt": "A = {1, 2, 3} and B = {3, 4}. What is A union B?",
            "options": ["{1, 2, 3, 4}", "{3}", "{1, 2, 4}"],
            "answer": 0,
            "why": "The union gathers every distinct member: 1, 2, 3 and 4. The 3 is shared, so it is written once. {3} is the intersection, and the last option drops the shared member.",
        },
    },
    {
        "id": "stack",
        "name": "Stack",
        "matches": ["indices", "logarithm", "power", "exponent"],
        "topics": ["math.indices", "math.logarithms"],
        "street": "Crates outside the market stack in doubling layers: 1, 2, 4, 8. Ask how tall after five layers and you multiply. Ask how many layers to reach 32 and you are running the same relationship backwards.",
        "science": "An index records repeated multiplication: a^n means n factors of a. A logarithm asks the inverse question: log_a b is the exponent to which a must be raised to give b. They are two directions of one relationship, so a logarithm does not divide and an index does not add.",
        "apply": {
            "prompt": "A rumour doubles every hour. At 6 pm, 8 people know. How many know at 9 pm?",
            "options": ["64, because 8 x 2^3", "24, because 8 x 3", "512, because 8^3"],
            "answer": 0,
            "why": "Three hours pass, and each hour doubles the reach: 8 x 2 x 2 x 2 = 64. Multiplying by 3 treats doubling as adding, and 8^3 cubes the starting number instead of applying three doublings.",
        },
        "test": {
            "prompt": "2^k = 32. What is k, and which operation answers that question?",
            "options": ["k = 5, found with a logarithm", "k = 16, found by division", "k = 6, found by adding"],
            "answer": 0,
            "why": "2^5 = 32, so k = 5. A logarithm asks for the exponent that produces a value. Dividing 32 by 2 gives 16, which is one step of halving, not the number of factors.",
        },
    },
    {
        "id": "proof",
        "name": "Proof",
        "matches": ["algebra", "quadratic", "polynomial"],
        "topics": ["math.algebraic_expressions", "math.quadratic_equations", "math.polynomials"],
        "street": "Proof is the difference between 'I think say' and 'I can show you'. One is a feeling; the other survives being questioned.",
        "science": "In mathematics, a proof is a chain of valid steps from accepted facts to a conclusion. Each step must follow from the previous ones. Substituting a value back into an equation checks a candidate answer, but a general proof must hold for every value in the stated domain.",
        "apply": {
            "prompt": "You solve 2x + 3 = 11 and get x = 4. What is the strongest way to check it?",
            "options": ["Ask somebody else if 4 looks right", "Substitute x = 4 back into the original equation", "Try x = 5 and see whether it also works"],
            "answer": 1,
            "why": "Substitution tests the actual claim: 2(4) + 3 = 11. Trying another value does not verify the solution, and asking somebody is not a mathematical check.",
        },
        "test": {
            "prompt": "A student says: 'x² = 16, so x = 4.' What is missing from that reasoning?",
            "options": ["Nothing, because 4² is 16", "The negative root, x = −4", "A graph of the equation"],
            "answer": 1,
            "why": "Both 4 and −4 square to 16. Ignoring the negative root loses a valid solution, which matters for equations but not for a length.",
        },
    },
    {
        "id": "grid",
        "name": "Grid",
        "matches": ["matrix", "matrices", "coordinate", "distance", "midpoint", "transformation"],
        "topics": ["math.matrices", "math.straight_line", "math.distance_midpoint"],
        "street": "A grid is how a bus park works: every position has two numbers, and you cannot describe where you are with only one.",
        "science": "Coordinates locate a point using ordered numbers, usually (x, y). Vectors have magnitude and direction and can be added component by component. A matrix is a rectangular array of numbers that can represent a transformation, and matrix multiplication combines transformations in order.",
        "apply": {
            "prompt": "A point moves from (2, 3) to (6, 9). What is the midpoint of its path?",
            "options": ["(4, 6)", "(8, 12)", "(2, 3)"],
            "answer": 0,
            "why": "The midpoint averages the coordinates: ((2+6)/2, (3+9)/2) = (4, 6). Adding without dividing gives the far endpoint of a doubled journey.",
        },
        "test": {
            "prompt": "Vector a = (3, 1) and vector b = (−1, 4). What is a + b?",
            "options": ["(2, 5)", "(4, −3)", "(3, 4)"],
            "answer": 0,
            "why": "Add corresponding components: 3 + (−1) = 2 and 1 + 4 = 5. Vectors combine by component, not by multiplying the pairs.",
        },
    },
    {
        "id": "word",
        "name": "Word",
        "matches": ["vocabulary", "synonym", "antonym", "idiom", "collocation", "figurative", "word formation", "lexis"],
        "topics": ["engl.vocabulary_fields", "engl.synonyms_antonyms", "engl.idioms", "engl.figurative_language", "engl.word_formation"],
        "street": "A word is not just a sound. It carries a whole attitude into the room with it. 'Thrifty' and 'stingy' can describe the same behaviour and still start different fights.",
        "science": "Word meaning has denotation, the literal dictionary sense, and connotation, the associations a word carries. Synonyms share a core meaning but often differ in register, intensity or connotation. Idioms are fixed expressions whose meaning is not built from the literal words alone.",
        "apply": {
            "prompt": "A notice says a student is 'thrifty'. Another says the same student is 'stingy'. What is the main difference?",
            "options": ["Their denotation is completely different", "Their connotation and attitude differ", "One is a verb and one is a noun"],
            "answer": 1,
            "why": "Both describe careful spending, but 'thrifty' is approving and 'stingy' is critical. The connotation changes how the reader feels about the same fact.",
        },
        "test": {
            "prompt": "'The room was a zoo.' Which statement is accurate?",
            "options": ["It is literal: animals were present", "It is metaphorical: the room was chaotic", "It is an idiom that means the room was empty"],
            "answer": 1,
            "why": "The comparison is figurative, not literal. The word 'zoo' carries the idea of noise and disorder into the description of the room.",
        },
    },
    {
        "id": "grammar",
        "name": "Structure",
        "matches": ["noun", "pronoun", "verb", "tense", "concord", "adjective", "adverb", "preposition", "conjunction", "article", "determiner", "phrase", "clause", "sentence", "question tag", "reported speech", "passive", "conditional", "modal", "punctuation"],
        "topics": ["engl.nouns_pronouns", "engl.verbs_tenses", "engl.concord", "engl.adjectives_adverbs", "engl.prepositions", "engl.conjunctions", "engl.articles_determiners", "engl.phrases_clauses", "engl.sentence_types", "engl.question_tags", "engl.reported_speech", "engl.passive_voice", "engl.conditionals", "engl.modals", "engl.punctuation"],
        "street": "Structure is the way a sentence carries its own weight. Move one word and the whole thing leans the wrong way.",
        "science": "Grammar describes how words combine into phrases, clauses and sentences. Concord means subjects and verbs agree in number and person. Tense locates an action in time, while aspect shows whether it is complete or continuing. Punctuation marks boundaries and relationships that speech carries with pauses and stress.",
        "apply": {
            "prompt": "Which sentence is grammatically correct?",
            "options": ["The list of names were on the board.", "The list of names was on the board.", "The list of names been on the board."],
            "answer": 1,
            "why": "The subject is 'list', which is singular, so the verb is 'was'. 'Names' is inside a prepositional phrase and does not control the verb.",
        },
        "test": {
            "prompt": "'She said she ___ coming.' Which option correctly reports a present intention?",
            "options": ["is", "was", "were"],
            "answer": 1,
            "why": "In reported speech, a present tense usually shifts back: 'I am coming' becomes 'she said she was coming'. Keeping 'is' is possible only when the situation is still true and the speaker chooses to emphasise that.",
        },
    },
    {
        "id": "read",
        "name": "Read",
        "matches": ["comprehension", "summary", "register", "tone"],
        "topics": ["engl.comprehension_strategies", "engl.summary_writing", "engl.register_tone"],
        "street": "Reading is not moving your eyes across the page. It is working out what the writer is doing, and what they are hoping you will not notice.",
        "science": "Comprehension means extracting stated and implied meaning from a text. A summary states the main ideas in your own words, in the required number of sentences, leaving out examples and repetition. Register is the level of formality appropriate to the audience and purpose.",
        "apply": {
            "prompt": "A passage describes a long queue, a broken generator and a crowd that keeps checking the time. Which summary sentence is best?",
            "options": ["People were waiting and there was a generator.", "A delayed departure left passengers frustrated in the heat.", "The writer uses many details about the queue and the time."],
            "answer": 1,
            "why": "A summary names the main idea rather than listing details or commenting on technique. The details exist to support the point about delay and frustration.",
        },
        "test": {
            "prompt": "A writer says 'some people might argue' before presenting their own view. What is this move doing?",
            "options": ["It reports a fact without evaluation", "It distances the writer from a view before answering it", "It proves that the opposite view is correct"],
            "answer": 1,
            "why": "The phrase signals a counter-argument the writer intends to address. Recognising that structure matters more than memorising the sentence.",
        },
    },
    {
        "id": "story",
        "name": "Story",
        "matches": ["narrative", "essay", "letter", "writing", "argumentative", "expository", "formal", "informal"],
        "topics": ["engl.narrative_essay", "engl.argumentative_essay", "engl.expository_essay", "engl.formal_letter", "engl.informal_letter"],
        "street": "A story is not a list of things that happened. It is a person wanting something, something standing in the way, and what it costs them to keep going.",
        "science": "A narrative is organised around a situation, a complication and a resolution, with a consistent point of view and tense. An argument presents a thesis, supports it with reasons and evidence, and answers a counter-argument. Formal letters follow a fixed layout and a formal register; informal letters allow a personal tone.",
        "apply": {
            "prompt": "You are writing a letter to a bus company about a lost bag. Which opening is most appropriate?",
            "options": ["Hey guys, so my bag disappeared lol", "Dear Sir/Madam, I am writing to report a lost bag on your Lagos route.", "Listen, this company has been cheating people for years."],
            "answer": 1,
            "why": "A formal complaint uses a formal address, states the purpose clearly, and stays calm. The other openings are either too casual or hostile before the facts are established.",
        },
        "test": {
            "prompt": "A narrative describes a character who wants to win a debate but freezes on stage. Which part is the complication?",
            "options": ["The character wanting to win", "The moment the character freezes", "The description of the hall"],
            "answer": 1,
            "why": "The complication is the obstacle that disrupts the desire. The freeze creates the tension the rest of the story must resolve.",
        },
    },
    {
        "id": "sound",
        "name": "Sound",
        "matches": ["vowel", "consonant", "stress", "intonation", "oral"],
        "topics": ["engl.vowel_sounds", "engl.consonant_sounds", "engl.stress_intonation"],
        "street": "Stress is what tells people which part of your sentence they should care about. Say the same words flat and the meaning goes missing.",
        "science": "English vowels are distinguished by tongue height, tongue position and lip shape. Consonants are classified by place and manner of articulation and by voicing. Stress is the relative emphasis on a syllable, and intonation is the pattern of pitch across an utterance; both can change meaning.",
        "apply": {
            "prompt": "You say 'I did not take your book' with strong stress on 'your'. What are you emphasising?",
            "options": ["That you did not take it at all", "That the book belongs to the other person, not to you", "That the action happened in the past"],
            "answer": 1,
            "why": "Stress narrows the contrast. Emphasising 'your' contrasts ownership; emphasising 'not' would deny the action, and 'did' would insist on the past tense.",
        },
        "test": {
            "prompt": "Which pair differs only by a single vowel sound in standard English?",
            "options": ["ship / sheep", "ship / shop", "ship / chip"],
            "answer": 0,
            "why": "'Ship' and 'sheep' differ in one vowel sound, /ɪ/ versus /iː/. 'Chip' differs in the initial consonant, and 'shop' in the vowel, but 'ship/sheep' is the classic minimal pair.",
        },
    },
    {
        "id": "cell",
        "name": "Cell",
        "matches": ["cell", "organelle", "characteristics", "classification"],
        "topics": ["bio.cell_structure", "bio.characteristics", "bio.cell_division"],
        "street": "A cell is a whole compound in miniature: walls, gates, a generator, a kitchen, a records office and a security post, all doing different jobs in one small space.",
        "science": "A cell is the basic structural and functional unit of living things. The nucleus holds genetic material and controls activity. Mitochondria release energy through respiration; chloroplasts carry out photosynthesis in plant cells; ribosomes build proteins. Plant cells also have a cellulose cell wall and a large permanent vacuole, which animal cells lack.",
        "apply": {
            "prompt": "A plant cell is given a drug that stops its chloroplasts working. Which process fails first?",
            "options": ["Respiration", "Photosynthesis", "Protein synthesis"],
          "answer": 1,
            "why": "Chloroplasts contain chlorophyll and are the site of photosynthesis. Mitochondria handle respiration and ribosomes handle protein synthesis, so those would not fail first.",
        },
        "test": {
            "prompt": "Which structure is present in a plant cell but absent in an animal cell?",
            "options": ["Cell membrane", "Cellulose cell wall", "Nucleus"],
            "answer": 1,
            "why": "Both cell types have a membrane and a nucleus. A cellulose cell wall is characteristic of plant cells, along with a large permanent vacuole and chloroplasts in photosynthesising cells.",
        },
    },
    {
        "id": "fuel",
        "name": "Fuel",
        "matches": ["photosynthesis", "respiration", "nutrition", "mineral"],
        "topics": ["bio.photosynthesis", "bio.respiration", "bio.animal_nutrition", "bio.mineral_nutrition"],
        "street": "Fuel is what keeps the compound running. Somebody has to buy it, somebody has to store it, and somebody has to deal with what is left after it burns.",
        "science": "Photosynthesis uses light energy to convert carbon dioxide and water into glucose and oxygen in chloroplasts. Respiration releases energy from glucose, using oxygen in aerobic respiration and producing carbon dioxide and water. Excretion removes metabolic waste, while homeostasis keeps internal conditions stable.",
        "apply": {
            "prompt": "A plant is kept in a sealed clear box with water and carbon dioxide but no light. What happens to photosynthesis?",
            "options": ["It continues because carbon dioxide is present", "It stops because light is needed to drive it", "It speeds up because the box is sealed"],
            "answer": 1,
            "why": "Photosynthesis needs light energy, not just the raw materials. Without light the light-dependent stage cannot run, even though carbon dioxide and water are available.",
        },
        "test": {
            "prompt": "During vigorous exercise, muscles may respire anaerobically. What is produced in human muscle cells?",
            "options": ["Ethanol and carbon dioxide", "Lactic acid", "Only oxygen"],
            "answer": 1,
            "why": "Human muscle cells produce lactic acid during anaerobic respiration. Yeast produces ethanol and carbon dioxide; oxygen is a reactant, not a product.",
        },
    },
    {
        "id": "signal",
        "name": "Signal",
        "matches": ["nervous", "hormone", "coordination", "control"],
        "topics": ["bio.nervous_system", "bio.hormones"],
        "street": "A signal is how one part of the compound tells another part to move now, without everybody shouting at once.",
        "science": "The nervous system transmits electrical impulses along neurons and communicates across synapses with neurotransmitters. Reflex actions are rapid, involuntary responses that bypass conscious decision-making. The endocrine system uses hormones carried in the blood; hormones are slower but can act for longer and affect several organs.",
        "apply": {
            "prompt": "You touch a hot pot and pull your hand away before you feel the pain. Which explains the speed?",
            "options": ["The brain consciously decided very quickly", "A reflex arc routed the response through the spinal cord", "The skin repaired itself instantly"],
            "answer": 1,
            "why": "A reflex arc sends the impulse to the spinal cord and straight back out, so the response is faster than a conscious decision. The brain receives the signal too, which is why you feel it just after.",
        },
        "test": {
            "prompt": "After a meal, blood glucose rises. Which hormone lowers it?",
            "options": ["Adrenaline", "Insulin", "Testosterone"],
            "answer": 1,
            "why": "Insulin, released by the pancreas, increases glucose uptake and storage, lowering blood glucose. Adrenaline raises it; testosterone is not the main glucose regulator.",
        },
    },
    {
        "id": "gene",
        "name": "Gene",
        "matches": ["genetic", "mendel", "chromosome", "variation", "evolution", "adaptation"],
        "topics": ["bio.mendelian_genetics", "bio.chromosomes_variation", "bio.evolution"],
        "street": "A gene is the family resemblance that skipped one person and landed on another. It is information passed on without anybody writing it down.",
        "science": "A gene is a section of DNA that codes for a protein or trait. Alleles are alternative versions of a gene; an organism may be homozygous or heterozygous. In complete dominance, the dominant allele is expressed in the heterozygote. Evolution is a change in allele frequencies in a population over generations, driven by variation, selection, mutation, gene flow and genetic drift.",
        "apply": {
            "prompt": "Two parents are both heterozygous for a dominant trait (Tt). What fraction of their children are expected to show the recessive trait?",
            "options": ["One quarter", "One half", "None"],
            "answer": 0,
            "why": "A Tt × Tt cross gives TT, Tt, Tt and tt. Only tt, one of four outcomes, shows the recessive trait, so the expected fraction is 1/4.",
        },
        "test": {
            "prompt": "A population of insects becomes resistant to a pesticide over several generations. Which explanation fits evolution by natural selection?",
            "options": ["Individual insects decided to become resistant", "Resistant variants survived and reproduced more", "The pesticide taught the insects a new gene"],
            "answer": 1,
            "why": "Variation existed before the pesticide. Resistant individuals survived and passed on their alleles, so resistance became more common. Acquired changes are not inherited this way.",
        },
    },
    {
        "id": "web",
        "name": "Web",
        "matches": ["ecosystem", "ecological", "nutrient cycle", "conservation", "population"],
        "topics": ["bio.ecosystem_energy", "bio.ecological_factors", "bio.nutrient_cycles", "bio.conservation"],
        "street": "A web is why you cannot fix one part of a compound and ignore the rest. Pull one thread and something three houses away feels it.",
        "science": "An ecosystem is a community of organisms interacting with one another and with their physical environment. Energy enters through producers and is lost as heat at each trophic level, so food chains rarely have more than four or five links. Nutrient cycles such as the carbon and nitrogen cycles recycle matter rather than energy.",
        "apply": {
          "prompt": "A farmer removes all the snakes from a field. What is the most likely short-term effect?",
          "options": ["The crops grow faster because there are fewer animals", "Rodent numbers rise because their predator is gone", "The soil gains more nitrogen immediately"],
          "answer": 1,
          "why": "Snakes are predators of rodents. Removing them releases rodent populations from predation, which can damage crops. The effect travels through the food web.",
        },
        "test": {
            "prompt": "Why is only about 10% of energy passed from one trophic level to the next?",
            "options": ["Most energy is lost as heat and used in life processes", "Predators do not eat enough", "Energy is destroyed completely at each level"],
            "answer": 0,
            "why": "Organisms use energy for respiration, movement and maintenance, and much is lost as heat. Energy is not destroyed; it is transferred and dissipated, which limits food chain length.",
        },
    },
    {
        "id": "defence",
        "name": "Defence",
        "matches": ["immunity", "vaccination", "microorganism", "disease", "biotechnology", "industry"],
        "topics": ["bio.immunity", "bio.microorganisms", "bio.biotechnology"],
        "street": "Defence is not only walls. It is the gate man who remembers faces, the neighbour who raises an alarm, and the record book that makes the next attack easier to stop.",
        "science": "The immune system defends against pathogens using physical barriers, innate responses such as inflammation and phagocytosis, and adaptive responses involving B cells, T cells and antibodies. Vaccination exposes the body to a harmless antigen so memory cells form before the real infection. Not all microorganisms are harmful; many are used in food production, medicine and waste treatment.",
        "apply": {
            "prompt": "A vaccine contains a weakened or inactivated pathogen. Why does it not usually cause the disease?",
            "options": ["It contains no antigens at all", "It cannot reproduce enough to cause illness but still triggers an immune response", "It destroys all bacteria in the body immediately"],
            "answer": 1,
            "why": "The antigen is present enough to stimulate an immune response and memory cells, but the pathogen is weakened or killed so it cannot establish the disease. That is the principle of vaccination.",
        },
        "test": {
            "prompt": "Which is a useful role of microorganisms?",
            "options": ["Producing antibiotics and fermenting food", "Causing every known disease", "Preventing all genetic variation"],
            "answer": 0,
            "why": "Microorganisms are used to make antibiotics, yoghurt, bread, ethanol and more. Only some are pathogens, which is why the useful roles matter.",
        },
    },
    {
        "id": "mixture",
        "name": "Mixture",
        "matches": ["solution", "solubility", "water", "hardness"],
        "topics": ["chem.solutions_solubility", "chem.water_hardness"],
        "street": "A mixture is a room full of people who are together but not joined. You can separate them without breaking anybody.",
        "science": "A mixture contains two or more substances not chemically combined, so each keeps its own properties. Filtration separates an insoluble solid from a liquid, distillation separates liquids by boiling point, and crystallisation recovers a dissolved solid. A solution is a homogeneous mixture of solute and solvent.",
        "apply": {
            "prompt": "You have muddy water and want clear water without dissolving anything new into it. Which method fits first?",
            "options": ["Filtration, because the mud is an insoluble solid", "Distillation, because water must be boiled", "Evaporation, because you want to keep the water"],
            "answer": 0,
            "why": "Filtration traps insoluble solids while the liquid passes through. Distillation would also work but is unnecessary for mud, and evaporation would lose the water you want to keep.",
        },
        "test": {
            "prompt": "Salt is dissolved in water. Which method recovers the solid salt?",
            "options": ["Filtration", "Evaporation or crystallisation", "Decantation"],
            "answer": 1,
            "why": "Dissolved salt passes through filter paper, so filtration will not separate it. Evaporating the water leaves the salt behind.",
        },
    },
    {
        "id": "acid",
        "name": "Acid",
        "matches": ["acid", "base", "salt", "titration", "ph", "indicator", "neutralisation"],
        "topics": ["chem.acids_bases", "chem.salts_titration", "chem.ph_indicators"],
        "street": "Acid is the friend whose comment cuts through the whole group chat. A base is the one who calms it down. Together they cancel out, but they leave something new behind.",
        "science": "An acid donates protons (H⁺) in aqueous solution; a base accepts them. The pH scale runs from 0 to 14, with values below 7 acidic, 7 neutral and above 7 basic. Neutralisation is the reaction of an acid with a base to form a salt and water. Titration uses a solution of known concentration to find an unknown one.",
        "apply": {
            "prompt": "A farmer's soil tests at pH 4.5. Which treatment is chemically appropriate?",
            "options": ["Add lime, a base, to raise the pH", "Add vinegar, an acid, to lower the pH", "Add pure water until the pH becomes 7"],
            "answer": 0,
            "why": "pH 4.5 is acidic, so a base such as lime neutralises some of the acidity and raises the pH. Adding acid would make it worse, and dilution alone would not reliably fix the soil.",
        },
        "test": {
            "prompt": "A solution turns universal indicator green. What is its approximate pH?",
            "options": ["About 1", "About 7", "About 13"],
            "answer": 1,
          "why": "Green on universal indicator is around pH 7, which is neutral. Red would be strongly acidic and violet strongly basic.",
        },
    },
    {
        "id": "mole",
        "name": "The Mole",
        "matches": ["mole", "stoichiometry", "molar", "gas laws", "yield"],
        "topics": ["chem.mole_concept", "chem.stoichiometry", "chem.gas_laws_chem"],
        "street": "The mole is how a market measures bulk without counting every grain. Nobody counts a bag of rice grain by grain; they weigh it, and everybody agrees on the unit.",
        "science": "A mole is the amount of substance containing 6.02 × 10²³ particles, the Avogadro constant. Moles = mass / molar mass. In a balanced equation, coefficients give the mole ratio. At room temperature and pressure, one mole of any gas occupies about 24 dm³.",
        "apply": {
            "prompt": "How many moles are in 36 g of water? (Molar mass of water = 18 g/mol)",
            "options": ["0.5 mol", "2 mol", "18 mol"],
            "answer": 1,
            "why": "Moles = mass / molar mass = 36 / 18 = 2 mol. Dividing by the molar mass converts grams into amount of substance.",
        },
        "test": {
            "prompt": "2H₂ + O₂ → 2H₂O. If 4 mol of H₂ reacts completely, how many moles of water form?",
            "options": ["2 mol", "4 mol", "8 mol"],
            "answer": 1,
            "why": "The equation says 2 mol H₂ gives 2 mol H₂O, a 1:1 ratio. So 4 mol H₂ gives 4 mol water. Oxygen is not the limiting factor here.",
        },
    },
    {
        "id": "chain",
        "name": "Chain",
        "matches": ["alkane", "alkene", "alkanol", "alcohol", "carboxylic", "ester", "soap", "detergent", "polymer", "organic"],
        "topics": ["chem.alkanes", "chem.alkenes", "chem.alcohols", "chem.carboxylic_acids", "chem.soaps", "chem.polymers"],
        "street": "A chain is a group of friends who keep the same shape while the ones at the end change the mood of the whole group.",
        "science": "Organic chemistry studies carbon compounds. Alkanes are saturated hydrocarbons with single bonds; alkenes contain a C=C double bond and are unsaturated. Alcohols contain an –OH group, carboxylic acids contain –COOH, and esters form from an alcohol plus a carboxylic acid. Polymers are long chains built from repeating monomers.",
        "apply": {
          "prompt": "A compound decolourises bromine water quickly. What does that suggest about it?",
            "options": ["It is a saturated alkane", "It contains a C=C double bond", "It is a carboxylic acid"],
            "answer": 1,
            "why": "Alkenes decolourise bromine water by addition across the double bond. Alkanes do not react this way in the dark, and acidity alone does not explain the observation.",
        },
        "test": {
            "prompt": "Which pair can react to form an ester?",
            "options": ["An alcohol and a carboxylic acid", "An alkane and water", "A metal and an alkene"],
            "answer": 0,
            "why": "Esterification joins an alcohol and a carboxylic acid, usually with an acid catalyst, releasing water. The other pairs do not form esters.",
        },
    },
    {
        "id": "metal",
        "name": "Metal",
        "matches": ["metal", "alloy", "corrosion", "extraction"],
        "topics": ["chem.metals_extraction", "chem.alloys_corrosion"],
        "street": "Metal is the friend who can take heat without complaining, but leave them outside in the rain and they will quietly change on you.",
        "science": "Metals are malleable, ductile and good conductors. Reactivity determines extraction: very reactive metals are obtained by electrolysis, while less reactive ones can be reduced with carbon. Alloys mix metals to improve properties. Corrosion, such as rusting, is an oxidation process; barrier methods and sacrificial protection slow it.",
        "apply": {
            "prompt": "An iron gate is rusting near the road. Which method protects it while still letting it be painted later?",
            "options": ["Coat it with oil and leave it uncovered", "Paint or galvanise it to keep oxygen and water away", "Store it in water overnight"],
            "answer": 1,
            "why": "Rusting needs oxygen and water. Painting or galvanising forms a barrier; galvanising also provides sacrificial protection if the coating is scratched. Water accelerates rusting.",
        },
        "test": {
            "prompt": "Why is aluminium extracted by electrolysis rather than by heating with carbon?",
            "options": ["Aluminium is too reactive for carbon reduction", "Aluminium is a non-metal", "Carbon reacts with aluminium to make a stronger metal"],
            "answer": 0,
            "why": "Aluminium is high in the reactivity series, so carbon cannot reduce its oxide effectively. Electrolysis of molten aluminium oxide supplies the needed energy.",
        },
    },
    {
        "id": "decay",
        "name": "Decay",
        "matches": ["radioactiv", "half-life", "nuclear"],
        "topics": ["phys.radioactivity"],
        "street": "Decay is the slow forgetting of a rumour. It never disappears all at once; every period, half of what is left goes quiet.",
        "science": "Radioactive decay is the spontaneous emission of particles or radiation from unstable nuclei. It is random for an individual nucleus but predictable for a large sample. Half-life is the time for half the nuclei in a sample to decay. Activity is measured in becquerels, one decay per second.",
        "apply": {
            "prompt": "A sample has a half-life of 5 days. After 15 days, what fraction of the original radioactive nuclei remains?",
            "options": ["One half", "One eighth", "One third"],
            "answer": 1,
            "why": "15 days is three half-lives. Each halves the remainder: 1 → 1/2 → 1/4 → 1/8. Dividing by three would confuse half-life with a linear rate.",
        },
        "test": {
            "prompt": "A source is left for four half-lives. What fraction of its original activity remains?",
            "options": ["1/4", "1/8", "1/16"],
            "answer": 2,
            "why": "After n half-lives the fraction is (1/2)ⁿ. For n = 4, that is 1/16. Activity follows the same exponential pattern as the number of undecayed nuclei.",
        },
    },
    {
        "id": "light",
        "name": "Light",
        "matches": ["light", "reflection", "refraction", "lens", "optical", "eye", "mirror"],
        "topics": ["phys.reflection_light", "phys.refraction_lenses", "phys.optical_instruments"],
        "street": "Light is the reason you can see a problem before you touch it. Change the angle and the same thing looks completely different.",
        "science": "Light travels in straight lines in a uniform medium. Reflection follows the law that the angle of incidence equals the angle of reflection. Refraction occurs when light changes speed at a boundary, bending toward the normal when it slows. Lenses use refraction to converge or diverge light and form images.",
        "apply": {
            "prompt": "A straw looks bent at the surface of a glass of water. What causes it?",
            "options": ["The water pushes the straw sideways", "Light from the straw bends as it leaves water and enters air", "The straw is actually bent below the surface"],
            "answer": 1,
            "why": "Light changes speed at the water-air boundary and refracts, so the image of the submerged part appears displaced. The straw itself is straight.",
        },
        "test": {
            "prompt": "A ray hits a plane mirror at 30° to the normal. What is the angle of reflection?",
            "options": ["30°", "60°", "90°"],
            "answer": 0,
            "why": "The angle of incidence equals the angle of reflection, and both are measured from the normal. So the reflected ray is also 30° from the normal.",
        },
    },
    {
        "id": "growth",
        "name": "Growth",
        "matches": ["reproduction", "growth", "development", "biotechnology", "industry"],
        "topics": ["bio.plant_reproduction", "bio.animal_reproduction", "bio.human_reproduction", "bio.growth_development", "bio.biotechnology"],
        "street": "Growth is not just getting bigger. It is getting organised enough to do something you could not do before.",
        "science": "Growth is a permanent increase in size and mass, often through cell division and cell enlargement. Development is the process of becoming more specialised and complex. Reproduction produces new individuals: sexual reproduction involves gametes and genetic variation, while asexual reproduction produces genetically identical offspring.",
        "apply": {
          "prompt": "A farmer wants many identical banana plants quickly. Which method fits best?",
            "options": ["Sexual reproduction from seed", "Asexual reproduction such as suckers or tissue culture", "Cross-pollination with a wild variety"],
            "answer": 1,
            "why": "Asexual reproduction produces genetically identical offspring and is faster for a uniform crop. Sexual reproduction introduces variation, which is useful for breeding but not for copying one plant exactly.",
        },
        "test": {
            "prompt": "Which statement about growth is accurate?",
            "options": ["Growth is always just an increase in cell number", "Growth can occur by cell division and cell enlargement", "Development and growth mean exactly the same thing"],
            "answer": 1,
          "why": "Growth can happen through more cells or larger cells. Development is different: it is the increase in complexity and specialisation.",
        },
    },
    {
        "id": "pattern",
        "name": "Pattern",
        "matches": ["periodicity", "periodic", "classification", "groups", "trends"],
        "topics": ["chem.periodicity", "bio.characteristics"],
        "street": "A pattern is what lets you predict the next person in a queue without asking their name. You recognise the order, then you use it.",
        "science": "The periodic table arranges elements by increasing atomic number. Elements in the same group have the same number of outer-shell electrons and similar chemical properties. Across a period, atomic radius generally decreases and ionisation energy generally increases, with exceptions at group boundaries.",
        "apply": {
            "prompt": "Two elements are in the same group of the periodic table. What do they most likely share?",
            "options": ["The same number of outer-shell electrons", "The same atomic mass", "The same number of neutrons"],
            "answer": 0,
            "why": "Group members share outer-shell electron arrangements, which is why their chemical behaviour is similar. Mass and neutron number vary between elements.",
        },
        "test": {
            "prompt": "Going across a period from left to right, what generally happens to atomic radius?",
            "options": ["It increases", "It decreases", "It stays exactly the same"],
            "answer": 1,
          "why": "Nuclear charge increases while electrons enter the same shell, pulling them closer, so the radius generally decreases across a period.",
        },
    },

    {
        "id": "sieve",
        "name": "Separation",
        "matches": ["separation", "filtration", "distillation", "chromatography", "mixture"],
        "topics": ["chem.matter_separation"],
        "street": (
            "Garri comes out of the sieve with the chaff left behind. Palm wine goes through cloth "
            "and the sediment stays. Nobody taught the sieve chemistry; it just knows that two "
            "things which behave differently can be pulled apart."
        ),
        "science": (
            "Separation techniques use a difference in physical properties, not a chemical change. "
            "Filtration traps an insoluble solid on filter paper. Evaporation removes the solvent "
            "and leaves a dissolved solid. Simple distillation boils off a liquid and condenses it, "
            "which works when the boiling points are far apart. Chromatography separates substances "
            "by how far they travel up a stationary phase. A magnet separates iron from sand."
        ),
        "apply": {
            "prompt": "A trader has salt mixed with sand and wants the salt back. Water is available. Which order actually works?",
            "options": [
                "Filter first, then evaporate the filtrate",
                "Evaporate first, then filter the residue",
                "Use a magnet to pull the salt out",
            ],
            "answer": 0,
            "why": "Salt dissolves, sand does not. Filtering removes the sand, and evaporating the clear filtrate leaves the salt. Evaporating first just leaves a salty sandy crust, and salt is not magnetic.",
        },
        "test": {
            "prompt": "Two clear liquids are mixed and form one clear liquid. Distillation gives two fractions at 78 \u00b0C and 100 \u00b0C. What have you separated?",
            "options": [
                "A mixture of two liquids with different boiling points",
                "A new compound formed by the mixing",
                "A suspension of one liquid in the other",
            ],
            "answer": 0,
            "why": "Two fractions at two fixed boiling points mean two liquids were present and physically separated. A new compound would not come apart at the original boiling points.",
        },
    },
    {
        "id": "shell",
        "name": "The Household",
        "matches": ["atomic structure", "isotope", "atom"],
        "topics": ["chem.atomic_structure", "phys.atomic_structure"],
        "street": (
            "Think of an atom as a household with a landlord at the centre and tenants arranged in "
            "rings outside. The number of landlords is the family name. The number of people in the "
            "house is the weight. Two houses can share a name and still carry different weights."
        ),
        "science": (
            "The proton number (atomic number, Z) fixes which element an atom is. The nucleon number "
            "(mass number, A) counts protons plus neutrons. Isotopes are atoms of the same element "
            "with different numbers of neutrons, so they have the same Z and different A. Electrons "
            "occupy shells around the nucleus, and the electron arrangement explains chemical "
            "behaviour."
        ),
        "apply": {
            "prompt": "Atom X has 11 protons, 12 neutrons and 11 electrons. Atom Y has 11 protons, 13 neutrons and 11 electrons. What are they?",
            "options": [
                "Different elements, because their masses differ",
                "Isotopes of the same element",
                "Ions of two different elements",
            ],
            "answer": 1,
            "why": "Both have 11 protons, so both are sodium. They differ only in neutron number, which makes them isotopes. The 11 electrons also mean both are neutral, not ions.",
        },
        "test": {
            "prompt": "An ion has 17 protons, 18 neutrons and 18 electrons. What is its charge and its mass number?",
            "options": ["-1 and 35", "+1 and 35", "-1 and 36"],
            "answer": 0,
            "why": "Charge is protons minus electrons: 17 - 18 = -1. Mass number counts protons and neutrons only: 17 + 18 = 35. Electrons add almost no mass, so they do not change A.",
        },
    },
    {
        "id": "cut",
        "name": "The Same Loaf",
        "matches": ["fraction", "decimal", "approximation"],
        "topics": ["math.fractions_decimals"],
        "street": (
            "Half a loaf is not a smaller bread. It is the same bread, cut, and the cut can be said "
            "three ways: one half, 0.5, fifty per cent. An approximation is when you round the price "
            "to the nearest naira because nobody carries kobo in the rain."
        ),
        "science": (
            "A fraction, a decimal and a percentage are three numerals for one rational value. "
            "Converting is exact: divide numerator by denominator, or multiply by 100 for a "
            "percentage. Approximating means replacing a value with a nearby one to a stated degree "
            "of accuracy, and the error is the difference between them. Rounding rules decide the "
            "last digit kept."
        ),
        "apply": {
            "prompt": "A stall sells 3/8 of a bag of rice to one customer and 0.25 of the same bag to another. How much is left?",
            "options": ["3/8", "1/2", "5/8"],
            "answer": 0,
            "why": "3/8 = 0.375 and 0.25 = 2/8, so 5/8 is sold and 3/8 remains. Converting both to eighths is what makes the comparison possible.",
        },
        "test": {
            "prompt": "A fare of \u20a61,247 is shared equally by 8 riders, rounded to the nearest naira. What does each rider pay, and what is the rounding error?",
            "options": ["\u20a6156, error \u20a61", "\u20a6156, error \u20a60.13", "\u20a6155, error \u20a67"],
            "answer": 0,
            "why": "1247/8 = 155.875, which rounds to 156. The error is 156 - 155.875 = 0.125, about 13 kobo, not one naira. Check the arithmetic before choosing the error.",
        },
    },
    {
        "id": "queue",
        "name": "The Queue Rule",
        "matches": ["sequence", "series", "arithmetic progression", "geometric progression"],
        "topics": ["math.sequences_series"],
        "street": (
            "The Nightline queue moves by a rule: two people join, then four, then six. Once you can "
            "state the rule, you can tell me who is standing at position twenty without counting "
            "twenty heads. The sum of the whole queue is a different question from the person at the end."
        ),
        "science": (
            "A sequence is an ordered list generated by a rule; a series is the sum of its terms. "
            "In an arithmetic progression the difference between consecutive terms is constant, so "
            "the nth term is a + (n-1)d and the sum of n terms is n/2[2a + (n-1)d]. In a geometric "
            "progression each term is multiplied by a constant ratio r, so the nth term is ar^(n-1)."
        ),
        "apply": {
            "prompt": "A queue starts with 3 people and gains 4 more at each stage. How many people are in the queue at stage 10?",
            "options": ["39", "43", "40"],
            "answer": 0,
            "why": "a = 3, d = 4, so the 10th term is 3 + (10-1)4 = 3 + 36 = 39. The number of jumps is one fewer than the stage number, which is where most errors happen.",
        },
        "test": {
            "prompt": "A savings scheme pays \u20a6500 in week 1 and increases by \u20a6200 each week. What is the total after 6 weeks?",
            "options": ["\u20a66,000", "\u20a63,600", "\u20a65,400"],
            "answer": 0,
            "why": "This is an arithmetic series with a = 500, d = 200, n = 6: S = 6/2[2(500) + 5(200)] = 3(1000 + 1000) = \u20a66,000. The series sum is not the same as the sixth week's payment.",
        },
    },
    {
        "id": "exact",
        "name": "The Tile Diagonal",
        "matches": ["surds", "irrational", "radical"],
        "topics": ["math.surds"],
        "street": (
            "Measure a square tile across the middle and the tape never lands on a tidy number. "
            "1.414 is a guess that keeps going. \u221a2 is the exact name of the length, and the "
            "exact name is what survives when the tape is put away."
        ),
        "science": (
            "A surd is an irrational root, such as \u221a2 or \u221a3, that cannot be written as a "
            "finite fraction of integers. Its decimal expansion never terminates or repeats, so any "
            "decimal you write is an approximation. Surds are simplified by factoring out perfect "
            "squares, and expressions are rationalised by multiplying by a conjugate so the "
            "denominator becomes rational."
        ),
        "apply": {
            "prompt": "Simplify \u221a50.",
            "options": ["5\u221a2", "25\u221a2", "2\u221a5"],
            "answer": 0,
            "why": "\u221a50 = \u221a(25 \u00d7 2) = \u221a25 \u00d7 \u221a2 = 5\u221a2. You take the root of the perfect square out, not the square itself.",
        },
        "test": {
            "prompt": "Why is 1.4142 not exactly \u221a2?",
            "options": [
                "Because \u221a2 is irrational, so no finite decimal equals it",
                "Because 1.4142 is too small to be a square root",
                "Because \u221a2 is a fraction with a large denominator",
            ],
            "answer": 0,
            "why": "If \u221a2 were a finite decimal it would be rational, but squaring shows \u221a2 cannot be a fraction of integers. So 1.4142 is a useful approximation with a small error, not the value itself.",
        },
    },
    {
        "id": "works",
        "name": "The Works",
        "matches": ["nitrogen", "sulphur", "environmental chemistry", "pollution"],
        "topics": ["chem.nitrogen_compounds", "chem.sulphur_compounds", "chem.environmental"],
        "street": (
            "At S\u00e1b\u00e0 Works nothing is wasted and nothing is free: what leaves one pipe is "
            "the input of the next. Nitrogen is the quiet worker who will not join in unless pushed. "
            "Sulphur is the one that leaves a smell you cannot argue with, and the outfall is where "
            "the whole ward finds out what the shift did."
        ),
        "science": (
            "Nitrogen is unreactive because of its strong triple bond; the Haber process pushes it "
            "to react with hydrogen over an iron catalyst at high pressure to make ammonia, which "
            "becomes fertiliser. Sulphur burns to sulphur dioxide, which the Contact process oxidises "
            "to sulphur trioxide for sulphuric acid. Both oxides are acidic and contribute to acid "
            "rain, so effluent must be treated and monitored."
        ),
        "apply": {
            "prompt": "A plant releases sulphur dioxide into damp air near the creek. Which change is expected?",
            "options": [
                "The gas dissolves and forms acidic rain that lowers the water pH",
                "The gas becomes harmless because water neutralises it",
                "The gas settles as solid sulphur and disappears",
            ],
            "answer": 0,
            "why": "Sulphur dioxide is an acidic oxide. In damp air it forms sulphurous and then sulphuric acid, lowering the pH of rain and the creek. Water does not neutralise an acidic oxide; it helps it dissolve.",
        },
        "test": {
            "prompt": "Why does the Haber process use high pressure and an iron catalyst?",
            "options": [
                "Pressure favours the smaller-volume ammonia side and iron speeds the rate",
                "Pressure makes nitrogen unreactive and iron removes impurities",
                "Both are needed to make the reaction release heat",
            ],
            "answer": 0,
            "why": "Four gas molecules form two, so high pressure shifts equilibrium towards ammonia. Iron is a catalyst, so it raises the rate without being used up. A catalyst does not change the equilibrium position.",
        },
    },
    {
        "id": "waste",
        "name": "The Soakaway",
        "matches": ["excretion", "homeostasis", "osmoregulation"],
        "topics": ["bio.excretion"],
        "street": (
            "A compound works because the soakaway takes the waste away and the gate is kept at the "
            "same height all night. If the waste stays, the whole place starts to smell like a "
            "decision nobody made. Remove the waste, hold the conditions, and the household keeps working."
        ),
        "science": (
            "Excretion is the removal of metabolic waste such as carbon dioxide, urea and excess "
            "salts; egestion is the removal of undigested food, which is not excretion. The kidneys "
            "filter blood, reabsorb what is useful and excrete urine, adjusting water and salt to "
            "keep the internal environment steady. Homeostasis is this regulation by negative "
            "feedback, which corrects a deviation rather than amplifying it."
        ),
        "apply": {
            "prompt": "On a hot day a farmer sweats heavily and produces less urine. What is the body regulating?",
            "options": [
                "Water balance, by conserving water in the kidneys",
                "Urea production, by stopping it completely",
                "Body temperature only, with no effect on the kidneys",
            ],
            "answer": 0,
            "why": "Sweat loses water, so the kidneys reabsorb more and urine volume falls. That is negative feedback holding water balance. Urea is still produced; temperature regulation is also happening, but the kidney change is the water response.",
        },
        "test": {
            "prompt": "Which of these is egestion rather than excretion?",
            "options": [
                "Passing out undigested fibre in faeces",
                "Removing carbon dioxide through the lungs",
                "Removing excess salt through the skin",
            ],
            "answer": 0,
            "why": "Faeces contain material that never entered the body's cells, so removing it is egestion. Carbon dioxide and excess salt are products of metabolism, so removing them is excretion.",
        },
    },
    {
        "id": "exchange",
        "name": "The Bureau",
        "matches": ["transformer", "alternating current", "voltage"],
        "topics": ["phys.transformers"],
        "street": (
            "A bureau de change does not create money. You hand over the same value in a different "
            "denomination and pay a small cut for the trouble. A transformer is the same trade: it "
            "changes the voltage denomination and leaves the power alone."
        ),
        "science": (
            "A transformer works only on alternating current. Two coils share a soft-iron core; the "
            "changing current in the primary sets up a changing magnetic flux, which induces an emf "
            "in the secondary. For an ideal transformer, Vp/Vs = Np/Ns and Ip/Is = Ns/Np, so power "
            "in equals power out. A step-up transformer has more secondary turns; a step-down has fewer."
        ),
        "apply": {
            "prompt": "A transformer has 200 primary turns and 1,000 secondary turns, with 240 V on the primary. What is the secondary voltage?",
            "options": ["1,200 V", "48 V", "240 V"],
            "answer": 0,
            "why": "Vs/Vp = Ns/Np = 1000/200 = 5, so Vs = 5 \u00d7 240 = 1,200 V. It is a step-up transformer, and the current falls by the same factor.",
        },
        "test": {
            "prompt": "Why does a transformer not work on a steady direct current?",
            "options": [
                "A steady current gives no changing flux, so no emf is induced",
                "Direct current is too weak to magnetise iron",
                "The secondary coil would melt immediately",
            ],
            "answer": 0,
            "why": "Induction needs a changing magnetic field. A steady direct current produces a steady flux, so the secondary sees no change and no emf. The iron core magnetises perfectly well either way.",
        },
    },
    {
        "id": "arrow",
        "name": "The Direction",
        "matches": ["vector", "scalar", "displacement"],
        "topics": ["math.vectors", "phys.scalars_vectors"],
        "street": (
            "\u2018The party is far\u2019 is a scalar: it tells you a size and leaves you walking. "
            "\u2018Two streets past the Brass Clock, towards the creek\u2019 is a vector: size with "
            "a direction, and now you can actually arrive."
        ),
        "science": (
            "A scalar has magnitude only, such as distance, speed, mass and energy. A vector has "
            "magnitude and direction, such as displacement, velocity, acceleration and force. Vectors "
            "add by resolving into perpendicular components and combining those, not by adding their "
            "sizes. Two 3 N forces at right angles give a resultant of 5 N, not 6 N."
        ),
        "apply": {
            "prompt": "A rider walks 3 km east, then 4 km north. What is the displacement from the start?",
            "options": ["5 km on a bearing north-east", "7 km east", "1 km north"],
            "answer": 0,
            "why": "The two legs are perpendicular, so the resultant is \u221a(3\u00b2 + 4\u00b2) = 5 km. Adding 3 + 4 treats vectors as scalars and ignores direction.",
        },
        "test": {
            "prompt": "Two forces of 3 N and 4 N act at right angles on the same point. What single force is equivalent?",
            "options": ["5 N at an angle between them", "7 N along the larger force", "1 N opposite the larger force"],
            "answer": 0,
            "why": "Perpendicular vectors combine by Pythagoras: \u221a(9 + 16) = 5 N, directed between the two. 7 N would only be right if they acted along the same line.",
        },
    },
]

FALLBACK = {
    "mathematics": "proof",
    "english": "word",
    "physics": "motion",
    "biology": "cell",
    "chemistry": "reaction",
}


def _matches(metaphor, topic):
    haystack = (str(topic.get("title", "")) + " " + str(topic.get("section", ""))).lower()
    score = 0
    for keyword in metaphor.get("matches", []):
        if keyword.lower() in haystack:
            score += 10
    for exact in metaphor.get("topics", []):
        if exact == topic.get("id"):
            score += 1000
    return score


def metaphor_for(topic):
    best = None
    best_score = 0
    for metaphor in METAPHORS:
        score = _matches(metaphor, topic)
        if score > best_score:
            best = metaphor
            best_score = score
    if best is not None:
        return best
    fallback_id = FALLBACK.get(str(topic.get("subject", "")), "proof")
    for metaphor in METAPHORS:
        if metaphor["id"] == fallback_id:
            return metaphor
    return METAPHORS[0]


def codename_for(subject_id, topic, index):
    special = CODENAMES.get(str(topic.get("id", "")))
    if special:
        return special
    op = OPS.get(subject_id, {}).get(str(topic.get("section", "")), "NIGHT")
    return "OP. %s \u00b7 RUN %02d" % (op, index + 1)


def _pick(lines, index):
    if not lines:
        return ""
    return lines[index % len(lines)]


def _mission_for(topic, district, index, section_index):
    subject_id = district["id"]
    giver = district["mentor"]
    crew = district["crew"]
    giver_doc = CHARACTERS[giver]
    crew_doc = CHARACTERS[crew]
    episode = topic.get("episode", {})
    section = str(topic.get("section", ""))
    stem = str(episode.get("mission", "")).strip().rstrip(".")
    metaphor = metaphor_for(topic)
    decision_set = DECISIONS[subject_id][index % len(DECISIONS[subject_id])]
    items = ITEMS[subject_id]
    return {
        "codename": codename_for(subject_id, topic, index),
        "name": str(topic.get("title", "")),
        "district": subject_id,
        "giver": giver,
        "crew": crew,
        "rank": "R%d" % (section_index + 1),
        "section": section,
        "stakes": str(episode.get("conflict", "")).strip(),
        "objective": str(episode.get("mission", "")).strip(),
        "reward": {
            "xp": 50 + (section_index % 6) * 8,
            "item": items[index % len(items)],
        },
        "dialogue": [
            {"who": giver, "line": _pick(giver_doc["lines"]["open"], index)},
            {"who": crew, "line": _pick(crew_doc["lines"]["open"], index + 2)},
            {"who": giver, "line": "Tonight's job: " + stem + "."},
            {"who": crew, "line": _pick(crew_doc["lines"]["close"], index + 1)},
        ],
        "decision": {
            "prompt": decision_set["prompt"],
            "options": [dict(option) for option in decision_set["options"]],
        },
        "metaphor": {
            "id": metaphor["id"],
            "name": metaphor["name"],
            "street": metaphor["street"],
            "science": metaphor["science"],
            "apply": metaphor["apply"],
            "test": metaphor["test"],
        },
        "debrief": {
            "giver": _pick(giver_doc["lines"]["close"], index),
            "crew": _pick(crew_doc["lines"]["close"], index + 2),
            "next": "The board has another run on it. The night is not finished.",
        },
        "item": items[(index + section_index) % len(items)],
    }


def enrich_pack(pack):
    """Attach district metadata and a mission sheet to every topic."""
    subject_id = str(pack.get("id", ""))
    district = next((d for d in DISTRICTS if d["id"] == subject_id), DISTRICTS[0])
    sections = [str(s.get("name", "")) for s in pack.get("sections", [])]
    for index, topic in enumerate(pack.get("topics", [])):
        topic["subject"] = subject_id
        section = str(topic.get("section", ""))
        section_index = sections.index(section) if section in sections else 0
        topic["mission"] = _mission_for(topic, district, index, section_index)
    pack["district"] = district
    return pack


def world_document(packs):
    subjects = {str(pack.get("id", "")): str(pack.get("name", "")) for pack in packs}
    districts = []
    for district in DISTRICTS:
        row = dict(district)
        row["subject_name"] = subjects.get(district["id"], district["name"])
        districts.append(row)
    return {
        "city": CITY,
        "player": PLAYER,
        "districts": districts,
        "characters": CHARACTERS,
        "looks": LOOKS,
        "skills": SKILLS,
        "items": ITEMS,
        "metaphors": {m["id"]: m for m in METAPHORS},
    }


