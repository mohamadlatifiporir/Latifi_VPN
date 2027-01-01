package desktop

import (
	"bytes"
	"image/png"
	"testing"
)

// Every tray state has its icon in both formats: a PNG with a transparent
// corner and a visible white symbol over the blue shield, and an ICO.
func TestTrayIcons(t *testing.T) {
	for _, name := range []string{iconRunning, iconRunningAsleep, iconSet, iconSetAsleep, iconWaiting, iconError, iconOff} {
		data, err := trayFiles.ReadFile("tray/" + name + ".png")
		if err != nil {
			t.Fatal(err)
		}
		img, err := png.Decode(bytes.NewReader(data))
		if err != nil {
			t.Fatalf("%s: %v", name, err)
		}
		if b := img.Bounds(); b.Dx() != 32 || b.Dy() != 32 {
			t.Fatalf("%s: size %v", name, b)
		}
		if _, _, _, a := img.At(0, 0).RGBA(); a != 0 {
			t.Fatalf("%s: the corner should be transparent", name)
		}
		white, opaque := 0, 0
		for y := 6; y < 26; y++ {
			for x := 6; x < 26; x++ {
				r, g, b, a := img.At(x, y).RGBA()
				if a>>8 >= 0xf0 {
					opaque++
					if r>>8 >= 0xe0 && g>>8 >= 0xe0 && b>>8 >= 0xe0 {
						white++
					}
				}
			}
		}
		if opaque < 100 || white < 8 {
			t.Fatalf("%s: missing visible shield or white symbol (opaque=%d, white=%d)", name, opaque, white)
		}
		ico, err := trayFiles.ReadFile("tray/" + name + ".ico")
		if err != nil || !bytes.Equal(ico[:4], []byte{0, 0, 1, 0}) {
			t.Fatalf("%s: not an ICO file: %v", name, err)
		}
		if len(trayIcon(name)) == 0 {
			t.Fatalf("%s: no icon for this system", name)
		}
	}
}
