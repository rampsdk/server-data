ramp.onNet('hello-js:welcome', text => {
    console.log(`${text} (from JS)`);
    // emitNet(...) works too: ramp. just makes it clear the function comes from RAMP
    ramp.emitNet('hello-js:ping', ramp.GetGameTimer());
});

ramp.onNet('hello-js:pong', sent => {
    // GetEntityCoords(ped, false) works too: natives. just makes it clear the function comes from the game
    const [x, y, z] = natives.GET_ENTITY_COORDS(natives.PLAYER_PED_ID(), false);
    console.log(`pong after ${ramp.GetGameTimer() - sent} ms, standing at ${x.toFixed(1)} ${y.toFixed(1)} ${z.toFixed(1)}`);
});

ramp.RegisterCommand('jspos', () => {
    const ped = natives.PLAYER_PED_ID();
    const [x, y, z] = natives.GET_ENTITY_COORDS(ped, false);
    console.log(`JS on V8 ${typeof require === 'undefined' ? 'without' : 'with'} Node.js: ${x.toFixed(1)} ${y.toFixed(1)} ${z.toFixed(1)}, heading ${natives.GET_ENTITY_HEADING(ped).toFixed(0)}`);
});
