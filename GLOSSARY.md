# Slay the Stone

A single-player card game: the player fights a series of computer-controlled **Enemies**, each with its own **Deck**, using **Minions** and **Spells**.

## Structure

**Run**:
A sequence of **Battles** against progressively harder **Enemies**, during which the player collects new **Cards**.

**Room**:
A themed stop in a **Run** (each one a decade, from the 1920s to the present) that holds exactly one **Battle**. Its theme decides the **Enemy** and its **Deck**.

**Battle**:
One fight between the player and a single **Enemy**, played in alternating **Turns**, player first, until one side's **Hero** is defeated.
_Avoid_: Fight, match, encounter

**Enemy**:
The computer-controlled opponent in a **Battle**, with its own **Hero**, **Deck** and **Board** row.
_Avoid_: Opponent (except when speaking generally about either side), AI

**Hero**:
A side's own attackable body: the player's **Hero** and the **Enemy**'s **Hero**. It has **Health** and can have **Block**; a **Battle** is lost when your **Hero** is defeated.
_Avoid_: Character, player character, face

**Turn**:
One side's go: draw a fresh **Hand**, spend **Energy** to play **Cards**, make **Minion** attacks, then discard the rest of the **Hand**.

## Cards

**Card**:
A playable card, either a **Minion** or a **Spell**, with an **Energy** **Cost**. Both the player and the **Enemy** play **Cards** from their own **Deck**.

**Cost**:
The **Energy** a **Card** takes to play.

**Minion**:
A **Card** that is placed into an empty **Card Slot** on its owner's **Board** row and stays there, with **Attack** and **Health**, until defeated. From its owner's next **Turn** onward, once per **Turn**, it can attack an enemy **Minion** or the enemy **Hero**; only the attacker deals damage. A defeated **Minion** goes to its owner's **Discard Pile**.

**Spell**:
A **Card** that resolves its effect (such as dealing **Damage** or gaining **Block**) as soon as it is played, then goes to its owner's **Discard Pile**.

## Zones

**Deck**:
The face-down pile each side draws **Cards** from. When it runs out, that side's **Discard Pile** is shuffled back in to form a new **Deck**.

**Hand**:
The **Cards** a side has drawn and can currently play.

**Discard Pile**:
Where a side's resolved **Spells** and defeated **Minions** go.
_Avoid_: Graveyard

**Board**:
The play area, made of one row of five **Card Slots** for each side.

**Card Slot**:
One of the five spaces in a side's **Board** row; it holds at most one **Minion**. When all five are full, that side can't place more **Minions**.

## Resources

**Energy**:
The resource spent to play **Cards**: a fixed amount at the start of each **Turn**; any left unspent is lost.
_Avoid_: Mana

**Attack**:
A **Minion**'s stat: how much damage it deals when it attacks. Also the act of a **Minion** attacking.

**Damage**:
What a **Spell** deals to a **Minion** or **Hero**, reducing **Block** first, then **Health**.

**Health**:
How much damage a **Minion** or **Hero** can take before being defeated.
_Avoid_: HP, life

**Block**:
Protection on a **Hero** that absorbs **Damage** and **Attacks** before **Health** does. It stacks, and resets to zero at the start of its owner's **Turn**. Only **Heroes** can have **Block**, never **Minions**.
_Avoid_: Armour, shield
