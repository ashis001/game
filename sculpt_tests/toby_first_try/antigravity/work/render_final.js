// render_final.js: renders individual full-quality Cycles shots (front, three_quarter, side, back) into params.out
const info = JSON.parse(fs.read(params.parts + '/parts.json'));
const stand = D.objects.get('Stand');
const shots = [
  ['front.png',         0],
  ['three_quarter.png', 32],
  ['side.png',          90],
  ['back.png',          180],
];
for (const [name, deg] of shots) {
  stand.animation_data_clear();
  stand.rotation_euler = [0, 0, deg * Math.PI / 180];
  C.view_layer.update();
  await ba.render.frame({
    path: `${params.out}/${name}`,
    camera: 'Cam',
    width: 800,
    height: 1000,
    preset: 'scene',
  });
}
return shots.map(s => s[0]);
