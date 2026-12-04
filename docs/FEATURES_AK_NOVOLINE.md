# AK Admin and Novoline: every feature, and what Puppy Admin has

Made from the two scripts (AK Admin: the deobfuscated dump on branch `ccr-83cbed05-mkflit`; Novoline: the owner's `novoline.lua`) and Puppy Admin's command list. **Yes** = Puppy Admin has it (maybe under another name, given in Notes). **Alts only** = Puppy Admin has it as an alt command. **No** = not in Puppy Admin (usable candidates to add). **Left out** = deliberately not implemented. Descriptions are the scripts' own help text; what a command really does in a given game is not checked here (many effects are only visible to you: "locally").

## Summary

| | AK Admin | Novoline commands |
|---|---|---|
| Yes | 72 | 117 |
| Alts only | 5 | 5 |
| No | 69 | 200 |
| Left out | 7 | 5 |
| Total | 153 | 327 |

Novoline's reanimation panel (library, states, live, every trick, keys, copy / sync / mimic / pair) is all in Puppy Admin's `reanim` window; its movement engines (fly, superfly, hatfly, helicopter, noclip, airwalk, swim, waypoints, follow / orbit / spectate) and performance commands are Puppy Admin's own commands. The table below is Novoline's whole command list.

## AK Admin (153 commands)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| admincheck | Check which players in the server have admin permissions | No |  |
| age | Check player account age [user] | No |  |
| aimlock | Automatically lock aim onto players | No |  |
| aitools | Use AI tool helpers for your character | No | loads a third-party tool |
| ambient | Change map lighting color | Yes |  |
| animcopy | Copy animations of nearby players | Yes | as reanim > Copy |
| animlogger | Log and track animation IDs being played | Yes | as animlog |
| animrecorder | Record your character animations | Yes | as reanim > Record |
| antiafk | Prevent getting disconnected for being AFK | Yes |  |
| antiall | Disable all standard restrictions locally | No |  |
| antifling | Prevent other players from flinging you | Yes |  |
| antisit | Prevent your character from sitting down | Yes |  |
| antislide | Prevent character from sliding on icy surfaces | No |  |
| antivcban | Prevent voice chat ban | Yes |  |
| antivoid | Prevent falling into the void (teleports you back) | Alts only | alt antivoid |
| autoclicker | Automatically click your mouse rapidly | Yes |  |
| backpack | View player backpack [user] | No |  |
| ball | Turn your character into a physical ball | No |  |
| bhop | Bunny hop automatically | Yes |  |
| block | Block player [user] | No |  |
| blur | Add blur effect | No |  |
| bring | Bring player to you [user] | Alts only | alt bring |
| call | Call players with custom phone/ringing effects | No |  |
| caranims | Play car animations | No |  |
| chams | Highlight players | Yes | as esp panel (chams) |
| chatcolor | Change your chat message color | No |  |
| chatlogs | Open the chat logger GUI to see all messages | Yes |  |
| clear | Clear console | No |  |
| clearerror | Clear error logs | No |  |
| clickdelete | Delete parts by clicking | Yes |  |
| clicktp | Hold Ctrl and Click to teleport | Yes |  |
| clip | Disable walk through walls | Yes |  |
| colbring | Bring parts or unanchored objects locally | No |  |
| console | Open developer console | No |  |
| copy |  | Yes | as reanim > Copy |
| crash | Close the game client | Left out | crashes the client / server |
| day | Change local time to day | Yes |  |
| destroy | Destroys all AK Admin GUIs and stops all functions. | No |  |
| dex | Load Dex Explorer natively (Alias: !explorer) | No | loads a third-party tool |
| domainexpansion | Trigger a domain expansion visual effect | No |  |
| dropkick | Play a dropkick animation on target | No |  |
| emotes | Open custom emotes menu | Yes |  |
| esp | See players through walls (Infinite Yield ESP) | Yes |  |
| explorer | alias of !dex | No | loads a third-party tool |
| facebang | Weld character face to target | Left out | sexual harassment of another player |
| facebang2 | Weld faces together | Left out | sexual harassment of another player |
| faceless | Remove your face locally | No |  |
| fixcam | Fix broken camera | Yes |  |
| fling | Fling player into the air [user] | Alts only | alt fling |
| flip | Flip your character upside down | No |  |
| fov | Change field of view to [number] | Yes |  |
| freecam | Fly camera freely | Yes |  |
| freegamepass | Unlock paid gamepasses locally in supported games | Left out | unlocks paid gamepasses (bypasses purchases) |
| friend | Send friend request to [user] | No |  |
| ftap | Fast tap/fast click objects | No |  |
| ftp | Free TP (Teleport) options | Yes |  |
| fullbright | Remove shadows and darkness | Yes |  |
| gokutp | Teleport behind a player with Goku sound effect | No |  |
| gravity | Change map gravity to [number] | No |  |
| headless | Remove your head locally | No |  |
| headsit | Sit on player's head [user] | No |  |
| hide | Hide player character [user] | Yes |  |
| hipheight | Change floating height to [number] | Yes |  |
| hug | Hug another player | Left out | harassment (forced contact) |
| infbaseplate | Create an infinite size baseplate locally | Yes |  |
| inspect | Inspect player avatar [user] | Yes |  |
| invis | Turn your character invisible locally | No |  |
| jerk | Play an offset jerk animation on target | Left out | sexual harassment of another player |
| jp | alias of !jumppower | No |  |
| jump | Force character to jump | No |  |
| jumppower | Change jump height to [number] (Alias: !jp) | No |  |
| kidnap | Attach another player to you to kidnap them | Left out | harassment (dragging another player) |
| kill |  | Yes |  |
| limborbit | Orbit parts around you | Yes | as limbs |
| loadpos | Teleport to your saved position | Yes | as gotowaypoint |
| mute | Mute player chat [user] | Yes |  |
| naked | Remove your clothes locally | No |  |
| name | Change your local display name to [string] | No |  |
| naturaldisastergodmode | Enable godmode in Natural Disaster Survival | No |  |
| night | Change local time to night | Yes |  |
| noclip | Walk through walls | Yes |  |
| noclipspeed | Change noclip speed to [number] | No |  |
| nofog | Remove map fog | Yes |  |
| nolimbs | Remove your limbs locally | No |  |
| nuke | Locally delete all map parts | Alts only | alt nuke |
| outfitstealer | Copy and wear target's outfit | No |  |
| partesp | Highlight specific parts with [string] | Yes |  |
| pinghop | Hop to another server based on ping | Yes |  |
| possaver | Save and load player coordinates | Yes | as waypoints |
| prefix | Change command prefix to [string] | Yes |  |
| r15 |  | No |  |
| r6 |  | No |  |
| re | Quick re-spawn/refresh character | No |  |
| reanim |  | Yes |  |
| rejoin | Rejoin the current server (Alias: !rj) | Yes |  |
| remotespy | Load SimpleSpy V3 to log remote events (Alias: !rspy) | No | loads a third-party tool |
| reverse | Reverse the direction of movements/controls | No |  |
| rizzlines | Spam random rizz lines in chat | No |  |
| rj | alias of !rejoin | Yes | as rejoin |
| rspy | alias of !remotespy | No | loads a third-party tool |
| savepos | Save your current position locally | Yes | as setwaypoint |
| serverhop | Hop to a new public server (Alias: !shop) | Yes |  |
| sfly | Super fly movement controls | Yes | as superfly |
| shaders | Apply custom graphics shaders locally | No | loads a third-party tool |
| shiftlock | Enable mobile shiftlock button | Yes |  |
| shlowest | Teleport to the server with fewest players | Yes |  |
| shmost | Teleport to the server with most players | Yes |  |
| shop | alias of !serverhop | Yes | as serverhop |
| sink | Sink into the ground | No |  |
| sit | Force character to sit | No |  |
| skymaster | Control sky and lighting | No |  |
| speed | Change walkspeed to [number] (Aliases: !ws, !walkspeed) | Yes |  |
| spin | Spin character around at [number] speed | Alts only | alt spin |
| spotify | Integrate and show Spotify status | No | loads a third-party tool |
| stalk | Stalk and follow another player | Yes | as alt stalk (alts) / follow |
| swim | Swim in the air | Yes |  |
| swordreach | Extend the range/reach of your sword tool | No |  |
| time | Set exact time to [number] | Yes |  |
| to | Teleport to player [user] | Yes | as goto |
| toggleui | Hides the UI into a draggable circle button. Click it to bring the UI back. | No |  |
| touchfling | Fling players upon touching them | No |  |
| tptool | Gives a tool to click teleport | Yes |  |
| trip | Make your character trip/fall over | No |  |
| uafling | Universal alternative fling method | No |  |
| ugcemotes | Play custom UGC emotes | Yes | as emotes |
| unbackpack | Stop viewing player backpack | No |  |
| unbhop | Disable bunny hop | Yes |  |
| unblock | Unblock player [user] | No |  |
| unblur | Remove blur effect | No |  |
| unchams | Stop highlighting players | Yes | as unesp |
| unclickdelete | Stop deleting parts | Yes |  |
| unesp | Stop seeing players through walls | Yes |  |
| unfling | Stop flinging | No |  |
| unfreecam | Revert camera | Yes |  |
| unfriend | Remove friend request/friendship from [user] | No |  |
| unfullbright | Revert map lighting | No |  |
| ungayify | Remove rainbow/pride visuals | No |  |
| unheadsit | Stop sitting on player's head | No |  |
| unhide | Unhide player character [user] | Yes |  |
| unmute | Unmute player chat [user] | Yes |  |
| unname | Revert local display name | No |  |
| unpartesp | Stop highlighting parts | Yes |  |
| unspin | Stop spinning | No |  |
| unswim | Disable swimming in the air | Yes |  |
| unview | Revert camera to your character | Yes | as unspectate |
| unxrays | Revert map translucency | Yes | as unxray |
| view | View another players camera [user] | Yes | as spectate |
| voidre | Reanimate character in the void | Yes | as reanim |
| walkonair | Create an invisible platform under your feet to walk in the air | No |  |
| walkspeed | alias of !speed | Yes | as speed |
| ws | alias of !speed | Yes | as speed |
| xrays | Make the map translucent | Yes | as xray |
| zoom | Change max camera zoom to [number] | No |  |

## Novoline commands (327)

### Movement (33)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| airwalk | Walk on air (Space to go up) | Yes |  |
| clearwaypoints | Delete all saved waypoints | Yes |  |
| clicktp | Hold Ctrl and click to teleport there | Yes |  |
| deletewaypoint | Delete a named waypoint | Yes |  |
| float | Spawn a platform beneath you (Q=down, E=up) | Yes |  |
| ftp | Teleport to mouse (F key) | Yes |  |
| goto | Teleport to player | Yes |  |
| gotowaypoint | Teleport to a saved waypoint | Yes |  |
| join | Join server by Job ID | Yes |  |
| nojumpcooldown | Remove jump cooldown in games | Yes |  |
| orbit | Orbit around player | Yes |  |
| pathfind | Pathfind to xyz or CFrame | Yes |  |
| rejoin | Rejoin this server | Yes |  |
| serverhop | Hop to a random server | Yes |  |
| setwaypoint | Save current position as a named waypoint | Yes |  |
| spectate | Spectate player camera | Yes |  |
| tptool | Equip click-to-teleport tool | Yes |  |
| tweengoto | Glide to a player | Yes |  |
| tweenspeed | Set tweengoto speed in studs per second | Yes |  |
| unairwalk | Disable airwalk | Yes |  |
| unclicktp | Stop click teleport | Yes |  |
| unfloat | Remove the float platform | Yes |  |
| unfollow | Stop following player | Yes |  |
| unftp | Disable FTP | Yes |  |
| unnojumpcooldown | Disable nojumpcooldown | Yes |  |
| unorbit | Stop orbiting | Yes |  |
| unpathfind | Stop current pathfinding route | Yes |  |
| unspectate | Stop spectating | Yes |  |
| untptool | Remove the teleport tool | Yes |  |
| unwalkto | Stop walking to player | Yes |  |
| walkto | Walk toward player | Yes |  |
| waypoints | List all saved waypoints | Yes |  |
| waypointtool | Equip a tool , click anywhere to place a waypoint there | Yes |  |

### Character (89)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| anchor | Freeze yourself in place | No |  |
| anim | Play animation by name or ID | Yes | as reanim |
| animspeed | Play your animations faster or slower | Yes | as reanim > Speed |
| antisit | Prevent being sat in a seat | Yes |  |
| antivoid | Put you back on the ground when you fall into the void | Alts only | alt antivoid |
| autojump | Jump again every time you land | No |  |
| clearwearing | Remove all worn accessories | No |  |
| clip | Disable noclip | Yes |  |
| disableanims | Disable character animations | No |  |
| disablesit | Prevent your character from sitting | No |  |
| drift | Sit and ice-slide with WASD | No |  |
| drophats | Drop hats as physical objects | No |  |
| enableanims | Enable character animations | No |  |
| enablesit | Re-enable sitting | No |  |
| fakelag | Open fakelag panel | No |  |
| firstperson | Lock the camera to first person | No |  |
| fly | Start flying; optional speed | Yes |  |
| fov | Set field of view | Yes |  |
| freeze | Anchor all your character parts (client) | No |  |
| friends | Open friends online panel | No |  |
| hamster | Turn into a hamster ball | No |  |
| hatfly | Fly your hat while body is parked under map | Yes |  |
| hats | Restore removed accessories | No |  |
| hipheight | Set humanoid hip height | Yes |  |
| infjump | Open infjump panel | No |  |
| invisible | Open invisible panel | No |  |
| jerk | Equip jerk tool | Left out | sexual harassment of another player |
| jump | Set jump power | No |  |
| lay | Lie down | No |  |
| loopjp | Loop jump power/height | No |  |
| loopws | Loop walkspeed | No |  |
| maxslope | Set the steepest slope you can walk up | No |  |
| naked | Remove all clothing | No |  |
| noclip | Walk through walls | Yes |  |
| nohats | Remove your accessories | No |  |
| norotate | Stop your character turning with the camera | No |  |
| npc | Start acting like an NPC | No |  |
| platform | Spawn platform under you | Yes | as float |
| reanim | Open reanim animations panel | Yes |  |
| refresh | Respawn and return to the same spot | No |  |
| removebaseplate | Remove all baseplates | No |  |
| reset | Kill your character | No |  |
| respawn | Respawn your character | No |  |
| rewind | Open rewind panel (hold key to rewind position) | Yes | as reanim > Reverse |
| sexyflip | Play Hot Backflip once | No |  |
| shiftlock | Enable shift-lock (if game has it off) | Yes |  |
| sit | Make your character sit | No |  |
| sitwalk | Walk with sit animation | No |  |
| spasm | Play spasm animation | No |  |
| spawnpoint | Respawn where you are standing now | No |  |
| speed | Set walk speed | Yes |  |
| spin | Spin your character | Alts only | alt spin |
| stationarywalk | Full-speed walk anims while moving slower | No |  |
| stopanim | Stop looping animation | Yes | as reanim > Stop animation |
| stopnpc | Stop acting like an NPC | No |  |
| superfly | Open Superfly panel (mouse/touch flight) | Yes |  |
| swim | Float in zero-gravity swim | Yes |  |
| thirdperson | Unlock the camera from first person | No |  |
| togglefly | Toggle fly on/off | Yes |  |
| trip | Fall over | No |  |
| ugc2 | Open UGC emote menu | No |  |
| unanchor | Unfreeze yourself | No |  |
| unanimspeed | Play your animations at normal speed | Yes | as reanim > Speed |
| unantisit | Disable antisit | Yes |  |
| unantivoid | Stop antivoid | Alts only | alt unantivoid |
| unautojump | Stop autojump | No |  |
| unchar | Go back to your own avatar | No |  |
| undrift | Stop drifting | No |  |
| unfly | Stop flying | Yes |  |
| unfreeze | Unanchor your character | No |  |
| unhamster | Disable hamster ball | No |  |
| unhatfly | Stop hatfly and restore your character | Yes |  |
| uninfjump | Disable infinite jump | No |  |
| unloopjp | Stop looping jump power | No |  |
| unloopws | Stop looping walkspeed | No |  |
| unnoclip | Restore collision | Yes |  |
| unnorotate | Let your character turn again | No |  |
| unnpc | Stop acting like an NPC | No |  |
| unsitwalk | Restore walk animation | No |  |
| unspasm | Stop spasm | No |  |
| unspin | Stop spinning | No |  |
| unstationarywalk | Disable stationary walk | No |  |
| unsuperfly | Disable superfly mode | Yes |  |
| unswim | Stop swimming | Yes |  |
| unwalltp | Disable wall top teleport | No |  |
| unwear | Remove all worn accessories | No |  |
| walltp | Toggle wall top teleport | No |  |
| wear | Wear a hat/accessory by asset ID | No |  |
| zip | Open Zip panel; teleport forward | No |  |

### Troll (43)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| annoy | Teleport around a player | No |  |
| asseat | Open asseat panel, make people eat your ass. | No |  |
| attach | Weld yourself to a player | Yes | as reanim > Tricks > Limb attachment |
| bang | Open bang control panel | Left out | sexual harassment of another player |
| carpet | Lie under player | No |  |
| creepywalk | Creepy looped walk/run anim | No |  |
| facebang | Open facebang control panel | Left out | sexual harassment of another player |
| fakeout | Briefly void yourself then snap back | No |  |
| fling | Spin fling yourself | Alts only | alt fling |
| helicopter | Fly while spinning like a helicopter | Yes |  |
| hide | Make player invisible | Yes |  |
| loopdelete | Keep hiding player on respawn | No |  |
| loopfling | Loop fling a player | No |  |
| nilchar | Nil your character (server-side invisible) | No |  |
| stalk | Follow player silently | Yes | as alt stalk (alts) / follow |
| stare | Stare at a player | No |  |
| starenear | Stare at the closest player | No |  |
| suck | Suck a player | No |  |
| timestop | Open timestop panel / freeze all players | No |  |
| touchfling | Open TouchFling panel (fling + no-clip toggles) | No |  |
| unannoy | Stop annoying | No |  |
| unasseat | Stop asseat | No |  |
| unasseat2 | Stop asseat2 - weld method. Do not use on shitty executors. | No |  |
| unattach | Remove attach weld | Yes | as reanim > Tricks > Let go all |
| unbackpack | Stop riding back | No |  |
| unbang2 | Stop bang2 - weld method. Do not use on shitty executors. | Left out | sexual harassment of another player |
| uncarpet | Stop carpet | No |  |
| uncreepywalk | Restore walk/run animation | No |  |
| unfacebang | Stop facebang | Left out | sexual harassment of another player |
| unfling | Stop flinging | No |  |
| unheadsit | Stop headsitting | No |  |
| unheadstand | Stop headstand | No |  |
| unhelicopter | Stop helicopter fly + anim | Yes |  |
| unhide | Restore player visibility | Yes |  |
| unloopdelete | Stop loop deleting player | No |  |
| unloopfling | Stop loop flinging | No |  |
| unnilchar | Restore nilled character | No |  |
| unshouldersit | Stop sitting on shoulder | No |  |
| unstalk | Stop stalking | No |  |
| unstare | Stop staring | No |  |
| unstarenear | Stop staring at closest | No |  |
| unsuck | Stop suck | No |  |
| untimestop | Unfreeze all players | No |  |

### Exploit (31)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| adonisbypass | Bypass Adonis admin detection | No | loads a third-party tool |
| aimbot | Open Aimbot panel | No |  |
| antikick | Client-side anti-kick hook | Yes |  |
| antiteleport | Block TeleportService from moving you | No |  |
| cobalt | Improved RemoteSpy | No | loads a third-party tool |
| dex | Load Dex Explorer | No | loads a third-party tool |
| disableproximityprompts | Disable all ProximityPrompts | No |  |
| enableproximityprompts | Enable all ProximityPrompts | No |  |
| esp | Open ESP panel | Yes |  |
| fireclickdetectors | Fire all ClickDetectors in workspace | No |  |
| fireproximityprompts | Fire all proximity prompts | No |  |
| fireproximitypromptsfind | Fire proximity prompts matching name | No |  |
| hitbox | Enlarge player hitboxes on your screen | Yes | as esp panel (hitboxes) |
| instantproximityprompts | Fire proximity prompts the moment you hold them | No |  |
| iy | Load Infinite Yield | No | loads a third-party tool |
| naturaldisastergodmode | Toggle god mode for Natural Disaster Survival | No |  |
| noproximitypromptlimits | Set all ProximityPrompt MaxActivationDistance to huge | No |  |
| radar | Open radar panel | No |  |
| raknet | Open RakNet desync panel | No |  |
| reach | Extend equipped tool size for reach | No |  |
| remotespy | Load RemoteSpy | No | loads a third-party tool |
| unantikick | Disable anti-kick | Yes |  |
| unantiteleport | Re-enable teleportation | No |  |
| unhitbox | Restore player hitboxes | Yes | as unesp |
| uninstantproximityprompts | Disable instant proximity prompts | No |  |
| unradar | Disable radar | No |  |
| unreach | Restore tool to original size | No |  |
| unxray | Disable X-ray | Yes |  |
| vcb2 | Run VC bypasser v2 | Yes | as antivcban |
| vcbypasser | Open VC bypasser panel | Yes | as antivcban |
| xray | Enable X-ray (see through walls) | Yes |  |

### Misc (93)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| antiafk | Prevent AFK kick | Yes |  |
| antilag | Lower graphics for more FPS, undo with unantilag | Yes |  |
| autoexecute | Toggle a command on/off the auto-run list | No |  |
| autograbtools | Auto-grab tools dropped into workspace | No |  |
| automate | Open automate rule builder | No |  |
| brightness | Set lighting brightness | No |  |
| btools | Give client building tools. Does not replicate. | No |  |
| chatedit | Open FE chat editor | No |  |
| clearprofiles | Delete every saved Novoline profile | No |  |
| clearsettings | Disable active toggles and restore default settings | No |  |
| console | Open dev console | No |  |
| copycoords | Copy current xyz and cframe | No |  |
| copyuser | Copy player username | No |  |
| day | Set time to day | Yes |  |
| disablebinds | Disable keybind execution | No |  |
| discord | Copy Discord invite | No | loads a third-party tool |
| droptools | Drop all tools from your backpack | No |  |
| enablebinds | Enable keybind execution | No |  |
| equiptools | Equip every tool from backpack | No |  |
| fcgoto | Move freecam to player | No |  |
| fcspeed | Set freecam nav speed | Yes | as freecam |
| findfriendgroups | Find groups of friends in the server | No |  |
| fps | Show current framerate | Yes |  |
| freecam | Enter free camera | Yes |  |
| freecamspeed | Set freecam nav speed | Yes | as freecam |
| friend | Send friend request | No |  |
| fullbright | Maximize all light ranges | Yes |  |
| gamma | Set lighting exposure/gamma | No |  |
| generate | Generate an item | No |  |
| globalshadows | Enable global shadows | Yes |  |
| grabtools | Grab dropped tools from workspace | No |  |
| gravity | Set workspace gravity | No |  |
| infbaseplate | Open infinite baseplate panel | Yes |  |
| inspect | Inspect player avatar | Yes |  |
| inviscam | See through walls (InvisiCam mode) | No |  |
| jobid | Copy a join link for your current server | No |  |
| light | Attach a light to yourself | No |  |
| lights | Restore removed lights | Yes |  |
| loopbrightness | Lock lighting brightness | No |  |
| loopgamma | Lock lighting exposure value | No |  |
| loopnoeffect | Keep post-processing effects disabled | Yes |  |
| loopnofog | Keep fog removed | Yes |  |
| maxzoom | Set max camera zoom distance | No |  |
| mute | Mute player voice chat | Yes |  |
| muteallvc | Mute all voice chat | No |  |
| night | Set time to night | Yes |  |
| noeffect | Disable all post-processing effects | Yes |  |
| nofog | Remove all fog from the game | Yes |  |
| nofullbright | Restore original lighting | Yes |  |
| nogravity | Remove gravity (float) | No |  |
| nolights | Remove all in-world lights | Yes |  |
| nosales | Disable purchase prompt popups | No |  |
| ping | Show your current ping | Alts only | alt ping |
| plastic | Set all parts to Plastic (FPS boost) | Yes |  |
| player | Open the music player panel | No |  |
| position | Show your current position | No |  |
| profile | Save/load/list/delete profiles | No |  |
| resetgravity | Restore default gravity | No |  |
| serverinfo | Show server info | No |  |
| shaders | Open shaders panel | No | loads a third-party tool |
| shlowest | Serverhop to server with FEWEST players | Yes |  |
| shmost | Serverhop to server with MOST players | Yes |  |
| skybox | Replace the skybox with an image ID or link | No |  |
| switchteam | Switch your team (client-side) | No |  |
| texturebp | Restore textures removed by untexturebp | Yes |  |
| time | Set lighting time | Yes |  |
| unantiafk | Disable anti-AFK | Yes |  |
| unantilag | Restore graphics after antilag | Yes |  |
| unautograbtools | Stop auto-grabbing tools | No |  |
| unequiptools | Unequip all held tools | No |  |
| unfreecam | Exit free camera | Yes |  |
| unfriend | Revoke friendship | No |  |
| unglobalshadows | Disable global shadows | Yes |  |
| uninviscam | Restore camera from InvisiCam | No |  |
| unlight | Remove your attached light | No |  |
| unlisten | Reset voice chat listener | No |  |
| unlockcam | Bypass forced first person and zoom limits | No |  |
| unloopbrightness | Unlock looped brightness | No |  |
| unloopgamma | Unlock looped gamma | No |  |
| unloopnoeffect | Stop loop disabling effects | Yes |  |
| unloopnofog | Restore fog | Yes |  |
| unmute | Unmute player voice chat | Yes |  |
| unmuteallvc | Unmute all voice chat | No |  |
| unplastic | Restore original materials | Yes |  |
| unshaders | Disable shaders | No |  |
| unskybox | Restore the original skybox | No |  |
| untexturebp | Remove all textures/decals from workspace parts | Yes |  |
| ununlockcam | Stop unlock camera | No |  |
| unvcbooster | Stop boosting voice chat volume | No |  |
| vcbooster | Open voice chat booster | No |  |
| volume | Set master volume (0-10) | No |  |
| whisper | Whisper to a player in chat | No |  |
| xnotify | Persistent notification (click X to dismiss) | No |  |

### Other (38)

| Command | What it does | Puppy Admin | Notes |
|---|---|---|---|
| addplugin | Add a plugin file from your workspace | No |  |
| animbundle | Open Animation Bundles menu | No |  |
| autoclick | Click on a timer at your mouse position | Yes | as autoclicker |
| chatmute | Mute a player in your chat | No |  |
| chats | Open your saved assistant chats | Yes | as logs |
| clickfling | Click a player to fling them (SkidFling) | No |  |
| flyspeed | Set fly speed (default 1) | Yes |  |
| newchat | Start a fresh conversation with the assistant | No |  |
| nextsong | Skip to the next song | No |  |
| norender | Turn 3D rendering off to save FPS | Yes |  |
| pausemusic | Pause the song that is playing | No |  |
| playmusic | Resume the paused song | No |  |
| plugins | Open the plugin manager | No |  |
| prevsong | Go back to the previous song | No |  |
| r | repeat last command | No |  |
| reloadplugins | Reload every plugin file | No |  |
| removeplugin | Remove a plugin | No |  |
| render | Turn 3D rendering back on | Yes |  |
| themepack | Pack a folder from Novoline/themes into a .nvtheme file | No |  |
| themereload | Load the themes in Novoline/themes again | No |  |
| togglefloat | Toggle float on/off | No |  |
| togglenoclip | Toggle noclip on/off | Yes |  |
| ugc | Open UGC emote menu | No |  |
| unaimbot | Disable aimbot | No |  |
| unautoclick | Stop autoclick | Yes | as autoclicker off |
| unchatmute | Unmute a player in your chat | No |  |
| unclickfling | Disable clickfling | No |  |
| unesp | Disable ESP | Yes |  |
| unfakelag | Disable fakelag | No |  |
| unhoverinventory | Disable hoverinventory | No |  |
| uninvisible | Disable invisibility | No |  |
| unraknet | Disable RakNet desync | No |  |
| unrewind | Disable rewind | Yes | as reanim > Reverse |
| untouchfling | Disable touchfling | No |  |
| unviewpart | Reset camera to your character | No |  |
| unwheelctrl | Stop driving the seat | No |  |
| viewpart | Focus camera on a named part/model | No |  |
| wheelctrl | Drive the seat you are sitting on | No |  |

