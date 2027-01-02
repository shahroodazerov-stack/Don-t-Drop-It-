## The first line goes on the ticket. At the door, the same customer
## signs for the load with a different reply for each surviving star.
extends RefCounted
## By load number, the pickup, the address on the note, and who will
## answer the door. The same workshop supplies the numbered story jobs.
const ADDRESSES:={
    # Produce and the bake sale
    210:[1480,1271,1075], # wedding cake
    211:[546,589,1080], # emmental wheel
    212:[525,521,1080], # watermelon crate
    213:[518,1293,1081], # ice cream sundae
    214:[517,1306,1109], # wobble jelly
    215:[521,1306,1109], # popcorn cart
    216:[517,1293,1081], # pie stack
    217:[512,589,1087], # giant pear
    218:[549,521,1080], # market carrots
    219:[517,1271,1079], # birthday cupcake
    220:[517,1306,1080], # bread basket
    221:[521,572,1080], # giant burger
    222:[521,1293,1081], # syrup pancakes
    223:[521,589,1080], # noodle pot
    224:[517,521,1079], # chocolate fountain
    225:[525,1271,1076], # preserves case
    226:[519,1302,1080], # pizza tower
    227:[517,1280,1099], # picnic hamper
    228:[517,1293,1081], # strawberry tart
    229:[518,589,1111], # cotton candy
    # Furnishings
    230:[1487,1284,1112], # grand piano
    231:[538,501,1074], # oak wardrobe
    232:[504,589,1082], # velvet sofa
    233:[553,485,1085], # rocking chair
    234:[553,492,1083], # drawers longcase
    235:[553,1309,1084], # grandfather clock
    236:[490,594,1090], # bunk bed
    237:[538,487,1090], # reading chair
    238:[572,501,1073], # billiards table
    239:[594,589,1090], # oak bookcase
    240:[521,485,1077], # cafe table
    241:[572,492,1085], # mattress stack
    242:[495,553,1083], # vanity mirror
    243:[538,594,1090], # coat tree
    244:[589,487,1110], # upright piano
    245:[594,501,1088], # rolltop desk
    # Glass and porcelain
    246:[544,1316,1083], # crystal chandelier
    247:[553,1314,1082], # cut glass vase
    248:[553,572,1080], # porcelain stack
    249:[553,544,1082], # gilded mirror
    250:[544,1316,1083], # stained glass
    251:[555,1314,1090], # lamp shade
    252:[504,572,1080], # tea service
    253:[1314,544,1082], # gallery bust
    254:[528,1316,1112], # crystal ball
    255:[588,1314,1107], # ceramic amphora
    256:[1486,1286,1097], # lightbulb box
    257:[550,544,1093], # glass sheets
    258:[526,1301,1099], # snow globe
    259:[553,1314,1083], # stoneware set
    260:[544,1313,1109], # neon arrow
    # Farm
    261:[549,505,1085], # hay round
    262:[505,549,1086], # straw bales
    263:[1484,1272,1085], # milk churns
    264:[513,511,1087], # egg trays
    265:[516,508,1086], # honey hive
    266:[489,506,1113], # prize pumpkin
    267:[1483,505,1087], # apple bushels
    268:[509,1273,1085], # seed sacks
    269:[546,516,1085], # cheese press
    270:[538,511,1087], # fence posts
    271:[513,508,1086], # chicken coop
    272:[508,506,1086], # wool bundles
    # The works
    273:[1488,537,1093], # brick pallet
    274:[537,540,1093], # sewer pipe
    275:[550,538,1101], # scaffold set
    276:[542,535,1092], # sandbag stack
    277:[1485,1278,1101], # timber bundle
    278:[535,542,1103], # girder pack
    279:[542,537,1093], # ready mix
    280:[549,540,1093], # wheelbarrows
    281:[537,538,1101], # road roll
    282:[545,535,1093], # tile pallet
    283:[539,545,1093], # insulation rolls
    284:[535,542,1103], # steel rebar
    285:[542,537,1093], # concrete barriers
    286:[538,540,1093], # lumber sheet
    287:[530,538,1101], # cable reel
    288:[1490,538,1101], # field generator
    289:[528,530,1072], # compressor
    290:[538,539,1093], # lathe machine
    291:[530,535,1093], # upright drill
    292:[537,541,1093], # cement mixer
    293:[530,538,1101], # valve block
    294:[535,530,1072], # furnace
    295:[535,539,1093], # boiler chest
    296:[540,535,1093], # transformer
    297:[535,541,1093], # turbine rotor
    298:[540,538,1101], # pump skid
    299:[529,530,1072], # forklift motor
    300:[538,539,1093], # rotary saw
    301:[530,535,1093], # press station
    302:[530,541,1093], # industrial fan
    # Water and other liquids
    303:[1482,1289,1095], # goldfish aquarium
    304:[541,1305,1102], # open cistern
    305:[525,1287,1084], # lemonade jug
    306:[1489,1305,1102], # water tote
    307:[510,536,1087], # wine cask
    308:[521,1305,1080], # hot soup cauldron
    309:[535,1289,1082], # paint buckets
    310:[565,546,1085], # fishbowl
    311:[553,536,1087], # lava lamp
    312:[582,1305,1102], # bath tub
    # Special handling
    313:[552,587,1107], # festival rockets
    314:[1492,585,1105], # giant magnet
    315:[591,1317,1105], # pressure bottles
    316:[587,586,1107], # glowing drum
    317:[529,1321,1105], # battery rack
    318:[538,587,1107], # buzz saw case
    319:[535,585,1105], # hot coals
    320:[552,1317,1112], # fireworks wheel
    321:[544,586,1107], # laboratory flasks
    322:[587,1321,1105], # unstable core
    323:[582,587,1107], # steam geyser
    324:[512,1315,1077], # cactus cluster
    # Outsize loads
    325:[570,1290,1095], # fishing boat
    326:[487,552,1074], # garden shed
    327:[542,551,1093], # marble column
    328:[499,1314,1082], # park fountain
    329:[538,1290,1097], # windmill sails
    330:[573,552,1097], # lighthouse cap
    331:[567,551,1082], # whale sculpture
    332:[505,1314,1083], # water tower
    333:[583,1290,1107], # observatory dome
    334:[588,1314,1107], # dinosaur skull
    335:[550,551,1111], # fairground horse
    336:[550,1310,1089], # rail car
    337:[1491,1294,1100], # ice statue
    338:[584,1324,1105], # radio dish
    339:[542,551,1093], # stone lion
    # The museum, the theatre and the tower
    340:[535,1303,1103], # bullion stack
    341:[553,1316,1110], # royal harp
    342:[568,1314,1082], # gallery canvas
    343:[567,1284,1112], # treasure chest
    344:[567,592,1088], # pearl necklace
    345:[553,1316,1076], # sapphire ring
    346:[589,1314,1083], # vintage cello
    347:[535,1312,1110], # ceremonial gong
    348:[553,592,1083], # glass slipper
    349:[539,1323,1104], # silk bolts
    # Science
    350:[583,1304,1107], # telescope
    351:[551,1320,1105], # research rover
    352:[530,1311,1072], # robot helper
    353:[586,1320,1107], # lab centrifuge
    354:[588,1318,1107], # microscope
    355:[587,1318,1106], # cryo pod
    356:[586,1322,1104], # weather balloon
    357:[587,583,1107], # gravity coil
    358:[586,1319,1107], # seismic array
    359:[587,1320,1105], # vacuum chamber
    # The magician's collection
    360:[553,1281,1114], # haunted wardrobe
    361:[588,583,1107], # alien egg
    362:[533,526,1112], # ghost lantern
    363:[594,488,1114], # spellbook
    364:[588,1281,1114], # floating crystal
    365:[553,583,1107], # mimic chest
    366:[586,526,1112], # bottled storm
    367:[553,488,1114], # cursed mirror
    368:[553,1281,1114], # levitating cauldron
    369:[586,583,1107], # time machine
    # Fairground
    370:[526,1274,1111], # rubber duck
    371:[535,526,1112], # toilet throne
    372:[513,1306,1109], # chicken balloon
    373:[521,1291,1097], # giant toaster
    374:[550,1274,1111], # runaway bowling
    375:[539,526,1112], # giant shoe
    376:[505,1306,1109], # mechanical bull
    377:[526,1291,1098], # trampoline
    378:[589,1274,1111], # chair tower
    379:[552,526,1112], # party cannon
    # Rail, harbour and sky
    380:[538,550,1074], # farmhouse move
    381:[535,547,1088], # cathedral bell
    382:[567,1320,1095], # stranded trawler
    383:[588,1318,1107], # fossil skeleton
    384:[585,1314,1107], # crashed saucer
    385:[548,551,1107], # frozen mammoth
    386:[551,550,1105], # rocket stage
    387:[535,547,1088], # turbine blade
    388:[550,1320,1108], # coaster loop
    389:[553,1318,1110], # concert organ
    # Animals
    1020:[505,508,1086], # buttercup sheep
    1021:[1481,575,1099], # maple the bear
    1022:[514,508,1085], # daisy cow
    1023:[505,508,1085], # piglet
    1025:[576,508,1086], # mountain goat
    1026:[487,508,1086], # chestnut pony
    1027:[593,508,1088], # pack donkey
}

