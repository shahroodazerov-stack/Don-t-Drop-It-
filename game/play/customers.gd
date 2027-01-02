## Notes on the signed delivery slips, from the customer who wrote the ticket.
## Rows are indexed by job, then by surviving pieces. No delivery at zero stars.
extends RefCounted

const REPLIES := {
    # Buttercup Valley
    0:["", "We’ll cut it very thin.", "Gran, we need two little people!", "Look, Gran! They know our dance!"],
    1:["", "Black coffee it is, then.", "Enough for porridge.", "Full to the brim."],
    2:["", "Straight into the cider vat.", "Save the bruised ones for me.", "Put a bushel by for the sheep."],
    3:["", "That bird’s too fat to fly.", "She knows what’s in the sacks.", "Quick, shut the mill door!"],
    4:["", "Enough for a nice low wall.", "That’ll be the back of the barn.", "Dad, we can put the roof on!"],
    5:["", "Fetch the soup pot.", "The judges only see one side.", "Blue ribbon. I can feel it."],
    6:["", "A very short concert.", "I’ll count you in again.", "I saved you a seat by the brass."],
    7:["", "Where was the kitchen again?", "Mind the step. It’s in the hall.", "My tea’s still on the table!"],

    # Pinewood
    8:["", "She’s up. Hide the honey.", "Hum her back to sleep.", "I can hear her snoring from here."],
    9:["", "He left us the napkins.", "Who puts a paw print in a pie?", "Fancy a sandwich up the tree?"],
    10:["", "Easy, Chestnut. You’re home.", "An apple ought to square us.", "She slept through the whole lake road."],
    11:["", "I can make a footstool.", "Just enough for a bunk bed.", "Hear that? The saws are running!"],
    12:["", "Plug in the fridge first.", "Lights on. Kettle off for now.", "The whole valley lit up at once!"],
    13:["", "Does anyone here play drums?", "Take it down half a step.", "Even the fireflies came in on cue."],
    14:["", "Has it still got my hat?", "Give me that slip. Drop it!", "Good chest. Have a biscuit."],
    15:["", "We’ll do the bass part by mouth.", "That whistle’s new.", "You can hear it across the lake!"],

    # Port Limone
    16:["", "Just Halley, then.", "Two comets for the night tank.", "Three tails. Count them again!"],
    17:["", "One glass. Six straws.", "We’ll top it up with ice.", "Ring for a second round!"],
    18:["", "Get the big bucket.", "She always did lean to port.", "First time she’s come in dry."],
    19:["", "Hand me a straw, would you?", "That cherry’s a strong swimmer.", "Three spoons, please!"],
    20:["", "One bulb will get us to dawn.", "Light’s on. Mind the straw.", "There! The fleet’s turning home."],
    21:["", "It’s a drinking fountain now.", "Good. We’ve got a trickle.", "Kids, get your shoes off!"],
    22:["", "It’ll float. On its side.", "Tell the judges the beak counts.", "Round the duck and back. Go!"],
    23:["", "We’ve patched worse at sea.", "That’s a land barnacle.", "Safe in her shed. Good old girl."],

    # Frostcap
    24:["", "It’s snowing on my boots.", "Now both houses have a draught.", "There’s our igloo. There’s us!"],
    25:["", "Set it down by the drain.", "Do swans need ears?", "Get the chisel. It needs your name."],
    26:["", "Hello, you two.", "They’ve made a tiny shoal!", "I’ll get the big tank down."],
    27:["", "Where do we keep the mop?", "I’ll take the sticky case.", "Toast for everyone!"],
    28:["", "The goat left us a pickle.", "He ate the return tickets too?", "Room for one more in the gondola!"],
    29:["", "Just enough to get us there.", "I’ll take the cooler ones.", "Pressure’s good. Clear the pad!"],
    30:["", "I think the mountain heard.", "Was that an echo?", "You can let go of the clapper now."],
    31:["", "Easy with that last strap.", "We’ll comb the ice out.", "Look at those eyelashes!"],

    # Red Mesa
    32:["", "I’ve lost a button. Stand back.", "My belt buckle’s stuck.", "I lost that wrench in ’82!"],
    33:["", "That covers my lunch.", "I’ll owe the night shift.", "Line up, lads. Payday!"],
    34:["", "Fold it over. Calzone.", "Cheese goes on top next time.", "Still hot! Call the night shift."],
    35:["", "Little calves first.", "One trough at a time, then.", "They heard you a mile off."],
    36:["", "We’ll all have to share.", "Front row gets first dibs.", "Pass it down. Quiet bit coming."],
    37:["", "A whisker, maybe?", "Look, Gran. Two ears.", "There he is, right over our house."],
    38:["", "We’ll need the big jack.", "It made that noise before.", "Would you look at that. Out of fuel."],
    39:["", "All I see is the crack.", "Try the other eyepiece.", "There’s a whole desert in one grain."],

    # Riverton
    40:["", "Still teatime.", "We’ll set it by the next tram.", "On the stroke of midnight!"],
    41:["", "He needs a sit-down.", "He’s waving with the wrong hand.", "His first step was towards you!"],
    42:["", "Three tickets, please. On you.", "Split it with the cabbie?", "Pick a seat. I’m paying."],
    43:["", "There’s a gap in his smile.", "Dibs on the gold tooth.", "I catalogued that as a pebble."],
    44:["", "Tweezers are in the top drawer.", "We can grow another from that bit.", "Oh! One’s about to flower."],
    45:["", "It’ll make a lovely lamp.", "Hang it a little higher.", "A hundred little rainbows!"],
    46:["", "They’re already on lap two.", "False start. Back to the line!", "Would you do the honours?"],
    47:["", "Everybody off at the kerb.", "We can straighten that on the rails.", "Tickets, please. Even you, driver."],

    # Rocket Ridge
    48:["", "Cut the power to the canteen.", "The fans are coming back on.", "Control here. We have power."],
    49:["", "Hand me that towel.", "There’s a little fog on the glass.", "Still reading forty below."],
    50:["", "That’s quite a mountain you drew.", "That spike was my foot. Sorry.", "We picked up a mouse at the gate."],
    51:["", "Whose tracks are those?", "We’ll start it on the flat.", "First prints on the moon! Almost."],
    52:["", "Everyone behind the yellow line.", "Let it cool before we spin it up.", "Field’s steady. Close the ring."],
    53:["", "Catch that string!", "One more knot should do it.", "Ready? Let go on three!"],
    54:["", "We can patch the patch.", "Any good with a needle?", "We’ll be aloft by dawn."],
    55:["", "Pass the hose! Right, we’re clear.", "One scorch mark. We can fly.", "All green. Start the countdown!"]
}
