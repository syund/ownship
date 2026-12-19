// Copyright (c) 2026 Samuel Yund.
// This Source Code Form is subject to the terms of the Mozilla Public License,
// v. 2.0, with the Commons Clause License Condition v1.0. If a copy of the
// license was not distributed with this file, see the LICENSE file at
// https://github.com/syund/ownship.

import SwiftUI

/// A believable corner of a VFR sectional, laid out the way a real chart is. The printed base
/// (stepped elevation tints, contours, a river valley with a railroad, highway and towns) is a
/// vector image; the aeronautical overlay is drawn on it in the chart's own conventions:
/// - The outer shelf of a Class B in solid blue, centred on a primary airport off the chart, labelled
///   ceiling over floor in hundreds of feet MSL, inside a magenta Mode C veil.
/// - A towered airport in blue inside a dashed blue Class D, its ceiling in hundreds of feet MSL
///   in a dashed box.
/// - A non-towered airport in magenta inside a Class E vignette, which fades toward the airport.
/// - A VOR-DME in the hills with its compass rose turned to magnetic north, and Victor airways
///   leaving along radials, each labelled with its magnetic course and number.
/// - A latitude and a longitude line with minute ticks, a maximum elevation figure in every
///   quadrant they make, obstructions with MSL over AGL heights, spot elevations and the isogonic
///   line.
/// There are no names or frequencies, and no label crosses a line.
/// All positions are in the base image's 1524 x 884 space, so the symbols stay on the terrain
/// they belong to at any size.
struct SectionalChart: View {
    let theme: Theme

    private static let blue = Color(red: 0.11, green: 0.30, blue: 0.60)
    private static let airwayBlue = Color(red: 0.40, green: 0.60, blue: 0.80)
    private static let magenta = Color(red: 0.62, green: 0.14, blue: 0.44)
    private static let ink = Color(red: 0.15, green: 0.16, blue: 0.20)
    private nonisolated static let paper = Color(red: 0.96, green: 0.94, blue: 0.86)

    var body: some View {
        Canvas { c, size in
            let image = c.resolve(Image("SectionalBase"))
            let k = max(size.width / 1524, size.height / 884)
            let ox = (size.width - 1524 * k) / 2
            let oy = (size.height - 884 * k) / 2
            c.draw(image, in: CGRect(x: ox, y: oy, width: 1524 * k, height: 884 * k))
            // The overlay is laid out once, at the scale of a large iPhone, and scaled with the map,
            // so every symbol and label keeps its place relative to the others on any screen.
            let unit: CGFloat = 0.4
            c.translateBy(x: ox, y: oy)
            c.scaleBy(x: k / unit, y: k / unit)
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * unit, y: y * unit) }
            let blue = Self.blue
            let magenta = Self.magenta
            let ink = Self.ink

            /// Chart text on a thin paper-coloured halo, which knocks out the contours beneath it as a
            /// printed chart does.
            func text(
                _ s: String, _ p: CGPoint, _ size: CGFloat, _ color: Color, weight: Font.Weight = .bold,
                anchor: UnitPoint = .center
            ) {
                let font = Font.system(size: size, weight: weight).width(.condensed)
                let halo = c.resolve(Text(verbatim: s).font(font).foregroundStyle(Self.paper))
                let r = min(1.4, max(0.9, size / 9))
                for i in 0..<12 {
                    let a = Double(i) * .pi / 6
                    c.draw(
                        halo, at: CGPoint(x: p.x + r * CGFloat(cos(a)), y: p.y + r * CGFloat(sin(a))), anchor: anchor)
                }
                c.draw(Text(verbatim: s).font(font).foregroundStyle(color), at: p, anchor: anchor)
            }
            func circle(_ center: CGPoint, _ r: CGFloat) -> Path {
                Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
            }
            /// Ceiling over floor, as Class B and C bands are labelled.
            func stacked(_ top: String, _ bottom: String, _ p: CGPoint, _ color: Color) {
                text(top, CGPoint(x: p.x, y: p.y - 5.5), 9, color, weight: .heavy)
                c.fill(Path(CGRect(x: p.x - 9, y: p.y - 0.6, width: 18, height: 1.2)), with: .color(color))
                text(bottom, CGPoint(x: p.x, y: p.y + 5.5), 9, color, weight: .heavy)
            }
            /// Hard-surfaced runway airport: filled disc, runway knocked out, fuel ticks.
            func airport(_ p: CGPoint, _ color: Color, angle: Double) {
                var g = c
                g.translateBy(x: p.x, y: p.y)
                g.rotate(by: .degrees(angle))
                for q in 0..<4 {
                    var t = g
                    t.rotate(by: .degrees(Double(q) * 90))
                    t.fill(Path(CGRect(x: -0.9, y: -8.6, width: 1.8, height: 2.8)), with: .color(color))
                }
                g.fill(circle(.zero, 6), with: .color(color))
                g.fill(Path(CGRect(x: -1, y: -4.6, width: 2, height: 9.2)), with: .color(.white))
            }
            func obstruction(_ p: CGPoint, _ msl: String, _ agl: String) {
                var o = Path()
                o.move(to: CGPoint(x: p.x - 3.5, y: p.y + 4))
                o.addLine(to: CGPoint(x: p.x, y: p.y - 5))
                o.addLine(to: CGPoint(x: p.x + 3.5, y: p.y + 4))
                c.stroke(o, with: .color(ink), lineWidth: 1)
                c.fill(circle(CGPoint(x: p.x, y: p.y + 3), 1), with: .color(ink))
                text(msl, CGPoint(x: p.x + 5, y: p.y - 3), 7.5, ink, weight: .heavy, anchor: .leading)
                text(agl, CGPoint(x: p.x + 5, y: p.y + 5), 7, ink, weight: .semibold, anchor: .leading)
            }
            func spot(_ p: CGPoint, _ elevation: String) {
                c.fill(circle(p, 1.2), with: .color(ink))
                text(elevation, CGPoint(x: p.x + 3, y: p.y), 7, ink, weight: .semibold, anchor: .leading)
            }
            func mef(_ p: CGPoint, _ thousands: String, _ hundreds: String) {
                text(thousands, p, 26, blue, weight: .heavy, anchor: .trailing)
                text(hundreds, CGPoint(x: p.x + 1, y: p.y - 6), 15, blue, weight: .heavy, anchor: .leading)
            }

