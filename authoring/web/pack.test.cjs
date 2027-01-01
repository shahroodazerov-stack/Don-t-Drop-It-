// Exercise the same file reads as Godot, including a short HTTP response.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, 'pack.js'), 'utf8');

function game() {
	const node = { stream_ops: {} };
	const volume = { writeFile() {}, lookupPath: () => ({ node }) };
	const received = [];
	const requests = [];
	const manifest = { first: 1, career: 7, size: 26, bytes: 4, parts: [0, 1, 2, 3, 4, 5, 6] };
	const response = (bytes) => ({ ok: true, arrayBuffer: async () => Uint8Array.from(bytes).buffer });
	const context = {
		console, setTimeout, clearTimeout, matchMedia: () => ({ matches: true }), navigator: {},
		document: { hidden: false, addEventListener() {} },
		fetch(url) {
			if (url === 'pack.json') return Promise.resolve({ ok: true, json: () => manifest });
			return new Promise((resolve) => requests.push([url, (bytes) => resolve(response(bytes))]));
		},
		Shaders: { open: (done) => done() },
		XMLHttpRequest: class {
			open(_method, url) { received.push(url); }
			overrideMimeType() {}
			send() {
				this.status = 200;
				this.responseText = String.fromCharCode(5, 6, 7, 8);
			}
		},
	};
	const pack = vm.runInNewContext(source + '\nPack', context);
	const start = async (bytes = [1, 2, 3, 4]) => {
		await pack.open({ loadPromise: async () => response(typeof bytes === 'function' ? bytes() : bytes).arrayBuffer() });
		pack.mount(volume, 'index.pck');
	};
	return { pack, context, start, requests, received };
}

test('a short opening download stops before the pack mounts', async () => {
	const { start, requests } = game();
	await assert.rejects(start([1, 2]), /stopped early/);
	assert.equal(requests.length, 0);
});

test('a short background transfer retries on demand and spans file boundaries', async () => {
	const { pack, start, requests, received } = game();
	await start();
	assert.equal(requests.length, 4);
	requests[0][1]([5, 6]);
	requests[1][1]([9, 10, 11, 12]);
	await new Promise(setImmediate);
	assert.equal(pack.parts.has(1), false);
	const out = new Uint8Array(10);
	assert.equal(pack.read(null, out, 1, 8, 2), 8);
	assert.deepEqual(Array.from(out), [0, 3, 4, 5, 6, 7, 8, 9, 10, 0]);
	assert.deepEqual(received, ['pack/1.bin']);
	assert.equal(pack.read(null, out, 1, 8, 2), 8);
	assert.equal(received.length, 1);
});

test('the last part may be short and the opening stays resident', async () => {
	const { pack, start } = game();
	await start();
	pack.keep = 1;
	pack.store(4, new Uint8Array(4));
	pack.store(6, Uint8Array.of(25, 26));
	const out = new Uint8Array(3);
	assert.equal(pack.read(null, out, 0, 3, 24), 2);
	assert.deepEqual(Array.from(out), [25, 26, 0]);
	assert.equal(pack.read(null, out, 0, 3, 26), 0);
	assert.deepEqual(Array.from(pack.parts.keys()), [0, 6]);
});

test('no prefetch while hidden, bounded work on return and after new progress', async () => {
	const { pack, start, context, requests } = game();
	context.document.hidden = true;
	pack.ahead = 2;
	await start();
	assert.equal(requests.length, 0);
	context.document.hidden = false;
	pack.follow();
	assert.equal(requests.length, 2);
	requests[1][1]([9, 10, 11, 12]);
	await new Promise(setImmediate);
	pack.part(2);
	assert.equal(requests.length, 3);
});

test('a fresh transfer can repair a short opening response before mounting', async () => {
	const { start, pack } = game();
	const downloads = [[1, 2], [1, 2, 3, 4]];
	await start(() => downloads.shift());
	assert.equal(downloads.length, 0);
	assert.deepEqual(Array.from(pack.part(0)), [1, 2, 3, 4]);
});

test('a jump does not prefetch the file it just read', async () => {
	const { start, pack, requests, received } = game();
	pack.ahead = 1;
	await start();
	pack.part(3);
	assert.deepEqual(received, ['pack/3.bin']);
	assert.deepEqual(requests.map(([url]) => url), ['pack/1.bin', 'pack/2.bin']);
});

