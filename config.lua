Config = {}
Config.Command = 'bloodcast'
Config.Cooldown = 2 -- seconds; set to 0 to disable
Config.ViewDistance = 60.0
Config.Asset = 'core'
Config.LoadTimeout = 3000
Config.FingerBones = { 58866, 58867, 58868 } -- right-hand finger bones
Config.HandBone = 57005
Config.ForwardOffset = 0.035
Config.Rotation = vector3(0.0, 0.0, 0.0) -- tune native particle orientation in-game
Config.Animation = { enabled = false, dict = 'anim@mp_player_intcelebrationmale@finger', name = 'finger', flag = 49 }
-- interval in milliseconds; duration in seconds; scale is particle multiplier
-- Particle names and orientation must be visually verified on your game build.
Config.Modes = {
 [1] = { name = 'Fingertip spray', effect = 'blood_stab', duration = 5, interval = 160, scale = 1.5, count = 1, spread = 0.0 },
 [2] = { name = 'Blood stream', effect = 'blood_stab', duration = 5, interval = 85, scale = 1.5, count = 2, spread = 0.015 },
 [3] = { name = 'Blood mist', effect = 'blood_entry', duration = 5, interval = 180, scale = 1.9, count = 3, spread = 0.12 },
 [4] = { name = 'Blood burst', effect = 'blood_entry', duration = 2, interval = 220, scale = 2.3, count = 3, spread = 0.08 },
 [5] = { name = 'Blood swirl', effect = 'blood_stab', duration = 8, interval = 100, scale = 1.0, count = 2, spread = 0.0, orbit = 0.22, speed = 5.0 }
}
