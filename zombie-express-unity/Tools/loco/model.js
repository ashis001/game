// The armoured 2-6-2: gunmetal boiler, domes, brass fittings, spoked drivers with working rods,
// riveted cab and bunker, red-oxide running boards and cow-catcher.
import { Part, V, frame, rnd, seed } from './kit.js';
// surface kinds (see paint.js): what each face is made of
export const K = { IRON: 0, STEEL: 1, RED: 2, BRASS: 3, FRAME: 4, GLASS: 5, LAMP: 6, RAIL: 7, PLATE: 8, COAL: 9, DARK: 10, SMOKE: 11 };
const X = [1, 0, 0], Y = [0, 1, 0], Z = [0, 0, 1], PI = Math.PI;
export const AX = [1.9, 0.1, -1.7], R = 0.78, CR = 0.33, CYL = [0.9, 3.95], ROD = 2.55;   // axles, wheel radius, crank, cylinder height / position, main rod
export const PHASE = { L: -35 * PI / 180, R: 55 * PI / 180 };                              // sides are quartered, as on a real engine
const circ = (n, r, a0 = 0, a1 = 2 * PI) => Array.from({ length: n }, (_, i) => { const a = a0 + (a1 - a0) * i / (Math.abs(a1 - a0 - 2 * PI) < 1e-6 ? n : n - 1); return [Math.cos(a) * r, Math.sin(a) * r]; });

