"""Synthesize the short nonverbal and environmental cues with no external samples."""
import numpy as np
from scipy import signal
from scipy.io import wavfile
rng=np.random.default_rng(12)
S=24000
def init(duration):
    global t,u,noise
    t=np.arange(int(S*duration))/S
    u=t/duration
    noise=rng.normal(size=t.size)
def tone(f):return np.sin(np.cumsum(f+0*t)*2*np.pi/S)
def air(lo,hi):return signal.sosfilt(signal.butter(2,[lo,hi],fs=S,btype='band',output='sos'),noise)
def out(name,y):
    y=y*np.minimum(1,t*650)*np.minimum(1,(1-u)*18)
    y=np.tanh(y/(np.std(y)*4.3))
    wavfile.write('audio/'+name+'.wav',S,np.int16(y*29000))
for i,base in enumerate([1070,302,840,202,575,163,391,473,103,84,235,316,110,145,89,66,76,168,108,91,189,633,377,329,246]):
    init(.24+(i%6)*.021)
    f=base*(1.36-.8*u+.13*np.sin((2+i%4)*u*np.pi*2))
    cry=(tone(f)+.45*tone(f*2.02)+.22*tone(f*3.04))
    if i in (5,13,14,18,24):cry=.4*cry+sum(tone(base*k)*np.exp(-u*k*.25) for k in (3,5.71,9.4))
    if i in (0,1,2,21,22,23):cry=cry*(.5+.4*np.sin(t*(117+i*7)))+air(2600,8200)*.77
    if i in (8,9,11,15,16,19,20):cry=cry*(1+.53*tone(33+i))+air(120,870)*1.7
    hit=(tone(68+152*np.exp(-t*49))+air(290,3800))*np.exp(-t*36)
    out('beast%d'%i,hit+cry*.58*np.minimum(1,t*46)*np.exp(-u*3.35))
for i in range(6):
    init([.29,.44,.32,.29,.55,.6][i])
    swoosh=air(350,4300)*np.exp(-((u-.36)/.21)**2)
    if i<2:
        y=swoosh+.35*tone((440-i*170)*(1.6-u))*np.sin(np.pi*u)**3
        y+=.22*(tone(1780-i*520)+tone(2730-i*890))*np.exp(-6*abs(u-.51))
    elif i==2:y=.6*swoosh+(tone(296-147*u)+.4*tone(727-400*u))*np.exp(-6*u)
    elif i==3:y=air(450,6100)*(np.exp(-t*65)+np.exp(-80*abs(t-.08)))+.46*tone(188-98*u)*np.exp(-7*u)+.39*swoosh
    elif i==4:y=sum(tone(k*(220+432*u))*np.exp(-4*u) for k in (1,1.5,2))+.36*swoosh
    else:y=(tone(197+51*np.sin(u*17))+tone(395-216*u))*(1+.53*tone(11))*np.exp(-3*u)+swoosh
    out('weapon%d'%i,y)
for i in range(6):
    init(.17)
    out('step%d'%i,(tone(136-85*u)+air(90,700)*2)*np.exp(-31*t)+air([700,900,2500,3300,1300,450][i],7400)*(.19+.06*i)*np.exp(-t*22))
for voice,(hz,formants) in enumerate([(131,(636,1120,2340)),(206,(831,1390,2810))]):
    for action in range(3):
        init([.45,.27,.31][action])
        f=hz*([1.03,1.19,1.34][action]+.27*np.sin(u*np.pi*1.5)-.23*u)
        buzz=signal.sawtooth(np.cumsum(f)*2*np.pi/S,width=.21)+noise*.049
        y=0
        for a,w in zip(formants,[1,.57,.28]):
            y+=w*signal.lfilter(*signal.iirpeak(a,5,fs=S),buzz)
        y+=.054*tone(f)+.037*air(530,3500)
        env=np.minimum(1,t*39)*np.exp(-u*2)
        if action==0:env*=.75-.45*np.cos(12*u)
        out('voice%d_%d'%(voice,action),y*env)
for name,f1,f2,dur in [('alert',205,694,.38),('gain',537,1080,.32),('bind',313,1252,.54),('fall',192,42,1.1),('step',189,57,.21),('hit',142,47,.19)]:
    init(dur)
    f=f1+(f2-f1)*u
    out(name,(tone(f)+.28*tone(f*2.01)+.2*tone(f*3))*np.exp(-u*2)+air(260,3100)*(.92 if name in ('step','hit') else .11)*np.exp(-u*4))
init(.42)
out('tumble',air(160,3400)*np.sin(np.pi*u)**2*(.6+.32*np.cos(15*u))+tone(104-55*u)*np.exp(-((u-.78)*12)**2)*.35)
init(.31)
out('wound',(tone(62+184*np.exp(-20*u))+.6*air(110,5700)+.27*tone(255-75*u))*np.exp(-6*u))
for i in range(25):
    init(.28+i%5*.042)
    f=(90+(i*73)%490)*(.76+u*.6+.17*np.sin((i%6+2)*6*u))
    out('snarl%d'%i,(tone(f)+.35*tone(2.08*f)+air(230,3400)*(i%4+.4))*np.sin(np.pi*u)**2)
