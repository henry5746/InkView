import UIKit

struct SampleTattooLibrary {

    static func designs(for category: TattooCategory) -> [TattooDesign] {
        switch category {
        case .traditional: return traditionalDesigns
        case .geometric:   return geometricDesigns
        case .minimalist:  return minimalistDesigns
        case .nature:      return natureDesigns
        case .tribal:      return tribalDesigns
        case .aiGenerated: return []
        }
    }

    // MARK: - Catalogue

    private static var traditionalDesigns: [TattooDesign] {
        [
            make("Anchor",  .traditional, drawAnchor),
            make("Rose",    .traditional, drawRose),
            make("Eagle",   .traditional, drawEagle),
            make("Dagger",  .traditional, drawDagger),
            make("Ship",    .traditional, drawShip),
        ]
    }

    private static var geometricDesigns: [TattooDesign] {
        [
            make("Flower of Life", .geometric, drawFlowerOfLife),
            make("Triangle",       .geometric, drawNestedTriangles),
            make("Mandala",        .geometric, drawMandala),
            make("Hexagon",        .geometric, drawHexagon),
            make("Sri Yantra",     .geometric, drawSriYantra),
        ]
    }

    private static var minimalistDesigns: [TattooDesign] {
        [
            make("Heartbeat", .minimalist, drawHeartbeat),
            make("Mountain",  .minimalist, drawMountain),
            make("Arrow",     .minimalist, drawArrow),
            make("Infinity",  .minimalist, drawInfinity),
            make("Wave",      .minimalist, drawWave),
        ]
    }

    private static var natureDesigns: [TattooDesign] {
        [
            make("Wolf",    .nature, drawWolf),
            make("Tree",    .nature, drawTree),
            make("Feather", .nature, drawFeather),
            make("Lotus",   .nature, drawLotus),
            make("Snake",   .nature, drawSnake),
        ]
    }

    private static var tribalDesigns: [TattooDesign] {
        [
            make("Tribal Sun", .tribal, drawTribalSun),
            make("Maori Koru", .tribal, drawMaoriKoru),
            make("Aztec Sun",  .tribal, drawAztecSun),
            make("Celtic",     .tribal, drawCelticKnot),
            make("Polynesian", .tribal, drawPolynesian),
        ]
    }

    // MARK: - Factory

    private static func make(_ name: String, _ category: TattooCategory, _ draw: @escaping (CGContext, CGRect) -> Void) -> TattooDesign {
        let size = CGSize(width: 300, height: 300)
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false  // transparent background so it overlays cleanly on camera
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let image = renderer.image { ctx in
            ctx.cgContext.setLineCap(.round)
            ctx.cgContext.setLineJoin(.round)
            draw(ctx.cgContext, CGRect(origin: .zero, size: size))
        }
        return TattooDesign(name: name, category: category, image: image)
    }

    // MARK: - Traditional

