local message = require("neohack.message")
local utils = require("neohack.utils")

local M = {}

--- You can do an action with an object to a target
---@class Request
---@field action string
---@field object string|nil
---@field target string|nil

---comment
---@param raw_string string
---@return Request|nil
M.parse_request = function(raw_string)
  local words = utils.split_words(raw_string)
  if words == nil or #words == 0 then
    return nil
  end

  return {
    action = words[1],
    object = words[2],
    target = words[3],
  }
end

M.no_actions_one = {
  "computer says no",
  "You forgot how to %s",
  "You could %s but you decide not to",
  "You %s but then nothing happened",
  "You tried to %s but it was a bit embarassing",
  "You %s again and again but it just doesn't work",
  "I’m sorry, Dave. I’m afraid I can’t do that",

  "Why would you want to %s, even Gandalf would be confused.",
  "Attempting to %s? You must be as lost as a hobbit in Mordor.",
  "You can't just %s and expect dragons to bow to you.",
  "Trying to %s? This ain't your first rodeo, pal.",
  "You've got some nerve trying to %s in this town.",
  "You can't just %s; this isn't a pulp fiction novel.",
  "Arrr, ye can't %s without me parrot's permission.",
  "Trying to %s? You're walking the plank for sure!",
  "Even Blackbeard himself wouldn't dare to %s.",
  "Are you trying to %s? That's not how wormholes work!",
  "You can't just %s; it defies all known laws of physics.",
  "The Federation doesn’t condone attempts to %s.",
  "Are you trying to %s? That's not how wormholes work!",
  "You can't just %s; it defies all known laws of physics.",
  "The Federation doesn’t condone attempts to %s.",
  "You're gonna try to %s? Well, I'll be a tumbleweed's uncle.",
  "In this dusty town, folks don't take kindly to those who %s.",
  "You can't just %s, not even with the sheriff's badge.",
  "Trying to %s? Not even Superman can pull that off.",
  "You can't %s; even the Justice League is stumped.",
  "That’s a super-villain move, trying to %s.",
  "Did you just try to %s? That's like rebooting a toaster.",
  "You can't %s; this isn't a sci-fi movie.",
  "Attempting to %s? That’s a 404 error waiting to happen.",
  "You think you can %s? Even Merlin would be stumped.",
  "Trying to %s? Did you forget your spellbook?",
  "You can't just %s; the elves would be appalled.",
  "Trying to %s? That's more suspicious than a raincoat in the desert.",
  "You can't %s; it's not in the cards, gumshoe.",
  "You wanna %s? This ain't my first case, rookie.",
  "Ahoy! You can't %s without a proper Jolly Roger.",
  "Trying to %s? Ye must be three sheets to the wind.",
  "You can't %s; even Davy Jones would laugh.",
  "Attempt to %s? That's light-years away from possible.",
  "You can’t just %s; it’s against the Galactic Code.",
  "Trying to %s? You must be from an alternate dimension.",
  "You reckon you can %s? Not in this dusty town, partner.",
  "Trying to %s? That's a showdown waiting to happen.",
  "You can't %s; even the tumbleweeds disagree.",
  "Thinking you can %s? Not even with all the superpowers combined.",
  "Trying to %s? That's beyond even the Avengers’ paygrade.",
  "You can’t %s; it's not on the superhero registry.",
  "Attempting to %s? That's a firmware update you don't have.",
  "You can't just %s; not even the latest patch can fix that.",
  "Trying to %s? You must have encountered a serious bug.",
  "You really want to %s? That's as sensible as Vogon poetry.",
  "Thinking you can %s? You'd need a Pan Galactic Gargle Blaster for that.",
  "Planning to %s? Don't forget your towel!",
  "Attempting to %s? Not even Zaphod would dare.",
  "Going to %s? Marvin would find that depressing.",
  "Trying to %s? That's utterly improbable.",
  "About to %s? Make sure it's not Thursday.",
  "Hoping to %s? Even the Guide would advise against it.",
  "Preparing to %s? That's a job for the Heart of Gold.",
  "Believing you can %s? You must have the Infinite Improbability Drive.",
}

M.no_actions_two = {
  "computer says no",
  "I’m sorry, Dave. I’m afraid I can’t do that",
  "Why would you want to %s especially with a %s",

  "I'm pretty sure you can't %s a %s without some serious magic involved.",
  "Have you tried turning it off and on again? Because you definitely can't %s with a %s.",
  "In which universe does it make sense to %s a %s? Not this one, that's for sure!",
  "Do you have a permit to %s a %s? Thought so.",
  "Even the wizards of yore couldn't %s a %s. Nice try, though!",
  "Attempting to %s a %s is like trying to teach a fish to climb a tree. Good luck!",
  "This isn't your ordinary %s. Trying to %s it is downright impossible.",
  "I've seen many things in my time, but trying to %s a %s takes the cake.",
  "Unless you're hiding superpowers, you can't %s a %s here.",
  "Trying to %s a %s? That's a one-way ticket to nowhere!",
  "Are you trying to %s with a %s? I'm not sure Larry himself would dare!",
  "Did you really think %sing a %s would get you anywhere here? Nice try, Casanova.",
  "Oh, you naughty thing! %sing a %s won't win you any points in this game.",
  "If Larry can't %s a %s, then neither can you. Let's try something less... adventurous.",
  "Ah, the classic %s a %s move. Too bad it's as useful as a broken heart.",
  "Even Leisure Suit Larry would blush at the thought of %sing a %s!",
  "Trying to %s a %s? This isn't that kind of adventure, if you know what I mean.",
  "I'm flattered, but no amount of charm will let you %s a %s here.",
  "Not even Larry's smooth moves can make %sing a %s a thing.",
  "Whoa there, tiger! %sing a %s is a no-go, even for someone as suave as you.",
  "Houston, we have a problem! %sing a %s is as effective as a broken hyperspace drive.",
  "Did you really think %sing a %s would help? You must be stuck in a temporal anomaly!",
  "Even the Sarien battlecruisers would laugh at the thought of %sing a %s!",
  "That's a negative on the %s with a %s. Better recalibrate your tricorder.",
  "Attempting to %s a %s? Not even StarCon Academy would approve of that maneuver.",
  "You’re trying to %s a %s? I’d say that’s an out-of-this-world mistake!",
  "Attempting to %s a %s? You'd have better luck navigating the Labion Terror Beast.",
  "Roger, your attempt to %s a %s is more baffling than a two-headed, Martian pygmy!",
  "Engage your brain, space cadet! %sing a %s isn't in this galaxy's protocol.",
  "Attempting to %s with a %s? That's as sensible as Vogon poetry.",
  "Trying to %s with a %s? You'd have better luck with a Pan Galactic Gargle Blaster.",
  "You think you can %s with a %s? Not without your trusty towel.",
  "Not even Zaphod Beeblebrox would %s with a %s.",
  "You're as optimistic as Marvin trying to %s with a %s.",
  "Imagine trying to %s with a %s. Utterly improbable.",
  "Only a hitchhiker would try to %s with a %s.",
  "That's as peculiar as trying to %s with a %s.",
  "Even the Guide wouldn't recommend trying to %s with a %s.",
  "That's as futile as trying to %s with a %s.",
}

