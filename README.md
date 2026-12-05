# Hex-Bloodcast
Standalone FiveM resource. Requires OneSync for server ped validation. No framework or streamed assets.

Install the Hex-Bloodcast folder in resources and add `ensure Hex-Bloodcast` to server.cfg.
Use /bloodcast 1 through 5 or /bloodcast stop. Default cooldown is two seconds from cast start. Only one cast per player. Edit config.lua for all visual settings. Animation is optional and disabled by default; position your hand using an emote if desired.

Native blood particles are short-lived bursts, not fluid simulation. Particle names, bone offsets, direction, and animation require in-game verification. Blood effects may be affected by client graphics settings. Existing particles naturally expire after cancellation. No damage, blood decals or weapon shots are deliberately applied. Clients render local particles for server-authorized casts; this avoids duplicate networked particles. No idle per-frame loop. Performance depends on simultaneous visible casts. Restart the resource after config changes.
