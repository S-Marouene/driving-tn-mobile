import math
import struct
import wave
from pathlib import Path

output = Path(__file__).resolve().parent.parent / 'assets' / 'audio' / 'question.wav'
output.parent.mkdir(parents=True, exist_ok=True)

rate = 22050
seconds = 1.2
with wave.open(str(output), 'w') as audio:
    audio.setnchannels(1)
    audio.setsampwidth(2)
    audio.setframerate(rate)
    for i in range(int(rate * seconds)):
        t = i / rate
        envelope = min(1, t * 20, (seconds - t) * 20)
        value = int(12000 * envelope * math.sin(2 * math.pi * (440 + 80 * math.sin(t * 3)) * t))
        audio.writeframes(struct.pack('<h', value))
