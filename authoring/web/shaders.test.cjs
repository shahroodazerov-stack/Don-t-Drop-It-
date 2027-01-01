// The optional catalogue must be transparent to Godot, including when
// the player reaches a shader before its background compilation starts.
const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname, 'shaders.js'), 'utf8');

function game({ phone = false, title = 1, missing = false, linked = true, parallel = false } = {}) {
	let compiled = 0, links = 0, cancelled = 0;
	const catalogue = {
		title, first: Math.max(title, 2), parts: ['vertex', 'sky', 'grass', 'glitter'],
		sources: [0, 1, 2, 3].map((i) => [[i, 1]]),
		programs: [[0, 1], [0, 2], [0, 3]],
	};
	class Context {
		VERTEX_SHADER = 1;
		FRAGMENT_SHADER = 2;
		LINK_STATUS = 3;
		COMPILE_STATUS = 4;
		getExtension() { return parallel ? { COMPLETION_STATUS_KHR: 5 } : null; }
		isContextLost() { return false; }
		createShader() { return {}; }
		shaderSource(shader, text) { shader.glsl = text; }
		compileShader(shader) { assert.ok(shader.glsl); compiled++; }
		deleteShader() {}
		getShaderParameter() { return true; }
		createProgram() { return {}; }
		attachShader() {}
		transformFeedbackVaryings() {}
		linkProgram(program) { program.id = ++links; }
		getProgramParameter(program, name) { return name === 5 || (program.id && linked); }
		useProgram(program) { return program.id; }
		deleteProgram(program) { if (program.id) cancelled++; }
	}
	for (const method of ['getUniformLocation', 'getUniformBlockIndex', 'uniformBlockBinding', 'getActiveUniform',
		'getActiveUniforms', 'getActiveUniformBlockParameter', 'getActiveUniformBlockName', 'getAttribLocation', 'getActiveAttrib',
		'getProgramInfoLog', 'getUniformIndices', 'getUniform', 'validateProgram']) Context.prototype[method] = () => {};
	const gl = new Context();
	const context = {
		console, window: {}, WebGL2RenderingContext: Context, clearTimeout,
		setTimeout: (f, ms) => ms === 3000 ? setTimeout(f, ms) : setImmediate(f),
		matchMedia: () => ({ matches: phone }),
		document: { hidden: false, getElementById: () => ({ getContext: () => gl }) },
		fetch: async () => ({ ok: !missing, json: async () => catalogue }),
	};
	const shaders = vm.runInNewContext(source + '\nShaders', context);
	const request = (text, streams = false) => {
		const program = gl.createProgram();
		for (const [type, part] of [[1, 'vertex'], [2, text]]) {
			const shader = gl.createShader(type);
			gl.shaderSource(shader, part);
			gl.compileShader(shader);
			assert.equal(gl.getShaderParameter(shader, gl.COMPILE_STATUS), true);
			gl.attachShader(program, shader);
		}
		if (streams) gl.transformFeedbackVaryings(program);
		gl.linkProgram(program);
		const id = gl.useProgram(program);
		gl.deleteProgram(program);
		return id;
	};
	return { shaders, request, counts: () => [compiled, links, cancelled], document: context.document };
}

test('the player can start at the title and a touch device skips the last detail level', async () => {
	const { shaders, counts } = game({ phone: true, parallel: true });
	const ready = [];
	await shaders.open(() => ready.push(counts()));
	assert.deepEqual(ready, [[2, 1, 0]]);
	assert.deepEqual(counts(), [3, 2, 0]);
});

test('a game that reaches a road immediately does not prepare the same program twice', async () => {
	const { shaders, request, counts } = game();
	let onRoad;
	await shaders.open(() => { onRoad = request('grass'); });
	assert.equal(onRoad, 2);
	assert.deepEqual(counts(), [5, 3, 1]);
	assert.equal(request('sky'), 1);
	assert.equal(request('sky'), 4);
	assert.equal(shaders.used, 1);
	assert.equal(shaders.missed, 2);
});

test('a transform feedback program always uses its own link and preserves the ordinary one', async () => {
	const { shaders, request } = game();
	await shaders.open(() => {});
	assert.equal(request('grass', true), 4);
	assert.equal(request('grass'), 2);
});

test('a failed link is discarded and compiled normally', async () => {
	const { shaders, request, counts } = game({ linked: false });
	await shaders.open(() => {});
	assert.equal(request('grass'), 4);
	assert.deepEqual(counts(), [6, 4, 2]);
});

test('an absent, invalid or title-only catalogue always releases the loader once', async () => {
	for (const options of [{ missing: true }, { title: 0 }, { title: 3 }]) {
		const { shaders, counts } = game(options);
		let calls = 0;
		await shaders.open(() => calls++);
		assert.equal(calls, 1);
		assert.equal(counts()[1], options.title === 3 ? 3 : 0);
	}
});

test('background work pauses in a hidden document', async () => {
	const { shaders, document, counts } = game();
	let resume;
	document.addEventListener = (event, callback) => { if (event === 'visibilitychange') resume = callback; };
	const opening = shaders.open(() => { document.hidden = true; });
	await new Promise(setImmediate);
	assert.deepEqual(counts(), [2, 1, 0]);
	document.hidden = false;
	resume();
	await opening;
	assert.deepEqual(counts(), [4, 3, 0]);
});
