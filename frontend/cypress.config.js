import { defineConfig } from 'cypress';

export default defineConfig({
    e2e: {
        baseUrl: 'http://localhost:5173',
        video: true,
        screenshotOnRunFailure: true,
        viewportWidth: 1280,
        viewportHeight: 720,
        supportFile: 'cypress/support/e2e.js',
        setupNodeEvents(on, config) {
            const { addLog, saveSRT, reset } = require('./cypress/support/srt-generator.js');

            // Custom task for logging
            on('task', {
                log({ message }) {
                    addLog(message);
                    console.log('📝 Log:', message);
                    return null;
                },
                saveSRT({ specName }) {
                    const filePath = saveSRT(specName);
                    return filePath;
                },
                resetSRT() {
                    reset();
                    return null;
                }
            });

            // Generate SRT after each spec
            on('after:spec', (spec, results) => {
                const specName = spec.name;
                console.log(`\n🎬 Generating SRT for: ${specName}`);
                saveSRT(specName);
                reset();
            });
        },
    },
});