export function build() {
  seed(7); const parts = [], mk = (n, p) => { const q = new Part(n, p); parts.push(q); return q; };
  const b = mk('Body');
  const BZ = 2.45, yF = 3.25, yB = -3.1, rad = y => y > 0.6 ? 0.93 : 0.93 + Math.min(1, (0.6 - y) / 1.6) * 0.12;   // boiler axis height, taper towards the firebox
  const bax = frame([0, 0, BZ], Y, Z), onB = (y, deg, lift = 0) => { const a = deg * PI / 180, r = rad(y) + lift; return [Math.sin(a) * r, y, BZ + Math.cos(a) * r]; }, nB = deg => [Math.sin(deg * PI / 180), 0, Math.cos(deg * PI / 180)];

  // ---- boiler, bands, rivet rows
  b.lathe(bax, [[[1.05, yB], [1.05, -1.0], [0.93, 0.6], [0.93, yF]]], 40, K.IRON);
  for (const y of [-2.95, -1.85, -0.85, 0.65, 1.75, 2.75]) { const r = rad(y); b.den = .7; b.lathe(bax, [[[r, y - .045], [r + .02, y - .045]], [[r + .02, y - .045], [r + .02, y + .045]], [[r + .02, y + .045], [r, y + .045]]], 40, K.STEEL); b.den = 1; b.box(onB(y, 100, .045), [.05, .12, .09], K.STEEL); b.box(onB(y, -100, .045), [.05, .12, .09], K.STEEL); }
  for (const y of [-1.0, 0.5, 1.9]) for (let d = -116; d <= 116; d += 8) b.rivet(onB(y + (y === 0.5 ? 0 : .14), d), nB(d), K.IRON, .022);
  for (const s of [-1, 1]) {                                                                  // firebox staybolts, washout plugs, patches
    for (let i = 0; i < 6; i++) for (let j = 0; j < 3; j++) b.rivet(onB(-2.75 + i * .16, s * (58 + j * 13)), nB(s * (58 + j * 13)), K.IRON, .018);
    for (const y of [-2.35, -1.45]) { const p = onB(y, s * 40), n = nB(s * 40); b.cyl(p, V.add(p, V.mul(n, .07)), .07, K.STEEL, 8); b.cyl(p, V.add(p, V.mul(n, .11)), .035, K.BRASS, 6); }
    const p = onB(1.25, s * 62, .012); const fr = { x: Y, y: V.cross(nB(s * 62), Y), z: nB(s * 62) }; b.box(p, [.55, .42, .03], K.PLATE, fr); b.rivetRect(V.add(p, V.mul(fr.z, .015)), fr.x, fr.y, .46, .33, fr.z, K.PLATE, .12, .018);
  }
  // ---- smokebox and door
  b.lathe(bax, [[[.93, yF], [.99, yF]], [[.99, yF], [.99, 4.66]], [[.99, 4.66], [.9, 4.74]], [[.9, 4.74], [.8, 4.74]]], 40, K.SMOKE);
  for (const y of [yF + .07, 4.58]) for (let d = -124; d <= 124; d += 8) { const a = d * PI / 180; b.rivet([Math.sin(a) * .99, y, BZ + Math.cos(a) * .99], nB(d), K.SMOKE, .022); }
  b.lathe(bax, [[[.8, 4.72], [.8, 4.77]], [[.8, 4.77], [.74, 4.8], [.5, 4.88], [.2, 4.93], [0, 4.94]]], 36, K.SMOKE);
  for (let i = 0; i < 14; i++) { const a = 2 * PI * (i + .5) / 14, c = [Math.sin(a), Math.cos(a)]; b.beam([c[0] * .68, 4.83, BZ + c[1] * .68], [c[0] * .86, 4.78, BZ + c[1] * .86], .07, .05, K.STEEL, Y); b.rivet([c[0] * .86, 4.80, BZ + c[1] * .86], Y, K.STEEL, .03); }
  for (const z of [-.28, .28]) b.beam([-.84, 4.86, BZ + z], [-.12, 4.95, BZ + z], .05, .07, K.STEEL);
  b.cyl([-.84, 4.84, BZ - .4], [-.84, 4.84, BZ + .4], .035, K.STEEL, 8);
  b.lathe(frame([0, 4.9, BZ], Y, Z), [[[.2, 0], [.2, .16]], [[.2, .16], [.245, .16]], [[.245, .16], [.245, .24]], [[.245, .24], [.19, .24]], [[.19, .24], [.185, .2]]], 20, K.STEEL);  // centre lamp
  b.lathe(frame([0, 4.9, BZ], Y, Z), [[[.188, .2], [.12, .225], [0, .235]]], 20, K.LAMP);
  b.pipe([[-.95, 4.45, BZ + .5], [-.72, 5.0, BZ + .78], [0, 5.02, BZ + 1.0], [.72, 5.0, BZ + .78], [.95, 4.45, BZ + .5]], .018, K.RAIL, 6, .2);

  // ---- chimney, headlamp, domes, fittings
  b.lathe(frame([0, 4.0, 3.3], Z), [[[.5, 0], [.48, .1], [.36, .2], [.31, .34]], [[.31, .34], [.335, .34]], [[.335, .34], [.335, .4]], [[.335, .4], [.3, .4]], [[.3, .4], [.29, .62], [.33, .95]], [[.33, .95], [.39, .95]], [[.39, .95], [.41, 1.03], [.39, 1.09]], [[.39, 1.09], [.3, 1.09]]], 24, K.SMOKE);
  b.lathe(frame([0, 4.0, 3.3], Z), [[[.3, 1.09], [.27, .7]], [[.27, .7], [0, .7]]], 24, K.DARK);
  for (let i = 0; i < 12; i++) { const a = 2 * PI * i / 12; b.rivet([Math.sin(a) * .43, 4.0 + Math.cos(a) * .43, 3.452], [Math.sin(a) * .6, Math.cos(a) * .6, .8], K.SMOKE, .022); }
  const hl = frame([0, 4.5, 3.78], Y, Z);                                                      // big headlamp on its bracket
  b.lathe(hl, [[[0, -.12], [.16, -.1], [.235, 0]], [[.235, 0], [.235, .36]], [[.235, .36], [.285, .36]], [[.285, .36], [.285, .46]], [[.285, .46], [.225, .46]], [[.225, .46], [.215, .39]]], 24, K.IRON);
  b.lathe(hl, [[[.218, .39], [.14, .425], [0, .44]]], 24, K.LAMP);
  b.lathe(hl, [[[.235, .1], [.25, .12], [.235, .14]]], 24, K.BRASS); b.cyl([0, 4.62, 4.0], [0, 4.62, 4.09], .07, K.IRON, 10); b.cyl([0, 4.62, 4.09], [0, 4.62, 4.11], .1, K.IRON, 10);
  for (const s of [-1, 1]) { b.beam([s * .17, 4.32, 3.5], [s * .17, 4.95, 3.5], .05, .04, K.FRAME); b.beam([s * .17, 4.36, 3.34], [s * .17, 4.36, 3.52], .05, .05, K.FRAME, Y); b.beam([s * .17, 4.6, 3.36], [s * .17, 4.88, 3.5], .04, .04, K.FRAME); }
  b.box([0, 4.65, 3.53], [.44, .5, .03], K.FRAME);
  const dome = (y, r, h, z0) => {
    b.lathe(frame([0, y, z0], Z), [[[r + .12, -.06], [r + .1, .03], [r + .015, .11], [r, .18]], [[r, .18], [r, h * .55], [r * .96, h * .72], [r * .8, h * .87], [r * .5, h * .97], [0, h]]], 28, K.IRON);
    b.lathe(frame([0, y, z0], Z), [[[r + .002, h * .5], [r + .02, h * .5 + .01], [r + .02, h * .5 + .05], [r + .002, h * .5 + .06]]], 28, K.STEEL); };
  dome(2.35, .4, .62, 3.3); b.cyl([0, 2.35, 3.9], [0, 2.35, 3.96], .2, K.STEEL, 16); b.beam([-.16, 2.35, 3.98], [.16, 2.35, 3.98], .04, .05, K.STEEL);
  dome(.85, .4, .74, 3.3);
  for (const s of [-1, 1]) for (const [dy, fy] of [[.2, 2.15], [-.2, .9]]) {                   // sand pipes from the dome to the rails
    b.box([s * .39, 2.35 + dy, 3.45], [.12, .1, .12], K.STEEL); const P = [[s * .42, 2.35 + dy, 3.42]]; for (const d of [35, 50, 65, 80, 92]) P.push(onB(2.35 + dy + (fy - 2.35 - dy) * (d - 25) / 80, s * d, .03)); P.push([s * .95, fy, 1.85]); b.pipe(P, .022, K.STEEL, 6, .06); }
  b.lathe(frame([0, -.55, 3.42], Z), [[[.17, 0], [.17, .2]], [[.17, .2], [.21, .2]], [[.21, .2], [.21, .25]], [[.21, .25], [0, .27]]], 16, K.BRASS);   // safety valves and whistle
  for (const s of [-1, 1]) { b.cyl([s * .09, -.55, 3.66], [s * .09, -.55, 3.86], .05, K.BRASS, 10); b.cyl([s * .09, -.55, 3.86], [s * .09, -.55, 3.9], .065, K.BRASS, 10); }
  b.cyl([.12, -1.35, 3.45], [.12, -1.35, 3.72], .03, K.BRASS, 8); b.lathe(frame([.12, -1.35, 3.72], Z), [[[.065, 0], [.075, .04], [.075, .28], [.05, .35], [0, .37]]], 12, K.BRASS); b.cyl([.12, -1.35, 4.08], [.12, -1.35, 4.15], .02, K.BRASS, 6);
  b.box([0, -2.1, 3.56], [.5, .42, .16], K.IRON); for (const s of [-1, 1]) { b.cyl([s * .3, -2.1, 3.56], [s * .42, -2.1, 3.52], .05, K.BRASS, 8); b.pipe([[s * .4, -2.1, 3.53], [s * .62, -2.1, 3.4], onB(-2.45, s * 45, .04), onB(-3.05, s * 45, .04)], .025, K.BRASS, 6, .08); }
  b.cyl([-.42, -1.35, 3.42], [-.42, -.95, 3.42], .12, K.IRON, 14); b.cyl([-.42, -.95, 3.42], [-.42, -.9, 3.42], .09, K.BRASS, 12); b.box([-.42, -1.15, 3.33], [.2, .3, .14], K.FRAME);   // turbo-generator
  b.pipe([[-.42, -.92, 3.46], [-.3, -.5, 3.5], [-.28, 1.6, 3.4], [-.28, 3.6, 3.5], [-.12, 4.35, 3.6]], .014, K.STEEL, 5, .1);                       // lamp conduit

  // ---- both sides: handrails, running boards, pipework, cylinders, motion brackets
  for (const s of [-1, 1]) {
    const rail = 62; b.pipe([onB(-3.1, s * rail, .1), onB(-1, s * rail, .1), onB(.6, s * rail, .1), [s * Math.sin(rail * PI / 180) * 1.06, 4.4, BZ + Math.cos(rail * PI / 180) * 1.06]], .02, K.RAIL, 6, .1);
    for (const y of [-2.6, -1.4, 0, 1.45, 3.0, 4.3]) { const r0 = y > yF ? .99 : rad(y), n = nB(s * rail), p = [n[0] * r0, y, BZ + n[2] * r0]; b.cyl(p, V.add(p, V.mul(n, .1)), .014, K.STEEL, 6, .014, 0); b.cyl(V.add(p, V.mul(n, .07)), V.add(p, V.mul(n, .13)), .03, K.STEEL, 8); }
    // running board with red-oxide valance
    const bz = 1.74; b.box([s * 1.14, .72, bz], [.6, 7.64, .035], K.PLATE); b.box([s * 1.43, .72, bz - .07], [.035, 7.66, .15], K.RED); b.rivets([s * 1.448, -3.0, bz - .07], [s * 1.448, 4.45, bz - .07], 38, [s, 0, 0], K.RED, .016);
    for (const y of [-2.5, -.8, 1, 2.8]) b.beam([s * .85, y, bz - .3], [s * 1.36, y, bz - .03], .05, .05, K.FRAME);
    // steps down to the pilot deck
    for (const x of [.9, 1.41]) b.beam([s * x, 4.5, bz - .02], [s * x, 5.28, 1.14], .035, .17, K.RED); for (let i = 1; i < 4; i++) b.box([s * 1.155, 4.5 + .195 * i, bz - .02 - .15 * i + .03], [.48, .17, .03], K.PLATE);
    // guard rail beside the boards
    const gx = s * 1.4; b.pipe([[gx, 2.75, bz], [gx, 2.6, bz + .5], [gx, -.1, bz + .5], [gx, -.1, bz]], .022, K.RAIL, 6, .1); for (const y of [1.7, .8]) b.cyl([gx, y, bz], [gx, y, bz + .5], .018, K.RAIL, 6);
    // long pipes, injector, feed clack
    b.pipe([onB(-3.1, s * 104, .06), onB(-.9, s * 104, .06), onB(.6, s * 104, .08), onB(2.55, s * 104, .08), onB(2.75, s * 80, .08), onB(2.75, s * 58, .04)], .035, K.IRON, 8, .1);
    { const p = onB(2.75, s * 56), n = nB(s * 56); b.cyl(p, V.add(p, V.mul(n, .14)), .08, K.BRASS, 10); b.cyl(p, V.add(p, V.mul(n, .03)), .13, K.STEEL, 12); }
    b.pipe([onB(-3.1, s * 92, .05), onB(-.5, s * 92, .05), onB(1.4, s * 92, .05), onB(3.2, s * 92, .06)], .018, K.BRASS, 6, .1);
    // air reservoir and pump below the board
    b.lathe(frame([s * 1.2, -.75, 1.5], Y, Z), [[[0, -.06], [.1, -.04], [.15, 0]], [[.15, 0], [.15, 1.5]], [[.15, 1.5], [.1, 1.54], [0, 1.56]]], 16, K.IRON); for (const y of [-.5, .5]) b.lathe(frame([s * 1.2, y, 1.5], Y, Z), [[[.152, 0], [.165, .005], [.165, .055], [.152, .06]]], 16, K.STEEL);
    b.pipe([[s * 1.2, .8, 1.5], [s * 1.2, 1.2, 1.5], [s * 1.28, 1.5, 1.42], [s * 1.28, 3.3, 1.42]], .025, K.STEEL, 6, .1);
    // steam pipe from smokebox to cylinder
    b.pipe([[s * .86, 3.95, 2.3], [s * 1.12, 3.95, 2.05], [s * 1.16, 3.95, 1.3]], .15, K.IRON, 14, .25); b.cyl([s * .84, 3.95, 2.33], [s * .93, 3.95, 2.25], .22, K.IRON, 14); b.cyl([s * 1.16, 3.95, 1.36], [s * 1.16, 3.95, 1.42], .21, K.IRON, 14);
    // cylinder and valve chest
    const cx = s * 1.12, cz = CYL[0]; const jacket = [[-.36, -.3], [-.2, -.4], [.12, -.4], [.33, -.25], [.36, 0], [.36, .4], [.28, .48], [-.36, .48]].map(p => [p[0] * s, p[1]]);
    b.extrude({ o: [cx, CYL[1], cz], x: X, y: Z, z: [0, -1, 0] }, jacket, 1.0, K.IRON, 0);
    for (const e of [-1, 1]) { const f = frame([cx, CYL[1] + e * .5, cz], [0, e, 0], Z); b.lathe(f, [[[.32, 0], [.32, .07]], [[.32, .07], [.22, .075]], [[.22, .075], [.2, .12], [.1, .14], [0, .14]]], 22, K.STEEL); for (let i = 0; i < 10; i++) { const a = 2 * PI * i / 10; b.rivet([cx + Math.sin(a) * .27, CYL[1] + e * .572, cz + Math.cos(a) * .27], [0, e, 0], K.STEEL, .022); }
      b.lathe(frame([cx + s * .03, CYL[1] + e * .5, cz + .34], [0, e, 0], Z), [[[.14, 0], [.14, .08]], [[.14, .08], [0, .1]]], 16, K.STEEL); }
    b.rivetRect([s * 1.481, CYL[1], cz + .2], Y, Z, .88, .3, X.map(v => v * s), K.IRON, .125, .018);
    b.cyl([cx, 4.2, cz - .4], [cx, 4.2, cz - .52], .03, K.BRASS, 6); b.cyl([cx, 3.7, cz - .4], [cx, 3.7, cz - .52], .03, K.BRASS, 6);
    // crosshead guides, motion bracket, valve gear
    for (const z of [.15, -.15]) b.box([cx, 2.72, cz + z], [.11, 1.46, .05], K.STEEL); b.extrude({ o: [s * 1.05, 2.0, 1.2], x: X, y: Z, z: [0, -1, 0] }, [[-.35, -.5], [.22, -.5], [.22, -.42], [.1, -.35], [.1, .1], [.25, .25], [.25, .5], [-.35, .5]].map(p => [p[0] * s, p[1]]), .07, K.FRAME);
    const lx = s * 1.3; b.extrude({ o: [lx, 1.62, 1.28], x: Y, y: Z, z: X }, [[-.05, -.34], [.04, -.34], [.0, -.12], [-.01, .1], [.05, .32], [-.05, .32], [-.1, .1], [-.1, -.12]], .06, K.STEEL);   // expansion link
    b.cyl([lx - .06, 1.57, 1.28], [lx + .06, 1.57, 1.28], .06, K.STEEL, 10); b.beam([lx, 1.62, 1.22], [lx, 3.2, 1.24], .035, .06, K.STEEL); b.cyl([cx + s * .03, 2.95, 1.24], [cx + s * .03, 3.5, 1.24], .028, K.STEEL, 8);
    b.beam([s * 1.3, 2.0, 1.62], [s * 1.3, 1.5, 1.62], .05, .05, K.FRAME); b.pipe([[s * 1.3, 1.25, 1.62], [s * 1.3, -1, 1.64], [s * 1.2, -3.1, 1.64]], .02, K.STEEL, 5, .1);    // reach rod
    // brake hangers, springs between the drivers
    for (const y of [1.0, -.8, -2.62]) { b.beam([s * .74, y, 1.35], [s * .74, y - .02, .55], .05, .07, K.FRAME, Y); b.box([s * .74, y + .03, .78], [.12, .09, .34], K.FRAME); }
    // frames
    b.den = .6; b.box([s * .56, -.4, 1.06], [.07, 11.5, .42], K.FRAME); b.den = 1;
    // pilot deck, front struts, marker lamps
    b.beam([s * .72, 5.35, 1.2], [s * .62, 4.62, 2.0], .05, .05, K.STEEL);
    b.cyl([s * .98, 5.45, 1.18], [s * .98, 5.45, 1.3], .035, K.STEEL, 8); const ml = frame([s * .98, 5.4, 1.42], Y, Z); b.lathe(ml, [[[0, -.06], [.1, -.03], [.125, .03]], [[.125, .03], [.125, .16]], [[.125, .16], [.15, .16]], [[.15, .16], [.15, .21]], [[.15, .21], [.115, .21]]], 16, K.IRON); b.lathe(ml, [[[.118, .185], [.07, .2], [0, .21]]], 16, K.LAMP);
  }
  // ---- pilot: deck, beam, cow-catcher, coupler
  b.box([0, 4.98, 1.12], [2.5, 1.2, .05], K.PLATE); b.box([0, 5.6, 1.0], [2.64, .14, .34], K.RED); b.rivetRect([0, 5.671, 1.0], X, Z, 2.5, .24, Y, K.RED, .18, .02);
  b.box([0, 4.75, .85], [1.0, 1.4, .3], K.FRAME); b.box([0, 4.1, 1.45], [1.1, 1.1, .7], K.FRAME);
  const tip = x => 6.5 - Math.abs(x) * .46, top = x => 5.82 - Math.abs(x) * .1;
  for (let i = -7; i <= 7; i++) { const x = i * .168, a = [x * .94, top(x), 1.08], m = [x * .98, top(x) + (tip(x) - top(x)) * .4, .58], c = [x * 1.04, tip(x), .16]; b.beam(a, m, .085, .05, K.RED, [0, .6, .8]); b.beam(m, c, .085, .05, K.RED, [0, .6, .8]); }
  for (const s of [-1, 1]) { b.beam([0, 6.5, .16], [s * 1.28, tip(1.28), .16], .09, .12, K.RED); b.beam([0, top(0), 1.1], [s * 1.18, top(1.18), 1.1], .1, .1, K.RED); b.beam([0, 6.1, .56], [s * 1.2, 5.92, .56], .06, .04, K.FRAME); b.beam([s * 1.2, 5.66, .86], [s * 1.26, 5.9, .2], .05, .12, K.RED); b.beam([s * .6, 5.6, .9], [s * .6, 6.1, .22], .07, .07, K.FRAME); }
  b.box([0, 5.9, 1.16], [.2, .5, .16], K.STEEL); b.extrude({ o: [0, 6.14, 1.16], x: X, y: Y, z: Z }, [[-.14, -.1], [.12, -.1], [.16, .02], [.15, .2], [.07, .22], [.06, .08], [-.05, .08], [-.06, .2], [-.15, .2], [-.18, .04]], .24, K.STEEL); b.cyl([.1, 6.26, 1.02], [.1, 6.26, 1.32], .03, K.STEEL, 8);
  b.pipe([[-.35, 5.66, 1.0], [-.35, 5.86, .98], [-.38, 5.92, .72], [-.38, 5.8, .6]], .03, K.DARK, 6, .12);

  // ---- firebox, ash pan, cross members
  b.box([0, -2.35, 1.62], [1.02, 1.5, .9], K.FRAME); b.box([0, -2.35, .95], [.94, 1.3, .5], K.FRAME); for (const y of [.9, -.8, 2.9]) b.box([0, y, 1.1], [1.1, .3, .25], K.FRAME);

  // ---- cab
  const y0 = -5.25, y1 = -3.1, zb = 1.42, ze = 3.36, wx = 1.4, zw0 = 2.36, zw1 = 3.14, wins = [[-4.98, -4.28], [-4.1, -3.4]], cz = (zb + ze) / 2;
  for (const s of [-1, 1]) {
    const w = (a, c, d, e) => b.box([s * wx, (a + c) / 2, (d + e) / 2], [.06, c - a, e - d], K.IRON);
    w(y0, y1, zb, zw0); w(y0, y1, zw1, ze); w(y0, wins[0][0], zw0, zw1); w(wins[0][1], wins[1][0], zw0, zw1); w(wins[1][1], y1, zw0, zw1);
    for (const [a, c] of wins) {
      const m = (a + c) / 2, W = c - a, H = zw1 - zw0, zc = (zw0 + zw1) / 2; for (const e of [-1, 1]) { b.box([s * 1.437, m, zc + e * H / 2], [.035, W + .1, .055], K.STEEL); b.box([s * 1.437, m + e * W / 2, zc], [.035, .055, H], K.STEEL); } b.box([s * 1.385, m, zc], [.02, W, H], K.GLASS); b.box([s * 1.4, m, zc], [.02, .03, H], K.STEEL); }
    b.beam([s * 1.5, -5.1, zw1 + .12], [s * 1.5, -3.3, zw1 + .12], .16, .02, K.IRON);              // rain strip
    b.box([s * 1.44, -4.2, 1.93], [.03, 1.15, .62], K.PLATE); b.rivetRect([s * 1.455, -4.2, 1.93], Y, Z, 1.05, .52, [s, 0, 0], K.PLATE, .13, .02);   // armour patch
    b.box([s * 1.44, (y0 + y1) / 2, zb + .05], [.035, y1 - y0 + .06, .14], K.RED); b.rivets([s * 1.458, y0 + .06, zb + .05], [s * 1.458, y1 - .06, zb + .05], 15, [s, 0, 0], K.RED, .018);
    b.rivets([s * 1.43, y0 + .05, zb + .25], [s * 1.43, y0 + .05, ze - .05], 13, [s, 0, 0], K.IRON, .018); b.rivets([s * 1.43, y1 - .05, zb + .25], [s * 1.43, y1 - .05, ze - .05], 13, [s, 0, 0], K.IRON, .018); b.rivets([s * 1.43, y0 + .15, ze - .06], [s * 1.43, y1 - .15, ze - .06], 14, [s, 0, 0], K.IRON, .018);
    b.pipe([[s * 1.43, y0 - .02, 1.6], [s * 1.52, y0 - .02, 1.62], [s * 1.52, y0 - .02, 2.9], [s * 1.43, y0 - .02, 2.92]], .018, K.RAIL, 6, .06); b.pipe([[s * 1.43, y1 + .05, 1.85], [s * 1.5, y1 + .05, 1.87], [s * 1.5, y1 + .05, 3.0], [s * 1.43, y1 + .05, 3.02]], .018, K.RAIL, 6, .06);
    for (const y of [-5.18, -4.72]) b.beam([s * 1.34, y, 1.4], [s * 1.34, y, .45], .04, .06, K.FRAME, Y); for (const z of [.48, .78, 1.08]) b.box([s * 1.34, -4.95, z], [.22, .48, .035], K.STEEL);   // ladder
    b.box([s * 1.0, -3.65, 1.12], [.5, .7, .46], K.IRON); b.rivetRect([s * 1.251, -3.65, 1.12], Y, Z, .6, .36, [s, 0, 0], K.IRON, .15, .016); b.pipe([[s * 1.15, -3.3, 1.0], [s * 1.15, -2.9, .95], [s * 1.0, -2.6, 1.3]], .03, K.STEEL, 6, .1);
    // front spectacle plate beside the boiler
    b.box([s * 1.2, y1, 2.0], [.4, .05, 1.16], K.IRON); b.box([s * 1.17, y1, 3.26], [.46, .05, .22], K.IRON); b.box([s * 1.35, y1, 2.86], [.1, .05, .6], K.IRON); b.box([s * 1.14, y1, 2.86], [.36, .02, .58], K.GLASS);
    // coal bunker
    b.box([s * 1.28, -5.74, 2.0], [.05, .94, 1.3], K.IRON); b.box([s * 1.28, -5.74, 2.66], [.09, 1.0, .06], K.STEEL); b.rivetRect([s * 1.306, -5.74, 2.0], Y, Z, .84, 1.16, [s, 0, 0], K.IRON, .16, .018); b.cyl([s * .85, -6.36, 1.0], [s * .85, -6.2, 1.0], .1, K.STEEL, 12); b.cyl([s * .85, -6.42, 1.0], [s * .85, -6.36, 1.0], .19, K.STEEL, 18);
  }
  const arc = (r0, cx0, n = 14) => { const rise = .52, half = 1.56 + cx0, r = (half * half + rise * rise) / (2 * rise), a = Math.asin(half / r); return Array.from({ length: n + 1 }, (_, i) => { const t = a - 2 * a * i / n; return [Math.sin(t) * (r + r0), Math.cos(t) * (r + r0) - r + rise]; }); };
  const roof = [...arc(.05, 0), ...arc(0, 0).reverse()]; b.extrude({ o: [0, -4.22, 3.34], x: X, y: Z, z: [0, -1, 0] }, roof, 2.9, K.SMOKE, 30);
  for (const y of [-5.6, -4.7, -3.8, -2.84]) b.extrude({ o: [0, y, 3.345], x: X, y: Z, z: [0, -1, 0] }, [...arc(.075, 0), ...arc(.0, 0).reverse()], .06, K.STEEL, 30);
  for (const y of [-5.5, -4.6, -3.7]) arc(.052, 0, 22).slice(1, -1).forEach(p => b.rivet([p[0], y, 3.34 + p[1]], V.norm([p[0] / 2.6, 0, 1]), K.SMOKE, .018));
  b.box([0, -4.25, 3.96], [1.0, .95, .07], K.PLATE); b.box([0, -4.25, 4.0], [.86, .8, .05], K.RED); b.rivetRect([0, -4.25, 4.025], X, Y, .78, .7, Z, K.RED, .16, .018); b.beam([-.2, -4.0, 4.05], [.2, -4.0, 4.05], .04, .04, K.STEEL);
  const gable = [...arc(.0, -.15), [-1.41, -.02], [1.41, -.02]]; b.extrude({ o: [0, y0, 3.34], x: X, y: Z, z: [0, -1, 0] }, gable, .05, K.IRON); b.extrude({ o: [0, y1, 3.34], x: X, y: Z, z: [0, -1, 0] }, gable, .05, K.IRON);
  b.box([0, -4.17, 1.38], [2.8, 2.2, .08], K.FRAME); for (const s of [-1, 1]) b.box([s * .95, y0, 2.4], [.9, .05, 1.95], K.IRON); b.box([0, -3.2, 2.35], [1.9, .12, 1.9], K.DARK);
  // bunker back, floor, coal, rear beam
  b.box([0, -6.2, 2.05], [2.6, .05, 1.4], K.IRON); b.rivetRect([0, -6.226, 2.05], X, Z, 2.4, 1.2, [0, -1, 0], K.IRON, .2, .02); b.box([0, -5.74, 1.36], [2.6, .95, .08], K.FRAME); b.box([0, -6.22, 1.02], [2.62, .16, .42], K.RED); b.rivetRect([0, -6.301, 1.02], X, Z, 2.4, .3, [0, -1, 0], K.RED, .2, .02); b.box([0, -6.42, 1.0], [.2, .42, .16], K.STEEL); b.box([0, -5.74, 2.3], [2.5, .9, .3], K.COAL);
  b.den = .8; for (let i = 0; i < 46; i++) { const x = rnd(-1.15, 1.15), y = rnd(-6.1, -5.38), r = rnd(.09, .19), z = 2.46 + .28 * (1 - Math.abs(x) / 1.3) * rnd(.4, 1); const f = frame([x, y, z], [rnd(-1, 1), rnd(-1, 1), rnd(.2, 1)]); b.lathe(f, [[[0, -r * .8], [r * rnd(.6, .9), -r * .35]], [[r * .9, -r * .35], [r * rnd(.8, 1), r * .3]], [[r * .95, r * .3], [0, r * rnd(.6, .9)]]], 5, K.COAL); } b.den = 1;

  // ---- wheels: one master wheel, every other one re-uses its texture space
  const wheel = (r, spokes, crank, seg) => {
    const p = new Part('w'), f = frame([0, 0, 0], X, Z);          // outer face towards +X
    p.lathe(f, [[[r - .1, -.07], [r, -.07]], [[r + .035, -.075], [r + .035, -.045]], [[r + .035, -.045], [r, -.045]], [[r, -.045], [r - .008, .07]], [[r - .008, .07], [r - .075, .075]]], seg, K.STEEL); p.lathe(f, [[[r - .075, .075], [r - .1, .055]], [[r - .1, .055], [r - .11, -.07]]], seg, K.IRON); p.lathe(f, [[[r - .1, -.076], [r + .035, -.076]]], seg, K.FRAME);
    p.lathe(f, [[[r - .1, .045], [r - .16, .04]], [[r - .16, .04], [r - .16, -.05]], [[r - .16, -.05], [r - .1, -.05]]], seg, K.IRON);
    p.lathe(f, [[[.15 * r / R, -.09], [.15 * r / R, .09]], [[.15 * r / R, .09], [.1 * r / R, .1], [0, .1]], [[0, -.09], [.15 * r / R, -.09]]], 16, K.IRON);
    for (let i = 0; i < spokes; i++) { const a = 2 * PI * (i + .5) / spokes, c = Math.cos(a), s = Math.sin(a); p.beam([0, c * .12 * r / R, s * .12 * r / R], [0, c * (r - .14), s * (r - .14)], .075, .055 * (spokes > 10 ? 1 : 1.2), K.IRON, [0, -s, c]); }
    if (crank) { p.lathe(frame([0, CR, 0], X, Z), [[[.12, -.02], [.12, .12]], [[.12, .12], [0, .12]]], 14, K.IRON); p.beam([.07, 0, 0], [.07, CR, 0], .1, .2, K.IRON);
      const cw = [...circ(12, r - .12, PI - .95, PI + .95), ...circ(5, r * .52, PI + .6, PI - .6)]; p.extrude({ o: [.0, 0, 0], x: Y, y: Z, z: X }, cw, .12, K.RED, 30); }
    return p; };
  const big = wheel(R, 14, true, 36), small = wheel(.42, 9, false, 24); parts.push(big, small); big.master = small.master = true;
  const turn = (p, a) => [p[0], p[1] * Math.cos(a) - p[2] * Math.sin(a), p[1] * Math.sin(a) + p[2] * Math.cos(a)];
  const axle = (name, y, r, src, gx) => { const w = mk(name, [0, y, r]); for (const [s, ph] of [[1, PHASE.R], [-1, PHASE.L]]) w.copy(src, p => { const q = turn(p, ph); return [s * (q[0] + gx), q[1] + y, q[2] + r]; }, s < 0); w.den = .5; w.cyl([-.7, y, r], [.7, y, r], .08, K.FRAME, 10, .08, 0); w.den = 1; };
  AX.forEach((y, i) => axle('Wheel_' + i, y, R, big, .74)); axle('SmallWheel_0', 4.98, .42, small, .74); axle('SmallWheel_1', -4.15, .42, small, .74);
  for (const y of [4.98, -4.15]) for (const s of [-1, 1]) { b.box([s * .9, y, .5], [.1, .3, .3], K.FRAME); b.beam([s * .9, y - .42, .72], [s * .9, y + .42, .72], .08, .12, K.FRAME); for (const e of [-1, 1]) b.beam([s * .9, y + e * .4, .7], [s * .9, y + e * .12, .42], .07, .06, K.FRAME); }

  // ---- rods (separate objects the game moves)
  for (const [n, s] of [['L', -1], ['R', 1]]) {
    const ph = PHASE[n], py = CR * Math.cos(ph), pz = CR * Math.sin(ph), x = s * .93, pin = [x, AX[1] + py, R + pz];
    const eye = (p, c, r, w, k) => { p.lathe(frame([c[0] - w / 2, c[1], c[2]], X, Z), [[[r, 0], [r, w]], [[r, w], [0, w]], [[0, 0], [r, 0]]], 16, k); };
    const sr = mk('SideRod_' + n, pin); for (const y of AX) { const c = [x, y + py, R + pz]; eye(sr, c, .13, .07, K.STEEL); sr.cyl([c[0], c[1], c[2]], [c[0] + s * .055, c[1], c[2]], .06, K.BRASS, 10); }
    for (let i = 0; i < 2; i++) { const a = [x, AX[i] + py - .1, R + pz], c = [x, AX[i + 1] + py + .1, R + pz]; sr.beam(a, c, .03, .12, K.STEEL); for (const e of [-1, 1]) sr.beam(V.add(a, [0, 0, e * .05]), V.add(c, [0, 0, e * .05]), .05, .028, K.STEEL); }
    const h = CYL[0] - (R + pz), reach = Math.sqrt(ROD * ROD - h * h), mx = s * 1.05, p0 = [mx, AX[1] + py, R + pz], p1 = [mx, AX[1] + py + reach, CYL[0]];
    const mr = mk('MainRod_' + n, p0); eye(mr, p0, .16, .08, K.STEEL); mr.cyl(p0, [p0[0] + s * .07, p0[1], p0[2]], .075, K.BRASS, 12); eye(mr, p1, .085, .07, K.STEEL); mr.beam(p0, p1, .028, .13, K.STEEL); { const d = V.norm(V.sub(p1, p0)), u = [0, -d[2], d[1]]; for (const e of [-1, 1]) mr.beam(V.add(V.add(p0, V.mul(d, .12)), V.mul(u, e * .055)), V.add(V.add(p1, V.mul(d, -.07)), V.mul(u, e * .05)), .055, .03, K.STEEL, u); }
    const ch = mk('Crosshead_' + n, [s * 1.12, p1[1], CYL[0]]), q = [s * 1.12, p1[1], CYL[0]]; ch.box(q, [.15, .3, .24], K.STEEL); ch.cyl([q[0] - .0, q[1], q[2]], [q[0] + s * .11, q[1], q[2]], .05, K.STEEL, 10); ch.cyl(q, [q[0], q[1] + 1.25, q[2]], .038, K.STEEL, 10); ch.beam([q[0] + s * .12, q[1] + .02, q[2] - .28], [q[0] + s * .12, q[1] + .02, q[2] + .42], .035, .06, K.STEEL, Y); ch.beam([q[0] + s * .1, q[1], q[2] - .08], [q[0] + s * .1, q[1], q[2] - .26], .03, .08, K.STEEL, Y);
  }
  return { parts, empties: [['Headlight', [0, 4.98, 3.78]], ['Chimney', [0, 4.0, 4.42]]] };
}
