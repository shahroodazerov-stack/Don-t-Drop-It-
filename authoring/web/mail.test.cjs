const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');

function setup(clipboard) {
	const prompts = [];
	const window = { prompt: (...args) => prompts.push(args) };
	const document = { getElementById() {}, querySelector() {} };
	vm.runInNewContext(fs.readFileSync(path.join(__dirname, 'opening.js'), 'utf8'),
		{ window, navigator: { clipboard }, document });
	return { prompts, mail: window.CourierMail };
}

test('a second tap cannot overwrite a race still on its way to the clipboard', async () => {
	const links = [];
	let finish;
	const { mail, prompts } = setup({ writeText(link) {
		links.push(link);
		return new Promise(resolve => { finish = resolve; });
	} });
	const delivery = mail.copy('#race=first');
	assert.equal(mail.pending, true);
	await mail.copy('#race=second');
	assert.deepEqual(links, ['#race=first']);
	finish();
	await delivery;
	assert.equal(mail.copied, true);
	assert.equal(mail.pending, false);
	assert.deepEqual(prompts, []);
});

test('manual selection works without a clipboard or permission', async () => {
	for (const clipboard of [undefined, { async writeText() { throw new Error('Denied'); } }]) {
		const { mail, prompts } = setup(clipboard);
		await mail.copy('#race=first');
		assert.equal(mail.copied, false);
		assert.equal(mail.pending, false);
		assert.deepEqual(prompts, [['Copy your race link', '#race=first']]);
	}
});
