"""Render the Scorge startup chord in G. Run from the project root."""
import subprocess
import numpy as np
sr=32000
t=np.arange(sr*4)/sr
mix=np.zeros((len(t),2))
def voice(start,n,amp,pan,pad=False):
    u=np.maximum(0,t-start)
    a=u*2*np.pi*(440*2**((n-69)/12))
    if pad:
        out=(np.sin(a)+.5*np.sin(a*1.004)+.2*np.sin(a*2.001))*(1-np.exp(-3*u))*np.exp(-u*.82)
    else:
        out=(np.sin(a)+.23*np.sin(2.002*a)*np.exp(-u*1.2)+.12*np.sin(3.991*a)*np.exp(-u*4)+.07*np.sin(5*a)*np.exp(-u*3))
        out*=(1-np.exp(-u*94))*np.exp(-u*2.15)
    mix[:]+=amp*out[:,None]*np.sqrt([1-pan,1+pan])
for n in [43,50,55]:voice(.06,n,.25,.5,True)
for start,n,amp,pan in [(.19,55,.55,.36),(.48,62,.46,.63),(.77,69,.39,.29),(1.06,71,.43,.68),(1.63,79,.25,.48)]:
    voice(start,n,amp,pan)
    voice(start+.29,n,amp*.21,1-pan)
for delay in [.067,.112,.223,.362,.537]:
    j=int(sr*delay)
    mix[j:]+=.105*mix[:-j,::-1]
mix*=np.clip((4-t[:,None])/.94,0,1)**2
mix*=.42/np.abs(mix).max()
subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(sr),'-ac','2','-i','-','-c:a','libvorbis','-q:a','6','audio/opening.ogg'],input=mix.astype('<f4').tobytes(),check=True)
