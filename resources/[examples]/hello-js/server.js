const os = require('os');

ramp.on('playerJoining', name => {
    console.log(`${name} joined as #${source}`);
    ramp.emitNet('hello-js:welcome', source, `Welcome ${name}!`);
});

ramp.onNet('hello-js:ping', sent => {
    ramp.emitNet('hello-js:pong', source, sent, ramp.GetGameTimer());
});

ramp.RegisterCommand('hellojs', () => {
    console.log(`hello from Node.js ${process.version} on ${os.platform()} to ${ramp.GetPlayers().length} player(s)`);
    console.log(`the Lua example says: ${exports.hello.greeting('JS')}`);
});

exports('greeting', name => `Hello ${name}, from JS`);

exports('later', async ms => {
    await ramp.Wait(ms);
    return `waited ${ms} ms`;
});