            // Isogonic line.
            var iso = Path()
            iso.move(to: point(330, -10))
            iso.addLine(to: point(250, 900))
            c.stroke(iso, with: .color(magenta.opacity(0.8)), style: StrokeStyle(lineWidth: 1.1, dash: [7, 4]))
            var isoLabel = c
            isoLabel.translateBy(x: point(296, 385).x, y: point(296, 385).y)
            isoLabel.rotate(by: .degrees(-85))
            isoLabel.draw(
                Text(verbatim: "8°E").font(.system(size: 8, weight: .heavy).width(.condensed)).foregroundStyle(magenta),
                at: CGPoint(x: 0, y: -8))

            // Graticule: a latitude line and a longitude line, ticked every minute, longer every five and ten.
            var grid = Path()
            let lat: CGFloat = 270
            let lon: CGFloat = 700
            grid.move(to: point(-10, lat))
            grid.addLine(to: point(1540, lat))
            grid.move(to: point(lon, -10))
            grid.addLine(to: point(lon, 900))
            for i in -30...30 {
                let len: CGFloat = i % 10 == 0 ? 7 : (i % 5 == 0 ? 5 : 2.5)
                let x = point(lon + CGFloat(i) * 28.5, lat)
                let y = point(lon, lat + CGFloat(i) * 37)
                grid.move(to: x)
                grid.addLine(to: CGPoint(x: x.x, y: x.y - len))
                grid.move(to: y)
                grid.addLine(to: CGPoint(x: y.x + len, y: y.y))
            }
            c.stroke(grid, with: .color(ink.opacity(0.8)), lineWidth: 0.7)

            // Maximum elevation figures, one in each quadrant.
            mef(point(450, 150), "10", "9")
            mef(point(1260, 130), "11", "6")
            mef(point(330, 735), "7", "9")
            mef(point(1080, 420), "8", "2")

            // Terrain notes.
            spot(point(385, 60), "10412")
            spot(point(810, 365), "7936")
            obstruction(point(590, 185), "9846", "(310)")
            obstruction(point(1140, 590), "7184", "(412)")

            // Mode C veil and Class B, centred on the primary airport off the chart's lower right.
            let primary = point(1900, 900)
            c.stroke(circle(primary, 1100 * unit), with: .color(magenta.opacity(0.85)), lineWidth: 1)
            for r: CGFloat in [560, 860] {  // only the outer shelf reaches the chart
                c.stroke(circle(primary, r * unit), with: .color(blue), lineWidth: 2.6)
            }
            stacked("120", "80", point(1255, 705), blue)

