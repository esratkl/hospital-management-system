const fs = require('fs');
const path = require('path');

class SRTGenerator {
    constructor() {
        this.logs = [];
        this.startTime = null;
    }

    addLog(message) {
        const timestamp = Date.now();
        if (!this.startTime) {
            this.startTime = timestamp;
        }
        this.logs.push({
            message,
            timestamp: timestamp - this.startTime
        });
    }

    formatTime(milliseconds) {
        const totalSeconds = Math.floor(milliseconds / 1000);
        const hours = Math.floor(totalSeconds / 3600);
        const minutes = Math.floor((totalSeconds % 3600) / 60);
        const seconds = totalSeconds % 60;
        const ms = milliseconds % 1000;

        return `${String(hours).padStart(2, '0')}:${String(minutes).padStart(2, '0')}:${String(seconds).padStart(2, '0')},${String(ms).padStart(3, '0')}`;
    }

    generateSRT() {
        let srtContent = '';

        this.logs.forEach((log, index) => {
            const startTime = log.timestamp;
            // Each subtitle shows for 3 seconds or until next log
            const duration = 3000;
            const endTime = startTime + duration;

            srtContent += `${index + 1}\n`;
            srtContent += `${this.formatTime(startTime)} --> ${this.formatTime(endTime)}\n`;
            srtContent += `${log.message}\n\n`;
        });

        return srtContent;
    }

    saveSRT(specName) {
        const srtDir = path.join(__dirname, '..', 'srt-output');

        // Create directory if it doesn't exist
        if (!fs.existsSync(srtDir)) {
            fs.mkdirSync(srtDir, { recursive: true });
        }

        const fileName = `${specName.replace(/\.cy\.js$/, '')}.srt`;
        const filePath = path.join(srtDir, fileName);

        const srtContent = this.generateSRT();
        fs.writeFileSync(filePath, srtContent, 'utf8');

        console.log(`✓ SRT file created: ${filePath}`);
        return filePath;
    }

    reset() {
        this.logs = [];
        this.startTime = null;
    }
}

// Global instance for each spec
let srtGenerator = new SRTGenerator();

module.exports = {
    addLog: (message) => srtGenerator.addLog(message),
    saveSRT: (specName) => srtGenerator.saveSRT(specName),
    reset: () => srtGenerator.reset(),
    getSRTGenerator: () => srtGenerator
};