    private static func drawAnchor(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(6 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        // Ring
        ctx.addEllipse(in: CGRect(x: cx - 22*s, y: cy - 115*s, width: 44*s, height: 44*s))
        ctx.strokePath()
        // Shaft
        ctx.move(to: CGPoint(x: cx, y: cy - 93*s))
        ctx.addLine(to: CGPoint(x: cx, y: cy + 80*s))
        ctx.strokePath()
        // Crossbar
        ctx.move(to: CGPoint(x: cx - 55*s, y: cy - 35*s))
        ctx.addLine(to: CGPoint(x: cx + 55*s, y: cy - 35*s))
        ctx.strokePath()
        // Flukes
        let fp = UIBezierPath()
        fp.move(to: CGPoint(x: cx - 60*s, y: cy + 45*s))
        fp.addCurve(to: CGPoint(x: cx + 60*s, y: cy + 45*s),
                    controlPoint1: CGPoint(x: cx - 60*s, y: cy + 100*s),
                    controlPoint2: CGPoint(x: cx + 60*s, y: cy + 100*s))
        ctx.addPath(fp.cgPath); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx - 60*s, y: cy + 45*s)); ctx.addLine(to: CGPoint(x: cx - 78*s, y: cy + 25*s)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx + 60*s, y: cy + 45*s)); ctx.addLine(to: CGPoint(x: cx + 78*s, y: cy + 25*s)); ctx.strokePath()
    }

    private static func drawRose(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(4 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.setFillColor(UIColor.black.cgColor)
        // Center oval
        ctx.addEllipse(in: CGRect(x: cx-28*s, y: cy-38*s, width: 56*s, height: 52*s)); ctx.strokePath()
        // Petals
        for i in 0..<6 {
            let a = CGFloat(i) * .pi / 3
            let px = cx + cos(a)*44*s, py = cy - 12*s + sin(a)*38*s
            ctx.addEllipse(in: CGRect(x: px-17*s, y: py-19*s, width: 34*s, height: 36*s)); ctx.strokePath()
        }
        // Stem
        let stem = UIBezierPath()
        stem.move(to: CGPoint(x: cx, y: cy+24*s))
        stem.addCurve(to: CGPoint(x: cx-12*s, y: cy+118*s),
                      controlPoint1: CGPoint(x: cx+12*s, y: cy+60*s),
                      controlPoint2: CGPoint(x: cx-8*s, y: cy+90*s))
        ctx.addPath(stem.cgPath); ctx.strokePath()
        // Leaf
        let leaf = UIBezierPath()
        leaf.move(to: CGPoint(x: cx-5*s, y: cy+68*s))
        leaf.addCurve(to: CGPoint(x: cx-38*s, y: cy+82*s), controlPoint1: CGPoint(x: cx-22*s, y: cy+58*s), controlPoint2: CGPoint(x: cx-38*s, y: cy+68*s))
        leaf.addCurve(to: CGPoint(x: cx-5*s, y: cy+68*s), controlPoint1: CGPoint(x: cx-28*s, y: cy+100*s), controlPoint2: CGPoint(x: cx-12*s, y: cy+80*s))
        ctx.addPath(leaf.cgPath); ctx.fillPath()
    }

    private static func drawEagle(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setFillColor(UIColor.black.cgColor)
        // Body
        let body = UIBezierPath(ovalIn: CGRect(x: cx-28*s, y: cy-28*s, width: 56*s, height: 66*s))
        ctx.addPath(body.cgPath); ctx.fillPath()
        // Wings
        for sign: CGFloat in [-1, 1] {
            let w = UIBezierPath()
            w.move(to: CGPoint(x: cx+sign*28*s, y: cy))
            w.addCurve(to: CGPoint(x: cx+sign*115*s, y: cy-22*s), controlPoint1: CGPoint(x: cx+sign*60*s, y: cy-38*s), controlPoint2: CGPoint(x: cx+sign*90*s, y: cy-38*s))
            w.addLine(to: CGPoint(x: cx+sign*122*s, y: cy+12*s))
            w.addCurve(to: CGPoint(x: cx+sign*28*s, y: cy+18*s), controlPoint1: CGPoint(x: cx+sign*78*s, y: cy+22*s), controlPoint2: CGPoint(x: cx+sign*50*s, y: cy+26*s))
            w.close(); ctx.addPath(w.cgPath); ctx.fillPath()
        }
        // Head
        ctx.addEllipse(in: CGRect(x: cx-19*s, y: cy-78*s, width: 38*s, height: 48*s)); ctx.fillPath()
        // Beak
        let beak = UIBezierPath()
        beak.move(to: CGPoint(x: cx+17*s, y: cy-54*s))
        beak.addLine(to: CGPoint(x: cx+36*s, y: cy-59*s))
        beak.addLine(to: CGPoint(x: cx+17*s, y: cy-44*s))
        beak.close(); ctx.addPath(beak.cgPath); ctx.fillPath()
        // Eye (white)
        ctx.setFillColor(UIColor.white.cgColor)
        ctx.addEllipse(in: CGRect(x: cx+2*s, y: cy-68*s, width: 10*s, height: 10*s)); ctx.fillPath()
    }

    private static func drawDagger(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setFillColor(UIColor.black.cgColor)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.setLineWidth(5 * s)
        // Blade
        let blade = UIBezierPath()
        blade.move(to: CGPoint(x: cx, y: cy-118*s))
        blade.addLine(to: CGPoint(x: cx-14*s, y: cy+18*s))
        blade.addLine(to: CGPoint(x: cx+14*s, y: cy+18*s))
        blade.close(); ctx.addPath(blade.cgPath); ctx.fillPath()
        // Guard
        ctx.addPath(UIBezierPath(roundedRect: CGRect(x: cx-34*s, y: cy+14*s, width: 68*s, height: 13*s), cornerRadius: 4*s).cgPath); ctx.fillPath()
        // Handle outline
        ctx.move(to: CGPoint(x: cx-11*s, y: cy+27*s)); ctx.addLine(to: CGPoint(x: cx-9*s, y: cy+98*s))
        ctx.move(to: CGPoint(x: cx+11*s, y: cy+27*s)); ctx.addLine(to: CGPoint(x: cx+9*s, y: cy+98*s))
        ctx.strokePath()
        // Wrap lines
        for i in 0..<4 {
            let y = cy + (38 + CGFloat(i)*17)*s
            ctx.move(to: CGPoint(x: cx-10*s, y: y)); ctx.addLine(to: CGPoint(x: cx+10*s, y: y)); ctx.strokePath()
        }
        // Pommel
        ctx.addPath(UIBezierPath(ovalIn: CGRect(x: cx-13*s, y: cy+94*s, width: 26*s, height: 20*s)).cgPath); ctx.fillPath()
    }

    private static func drawShip(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.setFillColor(UIColor.black.cgColor)
        ctx.setLineWidth(4 * s)
        // Hull
        let hull = UIBezierPath()
        hull.move(to: CGPoint(x: cx-90*s, y: cy+20*s))
        hull.addCurve(to: CGPoint(x: cx+90*s, y: cy+20*s), controlPoint1: CGPoint(x: cx-80*s, y: cy+60*s), controlPoint2: CGPoint(x: cx+80*s, y: cy+60*s))
        hull.addLine(to: CGPoint(x: cx+80*s, y: cy+20*s))
        hull.close(); ctx.addPath(hull.cgPath); ctx.fillPath()
        // Mast
        ctx.move(to: CGPoint(x: cx-10*s, y: cy+20*s)); ctx.addLine(to: CGPoint(x: cx-10*s, y: cy-110*s)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx+10*s, y: cy+20*s)); ctx.addLine(to: CGPoint(x: cx+10*s, y: cy-80*s)); ctx.strokePath()
        // Sails
        let s1 = UIBezierPath()
        s1.move(to: CGPoint(x: cx-10*s, y: cy-110*s))
        s1.addLine(to: CGPoint(x: cx+60*s, y: cy-70*s))
        s1.addLine(to: CGPoint(x: cx-10*s, y: cy-30*s))
        s1.close(); ctx.addPath(s1.cgPath); ctx.fillPath()
        let s2 = UIBezierPath()
        s2.move(to: CGPoint(x: cx+10*s, y: cy-80*s))
        s2.addLine(to: CGPoint(x: cx+65*s, y: cy-55*s))
        s2.addLine(to: CGPoint(x: cx+10*s, y: cy-10*s))
        s2.close(); ctx.addPath(s2.cgPath); ctx.fillPath()
    }

    // MARK: - Geometric

    private static func drawFlowerOfLife(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(2.5 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        let rad: CGFloat = 48 * s
        let offsets: [(CGFloat, CGFloat)] = [(0,0),(rad,0),(-rad,0),(rad/2, rad*0.866),(-rad/2, rad*0.866),(rad/2, -rad*0.866),(-rad/2, -rad*0.866)]
        for (dx, dy) in offsets {
            ctx.addEllipse(in: CGRect(x: cx+dx-rad, y: cy+dy-rad, width: rad*2, height: rad*2)); ctx.strokePath()
        }
        ctx.addEllipse(in: CGRect(x: cx-rad*2, y: cy-rad*2, width: rad*4, height: rad*4)); ctx.strokePath()
    }

    private static func drawNestedTriangles(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(4 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        for i in 0..<5 {
            let size = CGFloat(105 - i*20) * s
            let tp = UIBezierPath()
            tp.move(to: CGPoint(x: cx, y: cy - size))
            tp.addLine(to: CGPoint(x: cx + size * sin(.pi/3), y: cy + size * 0.5))
            tp.addLine(to: CGPoint(x: cx - size * sin(.pi/3), y: cy + size * 0.5))
            tp.close(); ctx.addPath(tp.cgPath); ctx.strokePath()
        }
    }

    private static func drawMandala(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(2 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.addEllipse(in: CGRect(x: cx-18*s, y: cy-18*s, width: 36*s, height: 36*s)); ctx.strokePath()
        for ring in 1...4 {
            let rr = CGFloat(ring) * 26 * s
            let count = ring * 8
            for i in 0..<count {
                let a = CGFloat(i) * 2 * .pi / CGFloat(count)
                let px = cx + cos(a)*rr, py = cy + sin(a)*rr
                ctx.addEllipse(in: CGRect(x: px-7*s, y: py-7*s, width: 14*s, height: 14*s)); ctx.strokePath()
            }
        }
        ctx.addEllipse(in: CGRect(x: cx-112*s, y: cy-112*s, width: 224*s, height: 224*s)); ctx.strokePath()
    }

    private static func drawHexagon(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(4 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        for rad in [100.0, 70.0, 40.0] {
            let rr = CGFloat(rad) * s
            let p = UIBezierPath()
            for i in 0..<6 {
                let a = CGFloat(i) * .pi/3 + .pi/6
                let pt = CGPoint(x: cx + rr*cos(a), y: cy + rr*sin(a))
                i == 0 ? p.move(to: pt) : p.addLine(to: pt)
            }
            p.close(); ctx.addPath(p.cgPath); ctx.strokePath()
        }
    }

    private static func drawSriYantra(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(3 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        // Upward triangles
        for size in [100.0, 75.0, 50.0] {
            let sz = CGFloat(size) * s
            let p = UIBezierPath()
            p.move(to: CGPoint(x: cx, y: cy - sz))
            p.addLine(to: CGPoint(x: cx + sz*sin(.pi/3), y: cy + sz*0.5))
            p.addLine(to: CGPoint(x: cx - sz*sin(.pi/3), y: cy + sz*0.5))
            p.close(); ctx.addPath(p.cgPath); ctx.strokePath()
        }
        // Downward triangles
        for size in [90.0, 65.0, 40.0] {
            let sz = CGFloat(size) * s
            let p = UIBezierPath()
            p.move(to: CGPoint(x: cx, y: cy + sz))
            p.addLine(to: CGPoint(x: cx + sz*sin(.pi/3), y: cy - sz*0.5))
            p.addLine(to: CGPoint(x: cx - sz*sin(.pi/3), y: cy - sz*0.5))
            p.close(); ctx.addPath(p.cgPath); ctx.strokePath()
        }
        ctx.addEllipse(in: CGRect(x: cx-108*s, y: cy-108*s, width: 216*s, height: 216*s)); ctx.strokePath()
    }

    // MARK: - Minimalist

    private static func drawHeartbeat(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(6 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        let p = UIBezierPath()
        p.move(to: CGPoint(x: cx-120*s, y: cy))
        p.addLine(to: CGPoint(x: cx-60*s, y: cy))
        p.addLine(to: CGPoint(x: cx-38*s, y: cy-58*s))
        p.addLine(to: CGPoint(x: cx-18*s, y: cy+50*s))
        p.addLine(to: CGPoint(x: cx, y: cy-28*s))
        p.addLine(to: CGPoint(x: cx+20*s, y: cy))
        p.addLine(to: CGPoint(x: cx+120*s, y: cy))
        ctx.addPath(p.cgPath); ctx.strokePath()
    }

    private static func drawMountain(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(5 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        // Big peak
        let big = UIBezierPath()
        big.move(to: CGPoint(x: cx-110*s, y: cy+78*s))
        big.addLine(to: CGPoint(x: cx, y: cy-80*s))
        big.addLine(to: CGPoint(x: cx+110*s, y: cy+78*s))
        ctx.addPath(big.cgPath); ctx.strokePath()
        // Small peak
        let sm = UIBezierPath()
        sm.move(to: CGPoint(x: cx-110*s, y: cy+78*s))
        sm.addLine(to: CGPoint(x: cx-58*s, y: cy+12*s))
        sm.addLine(to: CGPoint(x: cx-18*s, y: cy+78*s))
        ctx.addPath(sm.cgPath); ctx.strokePath()
        // Snow cap
        let snow = UIBezierPath()
        snow.move(to: CGPoint(x: cx-20*s, y: cy-55*s))
        snow.addLine(to: CGPoint(x: cx, y: cy-80*s))
        snow.addLine(to: CGPoint(x: cx+20*s, y: cy-55*s))
        ctx.addPath(snow.cgPath); ctx.strokePath()
    }

    private static func drawArrow(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(6 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.move(to: CGPoint(x: cx-100*s, y: cy)); ctx.addLine(to: CGPoint(x: cx+100*s, y: cy)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx+72*s, y: cy-28*s)); ctx.addLine(to: CGPoint(x: cx+100*s, y: cy)); ctx.addLine(to: CGPoint(x: cx+72*s, y: cy+28*s)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx-72*s, y: cy-24*s)); ctx.addLine(to: CGPoint(x: cx-100*s, y: cy)); ctx.addLine(to: CGPoint(x: cx-72*s, y: cy+24*s)); ctx.strokePath()
    }

    private static func drawInfinity(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(6 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.addEllipse(in: CGRect(x: cx-90*s, y: cy-44*s, width: 90*s, height: 88*s)); ctx.strokePath()
        ctx.addEllipse(in: CGRect(x: cx, y: cy-44*s, width: 90*s, height: 88*s)); ctx.strokePath()
    }

    private static func drawWave(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(5 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        for offset: CGFloat in [-20, 0, 20] {
            let p = UIBezierPath()
            p.move(to: CGPoint(x: cx-110*s, y: cy+offset*s))
            p.addCurve(to: CGPoint(x: cx+110*s, y: cy+offset*s),
                       controlPoint1: CGPoint(x: cx-55*s, y: cy+(offset-50)*s),
                       controlPoint2: CGPoint(x: cx+55*s, y: cy+(offset+50)*s))
            ctx.addPath(p.cgPath); ctx.strokePath()
        }
    }

    // MARK: - Nature

    private static func drawWolf(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setFillColor(UIColor.black.cgColor)
        // Head
        let head = UIBezierPath()
        head.move(to: CGPoint(x: cx, y: cy-98*s))
        head.addCurve(to: CGPoint(x: cx+68*s, y: cy-18*s), controlPoint1: CGPoint(x: cx+68*s, y: cy-98*s), controlPoint2: CGPoint(x: cx+78*s, y: cy-48*s))
        head.addLine(to: CGPoint(x: cx+48*s, y: cy+62*s))
        head.addLine(to: CGPoint(x: cx, y: cy+80*s))
        head.addLine(to: CGPoint(x: cx-48*s, y: cy+62*s))
        head.addCurve(to: CGPoint(x: cx-68*s, y: cy-18*s), controlPoint1: CGPoint(x: cx-78*s, y: cy-48*s), controlPoint2: CGPoint(x: cx-78*s, y: cy-18*s))
        head.addCurve(to: CGPoint(x: cx, y: cy-98*s), controlPoint1: CGPoint(x: cx-68*s, y: cy-98*s), controlPoint2: CGPoint(x: cx-8*s, y: cy-98*s))
        head.close(); ctx.addPath(head.cgPath); ctx.fillPath()
        // Ears
        for sign: CGFloat in [-1, 1] {
            let ear = UIBezierPath()
            ear.move(to: CGPoint(x: cx+sign*38*s, y: cy-78*s))
            ear.addLine(to: CGPoint(x: cx+sign*78*s, y: cy-138*s))
            ear.addLine(to: CGPoint(x: cx+sign*10*s, y: cy-98*s))
            ear.close(); ctx.addPath(ear.cgPath); ctx.fillPath()
        }
        // Eyes (white)
        ctx.setFillColor(UIColor.white.cgColor)
        ctx.addEllipse(in: CGRect(x: cx-38*s, y: cy-48*s, width: 24*s, height: 19*s)); ctx.fillPath()
        ctx.addEllipse(in: CGRect(x: cx+14*s, y: cy-48*s, width: 24*s, height: 19*s)); ctx.fillPath()
        // Pupils
        ctx.setFillColor(UIColor.black.cgColor)
        ctx.addEllipse(in: CGRect(x: cx-30*s, y: cy-45*s, width: 10*s, height: 13*s)); ctx.fillPath()
        ctx.addEllipse(in: CGRect(x: cx+22*s, y: cy-45*s, width: 10*s, height: 13*s)); ctx.fillPath()
    }

    private static func drawTree(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setFillColor(UIColor.black.cgColor)
        // Trunk
        let trunk = UIBezierPath()
        trunk.move(to: CGPoint(x: cx-14*s, y: cy+110*s))
        trunk.addLine(to: CGPoint(x: cx-9*s, y: cy+22*s))
        trunk.addLine(to: CGPoint(x: cx+9*s, y: cy+22*s))
        trunk.addLine(to: CGPoint(x: cx+14*s, y: cy+110*s))
        trunk.close(); ctx.addPath(trunk.cgPath); ctx.fillPath()
        // Foliage layers (bottom to top)
        for (i, w) in [(0, 95.0), (1, 108.0), (2, 88.0), (3, 60.0)] {
            let yBase = cy + CGFloat(30 - i*48)*s
            let ww = CGFloat(w)*s
            let p = UIBezierPath()
            p.move(to: CGPoint(x: cx, y: yBase-62*s))
            p.addLine(to: CGPoint(x: cx+ww/2, y: yBase))
            p.addLine(to: CGPoint(x: cx-ww/2, y: yBase))
            p.close(); ctx.addPath(p.cgPath); ctx.fillPath()
        }
    }

    private static func drawFeather(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(3 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        // Quill
        ctx.move(to: CGPoint(x: cx, y: cy-118*s)); ctx.addLine(to: CGPoint(x: cx, y: cy+108*s)); ctx.strokePath()
        // Barbs
        for i in -10...8 {
            let y = cy + CGFloat(i)*14*s
            let spread = max(0, 1 - abs(CGFloat(i)/10)) * 55*s
            ctx.move(to: CGPoint(x: cx, y: y)); ctx.addLine(to: CGPoint(x: cx-spread, y: y+14*s)); ctx.strokePath()
            ctx.move(to: CGPoint(x: cx, y: y)); ctx.addLine(to: CGPoint(x: cx+spread, y: y+14*s)); ctx.strokePath()
        }
    }

    private static func drawLotus(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(3 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        let rr: CGFloat = 68*s
        for i in 0..<8 {
            let a = CGFloat(i) * .pi/4
            let p = UIBezierPath()
            p.move(to: CGPoint(x: cx, y: cy))
            p.addCurve(to: CGPoint(x: cx+cos(a)*rr, y: cy+sin(a)*rr),
                       controlPoint1: CGPoint(x: cx+cos(a-0.4)*rr*0.8, y: cy+sin(a-0.4)*rr*0.8),
                       controlPoint2: CGPoint(x: cx+cos(a+0.4)*rr*0.8, y: cy+sin(a+0.4)*rr*0.8))
            p.addCurve(to: CGPoint(x: cx, y: cy),
                       controlPoint1: CGPoint(x: cx+cos(a+0.4)*rr*0.5, y: cy+sin(a+0.4)*rr*0.5),
                       controlPoint2: CGPoint(x: cx+cos(a-0.4)*rr*0.3, y: cy+sin(a-0.4)*rr*0.3))
            ctx.addPath(p.cgPath); ctx.strokePath()
        }
        ctx.addEllipse(in: CGRect(x: cx-19*s, y: cy-19*s, width: 38*s, height: 38*s)); ctx.strokePath()
    }

    private static func drawSnake(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(14 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        let p = UIBezierPath()
        p.move(to: CGPoint(x: cx, y: cy+110*s))
        p.addCurve(to: CGPoint(x: cx, y: cy-80*s),
                   controlPoint1: CGPoint(x: cx+80*s, y: cy+60*s),
                   controlPoint2: CGPoint(x: cx-80*s, y: cy))
        p.addCurve(to: CGPoint(x: cx, y: cy-110*s),
                   controlPoint1: CGPoint(x: cx+40*s, y: cy-90*s),
                   controlPoint2: CGPoint(x: cx+20*s, y: cy-115*s))
        ctx.addPath(p.cgPath); ctx.strokePath()
        // Head
        ctx.setLineWidth(2*s)
        ctx.setFillColor(UIColor.black.cgColor)
        ctx.addEllipse(in: CGRect(x: cx-18*s, y: cy-128*s, width: 36*s, height: 26*s)); ctx.fillPath()
        // Tongue
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.setLineWidth(2*s)
        ctx.move(to: CGPoint(x: cx, y: cy-128*s))
        ctx.addLine(to: CGPoint(x: cx, y: cy-142*s)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx, y: cy-138*s)); ctx.addLine(to: CGPoint(x: cx-8*s, y: cy-148*s)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx, y: cy-138*s)); ctx.addLine(to: CGPoint(x: cx+8*s, y: cy-148*s)); ctx.strokePath()
    }

    // MARK: - Tribal

    private static func drawTribalSun(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setFillColor(UIColor.black.cgColor)
        ctx.addEllipse(in: CGRect(x: cx-34*s, y: cy-34*s, width: 68*s, height: 68*s)); ctx.fillPath()
        for i in 0..<12 {
            let a = CGFloat(i) * .pi/6
            let ray = UIBezierPath()
            ray.move(to: CGPoint(x: cx+cos(a-0.14)*40*s, y: cy+sin(a-0.14)*40*s))
            ray.addLine(to: CGPoint(x: cx+cos(a)*100*s, y: cy+sin(a)*100*s))
            ray.addLine(to: CGPoint(x: cx+cos(a+0.14)*40*s, y: cy+sin(a+0.14)*40*s))
            ray.close(); ctx.addPath(ray.cgPath); ctx.fillPath()
        }
    }

    private static func drawMaoriKoru(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(5 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        // Spiral
        let p = UIBezierPath()
        for t in stride(from: 0.0, through: 4*Double.pi, by: 0.05) {
            let rad = 8*s + CGFloat(t)*10*s
            let x = cx + CGFloat(cos(t))*rad
            let y = cy + CGFloat(sin(t))*rad
            t == 0 ? p.move(to: CGPoint(x: x, y: y)) : p.addLine(to: CGPoint(x: x, y: y))
        }
        ctx.addPath(p.cgPath); ctx.strokePath()
        // Border lines
        ctx.setLineWidth(3*s)
        ctx.move(to: CGPoint(x: cx-105*s, y: cy-125*s)); ctx.addLine(to: CGPoint(x: cx+105*s, y: cy-125*s)); ctx.strokePath()
        ctx.move(to: CGPoint(x: cx-105*s, y: cy+125*s)); ctx.addLine(to: CGPoint(x: cx+105*s, y: cy+125*s)); ctx.strokePath()
    }

    private static func drawAztecSun(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(3 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        ctx.setFillColor(UIColor.black.cgColor)
        for rr in [100.0, 78.0] {
            ctx.addEllipse(in: CGRect(x: cx-CGFloat(rr)*s, y: cy-CGFloat(rr)*s, width: CGFloat(rr)*2*s, height: CGFloat(rr)*2*s)); ctx.strokePath()
        }
        ctx.addEllipse(in: CGRect(x: cx-38*s, y: cy-38*s, width: 76*s, height: 76*s)); ctx.fillPath()
        for i in 0..<4 {
            let a = CGFloat(i) * .pi/2
            let pt = UIBezierPath()
            pt.move(to: CGPoint(x: cx+cos(a)*78*s, y: cy+sin(a)*78*s))
            pt.addLine(to: CGPoint(x: cx+cos(a+0.28)*58*s, y: cy+sin(a+0.28)*58*s))
            pt.addLine(to: CGPoint(x: cx+cos(a-0.28)*58*s, y: cy+sin(a-0.28)*58*s))
            pt.close(); ctx.addPath(pt.cgPath); ctx.fillPath()
        }
    }

    private static func drawCelticKnot(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setLineWidth(6 * s)
        ctx.setStrokeColor(UIColor.black.cgColor)
        let rr: CGFloat = 58*s
        for i in 0..<3 {
            let a = CGFloat(i) * 2 * .pi/3 - .pi/2
            let px = cx + cos(a)*38*s, py = cy + sin(a)*38*s
            ctx.addEllipse(in: CGRect(x: px-rr/2, y: py-rr/2, width: rr, height: rr)); ctx.strokePath()
        }
        ctx.addEllipse(in: CGRect(x: cx-19*s, y: cy-19*s, width: 38*s, height: 38*s)); ctx.strokePath()
        ctx.addEllipse(in: CGRect(x: cx-108*s, y: cy-108*s, width: 216*s, height: 216*s)); ctx.strokePath()
    }

    private static func drawPolynesian(_ ctx: CGContext, _ r: CGRect) {
        let (cx, cy, s) = (r.midX, r.midY, r.width / 300)
        ctx.setFillColor(UIColor.black.cgColor)
        // Bands of triangles
        for row in 0..<5 {
            let y = cy - 80*s + CGFloat(row)*38*s
            for col in 0..<8 {
                let x = cx - 108*s + CGFloat(col)*28*s
                let flip = (row + col) % 2 == 0
                let tri = UIBezierPath()
                if flip {
                    tri.move(to: CGPoint(x: x, y: y+28*s))
                    tri.addLine(to: CGPoint(x: x+14*s, y: y))
                    tri.addLine(to: CGPoint(x: x+28*s, y: y+28*s))
                } else {
                    tri.move(to: CGPoint(x: x, y: y))
                    tri.addLine(to: CGPoint(x: x+14*s, y: y+28*s))
                    tri.addLine(to: CGPoint(x: x+28*s, y: y))
                }
                tri.close(); ctx.addPath(tri.cgPath); ctx.fillPath()
            }
        }
    }
}