            // VOR-DME in the hills: compass rose turned 8° east, and Victor airways on radials.
            let vor = point(960, 215)
            let rose = 120 * unit
            // Both end off the chart, so no crop shows an airway stopping in mid-air.
            let airways: [(end: CGPoint, label: String, course: String, at: CGFloat)] = [
                (point(-93, 923.5), "V8", "228°", 0.477),
                (point(1620, 250), "V81", "085°", 0.35),
            ]
            for a in airways {
                var p = Path()
                p.move(to: vor)
                p.addLine(to: a.end)
                c.stroke(p, with: .color(Self.airwayBlue.opacity(0.9)), lineWidth: 3)
            }
            var rc = c
            rc.translateBy(x: vor.x, y: vor.y)
            rc.rotate(by: .degrees(8))
            rc.stroke(circle(.zero, rose), with: .color(blue), lineWidth: 0.9)
            var ticks = Path()
            for deg in stride(from: 0, to: 360, by: 5) {
                let a = Double(deg) * .pi / 180
                let len: CGFloat = deg % 30 == 0 ? 7 : (deg % 10 == 0 ? 4.5 : 2.5)
                ticks.move(to: CGPoint(x: CGFloat(sin(a)) * rose, y: -CGFloat(cos(a)) * rose))
                ticks.addLine(to: CGPoint(x: CGFloat(sin(a)) * (rose - len), y: -CGFloat(cos(a)) * (rose - len)))
            }
            rc.stroke(ticks, with: .color(blue), lineWidth: 0.8)
            var arrow = Path()
            arrow.move(to: CGPoint(x: 0, y: -rose - 7))
            arrow.addLine(to: CGPoint(x: -3, y: -rose + 1))
            arrow.addLine(to: CGPoint(x: 3, y: -rose + 1))
            arrow.closeSubpath()
            rc.fill(arrow, with: .color(blue))
            for deg in stride(from: 0, to: 360, by: 30) where deg % 90 != 0 {
                var t = rc
                t.rotate(by: .degrees(Double(deg)))
                t.draw(
                    Text(verbatim: String(deg / 10)).font(.system(size: 6, weight: .bold).width(.condensed))
                        .foregroundStyle(blue),
                    at: CGPoint(x: 0, y: -rose + 11))
            }
            var hex = Path()
            for i in 0..<6 {
                let a = Double(i) * .pi / 3
                let pt = CGPoint(x: vor.x + CGFloat(cos(a)) * 5.5, y: vor.y + CGFloat(sin(a)) * 5.5)
                i == 0 ? hex.move(to: pt) : hex.addLine(to: pt)
            }
            hex.closeSubpath()
            c.stroke(Path(CGRect(x: vor.x - 7, y: vor.y - 6, width: 14, height: 12)), with: .color(blue), lineWidth: 1)
            c.stroke(hex, with: .color(blue), lineWidth: 1.1)
            c.fill(circle(vor, 1.3), with: .color(blue))
            for a in airways {
                let m = CGPoint(x: vor.x + a.at * (a.end.x - vor.x), y: vor.y + a.at * (a.end.y - vor.y))
                let box = CGRect(x: m.x - 11, y: m.y - 6, width: 22, height: 12)
                c.fill(Path(roundedRect: box, cornerRadius: 2), with: .color(theme.surface))
                c.stroke(Path(roundedRect: box, cornerRadius: 2), with: .color(blue), lineWidth: 0.8)
                text(a.label, m, 8, blue, weight: .heavy)
                // The course sits just outside the rose, beside the airway on its upper side.
                let len = hypot(a.end.x - vor.x, a.end.y - vor.y)
                let dx = (a.end.x - vor.x) / len
                let dy = (a.end.y - vor.y) / len
                let side: CGFloat = dx < 0 ? -1 : 1
                let along = rose + 22
                text(
                    a.course, CGPoint(x: vor.x + dx * along + side * dy * 12, y: vor.y + dy * along - side * dx * 12),
                    7, blue, weight: .heavy)
            }

            // Non-towered airport inside a Class E vignette: sharp outer edge, fading inward.
            let field = point(420, 500)
            let vr = 125 * unit
            c.fill(
                circle(field, vr),
                with: .radialGradient(
                    Gradient(stops: [
                        .init(color: magenta.opacity(0), location: 0.7),
                        .init(color: magenta.opacity(0.4), location: 1),
                    ]),
                    center: field, startRadius: 0, endRadius: vr))
            airport(field, magenta, angle: 72)

            // Towered airport inside Class D, just outside the Class B.
            let towered = point(700, 660)
            let dr = 150 * unit
            c.stroke(circle(towered, dr), with: .color(blue), style: StrokeStyle(lineWidth: 1.5, dash: [5, 3.5]))
            let ceiling = CGRect(x: point(760, 0).x - 10, y: point(0, 560).y - 6, width: 20, height: 12)
            c.stroke(Path(ceiling), with: .color(blue), style: StrokeStyle(lineWidth: 0.8, dash: [2.2, 1.8]))
            text("83", CGPoint(x: ceiling.midX, y: ceiling.midY), 8, blue, weight: .heavy)
            airport(towered, blue, angle: 72)
        }
    }
}
