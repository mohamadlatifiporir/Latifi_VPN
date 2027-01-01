from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

app = Path(__file__).resolve().parents[1]
root = app.parent
im = Image.open(app / "assets/latifi_icon.webp").convert("RGBA")

def save(path, img, **kw):
    p = root / path
    p.parent.mkdir(parents=True, exist_ok=True)
    img.save(p, **kw)

def sq(n):
    return im.resize((n,n), Image.Resampling.LANCZOS)

save("app/assets/logo.png", sq(512))
save("docs/images/logo.png", sq(512))
save("app/linux/runner/resources/app_icon.png", sq(256))
save("core/internal/service/web/icon.png", sq(192))
for path in ("app/windows/runner/resources/app_icon.ico","core/internal/desktop/appicon.ico"):
    save(path, sq(256), sizes=[(n,n) for n in (16,24,32,48,64,128,256)])
for n in (16,32,64,128,256,512,1024):
    save(f"app/macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{n}.png", sq(n))
for dpi,k in [("mdpi",1),("hdpi",1.5),("xhdpi",2),("xxhdpi",3),("xxxhdpi",4)]:
    path = f"app/android/app/src/main/res/mipmap-{dpi}/"
    n = round(108*k)
    foreground = Image.new("RGBA",(n,n))
    s = round(n*.67)
    foreground.alpha_composite(sq(s),((n-s)//2,(n-s)//2))
    save(path+"ic_launcher_foreground.png", foreground)
    save(path+"ic_launcher_background.png", Image.new("RGBA",(n,n),(10,47,155,255)))
    save(path+"ic_launcher.png", sq(round(48*k)))
banner = Image.new("RGBA",(320,180),(8,24,72,255))
banner.alpha_composite(sq(100),(20,40))
font = ImageFont.truetype(str(app / "assets/fonts/Vazirmatn-Bold.ttf"),24)
ImageDraw.Draw(banner).text((132,76),"Latifi VPN",font=font,fill="white")
save("app/android/app/src/main/res/drawable-xhdpi/banner.png",banner)
for prefix,states in [
    ("app/assets/tray",{"off":None,"on":"#48e0a3","idle":"#48e0a3","error":"#ff5474","busy1":"#3b82f6","busy2":"#79a8ff","busy3":"#a8c5ff","busy4":"#ffffff"}),
    ("core/internal/desktop/tray",{"off":None,"running":"#48e0a3","set":"#60a5fa","running-asleep":"#98afa8","set-asleep":"#9aaec2","waiting":"#79a8ff","error":"#ff5474"})]:
    for name,color in states.items():
        icon = sq(128)
        if color:
            ImageDraw.Draw(icon).ellipse((88,88,123,123),fill=color,outline="#091c39",width=5)
        size = 32 if prefix.startswith("core/") else 64
        png = icon.resize((size, size), Image.Resampling.LANCZOS)
        for x, y in ((0, 0), (0, size-1), (size-1, 0), (size-1, size-1)):
            png.putpixel((x, y), (0, 0, 0, 0))
        save(f"{prefix}/{name}.png", png)
        save(f"{prefix}/{name}.ico",icon,sizes=[(n,n) for n in (16,24,32,48,64,128)])
