exports('runJS', (snippet) => {
    if (ramp.IsDuplicityVersion() && ramp.GetInvokingResource() !== ramp.GetCurrentResourceName()) {
        return [ 'Invalid caller.', false ];
    }

    try {
        return [ new Function(snippet)(), false ];
    } catch (e) {
        return [ false, e.toString() ];
    }
});