const NOTES := {
    # Wedding Cake
    210:["We’re doing the vows again. Same orchard, same cake, taller children.",
        "The children got to it first?", "We’ll cut from this side.", "I kept the little figures."],
    # Emmental Wheel
    211:["Class Two wants to count the holes before I make the sandwiches.",
        "We can count the crumbs.", "Save the big slice for Miss.", "Thirty holes! I owe them a pound."],
    # Watermelon Crate
    212:["It’s forty degrees in this kitchen. I’ve got a bath of ice out back.",
        "One cold slice apiece.", "That one goes in the punch.", "Hear that knock? Just ripe."],
    # Ice Cream Sundae
    213:["The long spoon’s in the till. If it starts to drip, get here quick.",
        "Slide it under the tap.", "Where’s the cherry gone?", "Good grief, look at the height!"],
    # Wobble Jelly
    214:["We show the monster film at dusk. Guess what’s playing the monster.",
        "It’s been in a fight.", "Still got a decent shiver.", "Turn the projector on it!"],
    # Popcorn Cart
    215:["Park by the screen. I can sell a bag to every car in the back row.",
        "The front row can share.", "A little salt covers a lot.", "I can smell it from the booth."],
    # Pie Stack
    216:["My dad reckons pie goes under ice cream. Bring his proof.",
        "Pie crumbs go on top.", "I’ll have the one with a roof.", "Well Dad, get the scoop."],
    # Giant Pear
    217:["My pupils grew this in a bottle. The caretaker cut the bottle off.",
        "A pear for the staff room.", "Mind the bruise by the stem.", "Taller than the headmaster!"],
    # Market Carrots
    218:["The soup’s been onion for a week. Come in the kitchen door.",
        "Onion again tomorrow.", "I’ll peel the little ones.", "Get my big stockpot down."],
    # Birthday Cupcake
    219:["Gran wants one candle for every decade. Leave room for nine.",
        "One candle will do.", "We can turn it round.", "Ninety and she blew them all out!"],
    # Bread Basket
    220:["Look for a little van under the screen. I’ve got the sausages.",
        "We’ll slice it thin.", "Hot dogs till the interval.", "The bread’s still warm!"],
    # Giant Burger
    221:["Table six ordered the biggest thing on the menu. Bring a stepladder.",
        "I can carry that myself.", "Which floor is the pickle on?", "Table six, meet table seven."],
    # Syrup Pancakes
    222:["Bring the stack round to the ice cream shop. We’ll do the folding.",
        "Scrape the syrup off the plate.", "Save two for the twins.", "The top one’s still steaming."],
    # Noodle Pot
    223:["Lunch is at twelve. Ring the little bell by the bicycle shed.",
        "More broth, fewer noodles.", "Get the short chopsticks.", "That’ll feed the football team!"],
    # Chocolate Fountain
    224:["Sixteen strawberries on sticks and nothing to dip them in. Hurry.",
        "A spoonful each, then.", "It runs if you tilt it.", "Oh, it’s gone up my sleeve!"],
    # Preserves Case
    225:["There’s a jar for every guest. I’ve written their names on the lids.",
        "Who’s got a spare lid?", "I’ll set one between each pair.", "Even Uncle Kit’s marmalade!"],
    # Pizza Tower
    226:["The quarry boys eat a whole pizza each. I’ve got a head count of ten.",
        "Cut them into eighths.", "Someone likes the crusts.", "Lads! Wash up and get in here!"],
    # Picnic Hamper
    227:["A ranger left her lunch on the bench. The trail goes up behind the hut.",
        "I’ll take what’s wrapped.", "He left me a pickle, at least.", "You even packed the flask!"],
    # Strawberry Tart
    228:["Keep the berries facing up. My little boy laid them in a spiral.",
        "A dab of cream here, perhaps.", "It’s a very short spiral.", "He counted every one of those."],
    # Cotton Candy
    229:["The school fête opens at two. Don’t let the goats near the sticks.",
        "There’s a tuft on your ear.", "Small clouds today.", "We’ll need both hands for that."],
    # Grand Piano
    230:["The bats come out on the first chord. Bring the grand to the clearing.",
        "Will it play in one key?", "One sour note. Hear it?", "Look up. There they go!"],
    # Oak Wardrobe
    231:["Measure the way in through the yard. I built the porch round the old one.",
        "That’ll fit through the door.", "I’ve got a spare hinge.", "Half an inch to spare!"],
    # Velvet Sofa
    232:["Our school play needs a throne. The king is seven and a bit sticky.",
        "Fetch the royal cushions.", "Velvet side to the audience.", "Your Majesty, take a seat."],
    # Rocking Chair
    233:["Leave my rocker by the window. I like to watch the milk van go by.",
        "Best if I sit quite still.", "I’ll sand that runner.", "There goes the milk van now."],
    # Drawers Longcase
    234:["Each grandchild gets a drawer when they stay. The youngest gets the bottom.",
        "Socks can go in the suitcase.", "Two can share the top.", "They’ve chosen their drawers."],
    # Grandfather Clock
    235:["Every tram in town runs by our clock. Keep hold of that pendulum.",
        "We’ll go by my watch.", "Four minutes slow. Wind it up.", "Hear the tram on the hour?"],
    # Bunk Bed
    236:["We’re holding a readathon at the library. The winner gets the top bunk.",
        "It’s a day bed now.", "I’ll borrow a ladder.", "You can read till the lights go out!"],
    # Reading Chair
    237:["My chair’s been away for a month. I’ve got three chapters left.",
        "I’ll finish standing up.", "I can tuck a cushion in there.", "Now, where did I leave my book?"],
    # Billiards Table
    238:["The room’s exactly twelve feet long. Come through the French windows.",
        "Mountain billiards, anyone?", "One leg needs a coaster.", "Rack them up. You break."],
    # Oak Bookcase
    239:["The children have read all the books on the floor. We need a shelf.",
        "The thin books will fit.", "I can put comics down there.", "A whole shelf for dinosaurs!"],
    # Cafe Table
    240:["I’ve promised the postman coffee in the garden. He’s due any minute.",
        "We’ll lean on the fence.", "I’ll fold a letter under that leg.", "Two cups and the crossword fit."],
    # Mattress Stack
    241:["The cousins arrive on the last bus. I’ve got sheets for all of them.",
        "Roll out the sleeping bags.", "The little ones can share.", "They’ve started bouncing already."],
    # Vanity Mirror
    242:["Mind the silvering. That mirror’s been on our books since the flood.",
        "I can see one eyebrow.", "I’ll hang it in the shade.", "Why, there’s my old face!"],
    # Coat Tree
    243:["Deliver the coat stand before story hour. It’s raining out there.",
        "Pile the coats by the door.", "Hang the hats on that side.", "An empty hook for every coat."],
    # Upright Piano
    244:["Mum says she’ll teach me the left hand when the piano gets here.",
        "The right hand it is.", "Middle C sticks a bit.", "Mum, come play the other half."],
    # Rolltop Desk
    245:["I’ve got the key to the desk but I can’t remember what’s in it.",
        "Looks like we won’t need a key.", "A stiff roll. Give it a tug.", "Ah. Last year’s tax return."],
    # Crystal Chandelier
    246:["The ballroom opens tonight. We’re hanging the crystals at six.",
        "Set out the candles.", "Hang the long side to the door.", "You can see it from the square!"],
    # Cut Glass Vase
    247:["Bring the blue vase to the side door. The plinth slopes to the right.",
        "I’ll put it under glass.", "It leans the right way now.", "Look how it catches the blue."],
    # Porcelain Stack
    248:["It’s wedding season at the hotel. The dishwasher’s down to one plate.",
        "Make that two plates.", "We’ll serve in shifts.", "Set all twelve tables!"],
    # Gilded Mirror
    249:["We’re trying to match the gold in this frame. Hold it clear of the furnace.",
        "I can use that corner.", "That’s enough gilt to copy.", "A perfect match in daylight."],
    # Stained Glass
    250:["The brass tower needs its east window by sunrise. Look for the scaffolding.",
        "Plain glass for the gap.", "We can lead that seam again.", "The stairs have turned violet!"],
    # Lamp Shade
    251:["The shade goes over a single bulb in the map room. Mind the fringe.",
        "It makes a fine collar.", "We’ll trim the other side.", "You can read every street now."],
    # Tea Service
    252:["High tea at four. Take the back lane past the laundry.",
        "Bring out the tin mugs.", "Mind the hairline in the spout.", "Milk first, driver?"],
    # Gallery Bust
    253:["The sculptor’s sitting for a glass copy. Please bring his marble head.",
        "I recognised him by his chin.", "We can model the ear in clay.", "He’s got that exact frown."],
    # Crystal Ball
    254:["Madame Zola left her ball in a taxi. Her first sitting starts at five.",
        "She didn’t see that coming.", "A cloudy future, she says.", "She knew you’d be here early."],
    # Ceramic Amphora
    255:["This pot held olives for two thousand years. A few more bends to go.",
        "Another afternoon with the glue.", "One handle will hold.", "The olive stone’s still inside."],
    # Lightbulb Box
    256:["The spare lamp went out last night. Call up the stairs when you arrive.",
        "One bulb. Make it last.", "I’ll keep the other as a spare.", "See that flash across the bay?"],
    # Glass Sheets
    257:["Stand the panes on edge. The cutter wants a clean line to start on.",
        "Small windows it is.", "Mark the cracks with chalk.", "A straight cut right across."],
    # Snow Globe
    258:["My brother sent a snow globe to the igloo. He’s always been like that.",
        "It’s a little thawed.", "Shake it from the bottom.", "Look, snow! Very funny, Ed."],
    # Stoneware Set
    259:["Leave the crockery in the old kitchen exhibit. The blue bowl’s my favourite.",
        "Write ‘fragments’ on the label.", "That chip looks familiar.", "The blue bowl! I ate from that."],
    # Neon Arrow
    260:["Folks keep walking into the projection room. We need that arrow out front.",
        "Point it with your hand.", "It flickers on the bend.", "Everyone’s in the right queue!"],
    # Hay Round
    261:["Bring the round bale to the loft. I’ve chocked the other side of the door.",
        "I’ll rake up what’s left.", "Tie it once more before we roll.", "Straight into the cradle."],
    # Straw Bales
    262:["We’re making seats for the auction. Straw bales in two rows, please.",
        "Standing room at the back.", "We’ll make one long bench.", "Seats for the whole village!"],
    # Milk Churns
    263:["Set the churns in the shade. I’m skimming cream for the cheese tomorrow.",
        "Enough for a cup of tea.", "I’ll start a smaller wheel.", "There’s a lovely cap of cream."],
    # Egg Trays
    264:["I promised the press crew breakfast. There’s bacon on the griddle already.",
        "Just the one fried egg?", "Scramble that tray first.", "Every yolk standing high!"],
    # Honey Hive
    265:["The bees absconded last spring. Move the hive while they’re still indoors.",
        "I’ll fetch the veil.", "Half the colony’s on the gate.", "There’s the queen on her frame."],
    # Prize Pumpkin
    266:["The fair scales only go up to a hundred. Bring the pumpkin to the dairy.",
        "It’ll fit the kitchen scales.", "Lean the split against the wall.", "It’s heavier than the calf!"],
    # Apple Bushels
    267:["Stack the apples by the ladder. We’re putting up cider in the loft.",
        "One jug of cider coming up.", "Bruised ones go in the press.", "What a smell! Russets again?"],
    # Seed Sacks
    268:["We saved seed for the lower field. Keep the sacks well clear of the sails.",
        "Sow a strip by the gate.", "I’ll sweep those into a sack.", "That’s next summer sorted."],
    # Cheese Press
    269:["We squeeze wax out of the comb with an old cheese press. Ours has stuck.",
        "I’ll keep it for the screw.", "The handle still turns.", "That’ll save my wrists!"],
    # Fence Posts
    270:["It takes twelve posts to keep a goat out of an apple orchard. I’ve got two.",
        "We’ll fence the tree instead.", "I’ll space them a bit wider.", "Go on, try it now, goat."],
    # Chicken Coop
    271:["Bring the henhouse up to the stable. The lambs like the company.",
        "A bit draughty for a hen.", "I’ll tack wire over that gap.", "Hear them settling in?"],
    # Wool Bundles
    272:["We spin upstairs above the dairy. Mind the wool when you pass the trough.",
        "There’s a jumper in that.", "I’ll card out the straw.", "That fleece will run for miles."],
    # Brick Pallet
    273:["Bring the bricks round to the works. The new chimney’s short by six courses.",
        "Enough to block the draught.", "We’ll turn the chips inwards.", "We can cap it by Friday."],
    # Sewer Pipe
    274:["The old pipe under the wheelhouse has sprung a leak. I’m in boots already.",
        "Find me a longer bucket.", "I’ll cut the good end off.", "Dry socks tonight!"],
    # Scaffold Set
    275:["The mill roof’s a long way up. I need the staging before I can fix it.",
        "Send up a ladder too.", "That’ll reach the gutter.", "I can see the valley from here."],
    # Sandbag Stack
    276:["Water’s coming under the foundry doors. Stack the bags by the steps.",
        "Block the little door first.", "We’ll dam the wide end.", "The floor’s drying already."],
    # Timber Bundle
    277:["Line the logs up with the chute. I’ll count them at the bottom.",
        "I heard a single splash.", "Hold the next pair a moment.", "That last one flew!"],
    # Girder Pack
    278:["The belts at the quarry need a new frame. Bring the girders through gate two.",
        "One upright will have to wait.", "That bend will press out.", "Bolt holes line up a treat."],
    # Ready Mix
    279:["The floor’s half poured. Follow the muddy boot prints to the gap.",
        "A step, then a step back down.", "We’ll slope it to the drain.", "Finish it with a handprint?"],
    # Wheelbarrows
    280:["I’ve got twenty men moving gravel at the dam and one wheelbarrow.",
        "Well, that doubles our fleet.", "I’ll take the squeaky one.", "Everyone grab a pair of handles!"],
    # Road Roll
    281:["Even the tractor gets stuck on our drive. Roll us a strip past the sawmill.",
        "That covers the worst rut.", "I’ll patch it at the corner.", "Smooth enough to skate on."],
    # Tile Pallet
    282:["These tiles go round the hot end of the foundry. Red side out, please.",
        "Start with the patch by my feet.", "Cut the corners out of those.", "A neat red line to the door."],
    # Insulation Rolls
    283:["The brickworks gets cold once the fires go out. Bring the roof insulation.",
        "Wrap it round my knees.", "We’ll start above the office.", "No more frost in the tea urn!"],
    # Steel Rebar
    284:["They cut the steel to length for us. Please keep those long ends straight.",
        "We can make hooks with that.", "Lay the bent rods aside.", "The whole bundle fits the jig."],
    # Concrete Barriers
    285:["Our barriers keep wandering off. I’ve painted the new ones bright orange.",
        "That’ll stop a bicycle.", "I’ll close one lane for now.", "Try walking off with those!"],
    # Lumber Sheet
    286:["The inspection hatch at the dam needs a cover. I sent the size on a postcard.",
        "I can still see the water.", "We’ll turn the split to the bank.", "I got the inches right!"],
    # Cable Reel
    287:["We’ve run out of cable twenty yards from the mill. Bring a full reel.",
        "Off by ten yards this time.", "It’ll reach if we go straight.", "Plenty left for the yard light."],
    # Field Generator
    288:["The saw stopped halfway through an oak. I need the generator by the gate.",
        "Enough power for the kettle?", "Give the starter another pull.", "Hear that saw singing again!"],
    # Compressor
    289:["We’ve been filling tyres with a foot pump since Tuesday. Bring us some air.",
        "My left foot’s still on duty.", "It’ll do the small tyres.", "Stand back from that hose!"],
    # Lathe Machine
    290:["We turn our own wooden bobbins. Get the lathe here before the looms run out.",
        "A little lop-sided, that one.", "I’ll centre the chuck again.", "First bobbin off the line!"],
    # Upright Drill
    291:["The casting’s in place. We just need a drill tall enough to reach over it.",
        "I’ll start with a pilot hole.", "The table’s a shade low.", "Straight through first go."],
    # Cement Mixer
    292:["The sea keeps taking bites out of our loading steps. Bring the mixer at low tide.",
        "One step before the tide turns.", "That rattle’s new.", "Give me a shovel. We’re mixing!"],
    # Valve Block
    293:["I’ve got a leak on the lifting bench. I’ll trade you a cedar plank for a valve.",
        "It still drips on my boot.", "We’ll try the second outlet.", "Up she goes. Pick a plank!"],
    # Furnace
    294:["I’m heating the gears before I fit them. Bring the little furnace round back.",
        "That’ll warm a washer.", "The door needs a new pin.", "Nice even heat all round."],
    # Boiler Chest
    295:["Steam runs every loom in here. Use the wide gate behind the dye vats.",
        "We’ll run the ribbon loom.", "Pressure’s climbing slowly.", "There goes the first yard of silk!"],
    # Transformer
    296:["The foundry lights dim when we lift the ladle. Bring the new transformer.",
        "Can you shine your lights here?", "Still a bit of a flicker.", "I can see the far wall again."],
    # Turbine Rotor
    297:["Salt got into the old rotor. Keep this one wrapped till you get inside.",
        "That blade’s for the scrap bin.", "I’ll balance it on the bench.", "Spins for a full minute!"],
    # Pump Skid
    298:["We float the logs into the mill. We need the pond pump to float them out again.",
        "That moves a little water.", "Give the hose a squeeze.", "Here comes the first log now."],
    # Forklift Motor
    299:["Our forklift’s on blocks by the door. I’ve promised it a new motor.",
        "Keep it on the blocks.", "It goes backwards nicely.", "Want a lift back to the gate?"],
    # Rotary Saw
    300:["The cloth cutter’s down to a pair of scissors. Bring the round saw up to me.",
        "Pass me the scissors again.", "We can trim the rough edge.", "Six layers with one pass!"],
    # Press Station
    301:["The press stamps our name into the castings. Come to the big green door.",
        "Got the initials at least.", "The last letter’s a bit faint.", "There we are in capitals."],
    # Industrial Fan
    302:["Open a window in here and the salt blows out. I’m trying a fan instead.",
        "It’ll cool my desk.", "A good breeze on this side.", "The whole floor’s getting air."],
    # Goldfish Aquarium
    303:["Three fish for the big window. Come in quietly. The whale’s having a nap.",
        "You’ve got the pool to yourself.", "Those two stick together.", "A little school of their own!"],
    # Open Cistern
    304:["We measure the spring flow by the tankful. Leave the top open for me.",
        "That’ll take all day to fill.", "Mark the new level in chalk.", "Right to the very lip."],
    # Lemonade Jug
    305:["The bell ringers are parched. Bring the lemonade to the foot of the tower.",
        "A sip for the tenor bell.", "We can squeeze another lemon.", "Cheers from all eight of us!"],
    # Water Tote
    306:["The pump won’t start dry. Bring a tank of water up from the lower spring.",
        "Just enough to wet the pipe.", "It’s beginning to gurgle.", "There’s a good head of water!"],
    # Wine Cask
    307:["Before you roll that barrel in, make sure it’s the one with the purple mark.",
        "A thimbleful for the taster.", "I’ll put it in a smaller cask.", "That’s the year we got married."],
    # Hot Soup Cauldron
    308:["The night shift’s cold and wet. There’s a hook for the soup pot by the pump.",
        "I’ll scrape the bottom.", "A ladle and a half each.", "I can smell the bay leaves."],
    # Paint Buckets
    309:["We’re painting the sea on the wall behind the tank. Bring every blue you’ve got.",
        "Deep water only, then.", "I’ll mix a little white in.", "Look at all those blues!"],
    # Fishbowl
    310:["My goldfish lives on the creamery counter. Bring him home from the show.",
        "I’ll top you up, little fellow.", "You’ve had a bit of a ride.", "Did he win? Show me the ribbon!"],
    # Lava Lamp
    311:["That lamp in the bottling room was a present from the very first shift.",
        "One lonely bubble.", "It’s starting to rise again.", "Look at it go, just like ’68."],
    # Bath Tub
    312:["Bring the bath up to the spring. Our first customer’s waiting in a towel.",
        "I’ll soak my feet.", "Tell him to sit at this end.", "Water’s lovely. Jump in!"],
    # Festival Rockets
    313:["The lab’s turning fifty. Keep the rockets cool right up to the gate.",
        "We’ll light a sparkler too.", "Save the red one for last.", "We’ll wake the next valley!"],
    # Giant Magnet
    314:["I dropped a spanner down a shaft at the pad. Bring the biggest magnet you own.",
        "Got a paper clip.", "That’s my socket set.", "My spanner! And my lunch tin!"],
    # Pressure Bottles
    315:["The pad crew need the bottles cold. They’re watching the gauges from here.",
        "One green dial.", "Two in the green. Hold there.", "All steady. Close the hatch."],
    # Glowing Drum
    316:["I can see that drum from my office window. Cool it off before it gets any brighter.",
        "Put it behind the thick glass.", "That’s a comfortable glow.", "Just bright enough to read by."],
    # Battery Rack
    317:["The ring draws a lot of power at once. Keep the batteries out of the heat.",
        "We’ll try a short pulse.", "We’ve got half a turn.", "A full lap on the first pulse!"],
    # Buzz Saw Case
    318:["The saw’s going into the quiet chamber. Hold the case shut over the bumps.",
        "I hear it from here.", "Oil that hinge before we start.", "Close the door. Listen to that."],
    # Hot Coals
    319:["They’ve given us the night launch. Bring the coals for the crew’s brazier.",
        "One ember. Can you blow on it?", "I’ll put the kettle over here.", "Warm hands for the countdown."],
    # Fireworks Wheel
    320:["My wheel goes round when the countdown hits zero. Cool it till then!",
        "Half a spin, if we’re lucky.", "Stand on the bright side.", "There’s a whole sun up there."],
    # Laboratory Flasks
    321:["We collect rain for the lab. Keep the flasks in the order you found them.",
        "We’ve still got Tuesday.", "Was this one before the storm?", "There’s the whole week’s rain."],
    # Unstable Core
    322:["Watch the heat on the way round. The ring crew will meet you with the trolley.",
        "Park it in the cooling bay.", "Give us a minute to settle it.", "We’ve got a steady beam."],
    # Steam Geyser
    323:["Bring a sample of the hot spring to the chamber. We’ll see what boils away.",
        "A teaspoon for the test.", "There’s a little steam left.", "That ought to fog the windows!"],
    # Cactus Cluster
    324:["The gardeners are wearing oven gloves for this one. Take it gently over the holes.",
        "One prickly little survivor.", "I’ll pot the small ones.", "New buds on every arm."],
    # Fishing Boat
    325:["The tide stranded us in the road. Give the boat a lift back to the crane.",
        "She’ll need a day in the dock.", "I’ll patch her up at high tide.", "Get the ropes off. Let’s fish!"],
    # Garden Shed
    326:["The shed goes into storage today. I could swear I took the rake out.",
        "There’s the rake.", "We can put a tarp over it.", "Everything’s where I left it."],
    # Marble Column
    327:["We fly the column out at dawn. Watch the top as you enter the hangar.",
        "A pedestal will have to do.", "I’ll match the chips to the base.", "Tall enough to touch the rafters."],
    # Park Fountain
    328:["Bring the fountain into the courtyard. We’re hoping the water comes out level.",
        "A drinking bowl for pigeons.", "It sprays a little to the west.", "Even the pigeons are impressed."],
    # Windmill Sails
    329:["The old mill’s on an island. The drydock crew will lift the sails onto a barge.",
        "We’ll wait for a stiff wind.", "Those two need new canvas.", "They’re catching the wind already!"],
    # Lighthouse Cap
    330:["The lighthouse roof needs a dry place for winter. Our lockup has a high door.",
        "Well, it fits now.", "We’ll straighten the rim.", "Next stop, back on the light."],
    # Whale Sculpture
    331:["We’re weighing the whale at the freight hangar. The sculptor’s put money on it.",
        "We’ll have to weigh the pieces.", "Does the tail count separately?", "Exactly a ton. She wins!"],
    # Water Tower
    332:["The museum’s bought the old tower. Keep the tank steady on the way down.",
        "Put the tank on the ground.", "I can brace that leg.", "I can see it over the roof!"],
    # Observatory Dome
    333:["The dome’s sailing north to darker skies. Take it straight to the big crane.",
        "I can see stars through the side.", "We’ll fit another shutter.", "Turns with one finger!"],
    # Dinosaur Skull
    334:["Leave the skull by the museum stairs. The children want to count its teeth.",
        "Plenty of room for a toothbrush.", "He’s lost a back tooth.", "Count all the way round, class."],
    # Fairground Horse
    335:["The carousel horse is flying home for the summer. Keep the reins tucked in.",
        "We’ll send the saddle on later.", "I’ll touch up the mane.", "First class for this old mare."],
    # Rail Car
    336:["We found a spare rail car in a field. Bring it round to platform nine.",
        "It’ll make a fine waiting room.", "Mind the gap by the step.", "Nine o’clock to Riverton!"],
    # Ice Statue
    337:["My sister posed in the snow for that statue. Keep her in the shade.",
        "I recognise her scarf.", "Her nose is a little shorter.", "She’s got my sister’s grin."],
    # Radio Dish
    338:["The dish points out to sea. We’ve been listening for a balloon since Monday.",
        "All I hear is the sea.", "There’s a faint ticking.", "Three clear pips. Found it!"],
    # Stone Lion
    339:["Our lion’s due on the courthouse steps tomorrow. Air freight closes at six.",
        "Pack the paws separately.", "I’ll comb the chips out.", "He’ll scare the pigeons off."],
    # Bullion Stack
    340:["Bring the gold to the weighbridge. I’ve got last week’s figure in my pocket.",
        "I don’t like that number.", "We’re a bar or two light.", "Right down to the last ounce."],
    # Royal Harp
    341:["The harp goes in the stairwell. You can hear every string from the street.",
        "She can play it one-handed.", "I’ll find a spare string.", "That sound goes up seven floors."],
    # Gallery Canvas
    342:["The seascape goes in the crooked gallery. The horizon’s our only level line.",
        "A very rough sea today.", "Most of the boat’s still there.", "There. The whole room’s level."],
    # Treasure Chest
    343:["The pirates come on in act two. Get the chest to the stage before the interval.",
        "Somebody’s already been here.", "We’ll fill it out with buttons.", "Wait till the captain sees this!"],
    # Pearl Necklace
    344:["Evidence for the pearl case, please. The clerk has a picture of the clasp.",
        "Call someone with a sieve.", "I’ll count them twice.", "The clasp matches the picture."],
    # Sapphire Ring
    345:["I’m proposing at the top of the tower. Give the ring to the lift attendant.",
        "I’d better practise my speech.", "I’ll turn the stone a little.", "She’s on her way up!"],
    # Vintage Cello
    346:["The maker signed inside the cello. We’ve got a little light to read it by.",
        "I can see inside from here.", "There’s half a name.", "There it is, in her own hand."],
    # Ceremonial Gong
    347:["Strike the gong at the grandstand when you arrive. That starts the race.",
        "Did anybody hear it?", "They’re off in the near lane.", "They heard you across the river!"],
    # Glass Slipper
    348:["Three people have claimed this shoe. Bring it to court for a fitting.",
        "Nobody’s getting a foot in that.", "Mind the edge round the toe.", "Fits the clerk like a glove!"],
    # Silk Bolts
    349:["The airship needs silk for her rudder. Bring the bolts up to the tall mast.",
        "Time to get the patch bag.", "We can piece it together.", "She’ll turn on a penny now."],
    # Telescope
    350:["The new telescope belongs at the overlook. We have a clear night for once.",
        "All I see is my own eye.", "There’s a blur by the moon.", "I can count the moons of Jupiter!"],
    # Research Rover
    351:["Bring the rover out to the crater. We’ll run it up the steep side first.",
        "Start with that pebble.", "It pulls a little to the left.", "Up and over in one go!"],
    # Robot Helper
    352:["My helper missed the monorail. Bring him to the last stop and I’ll meet you.",
        "He’s asking for his other arm.", "He still knows my name.", "He’s waving at the driver!"],
    # Lab Centrifuge
    353:["The field team want to spin the crater dust before the wind picks up.",
        "A sample for the hand lens.", "I’ll balance out the wobble.", "Look at those layers of dust."],
    # Microscope
    354:["The museum’s tiniest exhibit needs its own microscope. Mind the lens.",
        "The slide’s bigger than the view.", "Focus just off centre.", "You can see its little feet!"],
    # Cryo Pod
    355:["Keep the pod cold. We’re opening it for the first time since the shuttle landed.",
        "Fetch the mop, please.", "Still a little frost inside.", "The ice crystals kept their shape."],
    # Weather Balloon
    356:["The balloon’s for the children by the capsule. Tie it to the rail when you arrive.",
        "It’s about their height now.", "We’ll use a shorter string.", "That shadow covers the bus!"],
    # Gravity Coil
    357:["The observatory has a theory about the weight of a teaspoon. Bring the coil.",
        "Hand me a lighter spoon.", "It’s just off the table.", "It went straight to the ceiling!"],
    # Seismic Array
    358:["We’ve buried a bell under the hill. The array should tell us where it rings.",
        "I can hear a lorry, at least.", "Somewhere near the oak.", "Twenty feet down. Spot on!"],
    # Vacuum Chamber
    359:["The chamber goes on the crater floor. We’re timing a feather and a stone.",
        "The feather’s taking its time.", "I can hear a little hiss.", "They landed together!"],
    # Haunted Wardrobe
    360:["A tenant’s taken up residence in our wardrobe. He’d like to live by the old tree.",
        "He’s gone through the back.", "I’ll leave the door ajar.", "He’s hanging up his sheet!"],
    # Alien Egg
    361:["Whatever’s in that egg keeps tapping back. Bring it up to the telescope.",
        "Did it climb out on the way?", "That crack’s getting wider.", "Shh. Listen for three taps."],
    # Ghost Lantern
    362:["The toy shop wants a light for the puppet theatre. This one burns without a wick.",
        "I can just see the strings.", "A nice spooky glimmer.", "The shadows have started dancing."],
    # Spellbook
    363:["Bring the book up to my tower. If it falls open, keep your voice down.",
        "Why am I a frog?", "A few pages have taken wing.", "The bookmark’s still asleep."],
    # Floating Crystal
    364:["The old tree has a hollow where this crystal used to float. Bring it back at dusk.",
        "It’s rolling round the roots.", "It hovers if I hold my breath.", "Look up in the branches!"],
    # Mimic Chest
    365:["Leave the chest at the observatory. If it asks for a biscuit, say we’re out.",
        "Is that your sleeve in its teeth?", "It’s chewing on the latch.", "Good boy. Sit. Stay."],
    # Bottled Storm
    366:["The model harbour needs a storm for opening night. Keep the bottle cool.",
        "Put those boats back upright!", "A shower over the pier.", "A gale in a six-foot harbour!"],
    # Cursed Mirror
    367:["The mirror at the villa shows you next Tuesday. Please face it towards the wall.",
        "I see seven bad Tuesdays.", "A cloudy morning ahead.", "Ah, I found my keys!"],
    # Levitating Cauldron
    368:["I’ve tied the cauldron to a brick. Bring both to the clearing by the arch.",
        "It came down with a bang.", "I’ve got a heavier brick.", "Just the right height to stir."],
    # Time Machine
    369:["I’m expecting the time machine at the observatory yesterday. Don’t worry about it.",
        "You’re a week late again.", "We’ve lost a couple of hours.", "You’ve just left to fetch it."],
    # Rubber Duck
    370:["The giant duck goes in the pond below the wheel. Bring the little ones too.",
        "It’ll bob if you prop it up.", "That squeak’s gone down an octave.", "The ducklings are lining up!"],
    # Toilet Throne
    371:["The toy shop’s new king needs a seat. His Majesty chose the one that flushes.",
        "I’ll fetch a royal plunger.", "The lid’s on back to front.", "Long live the king!"],
    # Chicken Balloon
    372:["That chicken marks the entrance to the drive-in. Tie it down by the ticket booth.",
        "It’s laying very low.", "We’ll pump up the beak.", "You can see it from the bypass!"],
    # Giant Toaster
    373:["We’re making breakfast for every crew in the regatta. Bring the big toaster.",
        "One slice at a time, lads.", "The left slot still pops.", "Duck! Here comes breakfast!"],
    # Runaway Bowling
    374:["The bowling alley’s under the big wheel. Stop before you reach the pins.",
        "Gutter ball.", "Pick up the spare?", "Strike! Who’s keeping score?"],
    # Giant Shoe
    375:["Bring the giant shoe round to the toy shop. I’m fitting a nursery in the toe.",
        "A cot might fit in the heel.", "Mind the hole in the sole.", "Room for a dozen little beds."],
    # Mechanical Bull
    376:["It’s western night at the drive-in. Put the bull between the first two rows.",
        "I reckon I can ride him now.", "He’s still got a kick.", "Who wants the first eight seconds?"],
    # Trampoline
    377:["The trampoline goes on the rescue raft. We’re testing it at the regatta.",
        "Nobody jump just yet.", "Try the middle first.", "I can see over the lighthouse!"],
    # Chair Tower
    378:["We’re trying to spot the sea from the promenade. Bring the stack of chairs.",
        "I can see the kerb.", "I’m level with the ice cream van.", "There’s a ship on the horizon!"],
    # Party Cannon
    379:["The party cannon’s loaded with paper hats. Keep it cool until the shop opens.",
        "I’ll pick the hats off the roof.", "Aim it at the shorter queue.", "Everybody got one? Fire again!"],
    # Farmhouse Move
    380:["We’ve booked a goods train for the farmhouse. Leave the porch facing the engine.",
        "Send the chimney by post.", "I’ll sweep up the porch.", "I can still smell the pie inside."],
    # Cathedral Bell
    381:["The post office wants a bell for the last collection. Try to keep it quiet till then.",
        "A rather small ding.", "That’ll wake the sorting room.", "Last post! Get those letters in."],
    # Stranded Trawler
    382:["Yes, the trawler really is bound for the crater. The lake’s just over the rim.",
        "We can fish off the bank.", "Keep a bucket by your feet.", "We’ll be home with trout by tea."],
    # Fossil Skeleton
    383:["The skeleton stands under the shuttle. The tail has to go round a landing wheel.",
        "I’ll call it a study in bones.", "Hand me the spare ribs.", "It’s looking up at the shuttle!"],
    # Crashed Saucer
    384:["Bring the saucer to the museum. The owner’s waiting by the lost property desk.",
        "He says it used to be round.", "One more dent for the report.", "He’s offered us a ride home."],
    # Frozen Mammoth
    385:["Our passenger’s been frozen for ten thousand years. Keep him cold till boarding.",
        "He’s blinking. Get the vet.", "We’ll put ice round the tusks.", "Still asleep after all that."],
    # Rocket Stage
    386:["The rocket goes by rail from here. Keep the engine cool up to the siding.",
        "Tell the driver to hold the train.", "Give it a minute in the shade.", "Couple it up. We’re clear to go."],
    # Turbine Blade
    387:["Someone’s posted a wind turbine blade. We’ve opened both ends of the depot.",
        "I think it’ll fit the letterbox.", "I’ll wrap the tip again.", "Sign here for oversize mail."],
    # Coaster Loop
    388:["The coaster loop fits the crater rim exactly. We did the sums twice.",
        "A gentle slope for beginners.", "There’s a bit of a kink at the top.", "The rails meet to the inch!"],
    # Concert Organ
    389:["For the shuttle anniversary we’re playing the launch on a pipe organ. Bring earplugs.",
        "We’ve got a whistle at least.", "The low pipes sound convincing.", "I felt the floor lift!"],
    # Buttercup Sheep
    1020:["Buttercup’s tired after shearing. There’s a warm pen ready by the lambs.",
        "I’ll sit with her for a while.", "She wants her blanket.", "Fast asleep in fresh straw."],
    # Maple the Bear
    1021:["Maple sleeps through rain and thunder. A horn will wake her in a second.",
        "She’s asking for breakfast.", "One big yawn, then quiet.", "She’s still dreaming of honey."],
    # Daisy Cow
    1022:["Daisy likes a slow run home after milking. Her calf’s waiting in the stable.",
        "Take your time, old girl.", "She’ll settle when she sees him.", "Two noses over the gate."],
    # Piglet
    1023:["The little pig sleeps best on a folded coat. You can borrow mine for the ride.",
        "I’ll wash the coat tomorrow.", "One ear’s still twitching.", "You can hear him snore!"],
    # Mountain Goat
    1025:["Keep the goat calm on the way down. She’ll climb the gate if she gets excited.",
        "She’s on the roof again.", "Keep a hand on that latch.", "All four feet on the ground!"],
    # Chestnut Pony
    1026:["Chestnut likes to see where she’s going. Take the bends wide and easy.",
        "Steady, girl. Here’s an apple.", "She’s found the oat bucket.", "Did she sleep the whole way?"],
    # Pack Donkey
    1027:["Our donkey’s carried the post all week. Let him ride home for a change.",
        "That’s quite a complaint.", "A good roll will put him right.", "He’s resting his chin on you."],
}