M.no_actions_three = {
  "Nobody ever tried to %s a %s in the %s before, congratulations!",
  "Is not valid bencoding err:%s status:%s stacktrace:%s",

  "You really think you can %s with a %s in the %s? Good luck!",
  "That's a bold move to %s with a %s near the %s!",
  "Attempting to %s with a %s on the %s? That's hilarious.",
  "Not even the bravest adventurer would %s with a %s under the %s.",
  "Trying to %s with a %s next to the %s is just asking for trouble.",
  "Imagine trying to %s with a %s inside the %s. Ridiculous!",
  "You must be out of your mind to %s with a %s outside the %s.",
  "That's as crazy as trying to %s with a %s above the %s.",
  "Nobody in their right mind would %s with a %s below the %s.",
  "That's as futile as trying to %s with a %s in front of the %s.",
  "Trying to %s with a %s in the %s? That's a one-way ticket to the chief's office.",
  "Attempting to %s with a %s near the %s? That's not in the training manual.",
  "You call that police work? %s with a %s on the %s is just reckless.",
  "Not even the most decorated officer would %s with a %s under the %s.",
  "You're as bold as they come to %s with a %s next to the %s.",
  "Just imagine trying to %s with a %s inside the %s. Absurd!",
  "Only a rookie would try to %s with a %s outside the %s.",
  "That's as futile as trying to %s with a %s above the %s.",
  "You're asking for trouble if you try to %s with a %s below the %s.",
  "That's as laughable as trying to %s with a %s in front of the %s.",
  "You think you can %s with a %s in the %s? That's against protocol!",
  "Only a rookie would attempt to %s with a %s near the %s.",
  "Trying to %s with a %s on the %s? That's a fast track to a reprimand.",
  "Even the chief would shake his head at trying to %s with a %s under the %s.",
  "You’re braver than most to %s with a %s next to the %s.",
  "Imagine the paperwork if you tried to %s with a %s inside the %s.",
  "You must be joking if you think you can %s with a %s outside the %s.",
  "That's as futile as trying to %s with a %s above the %s.",
  "You're asking for a lecture if you try to %s with a %s below the %s.",
  "That's as ridiculous as trying to %s with a %s in front of the %s.",
  "Attempting to %s with a %s in the %s? Even King Graham would be puzzled.",
  "Trying to %s with a %s near the %s? That's as strange as a talking owl.",
  "You think you can %s with a %s on the %s? Only in Daventry!",
  "Not even a magic spell can help you %s with a %s under the %s.",
  "You're as brave as a knight to %s with a %s next to the %s.",
  "Imagine trying to %s with a %s inside the %s. Utterly fantastical!",
  "Only a true adventurer would try to %s with a %s outside the %s.",
  "That's as peculiar as trying to %s with a %s above the %s.",
  "Even the gnomes would laugh at trying to %s with a %s below the %s.",
  "That's as whimsical as trying to %s with a %s in front of the %s.",
  "Attempting to %s with a %s in the %s? That's as sensible as Vogon poetry.",
  "Trying to %s with a %s near the %s? You'd have better luck with a Pan Galactic Gargle Blaster.",
  "You think you can %s with a %s on the %s? Not without your trusty towel.",
  "Not even Zaphod Beeblebrox would %s with a %s under the %s.",
  "You're as optimistic as Marvin trying to %s with a %s next to the %s.",
  "Imagine trying to %s with a %s inside the %s. Utterly improbably.",
  "Only a hitchhiker would try to %s with a %s outside the %s.",
  "That's as peculiar as trying to %s with a %s above the %s.",
  "Even the Guide wouldn't recommend trying to %s with a %s below the %s.",
  "That's as futile as trying to %s with a %s in front of the Heart of Gold.",
}

---comment
---@param request Request
M.no_action = function(request)
  if request.target then
    local msg = M.no_actions_three[math.random(#M.no_actions_three)]
    message.notify(string.format(msg, request.action, request.object, request.target))
  elseif request.object then
    local msg = M.no_actions_two[math.random(#M.no_actions_two)]
    message.notify(string.format(msg, request.action, request.object))
  else
    local msg = M.no_actions_one[math.random(#M.no_actions_one)]
    message.notify(string.format(msg, request.action))
  end
end

return M
