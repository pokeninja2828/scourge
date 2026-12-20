"""Render original looping scores. Run from the Godot project with NumPy, SciPy and ffmpeg."""
import numpy as np, subprocess
from scipy import signal
from functools import lru_cache
from pathlib import Path
Path('audio').mkdir(exist_ok=True)
sr=32000
tau=np.pi*2
rng=np.random.default_rng(4829)
@lru_cache(None)
def render(inst,n,dur):
    t=np.arange(round(sr*dur))/sr
    f=440*2**((n-69)/12)
    env=lambda a,r:np.minimum(1,t/a)*np.minimum(1,(dur-t)/r)
    p=tau*f*t
    if inst=='bow':
        y=0
        for j in [-1,0,1]:
            x=p*(1+.0031*j)+.003*f*np.sin(tau*(4.8+.37*j)*t+j)+j*1.83
            y+=sum(np.sin(x*k)*(.76**(k-1))/k**.58 for k in range(1,10))
        return y*env(.27,.41)*.44*(.9+.1*np.sin(6*t))
    if inst=='horn':
        x=p+.12*np.sin(tau*4.6*t)
        return env(.13,.21)*(np.sin(x)+.65*np.sin(2*x)+.33*np.sin(3*x)+.16*np.sin(4*x))
    if inst=='harp':
        return sum(np.sin(p*k*(1+.00012*k*k))*np.exp(-t*(3+k*1.44))/k**.78 for k in range(1,8))*env(.002,.18)
    if inst=='chip':
        x=p+.12*np.sin(tau*5.4*t)*np.minimum(1,t*3)
        pulse=sum(np.cos(k*x)*np.sin(k*np.pi*.30)/k for k in range(1,min(16,int(12000/f))))
        return (.56*pulse+.55*np.cos(x))*env(.012,.07)*(.64+.36*np.exp(-t*13))
    if inst=='bass':return (np.sin(p)+.26*np.sin(2*p)+.1*np.sin(3*p))*env(.018,.11)
    if inst=='drum':return np.sin(p+8*(1-np.exp(-t*40)))*np.exp(-t*10)*env(.003,.04)
    noise=rng.normal(size=t.size)
    return signal.sosfilt(signal.butter(2,([800,5800] if inst=='snare' else [5800,12400]),fs=sr,btype='band',output='sos'),noise)*np.exp(-t*(26 if inst=='snare' else 54))*env(.002,.04)
