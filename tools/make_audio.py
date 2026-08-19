import math, wave, struct, os
os.makedirs('/home/ubuntu/tunisie_permis/assets/audio', exist_ok=True)
rate = 22050
seconds = 1.2
with wave.open('/home/ubuntu/tunisie_permis/assets/audio/question.wav','w') as f:
    f.setnchannels(1); f.setsampwidth(2); f.setframerate(rate)
    for i in range(int(rate*seconds)):
        t=i/rate
        env=min(1,t*20,(seconds-t)*20)
        value=int(12000*env*math.sin(2*math.pi*(440+80*math.sin(t*3))*t))
        f.writeframes(struct.pack('<h', value))
