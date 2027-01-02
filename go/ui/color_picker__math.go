package ui

import (
	"fmt"
	"math"
	"regexp"
	"strconv"
	"strings"
)

type colorHSV struct {
	h, s, v, a float64
	hex        string
}

var (
	colorCallRe = regexp.MustCompile(`^(rgb|hsl|oklch)a?\(([^()]+)\)$`)
	colorPartRe = regexp.MustCompile(`^[+-]?(\d+\.?\d*|\.\d+)(%|deg)?$`)
	colorHexRe  = regexp.MustCompile(`^([0-9a-f]{3,4}|[0-9a-f]{6}|[0-9a-f]{8})$`)
	colorSepRe  = regexp.MustCompile(`[\s,]+`)
)

// ColorValid reports whether text is a colour in hex, rgb(), hsl() or oklch().
func ColorValid(text string) bool {
	_, _, _, _, ok := colorParse(text)
	return ok
}

// ColorToHex converts any supported colour string to #rrggbb (or #rrggbbaa when
// not opaque), or returns "" when text is not a valid colour.
func ColorToHex(text string) string {
	r, g, b, a, ok := colorParse(text)
	if !ok {
		return ""
	}
	opacity := int(math.Round(a * 255))
	channels := []float64{r, g, b}
	if opacity != 255 {
		channels = append(channels, a)
	}
	var out strings.Builder
	out.WriteByte('#')
	for _, ch := range channels {
		fmt.Fprintf(&out, "%02x", int(math.Round(ch*255)))
	}
	return out.String()
}

// ColorContrast returns the WCAG contrast ratio (1 to 21) between color and on,
// or 0 if either is not a valid colour.
func ColorContrast(color, on string) float64 {
	r, g, b, a, ok1 := colorParse(color)
	x, y, z, _, ok2 := colorParse(on)
	if !ok1 || !ok2 {
		return 0
	}
	l1 := colorLight(r*a+x*(1-a), g*a+y*(1-a), b*a+z*(1-a))
	l2 := colorLight(x, y, z)
	hi, lo := l1, l2
	if lo > hi {
		hi, lo = lo, hi
	}
	return (hi + 0.05) / (lo + 0.05)
}

func colorLight(r, g, b float64) float64 {
	return 0.2126*colorLinear(r) + 0.7152*colorLinear(g) + 0.0722*colorLinear(b)
}

func colorLinear(c float64) float64 {
	if c <= 0.04045 {
		return c / 12.92
	}
	return math.Pow((c+0.055)/1.055, 2.4)
}

func colorGamma(c float64) float64 {
	if c <= 0.0031308 {
		return math.Max(c*12.92, 0)
	}
	return math.Min(1.055*math.Pow(c, 1.0/2.4)-0.055, 1)
}

func colorParse(text string) (r, g, b, a float64, ok bool) {
	if len(text) >= 100 {
		return 0, 0, 0, 0, false
	}
	text = strings.ToLower(strings.TrimSpace(text))
	if m := colorCallRe.FindStringSubmatch(text); m != nil {
		space, inner := m[1], strings.Replace(m[2], "/", " ", 1)
		raw := colorSepRe.Split(strings.TrimSpace(inner), -1)
		var parts []string
		for _, p := range raw {
			if p != "" {
				parts = append(parts, p)
			}
		}
		if len(parts) < 3 || len(parts) > 4 {
			return 0, 0, 0, 0, false
		}
		for _, p := range parts {
			if !colorPartRe.MatchString(p) {
				return 0, 0, 0, 0, false
			}
		}
		alpha := 1.0
		if len(parts) == 4 {
			alpha = colorPart(parts[3], 1)
		}
		rr, gg, bb := colorSpaceToRGB(space, parts[0], parts[1], parts[2])
		return rr, gg, bb, alpha, true
	}
	hex := strings.TrimPrefix(text, "#")
	if !colorHexRe.MatchString(hex) {
		return 0, 0, 0, 0, false
	}
	step := 2
	if len(hex) < 5 {
		step = 1
	}
	vals := [4]float64{0, 0, 0, 1}
	for i := 0; i*step < len(hex) && i < 4; i++ {
		chunk := hex[i*step : (i+1)*step]
		if step == 1 {
			chunk += chunk
		}
		n, _ := strconv.ParseInt(chunk, 16, 64)
		vals[i] = float64(n) / 255.0
	}
	return vals[0], vals[1], vals[2], vals[3], true
}

