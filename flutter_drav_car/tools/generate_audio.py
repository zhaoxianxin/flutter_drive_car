"""Generate original, quiet game sounds. Python standard library only."""
import math, wave, struct
from pathlib import Path
out = Path(__file__).resolve().parents[1] / 'assets/audio'
out.mkdir(parents=True, exist_ok=True)
rate = 22050

def write(name, notes, length, gain=.25):
    data = [0.] * int(rate * length)
    for start, duration, freq, volume in notes:
        for i in range(int(duration * rate)):
            t = i / rate
            index = int(start * rate) + i
            if index >= len(data): break
            envelope = min(1, t / .015) * max(0, 1 - t / duration)**1.8
            tone = math.sin(2 * math.pi * freq * t) + .16 * math.sin(4 * math.pi * freq * t)
            data[index] += tone * envelope * volume * gain
    with wave.open(str(out / (name + '.wav')), 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(rate)
        f.writeframes(b''.join(struct.pack('<h', int(max(-.95, min(.95, v))*32767)) for v in data))
write('coin', [(0,.16,880,1),(.08,.25,1320,.8)], .4)
write('go', [(0,.35,1046,.7),(.05,.3,1318,.4)], .5)
write('finish', [(i*.16,.6,f,.65) for i,f in enumerate([523,659,784,1046,1318])], 1.5)
melody = [523,0,659,784,659,0,587,0,523,659,784,0,880,784,659,0,587,0,698,880,784,0,659,0,587,659,523,0,392,0,523,0]
notes = [(i*.4,.36,f,.4) for i,f in enumerate(melody) if f]
for i in range(16):
    notes.append((i*.8,.65,[262,220,175,196][i//4],.23))
write('music', notes, 12.8, .19)

# Traditional nursery melodies, newly sequenced and synthesized here (no lyrics/recordings).
# C-major music-box arrangement at a comfortable 108 beats/minute.
pitches = {'C':523.251, 'D':587.330, 'E':659.255, 'F':698.456,
           'G':783.991, 'A':880.000, 'g':391.995}

def nursery(name, phrases):
    beat = 60 / 108
    melody_notes = []
    position = 0.
    for phrase in phrases:
        for pitch, beats in phrase:
            melody_notes.append((position * beat, beats * beat * .94, pitches[pitch], .58))
            position += beats
    # Warm, quiet accompaniment on alternating bass and chord tones.
    for step in range(int(position)):
        bass = [261.626, 174.614, 195.998, 261.626][(step // 4) % 4]
        melody_notes.append((step * beat, beat * .8, bass if step % 2 == 0 else bass * 1.5, .17))
    write(name, melody_notes, position * beat, .30)

nursery('twinkle', [
    [('C',1),('C',1),('G',1),('G',1),('A',1),('A',1),('G',2)],
    [('F',1),('F',1),('E',1),('E',1),('D',1),('D',1),('C',2)],
    [('G',1),('G',1),('F',1),('F',1),('E',1),('E',1),('D',2)],
    [('G',1),('G',1),('F',1),('F',1),('E',1),('E',1),('D',2)],
    [('C',1),('C',1),('G',1),('G',1),('A',1),('A',1),('G',2)],
    [('F',1),('F',1),('E',1),('E',1),('D',1),('D',1),('C',2)],
])
nursery('frere', [
    [('C',1),('D',1),('E',1),('C',1)] * 2,
    [('E',1),('F',1),('G',2)] * 2,
    [('G',.5),('A',.5),('G',.5),('F',.5),('E',1),('C',1)] * 2,
    [('C',1),('g',1),('C',2)] * 2,
])
write('pickup', [(0,.2,659,.65),(.1,.25,880,.6),(.2,.35,1046,.5)], .65)
write('power', [(i*.08,.35,f,.6) for i,f in enumerate([523,659,784,1046])], .7)
write('guard', [(0,.25,392,.4),(.08,.3,587,.5)], .45)

write('transform', [(i*.09,.5,f,.55) for i,f in enumerate([392,523,659,784,1046])], 1)


# Layered, seamless vehicle and ambience loops. All samples are generated locally.
def waveform(name, seconds, sample):
    import random
    rng = random.Random(29)
    data = bytearray()
    for i in range(int(rate * seconds)):
        t = i / rate
        value = sample(t, rng)
        data.extend(struct.pack('<h', int(max(-.9, min(.9, value)) * 32767)))
    with wave.open(str(out / (name + '.wav')), 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(rate); f.writeframes(data)

def sine(f,t): return math.sin(2*math.pi*f*t)
def pulse(t,period,decay): return math.exp(-(t % period)*decay)
# Half of a .154 road-unit stride at .28 units/s. The native players
# scale playback with road speed. Four steps make one seamless stereo-safe loop.
def footstep(t, rng, pig):
    count, phase = divmod(t, .275)
    f = (168 if pig else 86) * (1 if int(count)%2 else .93)
    body = sine(f, phase) * math.exp(-phase * (34 if pig else 25))
    scuff = rng.uniform(-1,1) * math.exp(-phase*55)
    return min(1,phase*180) * (.34*body + .052*scuff + .046*sine(2*f,phase)*math.exp(-phase*25))
waveform('engine_dinosaur',1.1,lambda t,r: footstep(t,r,False))
waveform('engine_peppa',1.1,lambda t,r: footstep(t,r,True))
waveform('ambient_candy',4,lambda t,r: .06*sine(1046.5,t)*pulse(t,1,7)+.035*sine(1318.5,t)*pulse(t,.5,12))
write('combo',[(i*.08,.35,f,.55) for i,f in enumerate([784,988,1175,1568])],.65)
write('warning',[(0,.17,784,.35),(.2,.22,659,.3)],.5)
write('revert',[(0,.22,784,.45),(.12,.3,523,.45)],.5)
write('dino_voice',[(0,.2,196,.6),(.13,.3,247,.6),(.32,.3,294,.4)],.7)
write('pig_voice',[(0,.16,392,.6),(.16,.18,523,.6),(.32,.22,440,.4)],.65)


# Version 1.3. Periodic, band-limited road/air noise and layered engine pulses.
# Feed the end of the period through both filters before recording its start.
def noise_band(seconds, low, high, seed):
    import random
    rng = random.Random(seed)
    raw = [rng.uniform(-1, 1) for _ in range(round(seconds * rate))]
    a = 1 - math.exp(-math.tau * low / rate)
    b = 1 - math.exp(-math.tau * high / rate)
    bass = treble = 0.
    samples = []
    for x in raw[-2048:] + raw:
        bass += (x - bass) * a
        treble += (x - treble) * b
        samples.append(treble - bass)
    return samples[2048:]

def band(name, seconds, low, high, seed, synth):
    noise = noise_band(seconds, low, high, seed)
    waveform(name, seconds, lambda t, rng: synth(t, noise[round(t * rate)]))

def motor(t, noise):
    # Audible mid harmonics carry the motor on small phone speakers.
    phase = math.tau*76*t + .26*sine(.5,t) + .12*sine(2,t)
    core = .092*math.sin(phase) + .072*math.sin(2*phase) + .038*math.sin(3*phase+.3)
    compression = .81 + .14*sine(19,t) + .05*sine(38,t)
    return core*compression + .021*math.sin(5*phase) + .095*noise

band('engine_car', 4, 120, 740, 89, motor)
band('engine_plane', 4, 130, 1040, 53,
     lambda t,n: (.10*sine(93,t)+.067*sine(186,t)+.035*sine(279,t)+.24*n)*(.76+.24*sine(31,t)))
band('engine_tank', 4, 170, 1450, 11,
     lambda t,n: .11*sine(53,t)+.046*sine(159,t)+(.38*n+.095*sine(235,t))*pulse(t,.125,29))
band('rolling', 4, 100, 1420, 29,
     lambda t,n: n*(.43+.035*sine(2,t)+.018*sine(8,t)))
band('ambient_sea', 8, 65, 900, 190,
     lambda t,n: n*(.31+.18*sine(.25,t)+.06*sine(.375,t)))

def meadow(t, noise):
    result = .15*noise
    for start, base, slope, duration in [(1.05,1550,1800,.19),(1.35,1720,-900,.22),
                                        (4.8,1350,1750,.23),(5.1,1510,950,.15)]:
        u = t - start
        if 0 < u < duration:
            result += .065*math.sin(math.pi*u/duration)**2*sine(base+slope*u/2,u)
    return result

band('ambient_grass', 8, 180, 860, 17, meadow)
band('near', .45, 170, 1770, 70,
     lambda t,n: n*.61*math.sin(math.pi*t/.45)**3)
band('bump', .42, 80, 670, 41,
     lambda t,n: min(1,t/.005)*(.22*math.sin(math.tau*(91*t+.86*(1-math.exp(-19*t))))
                                 +.15*n)*math.exp(-15*t))

def fragments(t, noise):
    out = .16*sine(114,t)*math.exp(-19*t)
    for j, start in enumerate([0,.018,.044,.079,.115,.176,.253]):
        u = t - start
        if u >= 0:
            out += min(1,u/.002)*(.27*noise+.042*sine(360+93*j,u))*math.exp(-43*u)
    return out

band('smash', .55, 350, 3400, 133, fragments)
write('start', [(0,.20,659,.52),(0,.14,988,.18)],.25)

def horn(t, rng):
    u = t if t < .21 else t-.235
    length = .165 if t < .21 else .245
    if not 0 < u < length: return 0
    ramp = min(1,u/.018,(length-u)/.055)
    return ramp*(.075*sine(392,u)+.061*sine(494,u)+.028*sine(784,u)+.016*sine(988,u))

waveform('horn',.52,horn)
