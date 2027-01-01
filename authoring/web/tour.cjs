// Opens the site once for each tour, side by side, and prints what the game
// asked the graphics driver to compile. Run by shaders.py.
//   node tour.cjs <site folder> <chromium or ""> <tour> [tour...]
const { chromium } = require('playwright');
const fs = require('fs');
const http = require('http');
const path = require('path');

const [site, browserPath, ...tours] = process.argv.slice(2);
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.json': 'application/json' };

function watch() {
	const list = window.Programs = { pairs: [] };
	const canvas = HTMLCanvasElement.prototype;
	const context = canvas.getContext;
	canvas.getContext = function (type, attributes) {
		if (type === 'webgl2' && this.id === 'canvas' && !list.attributes) list.attributes = { ...attributes };
		return context.call(this, type, attributes);
	};
	const gl = WebGL2RenderingContext.prototype;
	const wrap = (name, note) => {
		const native = gl[name];
		gl[name] = function (...args) { note.apply(this, args); return native.apply(this, args); };
	};
	wrap('shaderSource', (shader, text) => { shader.text = text; });
	wrap('attachShader', function (program, shader) {
		// Vertex source first, whatever the order.
		(program.parts ??= [])[this.getShaderParameter(shader, this.SHADER_TYPE) === this.VERTEX_SHADER ? 0 : 1] = shader.text;
	});
	wrap('transformFeedbackVaryings', (program) => { program.streams = true; });
	// Nobody looks at the pictures, and painting them without a graphics card takes minutes.
	for (const name of ['drawArrays', 'drawElements', 'drawArraysInstanced', 'drawElementsInstanced']) gl[name] = () => {};
	wrap('linkProgram', (program) => { if (!program.streams) list.pairs.push(program.parts); });
}

(async () => {
	const server = http.createServer((request, reply) => {
		const file = path.join(site, decodeURIComponent(request.url.split('?')[0]).replace(/\/$/, '/index.html'));
		if (!fs.existsSync(file)) return reply.writeHead(404).end();
		reply.writeHead(200, { 'content-type': TYPES[path.extname(file)] || 'application/octet-stream' });
		return fs.createReadStream(file).pipe(reply);
	}).listen(0, '127.0.0.1');
	const browser = await chromium.launch({ executablePath: browserPath || undefined,
		args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
	const lists = await Promise.all(tours.map(async (tour) => {
		const page = await browser.newPage({ viewport: { width: 200, height: 125 } });
		await page.addInitScript(watch);
		const remaining = tour.split(',').slice(1);
		const done = new Promise((resolve, reject) => {
			// Allow slow software renderers to make progress, but never
			// accept a partial list from a browser stranded on one stop.
			let timer;
			const watchStop = () => {
				clearTimeout(timer);
				timer = setTimeout(() => reject(new Error('Stuck on ' + tour + ' before ' + remaining[0])), 20 * 60 * 1000);
				timer.unref();
			};
			watchStop();
			page.on('console', (message) => {
				const text = message.text();
				if (/^TOUR|ERROR/.test(text)) console.error(tour, text);
				if (/^TOUR \d+$/.test(text) && text !== 'TOUR ' + remaining.shift()) reject(new Error('Unexpected stop ' + text));
				if (text.startsWith('TOUR ')) watchStop();
				if (text === 'TOUR done') {
					clearTimeout(timer);
					if (remaining.length) reject(new Error('Missing stops ' + remaining));
					else resolve();
				}
				if (/^(SCRIPT )?ERROR:/.test(text)) reject(new Error(text));
			});
			page.on('pageerror', reject);
			page.on('crash', () => reject(new Error('Crashed on ' + tour)));
		});
		const url = `http://127.0.0.1:${server.address().port}/?tour=${tour}`;
		await Promise.all([page.goto(url, { waitUntil: 'domcontentloaded', timeout: 180000 }), done]);
		const list = await page.evaluate(() => window.Programs);
		await page.close();
		return list;
	}));
	await browser.close();
	server.close();
	process.stdout.write(JSON.stringify(lists), () => process.exit());
})().catch((error) => { console.error(error); process.exit(1); });