func colorSpaceToRGB(space, x, y, z string) (float64, float64, float64) {
	switch space {
	case "rgb":
		return colorPart(x, 255), colorPart(y, 255), colorPart(z, 255)
	case "hsl":
		s, l := colorPart(y, 100), colorPart(z, 100)
		turn := colorNumber(x) / 30.0
		a := s * math.Min(l, 1-l)
		f := func(n float64) float64 {
			k := math.Mod(math.Mod(n+turn, 12)+12, 12)
			return l - a*math.Max(-1.0, math.Min(math.Min(k-3, 9-k), 1.0))
		}
		return f(0), f(8), f(4)
	default: // oklch
		light := colorPart(x, 1)
		chroma := colorPart(y, 0.4) * 0.4
		rad := colorNumber(z) * math.Pi / 180.0
		cx := chroma * math.Cos(rad)
		cy := chroma * math.Sin(rad)
		l := colorCube(light + 0.3963377774*cx + 0.2158037573*cy)
		m := colorCube(light - 0.1055613458*cx - 0.0638541728*cy)
		s := colorCube(light - 0.0894841775*cx - 1.291485548*cy)
		return colorGamma(4.0767416621*l - 3.3077115913*m + 0.2309699292*s),
			colorGamma(-1.2684380046*l + 2.6097574011*m - 0.3413193965*s),
			colorGamma(-0.0041960863*l - 0.7034186147*m + 1.707614701*s)
	}
}

func colorCube(x float64) float64 { return x * x * x }

func colorPart(text string, whole float64) float64 {
	var share float64
	if strings.HasSuffix(text, "%") {
		share = colorNumber(text) / 100.0
	} else {
		share = colorNumber(text) / whole
	}
	return math.Min(math.Max(share, 0.0), 1.0)
}

func colorNumber(text string) float64 {
	s := strings.TrimSuffix(strings.TrimSuffix(text, "%"), "deg")
	s = strings.TrimPrefix(s, "+")
	if strings.HasPrefix(s, ".") {
		s = "0" + s
	} else if strings.HasPrefix(s, "-.") {
		s = "-0" + s[1:]
	}
	n, _ := strconv.ParseFloat(s, 64)
	return n
}

func colorToHSV(text string) colorHSV {
	r, g, b, a, ok := colorParse(text)
	if !ok {
		return colorHSV{h: 0, s: 0, v: 1, a: 1}
	}
	v := math.Max(r, math.Max(g, b))
	d := v - math.Min(r, math.Min(g, b))
	var h float64
	switch {
	case d < 1e-6:
		h = 0
	case v == r:
		h = 60 * (g - b) / d
	case v == g:
		h = 60 * (2 + (b-r)/d)
	default:
		h = 60 * (4 + (r-g)/d)
	}
	if h < 0 {
		h += 360
	}
	s := 0.0
	if v > 0 {
		s = d / v
	}
	return colorHSV{h: h, s: s, v: v, a: a, hex: ColorToHex(text)}
}

func colorRoundStr(v float64, places int) string { return precise(roundTo(v, places)) }

func colorRootStyle(hsv colorHSV) string {
	colour := "transparent"
	solid := "white"
	if hsv.hex != "" {
		colour = hsv.hex
		if len(hsv.hex) >= 7 {
			solid = hsv.hex[:7]
		} else {
			solid = hsv.hex
		}
	}
	return fmt.Sprintf(
		"--colour: %s; --solid: %s; --hue: hsl(%s 100%% 50%%); --sat: %s; --bright: %s",
		colour, solid, colorRoundStr(hsv.h, 1), colorRoundStr(hsv.s, 4), colorRoundStr(hsv.v, 4),
	)
}
