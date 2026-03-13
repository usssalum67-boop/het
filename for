<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Market Manager 3D - First Person</title>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body { overflow: hidden; font-family: 'Segoe UI', sans-serif; background: #000; }
#three-canvas { position: fixed; top: 0; left: 0; width: 100%; height: 100%; z-index: 0; }
#hud { position: fixed; top: 0; left: 0; width: 100%; height: 100%; pointer-events: none; z-index: 10; }
#hud > * { pointer-events: auto; }
.top-bar { display: flex; justify-content: center; gap: 30px; padding: 10px 20px; background: linear-gradient(180deg, rgba(0,0,0,0.9) 0%, rgba(0,0,0,0.5) 80%, transparent 100%); }
.stat { text-align: center; color: #fff; }
.stat-label { font-size: 0.65rem; text-transform: uppercase; letter-spacing: 2px; color: #aaa; }
.stat-val { font-size: 1.4rem; font-weight: bold; }
.stat-val.money { color: #2ecc71; }
.stat-val.day { color: #f39c12; }
.stat-val.queue { color: #3498db; }
.stat-val.carrying { color: #e67e22; }
.phase-banner { text-align: center; padding: 6px 20px; border-radius: 20px; font-weight: bold; text-transform: uppercase; letter-spacing: 2px; font-size: 0.8rem; position: absolute; top: 60px; left: 50%; transform: translateX(-50%); backdrop-filter: blur(10px); border: 1px solid rgba(255,255,255,0.15); white-space: nowrap; }
.phase-unpack { background: rgba(155,89,182,0.3); color: #c39bd3; }
.phase-store { background: rgba(39,174,96,0.3); color: #82e0aa; }
.phase-order { background: rgba(52,152,219,0.3); color: #85c1e9; }
.panel { background: rgba(10, 10, 20, 0.88); border: 1px solid rgba(255,255,255,0.1); border-radius: 12px; padding: 14px; backdrop-filter: blur(12px); color: #eee; }
#order-panel { position: absolute; right: 15px; top: 100px; width: 250px; }
#order-panel h3 { margin-bottom: 8px; color: #2ecc71; font-size: 0.85rem; text-transform: uppercase; letter-spacing: 1px; }
.customer-box { padding: 10px; border-radius: 8px; margin-bottom: 8px; background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.08); }
.customer-box.difficult { border: 2px solid #8e44ad; background: rgba(142,68,173,0.15); }
.cust-label { font-weight: bold; font-size: 0.85rem; margin-bottom: 6px; }
.cust-label.karen { color: #bb6bd9; }
.order-item { display: flex; justify-content: space-between; padding: 3px 0; border-bottom: 1px dashed rgba(255,255,255,0.1); font-size: 0.8rem; }
.order-item:last-child { border-bottom: none; }
.order-item.collected { color: #2ecc71; }
.order-item.missing { color: #aaa; }
#basket-panel { position: absolute; bottom: 15px; left: 50%; transform: translateX(-50%); width: 350px; text-align: center; }
#basket-panel h3 { margin-bottom: 6px; color: #e67e22; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1px; }
#basket-items { display: flex; flex-wrap: wrap; gap: 4px; justify-content: center; min-height: 30px; }
.basket-tag { background: rgba(255,255,255,0.1); padding: 3px 8px; border-radius: 4px; font-size: 0.75rem; }
#catalog-panel { position: absolute; right: 15px; top: 100px; width: 260px; max-height: 80vh; overflow-y: auto; }
#catalog-panel h3 { margin-bottom: 8px; color: #3498db; font-size: 0.85rem; text-transform: uppercase; letter-spacing: 1px; }
.cat-section { margin-bottom: 10px; }
.cat-section-title { font-size: 0.7rem; color: #f39c12; text-transform: uppercase; letter-spacing: 1px; margin-bottom: 4px; padding-bottom: 2px; border-bottom: 1px solid rgba(255,255,255,0.1); }
.cat-item { display: flex; justify-content: space-between; align-items: center; padding: 6px; margin-bottom: 4px; border-radius: 6px; background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.06); }
.cat-item:hover { background: rgba(255,255,255,0.08); }
.cat-name { font-size: 0.8rem; font-weight: 600; }
.cat-detail { font-size: 0.65rem; color: #888; }
.cat-dot { width: 10px; height: 10px; border-radius: 50%; margin-right: 6px; display: inline-block; }
.cat-btns { display: flex; gap: 4px; align-items: center; }
.cat-btns button { background: linear-gradient(135deg, #3498db, #2980b9); border: none; color: #fff; padding: 3px 8px; border-radius: 4px; cursor: pointer; font-size: 0.7rem; font-weight: bold; }
.cat-btns button:hover { background: linear-gradient(135deg, #5dade2, #3498db); }
.cat-qty { font-size: 0.8rem; min-width: 20px; text-align: center; }
#truck-panel { position: absolute; left: 15px; top: 100px; width: 230px; max-height: 70vh; overflow-y: auto; }
#truck-panel h3 { margin-bottom: 8px; color: #9b59b6; font-size: 0.85rem; text-transform: uppercase; letter-spacing: 1px; }
.truck-item { display: flex; justify-content: space-between; align-items: center; padding: 6px; margin-bottom: 4px; border-radius: 6px; background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.06); font-size:0.8rem; }
#inv-panel { position: absolute; left: 15px; bottom: 15px; width: 260px; max-height: 200px; }
#inv-panel h3 { margin-bottom: 6px; color: #e67e22; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1px; display: flex; justify-content: space-between; }
.toss-btn { background: #f39c12; border: none; padding: 2px 8px; border-radius: 4px; cursor: pointer; font-weight: bold; font-size: 0.65rem; color: #000; }
#inv-list { max-height: 140px; overflow-y: auto; }
.inv-row { display: flex; justify-content: space-between; padding: 3px 0; border-bottom: 1px dashed rgba(255,255,255,0.08); font-size: 0.75rem; }
.spoiled { color: #e74c3c; font-weight: bold; animation: blink 1s infinite; }
@keyframes blink { 50% { opacity: 0.3; } }
#log-panel { position: absolute; right: 15px; bottom: 15px; width: 300px; max-height: 180px; }
#log-panel h3 { margin-bottom: 6px; color: #1abc9c; font-size: 0.8rem; text-transform: uppercase; letter-spacing: 1px; }
#log { max-height: 130px; overflow-y: auto; font-family: 'Courier New', monospace; font-size: 0.7rem; line-height: 1.4; }
.main-action { position: absolute; bottom: 30px; left: 50%; transform: translateX(-50%); display: flex; gap: 10px; }
.main-btn { padding: 12px 30px; border: none; border-radius: 25px; color: #fff; font-size: 0.9rem; font-weight: bold; cursor: pointer; letter-spacing: 1px; text-transform: uppercase; transition: 0.3s; box-shadow: 0 4px 20px rgba(0,0,0,0.4); }
.main-btn:hover { transform: scale(1.05); }
.hidden { display: none !important; }
::-webkit-scrollbar { width: 4px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.2); border-radius: 2px; }
#controls-hint { position: absolute; bottom: 80px; left: 50%; transform: translateX(-50%); background: rgba(0,0,0,0.7); color: #aaa; padding: 6px 16px; border-radius: 20px; font-size: 0.7rem; text-align: center; pointer-events: none; backdrop-filter: blur(5px); border: 1px solid rgba(255,255,255,0.1); }
#interact-prompt { position: absolute; top: 45%; left: 50%; transform: translate(-50%, -50%); background: rgba(0,0,0,0.8); color: #f1c40f; padding: 8px 18px; border-radius: 8px; font-size: 0.85rem; font-weight: bold; pointer-events: none; border: 1px solid rgba(241,196,15,0.3); display: none; }
#bankrupt-overlay { position: fixed; top:0; left:0; width:100%; height:100%; background: rgba(0,0,0,0.92); display: flex; flex-direction: column; align-items: center; justify-content: center; z-index: 999; }
#bankrupt-overlay h1 { color: #e74c3c; font-size: 3rem; margin-bottom: 10px; }
#bankrupt-overlay p { color: #aaa; margin-bottom: 20px; }
#bankrupt-overlay button { padding: 12px 30px; background: #e74c3c; border: none; color: white; font-size: 1rem; border-radius: 8px; cursor: pointer; }
#crosshair { position: fixed; top: 50%; left: 50%; width: 20px; height: 20px; transform: translate(-50%, -50%); pointer-events: none; z-index: 15; }
#crosshair::before, #crosshair::after { content: ''; position: absolute; background: rgba(255,255,255,0.7); }
#crosshair::before { width: 2px; height: 20px; left: 9px; top: 0; }
#crosshair::after { width: 20px; height: 2px; top: 9px; left: 0; }
#click-to-play { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0,0,0,0.85); display: flex; flex-direction: column; align-items: center; justify-content: center; z-index: 1000; cursor: pointer; }
#click-to-play h1 { color: #2ecc71; font-size: 2.5rem; margin-bottom: 15px; }
#click-to-play p { color: #aaa; font-size: 1.1rem; margin-bottom: 8px; }
#click-to-play .controls-info { color: #888; font-size: 0.85rem; margin-top: 20px; text-align: center; line-height: 1.8; }
#carry-indicator { position: fixed; bottom: 120px; left: 50%; transform: translateX(-50%); background: rgba(147, 81, 22, 0.9); color: #fff; padding: 8px 20px; border-radius: 8px; font-size: 0.85rem; font-weight: bold; pointer-events: none; border: 2px solid #d4a056; display: none; z-index: 15; }
</style>
</head>
<body>
<canvas id="three-canvas"></canvas>
<div id="crosshair"></div>
<div id="carry-indicator"></div>
<div id="click-to-play">
<h1>Market Manager 3D</h1>
<p>Click to start playing</p>
<div class="controls-info">
WASD - Move<br>
Mouse - Look around<br>
E - Pick up / Put down boxes<br>
E - Unpack box (at shelf/fridge area)<br>
E - Pick up items from shelves (during store hours)<br>
ESC - Release mouse
</div>
</div>
<div id="hud">
<div class="top-bar">
<div class="stat"><div class="stat-label">Day</div><div class="stat-val day" id="day-display">1</div></div>
<div class="stat"><div class="stat-label">Cash</div><div class="stat-val money" id="money-display">$50</div></div>
<div class="stat"><div class="stat-label">Queue</div><div class="stat-val queue" id="cust-count-display">0/5</div></div>
<div class="stat"><div class="stat-label">Basket</div><div class="stat-val carrying" id="basket-count">0</div></div>
</div>
<div class="phase-banner phase-unpack" id="phase-banner">Day 1: Unpack Delivery</div>
<div id="order-panel" class="panel hidden">
<h3>Current Order</h3>
<div class="customer-box" id="customer-box">
<div class="cust-label" id="cust-type-label">Customer #1</div>
<div id="order-display"></div>
</div>
<div style="display:flex; gap:6px; margin-top:8px;">
<button class="main-btn" style="flex:1;padding:8px;font-size:0.75rem;background:linear-gradient(135deg,#27ae60,#229954);" onclick="fulfillOrder()">Deliver</button>
<button class="main-btn" style="flex:1;padding:8px;font-size:0.75rem;background:linear-gradient(135deg,#e74c3c,#c0392b);" onclick="skipCustomer()">Reject</button>
</div>
</div>
<div id="catalog-panel" class="panel hidden">
<h3>Supplier Catalog</h3>
<div id="catalog-items"></div>
<div style="margin-top:10px; border-top:1px solid rgba(255,255,255,0.1); padding-top:8px;">
<div style="display:flex;justify-content:space-between;font-size:0.8rem;margin-bottom:6px;">
<span>Order Total:</span><span id="order-total" style="color:#2ecc71;font-weight:bold;">$0</span>
</div>
<div style="color:#3399ff;font-size:0.75rem;text-align:center;padding:6px;">Walk to the BLUE square to place order &amp; sleep</div>
</div>
</div>
<div id="truck-panel" class="panel hidden">
<h3>Delivery Truck</h3>
<div id="truck-items"></div>
</div>
<div id="basket-panel" class="panel hidden">
<h3>Shopping Basket</h3>
<div id="basket-items"></div>
</div>
<div id="inv-panel" class="panel">
<h3>Store Stock <button class="toss-btn" onclick="cleanInventory()">Toss Spoiled</button></h3>
<div id="inv-list"></div>
</div>
<div id="log-panel" class="panel">
<h3>Activity Log</h3>
<div id="log"></div>
</div>
<div id="controls-hint">WASD to move | Mouse to look | E to interact</div>
<div id="interact-prompt"></div>
</div>
<div id="bankrupt-overlay" class="hidden">
<h1>BANKRUPT!</h1>
<p>Your store has been seized by creditors.</p>
<button onclick="location.reload()">Try Again</button>
</div>
<script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
<script>
// === RENDERER ===
var canvas = document.getElementById('three-canvas');
var renderer = new THREE.WebGLRenderer({ canvas: canvas, antialias: true });
renderer.setSize(window.innerWidth, window.innerHeight);
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.0;
var scene = new THREE.Scene();
scene.background = new THREE.Color(0x87ceeb);
scene.fog = new THREE.Fog(0x87ceeb, 30, 120);
var camera = new THREE.PerspectiveCamera(75, window.innerWidth / window.innerHeight, 0.1, 200);
camera.position.set(0, 1.7, 3);
// === FIRST PERSON CONTROLS ===
var yaw = 0;
var pitch = 0;
var isPointerLocked = false;
document.getElementById('click-to-play').addEventListener('click', function() {
    canvas.requestPointerLock();
});
document.addEventListener('pointerlockchange', function() {
    isPointerLocked = document.pointerLockElement === canvas;
    document.getElementById('click-to-play').style.display = isPointerLocked ? 'none' : 'flex';
    document.getElementById('crosshair').style.display = isPointerLocked ? 'block' : 'none';
});
document.addEventListener('mousemove', function(e) {
    if (!isPointerLocked) return;
    var sensitivity = 0.002;
    yaw -= e.movementX * sensitivity;
    pitch -= e.movementY * sensitivity;
    pitch = Math.max(-Math.PI / 2.2, Math.min(Math.PI / 2.2, pitch));
});
// === LIGHTS ===
scene.add(new THREE.AmbientLight(0x404060, 0.5));
var mainLight = new THREE.DirectionalLight(0xffeedd, 0.7);
mainLight.position.set(5, 15, 10);
mainLight.castShadow = true;
mainLight.shadow.mapSize.set(2048, 2048);
mainLight.shadow.camera.near = 0.5;
mainLight.shadow.camera.far = 50;
mainLight.shadow.camera.left = -25;
mainLight.shadow.camera.right = 25;
mainLight.shadow.camera.top = 25;
mainLight.shadow.camera.bottom = -25;
scene.add(mainLight);
var lightPositions = [[-5,8,-2],[5,8,-2],[0,8,4]];
for (var li = 0; li < lightPositions.length; li++) {
    var lp = lightPositions[li];
    var pl = new THREE.PointLight(0xffaa44, 1.0, 25);
    pl.position.set(lp[0], lp[1], lp[2]);
    pl.castShadow = true;
    scene.add(pl);
}
var fridgeGlow = new THREE.PointLight(0x66ccff, 0.6, 8);
fridgeGlow.position.set(10, 3, -6);
scene.add(fridgeGlow);
// Sun light
var sunLight = new THREE.DirectionalLight(0xfff5e0, 1.2);
sunLight.position.set(20, 40, 10);
sunLight.castShadow = true;
sunLight.shadow.mapSize.set(2048, 2048);
sunLight.shadow.camera.near = 0.5;
sunLight.shadow.camera.far = 200;
sunLight.shadow.camera.left = -60;
sunLight.shadow.camera.right = 60;
sunLight.shadow.camera.top = 60;
sunLight.shadow.camera.bottom = -60;
scene.add(sunLight);
var skyAmbient = new THREE.HemisphereLight(0x87ceeb, 0x4a7c59, 0.6);
scene.add(skyAmbient);
function createLamp(x, z) {
    var g = new THREE.Group();
    var wire = new THREE.Mesh(new THREE.CylinderGeometry(0.02,0.02,2,8), new THREE.MeshStandardMaterial({color:0x333333}));
    wire.position.y = 9; g.add(wire);
    var shade = new THREE.Mesh(new THREE.ConeGeometry(0.7,0.5,16,1,true), new THREE.MeshStandardMaterial({color:0x444444, side:THREE.DoubleSide}));
    shade.position.y = 7.8; shade.rotation.x = Math.PI; g.add(shade);
    var bulb = new THREE.Mesh(new THREE.SphereGeometry(0.12,16,16), new THREE.MeshStandardMaterial({color:0xffffcc, emissive:0xffaa44, emissiveIntensity:2}));
    bulb.position.y = 7.7; g.add(bulb);
    g.position.set(x, 0, z); scene.add(g);
}
createLamp(-5,-2); createLamp(5,-2); createLamp(0,4);
// === STORE GEOMETRY ===
var floorCanvas = document.createElement('canvas');
floorCanvas.width = 512; floorCanvas.height = 512;
var fctx = floorCanvas.getContext('2d');
fctx.fillStyle = '#3d2b1f'; fctx.fillRect(0,0,512,512);
for (var ffx = 0; ffx < 512; ffx += 64) {
    for (var ffy = 0; ffy < 512; ffy += 64) {
        fctx.fillStyle = (ffx/64 + ffy/64) % 2 === 0 ? '#4a3728' : '#352218';
        fctx.fillRect(ffx+1, ffy+1, 62, 62);
    }
}
var floorTex = new THREE.CanvasTexture(floorCanvas);
floorTex.wrapS = floorTex.wrapT = THREE.RepeatWrapping;
var floorMesh = new THREE.Mesh(new THREE.PlaneGeometry(36,28), new THREE.MeshStandardMaterial({map:floorTex, roughness:0.7}));
floorMesh.rotation.x = -Math.PI/2; floorMesh.receiveShadow = true; scene.add(floorMesh);
// === OUTSIDE WORLD ===
// Large ground plane (grass + road)
var grassGround = new THREE.Mesh(new THREE.PlaneGeometry(300, 300), new THREE.MeshStandardMaterial({color:0x4a7c59, roughness:0.9}));
grassGround.rotation.x = -Math.PI/2;
grassGround.position.set(0, -0.05, 50);
grassGround.receiveShadow = true;
scene.add(grassGround);
// Parking lot (asphalt)
var parkingLot = new THREE.Mesh(new THREE.PlaneGeometry(60, 30), new THREE.MeshStandardMaterial({color:0x333333, roughness:0.95}));
parkingLot.rotation.x = -Math.PI/2;
parkingLot.position.set(0, -0.01, 30);
parkingLot.receiveShadow = true;
scene.add(parkingLot);
// Parking lot lines
for (var pli = 0; pli < 6; pli++) {
    var pline = new THREE.Mesh(new THREE.PlaneGeometry(0.15, 6), new THREE.MeshStandardMaterial({color:0xffffff, roughness:1}));
    pline.rotation.x = -Math.PI/2;
    pline.position.set(-12 + pli * 5, 0.01, 30);
    scene.add(pline);
}
// Road
var road = new THREE.Mesh(new THREE.PlaneGeometry(300, 10), new THREE.MeshStandardMaterial({color:0x2a2a2a, roughness:0.95}));
road.rotation.x = -Math.PI/2;
road.position.set(0, 0.0, 50);
road.receiveShadow = true;
scene.add(road);
// Road center line
for (var rli = 0; rli < 20; rli++) {
    var rdash = new THREE.Mesh(new THREE.PlaneGeometry(4, 0.2), new THREE.MeshStandardMaterial({color:0xffff00, roughness:1}));
    rdash.rotation.x = -Math.PI/2;
    rdash.position.set(-90 + rli * 10, 0.02, 50);
    scene.add(rdash);
}
// Sidewalk
var sidewalk = new THREE.Mesh(new THREE.PlaneGeometry(60, 5), new THREE.MeshStandardMaterial({color:0x999999, roughness:0.8}));
sidewalk.rotation.x = -Math.PI/2;
sidewalk.position.set(0, 0.01, 17);
sidewalk.receiveShadow = true;
scene.add(sidewalk);
// Curb
var curb = new THREE.Mesh(new THREE.BoxGeometry(60, 0.2, 0.4), new THREE.MeshStandardMaterial({color:0xaaaaaa, roughness:0.7}));
curb.position.set(0, 0.1, 19.8);
scene.add(curb);
// === BUILDINGS (across the street) ===
var buildingData = [
    {x:-40, z:65, w:18, h:20, d:12, color:0xc8a882},
    {x:-18, z:68, w:12, h:28, d:10, color:0x8899aa},
    {x:2, z:66, w:16, h:16, d:12, color:0xbb9977},
    {x:22, z:67, w:14, h:24, d:10, color:0x99aabb},
    {x:42, z:65, w:18, h:18, d:12, color:0xccaa88}
];
for (var bdi2 = 0; bdi2 < buildingData.length; bdi2++) {
    var bd2 = buildingData[bdi2];
    var bldg = new THREE.Mesh(new THREE.BoxGeometry(bd2.w, bd2.h, bd2.d), new THREE.MeshStandardMaterial({color:bd2.color, roughness:0.8}));
    bldg.position.set(bd2.x, bd2.h/2, bd2.z);
    bldg.castShadow = true; bldg.receiveShadow = true;
    scene.add(bldg);
    // Windows
    for (var wr = 0; wr < Math.floor(bd2.h/4); wr++) {
        for (var wc = 0; wc < Math.floor(bd2.w/4); wc++) {
            var win = new THREE.Mesh(new THREE.PlaneGeometry(1.2, 1.5), new THREE.MeshStandardMaterial({color:0xaaddff, emissive:0x223344, emissiveIntensity:0.3, roughness:0.1}));
            win.position.set(bd2.x - bd2.w/2 + 2 + wc*4, 2 + wr*4, bd2.z - bd2.d/2 - 0.01);
            scene.add(win);
        }
    }
}
// === TREES ===
function createTree(x, z) {
    var tg = new THREE.Group();
    var trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.3, 2, 8), new THREE.MeshStandardMaterial({color:0x5d3a1a, roughness:0.9}));
    trunk.position.y = 1; trunk.castShadow = true; tg.add(trunk);
    var foliage = new THREE.Mesh(new THREE.SphereGeometry(1.5, 10, 8), new THREE.MeshStandardMaterial({color:0x2d7a2d, roughness:0.9}));
    foliage.position.y = 3.2; foliage.castShadow = true; tg.add(foliage);
    var foliage2 = new THREE.Mesh(new THREE.SphereGeometry(1.1, 10, 8), new THREE.MeshStandardMaterial({color:0x3a9a3a, roughness:0.9}));
    foliage2.position.set(0.5, 4.2, 0.3); tg.add(foliage2);
    tg.position.set(x, 0, z);
    scene.add(tg);
}
var treePositions = [[-22,18],[-20,20],[22,18],[20,20],[-22,22],[22,22],[-35,25],[35,25],[-40,20],[40,20],[-15,60],[15,60],[-30,62],[30,62]];
for (var ti2 = 0; ti2 < treePositions.length; ti2++) {
    createTree(treePositions[ti2][0], treePositions[ti2][1]);
}
// === STREET LIGHTS ===
function createStreetLight(x, z) {
    var slg = new THREE.Group();
    var pole = new THREE.Mesh(new THREE.CylinderGeometry(0.08, 0.1, 7, 8), new THREE.MeshStandardMaterial({color:0x555555, metalness:0.6}));
    pole.position.y = 3.5; slg.add(pole);
    var arm = new THREE.Mesh(new THREE.BoxGeometry(1.5, 0.1, 0.1), new THREE.MeshStandardMaterial({color:0x555555, metalness:0.6}));
    arm.position.set(0.75, 7, 0); slg.add(arm);
    var lamp = new THREE.Mesh(new THREE.SphereGeometry(0.2, 8, 8), new THREE.MeshStandardMaterial({color:0xffffcc, emissive:0xffaa44, emissiveIntensity:1.5}));
    lamp.position.set(1.5, 7, 0); slg.add(lamp);
    slg.position.set(x, 0, z);
    scene.add(slg);
}
createStreetLight(-15, 20);
createStreetLight(15, 20);
createStreetLight(-15, 45);
createStreetLight(15, 45);
// === STORE SIGN ===
var signPost = new THREE.Mesh(new THREE.BoxGeometry(0.2, 4, 0.2), new THREE.MeshStandardMaterial({color:0x555555}));
signPost.position.set(-16, 2, 14.5);
scene.add(signPost);
var signBoard = new THREE.Mesh(new THREE.BoxGeometry(6, 1.5, 0.2), new THREE.MeshStandardMaterial({color:0x27ae60, emissive:0x1a7a40, emissiveIntensity:0.3}));
signBoard.position.set(-13, 4.5, 14.5);
scene.add(signBoard);
// === CLOUDS (simple box clouds far away) ===
function createCloud(x, y, z) {
    var cg = new THREE.Group();
    var parts = [{x:0,y:0,s:3},{x:2,y:0.3,s:2.5},{x:-2,y:0.2,s:2.2},{x:1,y:0.8,s:2},{x:-1,y:0.6,s:1.8}];
    for (var cp = 0; cp < parts.length; cp++) {
        var cloud = new THREE.Mesh(new THREE.SphereGeometry(parts[cp].s, 7, 5), new THREE.MeshStandardMaterial({color:0xffffff, roughness:1}));
        cloud.position.set(parts[cp].x, parts[cp].y, 0);
        cg.add(cloud);
    }
    cg.position.set(x, y, z);
    scene.add(cg);
    return cg;
}
var clouds = [];
clouds.push(createCloud(-50, 35, 40));
clouds.push(createCloud(30, 40, 60));
clouds.push(createCloud(-20, 38, 80));
clouds.push(createCloud(60, 36, 50));
clouds.push(createCloud(-70, 42, 70));
var wallMat = new THREE.MeshStandardMaterial({color:0x2c2c3a, roughness:0.9});
var backWall = new THREE.Mesh(new THREE.BoxGeometry(36,12,0.3), wallMat);
backWall.position.set(0,6,-14); backWall.receiveShadow = true; scene.add(backWall);
var leftWall = new THREE.Mesh(new THREE.BoxGeometry(0.3,12,28), wallMat);
leftWall.position.set(-18,6,0); scene.add(leftWall);
var rightWall = new THREE.Mesh(new THREE.BoxGeometry(0.3,12,28), wallMat);
rightWall.position.set(18,6,0); scene.add(rightWall);
// Front wall with door opening
var frontWallLeft = new THREE.Mesh(new THREE.BoxGeometry(14,12,0.3), wallMat);
frontWallLeft.position.set(-11,6,14); scene.add(frontWallLeft);
var frontWallRight = new THREE.Mesh(new THREE.BoxGeometry(14,12,0.3), wallMat);
frontWallRight.position.set(11,6,14); scene.add(frontWallRight);
var frontWallTop = new THREE.Mesh(new THREE.BoxGeometry(8,5,0.3), wallMat);
frontWallTop.position.set(0,9.5,14); scene.add(frontWallTop);
// Door frame
var doorFrameMat = new THREE.MeshStandardMaterial({color:0x5D4037, roughness:0.5});
var doorFrameLeft = new THREE.Mesh(new THREE.BoxGeometry(0.3, 7, 0.5), doorFrameMat);
doorFrameLeft.position.set(-4, 3.5, 14); scene.add(doorFrameLeft);
var doorFrameRight = new THREE.Mesh(new THREE.BoxGeometry(0.3, 7, 0.5), doorFrameMat);
doorFrameRight.position.set(4, 3.5, 14); scene.add(doorFrameRight);
var doorFrameTop = new THREE.Mesh(new THREE.BoxGeometry(8.6, 0.3, 0.5), doorFrameMat);
doorFrameTop.position.set(0, 7, 14); scene.add(doorFrameTop);
var ceilingMesh = new THREE.Mesh(new THREE.PlaneGeometry(36,28), new THREE.MeshStandardMaterial({color:0x22222e}));
ceilingMesh.rotation.x = Math.PI/2; ceilingMesh.position.y = 10; scene.add(ceilingMesh);
// === FOOD DATA ===
var FOOD_TYPES = {
    "Apple": {buy:2, sell:4, life:3, perish:true, storage:'shelf', color:0xe74c3c},
    "Bread": {buy:3, sell:5, life:3, perish:true, storage:'shelf', color:0xd4a056},
    "Beans": {buy:1, sell:3, life:99, perish:false, storage:'shelf', color:0x6d4c2a},
    "Cereal": {buy:3, sell:6, life:99, perish:false, storage:'shelf', color:0xf39c12},
    "Chips": {buy:2, sell:4, life:99, perish:false, storage:'shelf', color:0xe67e22},
    "Pasta": {buy:2, sell:5, life:99, perish:false, storage:'shelf', color:0xfdebd0},
    "Milk": {buy:4, sell:7, life:2, perish:true, storage:'fridge', color:0xecf0f1},
    "Cheese": {buy:5, sell:9, life:3, perish:true, storage:'fridge', color:0xf1c40f},
    "Yogurt": {buy:3, sell:6, life:2, perish:true, storage:'fridge', color:0xf5b7b1},
    "Eggs": {buy:3, sell:5, life:4, perish:true, storage:'fridge', color:0xfdf2e9},
    "Juice": {buy:4, sell:7, life:3, perish:true, storage:'fridge', color:0xf9e79f},
    "Meat": {buy:6, sell:11, life:2, perish:true, storage:'fridge', color:0xc0392b},
    "Butter": {buy:3, sell:5, life:4, perish:true, storage:'fridge', color:0xf7dc6f}
};
// === SHELVES ===
var shelfMat = new THREE.MeshStandardMaterial({color:0x8B5E3C, roughness:0.6});
var SHELF_POSITIONS = [{x:-10, z:-8}, {x:-10, z:-3}, {x:-4, z:-8}, {x:-4, z:-3}];
var shelfGroups = [];
function createShelf(x, z) {
    var g = new THREE.Group();
    var w = 4.5;
    for (var i = 0; i < 3; i++) {
        var board = new THREE.Mesh(new THREE.BoxGeometry(w, 0.12, 1.3), shelfMat);
        board.position.y = 1.2 + i * 1.5;
        board.castShadow = true; board.receiveShadow = true;
        g.add(board);
    }
    var supportGeo = new THREE.BoxGeometry(0.12, 5, 0.12);
    var sxPositions = [-w/2 + 0.1, w/2 - 0.1];
    for (var si = 0; si < sxPositions.length; si++) {
        var s = new THREE.Mesh(supportGeo, shelfMat);
        s.position.set(sxPositions[si], 2.5, 0);
        g.add(s);
    }
    g.position.set(x, 0, z);
    scene.add(g);
    shelfGroups.push(g);
    return g;
}
for (var spi = 0; spi < SHELF_POSITIONS.length; spi++) {
    createShelf(SHELF_POSITIONS[spi].x, SHELF_POSITIONS[spi].z);
}
// === FRIDGES ===
var FRIDGE_POSITION = {x:12, z:-8};
var FRIDGE2_POSITION = {x:12, z:-2};
function createFridgeAt(pos) {
    var g = new THREE.Group();
    var body = new THREE.Mesh(new THREE.BoxGeometry(6,6,2.5), new THREE.MeshStandardMaterial({color:0xbdc3c7, roughness:0.3, metalness:0.3}));
    body.position.y = 3; body.castShadow = true; g.add(body);
    var glass = new THREE.Mesh(new THREE.BoxGeometry(5.5,5.5,0.05), new THREE.MeshStandardMaterial({color:0xaed6f1, transparent:true, opacity:0.3, roughness:0.1}));
    glass.position.set(0, 3, 1.3); g.add(glass);
    for (var i = 0; i < 3; i++) {
        var sh = new THREE.Mesh(new THREE.BoxGeometry(5.2, 0.08, 2), new THREE.MeshStandardMaterial({color:0xd5dbdb}));
        sh.position.set(0, 1.2 + i * 1.5, 0); g.add(sh);
    }
    var inner = new THREE.Mesh(new THREE.BoxGeometry(5.4,5.4,2.2), new THREE.MeshStandardMaterial({color:0x2980b9, emissive:0x1a5276, emissiveIntensity:0.15, transparent:true, opacity:0.2}));
    inner.position.y = 3; g.add(inner);
    g.position.set(pos.x, 0, pos.z);
    scene.add(g);
    return g;
}
createFridgeAt(FRIDGE_POSITION);
createFridgeAt(FRIDGE2_POSITION);
// === COUNTER ===
var counter = new THREE.Mesh(new THREE.BoxGeometry(8,1.2,1.5), new THREE.MeshStandardMaterial({color:0x5D4037, roughness:0.5}));
counter.position.set(0, 0.6, 6); counter.castShadow = true; counter.receiveShadow = true;
scene.add(counter);
var counterTop = new THREE.Mesh(new THREE.BoxGeometry(8.2, 0.1, 1.7), new THREE.MeshStandardMaterial({color:0x8D6E63, roughness:0.3}));
counterTop.position.set(0, 1.25, 6); scene.add(counterTop);
var register = new THREE.Mesh(new THREE.BoxGeometry(0.7, 0.5, 0.5), new THREE.MeshStandardMaterial({color:0x2c3e50, metalness:0.5, roughness:0.3}));
register.position.set(3, 1.5, 6); register.castShadow = true; scene.add(register);
var screenMat = new THREE.MeshStandardMaterial({color:0x2ecc71, emissive:0x2ecc71, emissiveIntensity:0.5});
var screenMesh = new THREE.Mesh(new THREE.BoxGeometry(0.4, 0.3, 0.04), screenMat);
screenMesh.position.set(3, 1.75, 5.75); screenMesh.rotation.x = -0.3; scene.add(screenMesh);
var welcomeMatMesh = new THREE.Mesh(new THREE.PlaneGeometry(3,2), new THREE.MeshStandardMaterial({color:0x2d5a27, roughness:1}));
welcomeMatMesh.rotation.x = -Math.PI/2; welcomeMatMesh.position.set(0, 0.02, 10);
scene.add(welcomeMatMesh);
// === TRUCK ===
var truckGroup = new THREE.Group();
var truckBody = new THREE.Mesh(new THREE.BoxGeometry(6,4,3), new THREE.MeshStandardMaterial({color:0x2c3e50}));
truckBody.position.y = 2; truckGroup.add(truckBody);
var truckCab = new THREE.Mesh(new THREE.BoxGeometry(2.5,2.5,2.8), new THREE.MeshStandardMaterial({color:0x34495e}));
truckCab.position.set(-4.2, 1.5, 0); truckGroup.add(truckCab);
var wheelXPositions = [-2, 2, -4];
for (var wi = 0; wi < wheelXPositions.length; wi++) {
    var wheelSides = [-1.2, 1.2];
    for (var ws = 0; ws < wheelSides.length; ws++) {
        var wheel = new THREE.Mesh(new THREE.CylinderGeometry(0.5,0.5,0.3,16), new THREE.MeshStandardMaterial({color:0x111111}));
        wheel.rotation.x = Math.PI/2;
        wheel.position.set(wheelXPositions[wi], 0.5, wheelSides[ws]);
        truckGroup.add(wheel);
    }
}
// Truck bed open back
var truckBedFloor = new THREE.Mesh(new THREE.BoxGeometry(6, 0.15, 3), new THREE.MeshStandardMaterial({color:0x3d3d3d}));
truckBedFloor.position.set(0, 0.9, 0); truckGroup.add(truckBedFloor);
truckGroup.position.set(-8, 0, 26);
truckGroup.visible = false;
scene.add(truckGroup);
// === TRIGGER ZONES (green squares player walks into to advance phase) ===
// Zone 1: "Open Store" - appears inside store after all boxes unpacked
var openStoreMat = new THREE.MeshStandardMaterial({color:0x00ff44, transparent:true, opacity:0.5, emissive:0x00ff44, emissiveIntensity:0.3});
var openStoreZone = new THREE.Mesh(new THREE.PlaneGeometry(4, 4), openStoreMat);
openStoreZone.rotation.x = -Math.PI/2;
openStoreZone.position.set(0, 0.04, 10);
openStoreZone.visible = false;
scene.add(openStoreZone);
// Label above zone
var openStoreLabel = null; // We'll use the interact prompt instead
// Zone 2: "Close Store & Order" - appears at counter after all customers served
var closeStoreMat = new THREE.MeshStandardMaterial({color:0xff8800, transparent:true, opacity:0.5, emissive:0xff8800, emissiveIntensity:0.3});
var closeStoreZone = new THREE.Mesh(new THREE.PlaneGeometry(4, 4), closeStoreMat);
closeStoreZone.rotation.x = -Math.PI/2;
closeStoreZone.position.set(0, 0.04, 4);
closeStoreZone.visible = false;
scene.add(closeStoreZone);
// Zone 3: "Place Order & Sleep" - appears at counter during ordering phase
var sleepMat = new THREE.MeshStandardMaterial({color:0x3399ff, transparent:true, opacity:0.5, emissive:0x3399ff, emissiveIntensity:0.3});
var sleepZone = new THREE.Mesh(new THREE.PlaneGeometry(4, 4), sleepMat);
sleepZone.rotation.x = -Math.PI/2;
sleepZone.position.set(0, 0.04, 4);
sleepZone.visible = false;
scene.add(sleepZone);
var zoneCooldown = 0; // prevent instant re-trigger
// === TRUCK BOXES (physical boxes on the truck that player picks up) ===
var truckBoxMeshes = []; // 3D meshes on the truck
var carriedBox = null; // currently carried box data {mesh, name, qty, storage}
var carriedBoxMesh = null; // the 3D mesh floating in front of player
// === UNPACK ZONES (areas inside store where you put boxes down to unpack) ===
// Shelf unpack zone marker
var shelfZoneMat = new THREE.MeshStandardMaterial({color:0x935116, transparent:true, opacity:0.3});
var shelfUnpackZone = new THREE.Mesh(new THREE.PlaneGeometry(6, 3), shelfZoneMat);
shelfUnpackZone.rotation.x = -Math.PI/2;
shelfUnpackZone.position.set(-7, 0.03, -5.5);
shelfUnpackZone.visible = false;
scene.add(shelfUnpackZone);
var fridgeZoneMat = new THREE.MeshStandardMaterial({color:0x2471a3, transparent:true, opacity:0.3});
var fridgeUnpackZone = new THREE.Mesh(new THREE.PlaneGeometry(6, 3), fridgeZoneMat);
fridgeUnpackZone.rotation.x = -Math.PI/2;
fridgeUnpackZone.position.set(12, 0.03, -5);
fridgeUnpackZone.visible = false;
scene.add(fridgeUnpackZone);
var unpackBoxes = [];
// === PLAYER (invisible in first person but we keep the group for position tracking) ===
var playerGroup = new THREE.Group();
playerGroup.position.set(0, 0, 3);
scene.add(playerGroup);
// === CUSTOMER ===
var customerGroup = null;
var customerVisible = false;
function createCustomer3D(isDiff) {
    if (customerGroup) scene.remove(customerGroup);
    var g = new THREE.Group();
    var bc = isDiff ? 0x8e44ad : 0x3498db;
    var cbody = new THREE.Mesh(new THREE.CylinderGeometry(0.45,0.55,1.4,12), new THREE.MeshStandardMaterial({color:bc, roughness:0.5}));
    cbody.position.y = 1.4; cbody.castShadow = true; g.add(cbody);
    var chead = new THREE.Mesh(new THREE.SphereGeometry(0.35,16,16), new THREE.MeshStandardMaterial({color:0xf0c8a0, roughness:0.5}));
    chead.position.y = 2.5; chead.castShadow = true; g.add(chead);
    var ceyePos = [[-0.13, 2.55, 0.3], [0.13, 2.55, 0.3]];
    for (var ce = 0; ce < ceyePos.length; ce++) {
        var ceye = new THREE.Mesh(new THREE.SphereGeometry(0.05,8,8), new THREE.MeshStandardMaterial({color:0x000000}));
        ceye.position.set(ceyePos[ce][0], ceyePos[ce][1], ceyePos[ce][2]);
        g.add(ceye);
    }
    if (isDiff) {
        var hair = new THREE.Mesh(new THREE.SphereGeometry(0.4,16,16,0,Math.PI*2,0,Math.PI*0.6), new THREE.MeshStandardMaterial({color:0xf1c40f}));
        hair.position.y = 2.65; g.add(hair);
        var browData = [[-0.13, 2.68, 0.3, 0.3], [0.13, 2.68, 0.3, -0.3]];
        for (var bdi = 0; bdi < browData.length; bdi++) {
            var brow = new THREE.Mesh(new THREE.BoxGeometry(0.18, 0.04, 0.04), new THREE.MeshStandardMaterial({color:0x000000}));
            brow.position.set(browData[bdi][0], browData[bdi][1], browData[bdi][2]);
            brow.rotation.z = browData[bdi][3];
            g.add(brow);
        }
    }
    var legPos = [[-0.15, 0.35, 0], [0.15, 0.35, 0]];
    for (var lg = 0; lg < legPos.length; lg++) {
        var leg = new THREE.Mesh(new THREE.CylinderGeometry(0.1,0.1,0.7,8), new THREE.MeshStandardMaterial({color:0x2c3e50}));
        leg.position.set(legPos[lg][0], legPos[lg][1], legPos[lg][2]);
        g.add(leg);
    }
    g.position.set(0, 0, 16);
    scene.add(g);
    customerGroup = g;
    customerVisible = true;
}
function removeCustomer3D() {
    customerVisible = false;
}
// === FOOD MESH FACTORY ===
function createFoodMesh(name) {
    var data = FOOD_TYPES[name];
    if (!data) return new THREE.Mesh(new THREE.BoxGeometry(0.2,0.2,0.2), new THREE.MeshStandardMaterial({color:0xcccccc}));
    var mesh;
    var color = data.color;
    switch (name) {
        case "Apple":
            mesh = new THREE.Mesh(new THREE.SphereGeometry(0.2,12,12), new THREE.MeshStandardMaterial({color:color, roughness:0.3}));
            var stem = new THREE.Mesh(new THREE.CylinderGeometry(0.015,0.015,0.12,6), new THREE.MeshStandardMaterial({color:0x4a2f0a}));
            stem.position.y = 0.2; mesh.add(stem); break;
        case "Bread":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.4,0.22,0.25), new THREE.MeshStandardMaterial({color:color, roughness:0.8}));
            var btop = new THREE.Mesh(new THREE.SphereGeometry(0.2,12,6,0,Math.PI*2,0,Math.PI/2), new THREE.MeshStandardMaterial({color:color, roughness:0.8}));
            btop.scale.set(1, 0.4, 0.6); btop.position.y = 0.08; mesh.add(btop); break;
        case "Beans":
            mesh = new THREE.Mesh(new THREE.CylinderGeometry(0.14,0.14,0.3,12), new THREE.MeshStandardMaterial({color:color, roughness:0.3, metalness:0.4}));
            var beanLabel = new THREE.Mesh(new THREE.CylinderGeometry(0.145,0.145,0.15,12), new THREE.MeshStandardMaterial({color:0x27ae60}));
            mesh.add(beanLabel); break;
        case "Cereal":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.3,0.4,0.1), new THREE.MeshStandardMaterial({color:color, roughness:0.5})); break;
        case "Chips":
            mesh = new THREE.Mesh(new THREE.CylinderGeometry(0.1,0.15,0.35,8), new THREE.MeshStandardMaterial({color:color, roughness:0.5})); break;
        case "Pasta":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.25,0.35,0.08), new THREE.MeshStandardMaterial({color:color, roughness:0.6})); break;
        case "Milk":
            mesh = new THREE.Mesh(new THREE.CylinderGeometry(0.12,0.15,0.4,8), new THREE.MeshStandardMaterial({color:color, roughness:0.2}));
            var mcap = new THREE.Mesh(new THREE.CylinderGeometry(0.08,0.12,0.06,8), new THREE.MeshStandardMaterial({color:0x3498db}));
            mcap.position.y = 0.22; mesh.add(mcap); break;
        case "Cheese":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.3,0.18,0.25), new THREE.MeshStandardMaterial({color:color, roughness:0.5})); break;
        case "Yogurt":
            mesh = new THREE.Mesh(new THREE.CylinderGeometry(0.1,0.12,0.2,12), new THREE.MeshStandardMaterial({color:color, roughness:0.3}));
            var ylid = new THREE.Mesh(new THREE.CylinderGeometry(0.11,0.11,0.02,12), new THREE.MeshStandardMaterial({color:0x8e44ad}));
            ylid.position.y = 0.1; mesh.add(ylid); break;
        case "Eggs":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.3,0.1,0.2), new THREE.MeshStandardMaterial({color:color, roughness:0.5}));
            for (var eei = 0; eei < 3; eei++) {
                var egg = new THREE.Mesh(new THREE.SphereGeometry(0.06,8,8), new THREE.MeshStandardMaterial({color:0xfdf2e9}));
                egg.position.set(-0.08 + eei * 0.08, 0.08, 0); egg.scale.y = 1.2; mesh.add(egg);
            } break;
        case "Juice":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.15,0.35,0.15), new THREE.MeshStandardMaterial({color:color, roughness:0.3}));
            var jcap = new THREE.Mesh(new THREE.CylinderGeometry(0.04,0.06,0.05,8), new THREE.MeshStandardMaterial({color:0xe67e22}));
            jcap.position.y = 0.19; mesh.add(jcap); break;
        case "Meat":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.3,0.08,0.2), new THREE.MeshStandardMaterial({color:color, roughness:0.4}));
            var wrap = new THREE.Mesh(new THREE.BoxGeometry(0.32,0.09,0.22), new THREE.MeshStandardMaterial({color:0xecf0f1, transparent:true, opacity:0.15}));
            mesh.add(wrap); break;
        case "Butter":
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.22,0.1,0.12), new THREE.MeshStandardMaterial({color:color, roughness:0.3})); break;
        default:
            mesh = new THREE.Mesh(new THREE.BoxGeometry(0.2,0.2,0.2), new THREE.MeshStandardMaterial({color:0xcccccc}));
    }
    mesh.castShadow = true;
    mesh.userData = { foodName: name };
    return mesh;
}
// === STORE STOCK ===
var storeStock = [];
function getShelfSlots(si) {
    var sp = SHELF_POSITIONS[si];
    var slots = [];
    for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 5; c++) {
            slots.push({x: sp.x - 1.8 + c * 0.9, y: 1.35 + r * 1.5, z: sp.z});
        }
    }
    return slots;
}
function getFridgeSlots(fi) {
    var fp = fi === 0 ? FRIDGE_POSITION : FRIDGE2_POSITION;
    var slots = [];
    for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 5; c++) {
            slots.push({x: fp.x - 2 + c * 1.0, y: 1.35 + r * 1.5, z: fp.z});
        }
    }
    return slots;
}
function placeItemOnStorage(item) {
    if (item.storage === 'shelf') {
        for (var si = 0; si < shelfGroups.length; si++) {
            var slots = getShelfSlots(si);
            var used = 0;
            for (var u = 0; u < storeStock.length; u++) {
                if (storeStock[u].storage === 'shelf' && storeStock[u].shelfIdx === si && storeStock[u].mesh) used++;
            }
            if (used < slots.length) {
                item.shelfIdx = si;
                item.slotIdx = used;
                var pos = slots[used];
                var mesh = createFoodMesh(item.name);
                mesh.position.set(pos.x, pos.y, pos.z);
                mesh.scale.set(0.8, 0.8, 0.8);
                mesh.userData.stockRef = item;
                scene.add(mesh);
                item.mesh = mesh;
                return true;
            }
        }
        return false;
    } else {
        for (var fi = 0; fi < 2; fi++) {
            var fslots = getFridgeSlots(fi);
            var fused = 0;
            for (var fu = 0; fu < storeStock.length; fu++) {
                if (storeStock[fu].storage === 'fridge' && storeStock[fu].fridgeIdx === fi && storeStock[fu].mesh) fused++;
            }
            if (fused < fslots.length) {
                item.fridgeIdx = fi;
                item.slotIdx = fused;
                var fpos = fslots[fused];
                var fmesh = createFoodMesh(item.name);
                fmesh.position.set(fpos.x, fpos.y, fpos.z);
                fmesh.scale.set(0.7, 0.7, 0.7);
                fmesh.userData.stockRef = item;
                scene.add(fmesh);
                item.mesh = fmesh;
                return true;
            }
        }
        return false;
    }
}
function refreshAllStockMeshes() {
    for (var ri = 0; ri < storeStock.length; ri++) {
        if (storeStock[ri].mesh) {
            scene.remove(storeStock[ri].mesh);
            storeStock[ri].mesh = null;
            storeStock[ri].shelfIdx = -1;
            storeStock[ri].fridgeIdx = -1;
        }
    }
    for (var rs = 0; rs < storeStock.length; rs++) {
        if (storeStock[rs].daysLeft > 0 && storeStock[rs].storage === 'shelf')
            placeItemOnStorage(storeStock[rs]);
    }
    for (var rf = 0; rf < storeStock.length; rf++) {
        if (storeStock[rf].daysLeft > 0 && storeStock[rf].storage === 'fridge')
            placeItemOnStorage(storeStock[rf]);
    }
}
// === GAME STATE ===
var money = 50;
var day = 1;
var currentCustomerIdx = 0;
var currentOrder = {};
var isDifficult = false;
var basket = [];
var pendingOrder = {};
var truckDelivery = [];
var gamePhase = 'unpack_morning';
var DIFFICULT_CUST_THRESHOLD = 100;
function getCustomersPerDay() { return 5 + Math.floor((day - 1) / 5); }
// === PLAYER MOVEMENT (First Person) ===
var moveKeys = {};
var playerSpeed = 6;
window.addEventListener('keydown', function(e) {
    if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;
    moveKeys[e.key.toLowerCase()] = true;
});
window.addEventListener('keyup', function(e) { moveKeys[e.key.toLowerCase()] = false; });
function collidesWithBox(px, pz, bx, bz, bw, bd, m) {
    return Math.abs(px - bx) < (bw + m) && Math.abs(pz - bz) < (bd + m);
}
function updatePlayer(dt) {
    var dx = 0, dz = 0;
    // Movement relative to camera direction
    var forward = new THREE.Vector3(0, 0, -1);
    forward.applyAxisAngle(new THREE.Vector3(0, 1, 0), yaw);
    var right = new THREE.Vector3(1, 0, 0);
    right.applyAxisAngle(new THREE.Vector3(0, 1, 0), yaw);
    if (moveKeys['w'] || moveKeys['arrowup']) { dx += forward.x; dz += forward.z; }
    if (moveKeys['s'] || moveKeys['arrowdown']) { dx -= forward.x; dz -= forward.z; }
    if (moveKeys['a'] || moveKeys['arrowleft']) { dx -= right.x; dz -= right.z; }
    if (moveKeys['d'] || moveKeys['arrowright']) { dx += right.x; dz += right.z; }
    if (dx !== 0 || dz !== 0) {
        var len = Math.sqrt(dx * dx + dz * dz); dx /= len; dz /= len;
        var nx = playerGroup.position.x + dx * playerSpeed * dt;
        var nz = playerGroup.position.z + dz * playerSpeed * dt;
        // Expanded bounds to include outside area
        nx = Math.max(-17, Math.min(17, nx));
        nz = Math.max(-13, Math.min(33, nz));
        // Collision with store objects
        var obstacles = [{x:0, z:6, w:4.5, d:1.2}];
        for (var oi = 0; oi < SHELF_POSITIONS.length; oi++)
            obstacles.push({x:SHELF_POSITIONS[oi].x, z:SHELF_POSITIONS[oi].z, w:2.5, d:1});
        obstacles.push({x:FRIDGE_POSITION.x, z:FRIDGE_POSITION.z, w:3.5, d:1.5});
        obstacles.push({x:FRIDGE2_POSITION.x, z:FRIDGE2_POSITION.z, w:3.5, d:1.5});
        // Wall collisions (but allow through door opening at x=-4 to x=4, z=14)
        var atDoor = (nx > -3.5 && nx < 3.5);
        if (!atDoor) {
            // Front wall collision
            if (nz > 13.5 && nz < 14.5) {
                nz = playerGroup.position.z;
            }
        }
        // Side walls
        if (nx < -17.5) nx = -17.5;
        if (nx > 17.5) nx = 17.5;
        // Back wall
        if (nz < -13.5) nz = -13.5;
        for (var ob = 0; ob < obstacles.length; ob++) {
            var o = obstacles[ob];
            if (collidesWithBox(nx, nz, o.x, o.z, o.w, o.d, 0.5)) {
                if (!collidesWithBox(playerGroup.position.x, nz, o.x, o.z, o.w, o.d, 0.5)) nx = playerGroup.position.x;
                else if (!collidesWithBox(nx, playerGroup.position.z, o.x, o.z, o.w, o.d, 0.5)) nz = playerGroup.position.z;
                else { nx = playerGroup.position.x; nz = playerGroup.position.z; }
            }
        }
        playerGroup.position.x = nx;
        playerGroup.position.z = nz;
    }
}
// === INTERACTION (E key) ===
window.addEventListener('keydown', function(e) {
    if (e.target.tagName === 'INPUT' || e.target.tagName === 'TEXTAREA') return;
    if (e.key.toLowerCase() === 'e') {
        handleInteraction();
    }
});
function handleInteraction() {
    var pPos = playerGroup.position;
    if (gamePhase === 'unpack_morning') {
        // If carrying a box, try to put it down at an unpack zone
        if (carriedBox) {
            var storageType = carriedBox.storage;
            var inShelfZone = (pPos.x > -12 && pPos.x < -2 && pPos.z > -10 && pPos.z < -1);
            var inFridgeZone = (pPos.x > 8 && pPos.x < 16 && pPos.z > -10 && pPos.z < -1);
            if ((storageType === 'shelf' && inShelfZone) || (storageType === 'fridge' && inFridgeZone) || inShelfZone || inFridgeZone) {
                // Unpack the box - place items on storage
                var data = FOOD_TYPES[carriedBox.name];
                for (var q = 0; q < carriedBox.qty; q++) {
                    var item = {name:carriedBox.name, daysLeft:data.life, sellPrice:data.sell, perish:data.perish, storage:data.storage, mesh:null, shelfIdx:-1, fridgeIdx:-1, slotIdx:-1};
                    storeStock.push(item);
                    placeItemOnStorage(item);
                }
                addLog("Unpacked " + carriedBox.qty + "x " + carriedBox.name + " onto " + data.storage, "#c39bd3");
                // Remove from truck delivery
                var removeName = carriedBox.name;
                truckDelivery = truckDelivery.filter(function(t) { return t.name !== removeName; });
                // Remove from unpackBoxes tracking
                for (var ub = 0; ub < unpackBoxes.length; ub++) {
                    if (unpackBoxes[ub].name === removeName) {
                        unpackBoxes.splice(ub, 1);
                        break;
                    }
                }
                // Clear carried box
                if (carriedBoxMesh) { scene.remove(carriedBoxMesh); carriedBoxMesh = null; }
                carriedBox = null;
                document.getElementById('carry-indicator').style.display = 'none';
                updateTruckPanel();
                updateUI();
                return;
            } else {
                // Drop box on ground (put it back near truck or where player is)
                addLog("Need to be near shelves or fridge to unpack!", "#ff7675");
                return;
            }
        }
        // If not carrying, try to pick up a box from the truck area
        var nearestBox = null;
        var nearestDist = 4;
        for (var bi = 0; bi < truckBoxMeshes.length; bi++) {
            if (truckBoxMeshes[bi].mesh) {
                var worldPos = new THREE.Vector3();
                truckBoxMeshes[bi].mesh.getWorldPosition(worldPos);
                var d = pPos.distanceTo(worldPos);
                if (d < nearestDist) {
                    nearestDist = d;
                    nearestBox = truckBoxMeshes[bi];
                }
            }
        }
        if (nearestBox) {
            // Pick up the box
            carriedBox = {name: nearestBox.name, qty: nearestBox.qty, storage: FOOD_TYPES[nearestBox.name].storage};
            // Remove from truck
            scene.remove(nearestBox.mesh);
            nearestBox.mesh = null;
            var idx = truckBoxMeshes.indexOf(nearestBox);
            if (idx >= 0) truckBoxMeshes.splice(idx, 1);
            // Create carried box mesh
            var boxColor = carriedBox.storage === 'fridge' ? 0x2471a3 : 0x935116;
            carriedBoxMesh = new THREE.Mesh(new THREE.BoxGeometry(0.8, 0.5, 0.5), new THREE.MeshStandardMaterial({color:boxColor, roughness:0.8}));
            var lb = new THREE.Mesh(new THREE.BoxGeometry(0.4,0.2,0.01), new THREE.MeshStandardMaterial({color:0xecf0f1}));
            lb.position.set(0, 0.1, 0.26);
            carriedBoxMesh.add(lb);
            scene.add(carriedBoxMesh);
            document.getElementById('carry-indicator').style.display = 'block';
            document.getElementById('carry-indicator').textContent = 'Carrying: ' + carriedBox.name + ' x' + carriedBox.qty + ' (Go to ' + carriedBox.storage + ' area & press E)';
            addLog("Picked up box: " + carriedBox.name + " x" + carriedBox.qty, "#c39bd3");
            return;
        }
    } else if (gamePhase === 'store_hours') {
        // Pick up items from shelves/fridge for customer orders
        var nearest = null, nd = 3;
        for (var ni = 0; ni < storeStock.length; ni++) {
            if (storeStock[ni].mesh && storeStock[ni].daysLeft > 0) {
                var d2 = pPos.distanceTo(storeStock[ni].mesh.position);
                if (d2 < nd) { nd = d2; nearest = storeStock[ni]; }
            }
        }
        if (nearest) pickUpItem(nearest);
    }
}
function pickUpItem(stockItem) {
    if (basket.length >= 8) { addLog("Basket full! (max 8)", "#ff7675"); return; }
    var dist = playerGroup.position.distanceTo(stockItem.mesh.position);
    if (dist > 4) { addLog("Walk closer!", "#ff7675"); return; }
    scene.remove(stockItem.mesh); stockItem.mesh = null;
    var idx = storeStock.indexOf(stockItem);
    if (idx >= 0) storeStock.splice(idx, 1);
    basket.push({name:stockItem.name, daysLeft:stockItem.daysLeft, sellPrice:stockItem.sellPrice, perish:stockItem.perish, storage:stockItem.storage});
    addLog("Picked up " + stockItem.name);
    refreshAllStockMeshes(); updateOrderDisplay(); updateUI();
}
// === CREATE TRUCK BOXES (physical 3D boxes on the truck bed) ===
function createTruckBoxes() {
    // Clear old truck box meshes
    for (var i = 0; i < truckBoxMeshes.length; i++) {
        if (truckBoxMeshes[i].mesh) scene.remove(truckBoxMeshes[i].mesh);
    }
    truckBoxMeshes = [];
    unpackBoxes = [];
    var grouped = {};
    for (var td = 0; td < truckDelivery.length; td++) {
        grouped[truckDelivery[td].name] = (grouped[truckDelivery[td].name] || 0) + 1;
    }
    var i2 = 0;
    var groupNames = Object.keys(grouped);
    for (var gi = 0; gi < groupNames.length; gi++) {
        var gname = groupNames[gi];
        var gdata = FOOD_TYPES[gname];
        var boxColor = gdata.storage === 'fridge' ? 0x2471a3 : 0x935116;
        var bm = new THREE.Mesh(new THREE.BoxGeometry(1.2, 0.8, 0.8), new THREE.MeshStandardMaterial({color:boxColor, roughness:0.8}));
        var col = i2 % 3, row = Math.floor(i2 / 3);
        // Position boxes on the truck bed
        bm.position.set(-1.5 + col * 1.5, 1.8 + row * 0.9, 0);
        bm.castShadow = true;
        bm.userData = {boxName:gname, boxQty:grouped[gname]};
        var lb = new THREE.Mesh(new THREE.BoxGeometry(0.6,0.3,0.01), new THREE.MeshStandardMaterial({color:0xecf0f1}));
        lb.position.set(0, 0.2, 0.41);
        bm.add(lb);
        truckGroup.add(bm);
        truckBoxMeshes.push({mesh:bm, name:gname, qty:grouped[gname]});
        unpackBoxes.push({mesh:bm, name:gname, qty:grouped[gname]});
        i2++;
    }
    updateTruckPanel();
}
function updateTruckPanel() {
    var td = document.getElementById('truck-items'); td.innerHTML = '';
    var anyLeft = false;
    // Show boxes still on truck
    for (var tp = 0; tp < truckBoxMeshes.length; tp++) {
        if (!truckBoxMeshes[tp].mesh) continue;
        anyLeft = true;
        var tdata = FOOD_TYPES[truckBoxMeshes[tp].name];
        var div = document.createElement('div'); div.className = 'truck-item';
        var icon = tdata.storage === 'fridge' ? '&#10052;' : '&#128230;';
        div.innerHTML = '<span>' + icon + ' ' + truckBoxMeshes[tp].name + ' x' + truckBoxMeshes[tp].qty + '</span><span style="font-size:0.65rem;color:#888;">' + tdata.storage + '</span>';
        td.appendChild(div);
    }
    // Show carried box
    if (carriedBox) {
        anyLeft = true;
        var cdata = FOOD_TYPES[carriedBox.name];
        var cdiv = document.createElement('div'); cdiv.className = 'truck-item';
        cdiv.style.borderColor = '#f1c40f';
        var cicon = cdata.storage === 'fridge' ? '&#10052;' : '&#128230;';
        cdiv.innerHTML = '<span>' + cicon + ' ' + carriedBox.name + ' x' + carriedBox.qty + '</span><span style="font-size:0.65rem;color:#f1c40f;">CARRYING</span>';
        td.appendChild(cdiv);
    }
    if (!anyLeft && !carriedBox) {
        td.innerHTML = '<div style="color:#82e0aa;font-size:0.8rem;">All unpacked! Walk to the GREEN square to open store!</div>';
        // Show the open-store trigger zone
        openStoreZone.visible = true;
    }
}
// === GAME FLOW ===
function startDay1() {
    var starterItems = [{name:'Apple',qty:4},{name:'Bread',qty:3},{name:'Beans',qty:5},{name:'Cereal',qty:2},{name:'Milk',qty:3},{name:'Cheese',qty:2},{name:'Eggs',qty:3},{name:'Juice',qty:2}];
    for (var si = 0; si < starterItems.length; si++) {
        for (var sq = 0; sq < starterItems[si].qty; sq++)
            truckDelivery.push({name:starterItems[si].name});
    }
    gamePhase = 'unpack_morning'; showPhase('unpack_morning');
    createTruckBoxes();
    truckGroup.visible = true;
    truckGroup.position.x = -8;
    shelfUnpackZone.visible = true;
    fridgeUnpackZone.visible = true;
    addLog("--- Day " + day + " Morning ---", "#f5d76e");
    addLog("Walk to the truck outside to pick up boxes!", "#c39bd3");
    addLog("Carry them inside & press E near shelves/fridge to unpack.", "#c39bd3");
    updateUI();
}
function finishUnpacking() {
    if (truckBoxMeshes.length > 0 || carriedBox) {
        addLog("Bring all boxes inside and unpack them first!", "#ff7675");
        return;
    }
    truckGroup.visible = false;
    shelfUnpackZone.visible = false;
    fridgeUnpackZone.visible = false;
    openStoreZone.visible = false;
    if (day > 1) triggerMorningEvents();
    gamePhase = 'store_hours'; showPhase('store_hours');
    currentCustomerIdx = 0; newCustomer();
    addLog("Store open! Walk to shelves and press E to collect items for orders.", "#82e0aa");
    updateUI();
}
function triggerMorningEvents() {
    for (var me = 0; me < storeStock.length; me++) {
        if (storeStock[me].perish) storeStock[me].daysLeft--;
    }
    var roll = Math.random();
    if (roll < 0.1) {
        var lc = Math.floor(storeStock.length / 4);
        for (var li2 = 0; li2 < lc; li2++) {
            if (storeStock.length > 0) { if (storeStock[0].mesh) scene.remove(storeStock[0].mesh); storeStock.shift(); }
        }
        addLog("EVENT: Night burglary! Lost " + lc + " items!", "#ff7675");
        refreshAllStockMeshes();
    } else if (roll < 0.18) {
        for (var ff = 0; ff < storeStock.length; ff++) { if (storeStock[ff].storage === 'fridge') storeStock[ff].daysLeft = 0; }
        addLog("EVENT: Fridge failure! Refrigerated items spoiled!", "#ff7675");
    } else { addLog("Quiet morning."); }
}
function returnBasketToStock() {
    for (var rb = 0; rb < basket.length; rb++) {
        storeStock.push({name:basket[rb].name, daysLeft:basket[rb].daysLeft, sellPrice:basket[rb].sellPrice, perish:basket[rb].perish, storage:basket[rb].storage, mesh:null, shelfIdx:-1, fridgeIdx:-1, slotIdx:-1});
    }
    basket = [];
}
function newCustomer() {
    var maxCust = getCustomersPerDay();
    if (currentCustomerIdx >= maxCust) {
        removeCustomer3D(); addLog("All customers served! Walk to the ORANGE square to close up.", "#74b9ff");
        document.getElementById('order-panel').classList.add('hidden');
        document.getElementById('basket-panel').classList.add('hidden');
        closeStoreZone.visible = true;
        returnBasketToStock(); refreshAllStockMeshes(); updateUI(); return;
    }
    currentCustomerIdx++;
    isDifficult = (money >= DIFFICULT_CUST_THRESHOLD) && (Math.random() < 0.3);
    createCustomer3D(isDifficult);
    var custBox = document.getElementById('customer-box'), label = document.getElementById('cust-type-label');
    if (isDifficult) { custBox.classList.add('difficult'); label.classList.add('karen'); label.innerText = "DIFFICULT CUSTOMER (KAREN)"; }
    else { custBox.classList.remove('difficult'); label.classList.remove('karen'); label.innerText = "Customer #" + currentCustomerIdx; }
    currentOrder = {};
    var tc = isDifficult ? 3 : (Math.floor(Math.random() * 2) + 1);
    var allNames = Object.keys(FOOD_TYPES);
    for (var ci = 0; ci < tc; ci++) {
        var n = allNames[Math.floor(Math.random() * allNames.length)];
        currentOrder[n] = (currentOrder[n] || 0) + (isDifficult ? 2 : (Math.floor(Math.random() * 2) + 1));
    }
    returnBasketToStock(); refreshAllStockMeshes(); updateOrderDisplay(); updateUI();
    var orderStr = '';
    var orderKeys = Object.keys(currentOrder);
    for (var ok = 0; ok < orderKeys.length; ok++) {
        if (ok > 0) orderStr += ', ';
        orderStr += orderKeys[ok] + 'x' + currentOrder[orderKeys[ok]];
    }
    addLog("Customer wants: " + orderStr, "#85c1e9");
}
function updateOrderDisplay() {
    var d = document.getElementById('order-display'); d.innerHTML = '';
    var orderNames = Object.keys(currentOrder);
    for (var od = 0; od < orderNames.length; od++) {
        var oname = orderNames[od]; var needed = currentOrder[oname]; var inB = 0;
        for (var ib = 0; ib < basket.length; ib++) { if (basket[ib].name === oname) inB++; }
        var cls = inB >= needed ? 'collected' : 'missing';
        d.innerHTML += '<div class="order-item ' + cls + '"><span>' + oname + '</span><span>' + inB + '/' + needed + '</span></div>';
    }
}
function fulfillOrder() {
    var orderNames = Object.keys(currentOrder);
    for (var fc = 0; fc < orderNames.length; fc++) {
        var fname = orderNames[fc]; var needed = currentOrder[fname]; var inB = 0;
        for (var fib = 0; fib < basket.length; fib++) { if (basket[fib].name === fname) inB++; }
        if (inB < needed) { addLog("Need " + (needed - inB) + " more " + fname + "!", "#fab1a0"); return; }
    }
    var totalSale = 0, spoiledCount = 0;
    for (var fs = 0; fs < orderNames.length; fs++) {
        var fsname = orderNames[fs];
        for (var fq = 0; fq < currentOrder[fsname]; fq++) {
            var idx = -1;
            for (var fi = 0; fi < basket.length; fi++) { if (basket[fi].name === fsname) { idx = fi; break; } }
            if (idx >= 0) { if (basket[idx].daysLeft <= 0) spoiledCount++; totalSale += basket[idx].sellPrice; basket.splice(idx, 1); }
        }
    }
    money += totalSale; addLog("Order complete! +$" + totalSale, "#2ecc71");
    screenMat.emissiveIntensity = 2; setTimeout(function() { screenMat.emissiveIntensity = 0.5; }, 300);
    if (spoiledCount > 0) { var fine = isDifficult ? 50 : 25; money -= fine; addLog("HEALTH VIOLATION: " + spoiledCount + " spoiled! -$" + fine, "#d63031"); }
    returnBasketToStock(); refreshAllStockMeshes(); newCustomer(); updateUI();
}
function skipCustomer() {
    if (isDifficult) { money -= 15; addLog("Karen trashed you on social media! -$15", "#d63031"); }
    else { addLog("Customer left."); }
    returnBasketToStock(); refreshAllStockMeshes(); removeCustomer3D(); newCustomer();
    updateUI();
}
// === ORDERING PHASE ===
function startOrderingPhase() {
    gamePhase = 'ordering'; showPhase('ordering'); removeCustomer3D(); pendingOrder = {};
    closeStoreZone.visible = false;
    sleepZone.visible = true;
    buildCatalog(); addLog("Store closed. Use the catalog to order, then walk to the BLUE square to sleep!", "#85c1e9"); updateUI();
}
function buildCatalog() {
    var container = document.getElementById('catalog-items'); container.innerHTML = '';
    var sections = {'Shelf Items': [], 'Refrigerated Items': []};
    var foodNames = Object.keys(FOOD_TYPES);
    for (var bn = 0; bn < foodNames.length; bn++) {
        if (FOOD_TYPES[foodNames[bn]].storage === 'shelf') sections['Shelf Items'].push(foodNames[bn]);
        else sections['Refrigerated Items'].push(foodNames[bn]);
    }
    var sectionNames = Object.keys(sections);
    for (var sn = 0; sn < sectionNames.length; sn++) {
        var secName = sectionNames[sn];
        var sDiv = document.createElement('div'); sDiv.className = 'cat-section';
        var prefix = secName === 'Refrigerated Items' ? '&#10052; ' : '';
        sDiv.innerHTML = '<div class="cat-section-title">' + prefix + secName + '</div>';
        var items = sections[secName];
        for (var si2 = 0; si2 < items.length; si2++) {
            var iname = items[si2]; var idata = FOOD_TYPES[iname];
            var item = document.createElement('div'); item.className = 'cat-item';
            var colorHex = idata.color.toString(16); while (colorHex.length < 6) colorHex = '0' + colorHex;
            var lifeStr = idata.perish ? idata.life + 'd' : 'Long';
            item.innerHTML = '<div style="display:flex;align-items:center;gap:6px;flex:1;"><span class="cat-dot" style="background:#' + colorHex + '"></span><div><div class="cat-name">' + iname + '</div><div class="cat-detail">$' + idata.buy + ' | Sells $' + idata.sell + ' | ' + lifeStr + '</div></div></div><div class="cat-btns"><button onclick="changeOrder(\'' + iname + '\',-1)">-</button><span class="cat-qty" id="qty-' + iname + '">0</span><button onclick="changeOrder(\'' + iname + '\',1)">+</button></div>';
            sDiv.appendChild(item);
        }
        container.appendChild(sDiv);
    }
}
function changeOrder(name, delta) {
    pendingOrder[name] = Math.max(0, (pendingOrder[name] || 0) + delta);
    document.getElementById('qty-' + name).textContent = pendingOrder[name];
    var total = 0; var poNames = Object.keys(pendingOrder);
    for (var po = 0; po < poNames.length; po++) total += pendingOrder[poNames[po]] * FOOD_TYPES[poNames[po]].buy;
    document.getElementById('order-total').textContent = '$' + total;
}
function placeOrder() {
    var total = 0; var poNames = Object.keys(pendingOrder);
    for (var pt = 0; pt < poNames.length; pt++) total += pendingOrder[poNames[pt]] * FOOD_TYPES[poNames[pt]].buy;
    if (total > money) { addLog("Can't afford!", "#ff7675"); return; }
    money -= total; addLog("Order placed: $" + total + ". Delivery tomorrow.", "#85c1e9");
    truckDelivery = [];
    for (var pn = 0; pn < poNames.length; pn++) {
        for (var pi = 0; pi < pendingOrder[poNames[pn]]; pi++)
            truckDelivery.push({name:poNames[pn]});
    }
    for (var ag = 0; ag < storeStock.length; ag++) { if (storeStock[ag].perish) storeStock[ag].daysLeft--; }
    day++; gamePhase = 'unpack_morning'; showPhase('unpack_morning');
    sleepZone.visible = false;
    // Reset player position to inside store
    playerGroup.position.set(0, 0, 3);
    if (truckDelivery.length > 0) {
        createTruckBoxes();
        truckGroup.visible = true;
        truckGroup.position.x = -8;
        shelfUnpackZone.visible = true;
        fridgeUnpackZone.visible = true;
        addLog("--- Day " + day + " Morning ---", "#f5d76e");
        addLog("Delivery arrived! Walk to the truck outside.", "#c39bd3");
    } else {
        truckGroup.visible = false;
        shelfUnpackZone.visible = false;
        fridgeUnpackZone.visible = false;
        addLog("--- Day " + day + " Morning ---", "#f5d76e");
        addLog("No deliveries. Opening store."); triggerMorningEvents();
        gamePhase = 'store_hours'; showPhase('store_hours'); currentCustomerIdx = 0;
        newCustomer();
    }
    refreshAllStockMeshes(); updateUI();
}
function cleanInventory() {
    var spoiled = []; var clean = [];
    for (var ci = 0; ci < storeStock.length; ci++) {
        if (storeStock[ci].daysLeft <= 0) { if (storeStock[ci].mesh) scene.remove(storeStock[ci].mesh); spoiled.push(storeStock[ci]); }
        else clean.push(storeStock[ci]);
    }
    storeStock = clean; refreshAllStockMeshes(); addLog("Tossed " + spoiled.length + " spoiled items."); updateUI();
}
// === UI MANAGEMENT ===
function showPhase(phase) {
    var banner = document.getElementById('phase-banner'), hint = document.getElementById('controls-hint');
    var panels = ['order-panel','catalog-panel','truck-panel','basket-panel'];
    for (var hp = 0; hp < panels.length; hp++)
        document.getElementById(panels[hp]).classList.add('hidden');
        switch (phase) {
            case 'unpack_morning':
                banner.className = 'phase-banner phase-unpack'; banner.textContent = 'Day ' + day + ': Unpack Delivery';
                document.getElementById('truck-panel').classList.remove('hidden');
                hint.textContent = 'WASD move | Mouse look | Walk to truck outside | E to pick up/unpack boxes | Walk to GREEN square to open store';
                break;
            case 'store_hours':
                banner.className = 'phase-banner phase-store'; banner.textContent = 'Store Hours - Collect & Serve';
                document.getElementById('order-panel').classList.remove('hidden');
                document.getElementById('basket-panel').classList.remove('hidden');
                hint.textContent = 'WASD move | Mouse look | Walk to shelves/fridge | E to collect items | Walk to ORANGE square when done';
                break;
            case 'ordering':
                banner.className = 'phase-banner phase-order'; banner.textContent = 'End of Day: Order Supplies';
                document.getElementById('catalog-panel').classList.remove('hidden');
                hint.textContent = 'Use catalog to order stock | Walk to BLUE square to sleep & start next day';
                break;
        }
}
function addLog(msg, color) {
    color = color || "#55efc4";
    document.getElementById('log').innerHTML = '<div style="color:' + color + '">&gt; ' + msg + '</div>' + document.getElementById('log').innerHTML;
}
function updateUI() {
    document.getElementById('money-display').innerText = '$' + money;
    document.getElementById('day-display').innerText = day;
    document.getElementById('cust-count-display').innerText = currentCustomerIdx + '/' + getCustomersPerDay();
    document.getElementById('basket-count').innerText = basket.length;
    var invList = document.getElementById('inv-list'); invList.innerHTML = '';
    var sc = {};
    for (var ui = 0; ui < storeStock.length; ui++) {
        var k = storeStock[ui].name;
        if (!sc[k]) sc[k] = {total:0, spoiled:0, storage:storeStock[ui].storage};
        sc[k].total++; if (storeStock[ui].daysLeft <= 0) sc[k].spoiled++;
    }
    var scNames = Object.keys(sc);
    for (var sn2 = 0; sn2 < scNames.length; sn2++) {
        var sname = scNames[sn2]; var sdata = sc[sname];
        var div = document.createElement('div'); div.className = 'inv-row';
        var spText = sdata.spoiled > 0 ? ' <span class="spoiled">(' + sdata.spoiled + ' bad)</span>' : '';
        var sicon = sdata.storage === 'fridge' ? '&#10052;' : '&#128230;';
        div.innerHTML = '<span>' + sicon + ' ' + sname + '</span><span>x' + sdata.total + spText + '</span>';
        invList.appendChild(div);
    }
    var bd = document.getElementById('basket-items'); bd.innerHTML = '';
    if (basket.length === 0) { bd.innerHTML = '<span style="color:#666;font-size:0.75rem;">Empty - pick up items from shelves</span>'; }
    else {
        var bcount = {};
        for (var bi2 = 0; bi2 < basket.length; bi2++) bcount[basket[bi2].name] = (bcount[basket[bi2].name] || 0) + 1;
        var bcNames = Object.keys(bcount);
        for (var bn2 = 0; bn2 < bcNames.length; bn2++) {
            var tag = document.createElement('span'); tag.className = 'basket-tag';
            tag.textContent = bcNames[bn2] + ' x' + bcount[bcNames[bn2]]; bd.appendChild(tag);
        }
    }
    if (money < 0) document.getElementById('bankrupt-overlay').classList.remove('hidden');
}
function checkTriggerZones() {
    if (zoneCooldown > 0) return;
    var pPos = playerGroup.position;
    // Green zone: open store (after all boxes unpacked)
    if (openStoreZone.visible && gamePhase === 'unpack_morning') {
        var oz = openStoreZone.position;
        if (Math.abs(pPos.x - oz.x) < 2.5 && Math.abs(pPos.z - oz.z) < 2.5) {
            zoneCooldown = 120;
            finishUnpacking();
            return;
        }
    }
    // Orange zone: close store (after all customers served)
    if (closeStoreZone.visible && gamePhase === 'store_hours') {
        var cz = closeStoreZone.position;
        if (Math.abs(pPos.x - cz.x) < 2.5 && Math.abs(pPos.z - cz.z) < 2.5) {
            zoneCooldown = 120;
            startOrderingPhase();
            return;
        }
    }
    // Blue zone: sleep / place order (during ordering phase)
    if (sleepZone.visible && gamePhase === 'ordering') {
        var sz = sleepZone.position;
        if (Math.abs(pPos.x - sz.x) < 2.5 && Math.abs(pPos.z - sz.z) < 2.5) {
            if (Object.keys(pendingOrder).length === 0) {
                addLog("Add items to your order first!", "#ff7675");
                zoneCooldown = 60;
                return;
            }
            zoneCooldown = 120;
            placeOrder();
            return;
        }
    }
}
function updateInteractionPrompt() {
    var prompt = document.getElementById('interact-prompt'), pPos = playerGroup.position;
    // Zone prompts
    if (openStoreZone.visible && gamePhase === 'unpack_morning') {
        var oz2 = openStoreZone.position;
        if (Math.abs(pPos.x - oz2.x) < 3 && Math.abs(pPos.z - oz2.z) < 3) {
            prompt.style.display = 'block'; prompt.style.color = '#00ff44';
            prompt.textContent = 'Walk here to OPEN STORE';
            return;
        }
    }
    if (closeStoreZone.visible && gamePhase === 'store_hours') {
        var cz2 = closeStoreZone.position;
        if (Math.abs(pPos.x - cz2.x) < 3 && Math.abs(pPos.z - cz2.z) < 3) {
            prompt.style.display = 'block'; prompt.style.color = '#ff8800';
            prompt.textContent = 'Walk here to CLOSE STORE & ORDER';
            return;
        }
    }
    if (sleepZone.visible && gamePhase === 'ordering') {
        var sz2 = sleepZone.position;
        if (Math.abs(pPos.x - sz2.x) < 3 && Math.abs(pPos.z - sz2.z) < 3) {
            prompt.style.display = 'block'; prompt.style.color = '#3399ff';
            prompt.textContent = 'Walk here to SLEEP & START NEXT DAY';
            return;
        }
    }
    prompt.style.color = '#f1c40f'; // reset color
    if (gamePhase === 'store_hours') {
        var nearest = null, nd = 3;
        for (var ip = 0; ip < storeStock.length; ip++) {
            if (storeStock[ip].mesh && storeStock[ip].daysLeft > 0) {
                var d = pPos.distanceTo(storeStock[ip].mesh.position);
                if (d < nd) { nd = d; nearest = storeStock[ip]; }
            }
        }
        if (nearest) { prompt.style.display = 'block'; prompt.textContent = '[E] Pick up ' + nearest.name; }
        else { prompt.style.display = 'none'; }
    } else if (gamePhase === 'unpack_morning') {
        if (carriedBox) {
            var inShelfZone = (pPos.x > -12 && pPos.x < -2 && pPos.z > -10 && pPos.z < -1);
            var inFridgeZone = (pPos.x > 8 && pPos.x < 16 && pPos.z > -10 && pPos.z < -1);
            if (inShelfZone || inFridgeZone) {
                prompt.style.display = 'block';
                prompt.textContent = '[E] Unpack ' + carriedBox.name + ' x' + carriedBox.qty + ' here';
            } else {
                prompt.style.display = 'block';
                prompt.textContent = 'Carry box to shelves or fridge area to unpack';
                prompt.style.color = '#aaa';
            }
        } else {
            // Check for nearby truck boxes
            var bnearest = null, bnd = 4;
            for (var bp = 0; bp < truckBoxMeshes.length; bp++) {
                if (truckBoxMeshes[bp].mesh) {
                    var worldPos = new THREE.Vector3();
                    truckBoxMeshes[bp].mesh.getWorldPosition(worldPos);
                    var bd3 = pPos.distanceTo(worldPos);
                    if (bd3 < bnd) { bnd = bd3; bnearest = truckBoxMeshes[bp]; }
                }
            }
            if (bnearest) { prompt.style.display = 'block'; prompt.textContent = '[E] Pick up ' + bnearest.name + ' x' + bnearest.qty; prompt.style.color = '#f1c40f'; }
            else { prompt.style.display = 'none'; }
        }
    } else { prompt.style.display = 'none'; }
}
// === FIRST PERSON CAMERA UPDATE ===
function updateCamera() {
    // Position camera at player eye level
    camera.position.set(playerGroup.position.x, 1.7, playerGroup.position.z);
    // Apply yaw and pitch
    var euler = new THREE.Euler(pitch, yaw, 0, 'YXZ');
    camera.quaternion.setFromEuler(euler);
    // Update carried box position (float in front of player, lower)
    if (carriedBoxMesh) {
        var forward = new THREE.Vector3(0, 0, -1);
        forward.applyQuaternion(camera.quaternion);
        carriedBoxMesh.position.set(
            camera.position.x + forward.x * 1.2,
            camera.position.y - 0.5 + forward.y * 1.2,
            camera.position.z + forward.z * 1.2
        );
        carriedBoxMesh.rotation.y = yaw;
    }
}
// === PARTICLES ===
var partCount = 120, partGeo = new THREE.BufferGeometry(), partPos = new Float32Array(partCount * 3);
for (var ppi = 0; ppi < partCount; ppi++) {
    partPos[ppi*3] = (Math.random()-0.5)*34; partPos[ppi*3+1] = Math.random()*10;
    partPos[ppi*3+2] = (Math.random()-0.5)*26;
}
partGeo.setAttribute('position', new THREE.BufferAttribute(partPos, 3));
scene.add(new THREE.Points(partGeo, new THREE.PointsMaterial({color:0xffeebb, size:0.04, transparent:true, opacity:0.3})));
// === ANIMATION LOOP ===
var clock = new THREE.Clock();
function animate() {
    requestAnimationFrame(animate);
    var dt = clock.getDelta(), t = clock.getElapsedTime();
    if (zoneCooldown > 0) zoneCooldown--;
    updatePlayer(dt); updateCamera(); updateInteractionPrompt(); checkTriggerZones();
    if (customerGroup && customerVisible) {
        if (customerGroup.position.z > 16.1) {
            customerGroup.position.z += (16 - customerGroup.position.z) * 3 * dt;
            customerGroup.position.y = Math.abs(Math.sin(t*8))*0.08;
        } else {
            customerGroup.position.z = 16;
            customerGroup.position.y = 0;
            customerGroup.rotation.y = Math.sin(t*1.5)*0.05;
        }
    }
    if (customerGroup && !customerVisible) {
        customerGroup.position.z += 8*dt;
        if (customerGroup.position.z > 24) { scene.remove(customerGroup); customerGroup = null; }
    }
    // Truck animation
    if (truckGroup.visible && truckGroup.position.x < -8) truckGroup.position.x += 8*dt;
    else if (truckGroup.visible) truckGroup.position.x = -8;
    // Zone pulsing
    var pulse = 0.35 + Math.sin(t * 3) * 0.2;
    if (gamePhase === 'unpack_morning') {
        shelfZoneMat.opacity = pulse;
        fridgeZoneMat.opacity = pulse;
    }
    if (openStoreZone.visible) openStoreMat.opacity = pulse;
    if (closeStoreZone.visible) closeStoreMat.opacity = pulse;
    if (sleepZone.visible) sleepMat.opacity = pulse;
    // Drift clouds slowly
    for (var ci2 = 0; ci2 < clouds.length; ci2++) {
        clouds[ci2].position.x += dt * 0.5;
        if (clouds[ci2].position.x > 100) clouds[ci2].position.x = -100;
    }
    var pArr = partGeo.attributes.position.array;
    for (var pai = 0; pai < partCount; pai++) { pArr[pai*3+1] += dt*0.1; if (pArr[pai*3+1] > 10) pArr[pai*3+1] = 0; }
    partGeo.attributes.position.needsUpdate = true;
    fridgeGlow.intensity = 0.6 + Math.sin(t*2)*0.05;
    renderer.render(scene, camera);
}
animate();
window.addEventListener('resize', function() {
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(window.innerWidth, window.innerHeight);
});
startDay1();
</script>
</body>
</html>