test('damaged index stops before requests start', async () => {
	const { start, context, requests } = game();
	context.fetch = async () => ({
		ok: true, json: () => ({ first: 2, bytes: 4, size: 8, career: 1, parts: ['a', 'b'] }),
	});
	await assert.rejects(start(), /read the delivery routes/);
	assert.equal(requests.length, 0);
});

test('repeated short foreground reads stop and offer a reload', async () => {
	const { start, pack, context, received } = game();
	context.document.hidden = true;
	let warning = '';
	context.Opening = { showError: (message) => { warning = message; } };
	await start();
	// The fake server returns four bytes even for the two-byte final part.
	assert.throws(() => pack.part(6), /Could not download game part 6/);
	assert.equal(received.length, 4);
	assert.match(warning, /reload/);
	assert.equal(pack.parts.has(6), false);
});

test('a later read cannot release a route with outstanding requests', async () => {
	const { pack, start, requests } = game();
	pack.ahead = 1;
	await start();
	pack.index.cake = 6;
	assert.equal(pack.cakeProgress(), 0);
	assert.equal(requests.length, 4);
	pack.part(5);
	requests[3][1]([1, 2, 3, 4]);
	await new Promise(setImmediate);
	assert.equal(pack.cakeProgress(), .4);
	for (const [, finish] of requests.slice(0, 3)) finish([1, 2, 3, 4]);
	await new Promise(setImmediate);
	assert.equal(pack.cakeProgress(), 1);
	assert.equal(requests.filter(([url]) => url === 'pack/5.bin').length, 0);
});

// Run scheduled browser tasks independently of frames submitted by the game.
function browserTurn(context) {
	const tasks = [];
	context.setTimeout = (callback, duration) => {
		assert.equal(duration, 100);
		tasks.push(callback);
	};
	return () => {
		assert.equal(tasks.length, 1);
		tasks.shift()();
	};
}

test('a damaged part can retry on demand and a stalled transfer cannot trap the player', async () => {
	const { pack, context, start, requests, received } = game();
	await start();
	const turn = browserTurn(context);
	pack.index.cake = 3;
	assert.equal(pack.cakeProgress(), 0);
	requests[0][1]([1]);
	await new Promise(setImmediate);
	for (let i = 0; i < 120; i++) {
		assert.equal(pack.cakeProgress(), .5);
		turn();
	}
	assert.equal(pack.cakeProgress(), 1);
	pack.part(1);
	assert.deepEqual(received, ['pack/1.bin']);
});

test('background tabs and slow draws do not turn pending downloads into synchronous reads', async () => {
	const { pack, start, context, requests, received } = game();
	await start();
	const turn = browserTurn(context);
	pack.index.cake = 5;
	assert.equal(pack.cakeProgress(), 0);
	context.document.hidden = true;
	turn();
	assert.equal(pack.idle, 0);
	for (let i = 0; i < 300; i++) assert.equal(pack.cakeProgress(), 0);
	context.document.hidden = false;
	for (let part = 0; part < 4; part++) {
		// The renderer ran over 240 frames before a fetch callback in Chromium.
		for (let frame = 0; frame < 600; frame++) assert.equal(pack.cakeProgress(), part / 4);
		for (let i = 0; i < 100; i++) {
			assert.equal(pack.cakeProgress(), part / 4);
			turn();
		}
		requests[part][1]([5, 6, 7, 8]);
		await new Promise(setImmediate);
	}
	assert.equal(pack.cakeProgress(), 1);
	for (let part = 1; part <= 4; part++) pack.part(part);
	assert.deepEqual(received, []);
});

test('old manifests and a route larger than memory fall back to ordinary reads', async () => {
	const { pack, start } = game();
	await start();
	assert.equal(pack.cakeProgress(), 1);
	pack.index.cake = 6;
	pack.keep = 2;
	assert.equal(pack.cakeProgress(), 1);
	assert.equal(pack.routeEnd, 0);
});

test('an isolated read well beyond the window does not queue the entire gap', async () => {
	const { pack, start, requests } = game();
	pack.ahead = 2;
	await start();
	pack.index.size = 400;
	pack.index.parts = Array.from({ length: 100 }, (_, i) => i);
	pack.index.career = 90;
	pack.part(80);
	assert.equal(pack.reached, 0);
	assert.equal(requests.length, 2);
	requests[0][1]([5, 6, 7, 8]);
	await new Promise(setImmediate);
	pack.part(1);
	assert.equal(requests.length, 2);
	pack.part(2);
	assert.equal(requests.length, 3);
});