# Key, tempo, beats per bar, scale, bass progression, melodic cells (scale degrees).
major=[0,2,4,5,7,9,11]; minor=[0,2,3,5,7,8,10]
scores=[
(55,104,3,major,[0,4,5,3,0,1,4,0],['024-67','64-21-','245-42','13-2--','467-94','532-10','124-61','0---4-']),
(50,78,4,minor,[0,0,5,3,0,2,6,4],['0---4-2-','1-0---4-','5--42---','3---1-2-','04--7-6-','4-2--0--','6--35-4-','1-------']),
(50,116,4,[0,1,4,5,7,8,10],[0,1,0,4,5,3,1,0],['014-3-1-','3--451--','0-14-676','431-----','5-78-754','31-34-1-','134-31--','0-----4-']),
(57,82,3,minor,[0,5,2,6,3,0,5,4],['7--42-','5---7-','9-74--','6-----','53-57-','4-20--','2--35-','41----']),
(53,115,3,[0,2,3,5,7,9,10],[0,3,6,2,3,1,6,0],['024-32','5-34-5','6--3-1','4-20--','357-65','2--31-','136-43','0---2-']),
(48,72,4,[0,1,3,5,7,8,10],[0,1,0,5,3,1,4,0],['4---51--','3-----1-','0-1-4---','5---2---','3--10---','1---35--','41--3-1-','0-------']),
(52,148,4,minor,[0,5,3,4,0,6,5,4],['0-40-467','5-25-757','31-357-3','414-6541','747-90-7','6-31-636','572-5457','414-1-41'])]
def score(idx,spec):
    key,bpm,meter,scale,chords,cells=spec
    beat=60/bpm
    length=round(beat*meter*16*sr)
    mix=np.zeros((length,2))
    def pitch(g):return key+scale[g%7]+12*(g//7)
    def put(at,inst,n,dur,gain,pan=0):
        wave=render(inst,n,round(dur*beat,4))
        frame=round(at*beat*sr)%length
        values=wave[:,None]*gain*np.sqrt([1-pan,1+pan])
        count=min(len(wave),length-frame)
        mix[frame:frame+count]+=values[:count]
        if count<len(wave):mix[:len(wave)-count]+=values[count:]
    for bar in range(16):
        start=bar*meter
        b=bar%8
        root=chords[b]
        bass=pitch(root)-12-(12 if root>3 else 0)
        for k,pan in enumerate([-.6,.4,-.18]):
            note=pitch(root+k*2)
            if note>key+10:note-=12
            put(start-.12,'bow',note,meter+.67,.125 if idx!=6 else .19,pan)
        put(start,'bass',bass,meter*.78,.245)
        put(start+meter-1,'bass',bass+7,.85,.14)
        if bar>=8 or idx in (5,6):
            put(start,'horn',pitch(root+2),meter*.83,.122,.24)
            if b%2==1:put(start+meter-1,'horn',pitch(root+4),1,.101,-.3)
        arp=[[0,4,7,9,7,4],[0,4,7,2,0,4,9,7],[0,7,4,2,7,4,2,4]][idx%3]
        for i in range(meter*2):
            at=start+i/2
            if idx not in (1,5) or i%2==0 or bar>7:
                put(at,'harp',pitch(root+arp[i%len(arp)]),2,.24 if i%2==0 else .17,(-.52 if i%2 else .46))
            if bar>=8 or idx in (2,4,6):
                put(at,'hat',40,.3,.045 if i%2 else .027,.32)
            if i==0 or (idx==6 and i in (3,5)) or (idx==2 and i==5):
                put(at,'drum',38 if idx==0 else 34,.85,.14 if idx==0 else .29)
            if i==meter or (idx==6 and i in (2,6)):put(at,'snare',0,.55,.086 if idx!=6 else .18,-.25)
        cell=cells[b]
        for i,c in enumerate(cell):
            if c=='-':continue
            span=1
            while i+span<len(cell) and cell[i+span]=='-':span+=1
            n=int(c)
            if bar>=8 and b in (1,2,4,5) and i%2==0:n+=2
            put(start+i*.5,'chip',pitch(n)+12,.46*span,.156 if idx!=6 else .19)
            if bar>=8 and i%2==0:put(start+i*.5,'harp',pitch(n+4)+12,1.3,.116,-.25)
    # Circular room reflections preserve tails across the loop point.
    for lag,gain in [(.047,.16),(.097,.1),(beat*.75,.13),(beat*1.5,.08)]:
        mix+=np.roll(mix[:,::-1],int(sr*lag),axis=0)*gain
    mix=np.tanh(mix*.193/np.std(mix))
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(sr),'-ac','2','-i','-','-c:a','libvorbis','-q:a','5',f'audio/theme{idx}.ogg'],input=mix.astype('<f4').tobytes(),check=True)
    render.cache_clear()
if __name__=='__main__':
    for idx,spec in enumerate(scores):score(idx,spec)

if __name__=='__main__':
    for i,(key,bpm,meter,scale,chords,cells) in enumerate(scores[1:6],7):
        answer=[''.join(str((8-int(c)+j%3)%9) if c.isdigit() else '-' for c in cells[k]) for j,k in enumerate([4,6,1,3,0,5,2,7])]
        score(i,(key-2,bpm+13,meter,scale,[chords[k] for k in (0,4,6,5,3,1,2,0)],answer))
